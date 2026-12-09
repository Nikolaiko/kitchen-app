import Foundation
import SwiftData
import Testing
@testable import kitchen_app

@Suite("История приготовления", .serialized)
@MainActor
struct CookingLogTests {
    @Test("V3.3 → V3.4 сохраняет рецепты, категории и покупки")
    func migrateExistingStore() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try KitchenStore.make(
                    schema: SchemaV3_3.self, migrationPlan: nil,
                    configuration: ModelConfiguration(url: url, cloudKitDatabase: .none)
                )
                let context = container.mainContext
                let recipe = SchemaV3_3.Recipe(title: "Омлет")
                let category = SchemaV3_3.Category(name: "Завтраки")
                let ingredient = SchemaV3_3.Ingredient(name: "Яйцо")
                context.insert(recipe)
                context.insert(category)
                context.insert(ingredient)
                recipe.category = category
                context.insert(SchemaV3_3.ShoppingItem(name: "Яйца", quantity: 6, unit: "шт", ingredient: ingredient))
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipe = try #require(context.fetch(FetchDescriptor<Recipe>()).first)
                #expect(recipe.title == "Омлет" && recipe.category?.name == "Завтраки")
                #expect(recipe.cookingLogs.isEmpty)
                #expect(try context.fetchCount(FetchDescriptor<CookingLog>()) == 0)
                let purchase = try #require(context.fetch(FetchDescriptor<ShoppingItem>()).first)
                #expect(purchase.quantity == 6 && purchase.ingredient?.name == "Яйцо")
            }
        }
    }

    @Test("Записи сохраняют поля и фото после перезапуска и удаления рецепта")
    func preserveCookingHistory() throws {
        let date = Date(timeIntervalSince1970: 1_800_000_000)
        let photo = Data(repeating: 0x42, count: 160_000)
        try withStore { url in
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipe = Recipe(title: "Омлет")
                context.insert(recipe)
                context.insert(CookingLog(recipe: recipe, cookedAt: date, rating: 5, notes: "Добавить зелень", photo: photo))
                context.insert(CookingLog(recipe: recipe, cookedAt: date.addingTimeInterval(-3600)))
                try context.save()
                #expect(recipe.cookingLogs.count == 2)
                recipe.title = "Омлет с сыром"
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipe = try #require(context.fetch(FetchDescriptor<Recipe>()).first)
                #expect(recipe.cookingLogs.count == 2)
                let log = try #require(recipe.cookingLogs.first { $0.rating == 5 })
                #expect(log.recipe === recipe)
                #expect(log.recipeTitle == "Омлет" && log.cookedAt == date)
                #expect(log.notes == "Добавить зелень" && log.photo == photo)
                context.delete(recipe)
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let logs = try context.fetch(FetchDescriptor<CookingLog>())
                #expect(logs.count == 2)
                #expect(logs.allSatisfy { $0.recipe == nil && $0.recipeTitle == "Омлет" })
                #expect(logs.first { $0.rating == 5 }?.photo == photo)
                let unrated = try #require(logs.first { $0.rating == nil })
                #expect(unrated.notes.isEmpty && unrated.photo == nil)
                #expect(try context.fetchCount(FetchDescriptor<Recipe>()) == 0)
            }
        }
    }

    private func open(_ url: URL) throws -> ModelContainer {
        try KitchenStore.make(configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
    }

    private func withStore(_ body: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try body(directory.appendingPathComponent("cooking.store"))
    }
}
