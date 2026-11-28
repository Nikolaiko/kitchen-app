import Foundation
import SwiftData
import Testing
@testable import kitchen_app

@Suite("Категории", .serialized)
@MainActor
struct CategoryTests {
    @Test("Обновление V3.1 сохраняет рецепты и basedOn")
    func migrationPreservesRecipes() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try KitchenStore.make(
                    schema: SchemaV3_1.self,
                    migrationPlan: nil,
                    configuration: ModelConfiguration(url: url, cloudKitDatabase: .none)
                )
                let base = SchemaV3_1.Recipe(title: "Омлет")
                let variation = SchemaV3_1.Recipe(title: "Омлет с сыром")
                container.mainContext.insert(base)
                container.mainContext.insert(variation)
                variation.basedOn = base
                try container.mainContext.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipes = try context.fetch(FetchDescriptor<Recipe>())
                #expect(recipes.count == 2)
                #expect(recipes.allSatisfy { $0.category == nil })
                let variation = try #require(recipes.first { $0.title == "Омлет с сыром" })
                #expect(variation.basedOn?.title == "Омлет")
                #expect(variation.basedOn?.variations.contains(variation) == true)
                #expect(try context.fetchCount(FetchDescriptor<CurrentSchema.Category>()) == 0)
            }
        }
    }

    @Test("Дерево и категория рецепта сохраняются; удаление обнуляет связи")
    func categoryRelationshipsAndDeletion() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let root = CurrentSchema.Category(name: "Завтраки")
                let child = CurrentSchema.Category(name: "Блюда из яиц")
                let recipe = Recipe(title: "Омлет")
                context.insert(root)
                context.insert(child)
                context.insert(recipe)
                child.parent = root
                recipe.category = root
                try context.save()
                #expect(root.children.contains(child))
                #expect(root.recipes.contains(recipe))
                // Смена категории и снятие выбора обновляют обратную сторону.
                recipe.category = child
                try context.save()
                #expect(root.recipes.isEmpty)
                #expect(child.recipes.contains(recipe))
                recipe.category = nil
                try context.save()
                #expect(child.recipes.isEmpty)
                recipe.category = root
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let root = try #require(context.fetch(FetchDescriptor<CurrentSchema.Category>()).first { $0.parent == nil })
                #expect(root.children.first?.name == "Блюда из яиц")
                #expect(root.recipes.first?.title == "Омлет")
                context.delete(root)
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let categories = try context.fetch(FetchDescriptor<CurrentSchema.Category>())
                let recipes = try context.fetch(FetchDescriptor<Recipe>())
                #expect(categories.count == 1)
                #expect(categories.first?.name == "Блюда из яиц")
                #expect(categories.first?.parent == nil)
                #expect(recipes.count == 1)
                #expect(recipes.first?.category == nil)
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
        try body(directory.appendingPathComponent("categories.store"))
    }
}
