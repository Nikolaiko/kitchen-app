import Foundation
import SwiftData
import Testing
@testable import kitchen_app

@Suite("Список покупок", .serialized)
@MainActor
struct ShoppingListTests {
    @Test("V3.2 → V3.3 сохраняет рецепт и категорию")
    func migrateExistingStore() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try KitchenStore.make(
                    schema: SchemaV3_2.self, migrationPlan: nil,
                    configuration: ModelConfiguration(url: url, cloudKitDatabase: .none)
                )
                let context = container.mainContext
                let category = SchemaV3_2.Category(name: "Завтраки")
                let recipe = SchemaV3_2.Recipe(title: "Омлет")
                context.insert(category)
                context.insert(recipe)
                recipe.category = category
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let recipe = try #require(container.mainContext.fetch(FetchDescriptor<Recipe>()).first)
                #expect(recipe.title == "Омлет")
                #expect(recipe.category?.name == "Завтраки")
                #expect(try container.mainContext.fetchCount(FetchDescriptor<ShoppingItem>()) == 0)
            }
        }
    }

    @Test("Удаление ингредиента очищает ссылки во всех покупках и сохраняет их содержимое")
    func manuallyNullifyShoppingItems() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let flour = Ingredient(name: "Мука")
                let milk = Ingredient(name: "Молоко")
                context.insert(flour)
                context.insert(milk)
                let first = ShoppingItem(name: "Мука для пирога", quantity: 500, unit: "г", ingredient: flour)
                let second = ShoppingItem(name: "Мука запас", quantity: 1, unit: "кг", ingredient: flour)
                second.isPurchased = true
                context.insert(first)
                context.insert(second)
                context.insert(ShoppingItem(name: milk.name, quantity: 2, unit: "л", ingredient: milk))
                context.insert(ShoppingItem(name: "Салфетки", unit: "уп"))
                try context.save()
                try IngredientDeletion.delete(flour, in: context)
                #expect(first.ingredient == nil && second.ingredient == nil)
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let items = try context.fetch(FetchDescriptor<ShoppingItem>())
                #expect(items.count == 4)
                let first = try #require(items.first { $0.name == "Мука для пирога" })
                let second = try #require(items.first { $0.name == "Мука запас" })
                #expect(first.ingredient == nil && first.quantity == 500 && first.unit == "г")
                #expect(second.ingredient == nil && second.quantity == 1 && second.isPurchased)
                #expect(items.first { $0.name == "Молоко" }?.ingredient?.name == "Молоко")
                #expect(items.first { $0.name == "Салфетки" }?.ingredient == nil)
                #expect(try context.fetchCount(FetchDescriptor<Ingredient>()) == 1)
            }
        }
    }

    @Test("Используемый в рецепте ингредиент не удаляется; ссылки покупок сохраняются")
    func refuseDeletionOfRecipeIngredient() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        let flour = Ingredient(name: "Мука")
        let recipe = Recipe(title: "Пирог")
        let item = ShoppingItem(name: flour.name, ingredient: flour)
        context.insert(flour)
        context.insert(recipe)
        context.insert(item)
        recipe.ingredients = [RecipeIngredient(ingredient: flour, quantity: 100, unit: "г")]
        try context.save()
        #expect(throws: (any Error).self) {
            try IngredientDeletion.delete(flour, in: context)
        }
        #expect(item.ingredient === flour)
        #expect(recipe.ingredients.first?.ingredient === flour)
        #expect(try context.fetchCount(FetchDescriptor<Ingredient>()) == 1)
    }

    @Test("Ингредиенты рецепта попадают в покупки с количеством и ссылками")
    func addRecipeToShoppingList() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        try KitchenSampleData.insert(into: context)
        let recipe = try #require(context.fetch(FetchDescriptor<Recipe>()).first)
        let oldCount = try context.fetchCount(FetchDescriptor<ShoppingItem>())
        #expect(try ShoppingListActions.addIngredients(of: recipe, in: context) == 3)
        #expect(try context.fetchCount(FetchDescriptor<ShoppingItem>()) == oldCount + 3)
        let items = try context.fetch(FetchDescriptor<ShoppingItem>())
        #expect(items.contains { $0.name == "Молоко" && $0.quantity == 100 && $0.unit == "мл" && $0.ingredient != nil })
        #expect(items.contains { $0.name == "Соль" && $0.quantity == 0 && !$0.isPurchased })
        #expect(try context.fetchCount(FetchDescriptor<Ingredient>()) == 3)
    }

    private func open(_ url: URL) throws -> ModelContainer {
        try KitchenStore.make(configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
    }

    private func withStore(_ body: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try body(directory.appendingPathComponent("shopping.store"))
    }
}
