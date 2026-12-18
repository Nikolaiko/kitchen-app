import Foundation
import SwiftData
import Testing
@testable import kitchen_app

@Suite("Кладовка", .serialized)
@MainActor
struct PantryTests {
    @Test("Количество, единица и ингредиент обязательны. Изменения применяются только при сохранении")
    func validateAndEdit() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        let milk = Ingredient(name: "Молоко")
        let cream = Ingredient(name: "Сливки")
        context.insert(milk)
        context.insert(cream)
        var draft = PantryItemDraft()
        #expect(!draft.canSave)
        draft.ingredient = milk
        for invalid in ["", "0", "-1", "nan", "inf", "1,2.3"] {
            draft.quantityText = invalid
            #expect(throws: (any Error).self) { try draft.save(editing: nil, in: context) }
        }
        draft.quantityText = "1,5"
        draft.unit = " "
        #expect(!draft.canSave)
        draft.unit = " л "
        draft.hasExpiration = true
        try draft.save(editing: nil, in: context)
        let item = try #require(milk.pantryItems.first)
        #expect(item.quantity == 1.5 && item.unit == "л")
        #expect(item.expiresAt == draft.expiresAt)

        var edit = PantryItemDraft(item: item)
        edit.ingredient = cream
        edit.quantityText = "0.5"
        edit.hasExpiration = false
        #expect(item.ingredient === milk && item.quantity == 1.5)
        try edit.save(editing: item, in: context)
        #expect(item.ingredient === cream && item.quantity == 0.5)
        #expect(item.expiresAt == nil && milk.pantryItems.isEmpty)
        #expect(cream.pantryItems.first === item)
        #expect(try context.fetchCount(FetchDescriptor<PantryItem>()) == 1)
    }

    @Test("V4 → V5 сохраняет состав, покупки и план с историей. Партии хранятся отдельно")
    func migrateAndReopen() throws {
        // SwiftData закрывает файлы SQLite асинхронно. Очистку tmp оставляем системе.
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("pantry-\(UUID().uuidString).store")
        let date = Date(timeIntervalSince1970: 1_800_000_000)

        try autoreleasepool {
            let container = try KitchenStore.make(schema: SchemaV4.self, migrationPlan: nil,
                configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
            let context = container.mainContext
            let egg = SchemaV4.Ingredient(name: "Яйцо")
            let recipe = SchemaV4.Recipe(title: "Омлет")
            context.insert(egg)
            context.insert(recipe)
            recipe.ingredients = [SchemaV4.RecipeIngredient(ingredient: egg, quantity: 3, unit: "шт")]
            let meal = SchemaV4.RecipeMeal(recipe: recipe, plannedAt: date)
            context.insert(meal)
            context.insert(SchemaV4.CookingLog(recipe: recipe, rating: 5, notes: "С сыром", plannedMeal: meal))
            let purchase = SchemaV4.ShoppingItem(name: egg.name, quantity: 10, unit: "шт", ingredient: egg)
            purchase.isPurchased = true
            context.insert(purchase)
            try context.save()
        }

        try autoreleasepool {
            let container = try KitchenStore.make(configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
            let context = container.mainContext
            #expect(try context.fetchCount(FetchDescriptor<PantryItem>()) == 0)
            let meal = try #require(context.fetch(FetchDescriptor<RecipeMeal>()).first)
            #expect(meal.recipe?.title == "Омлет" && meal.cookingLog?.rating == 5)
            let line = try #require(meal.recipe?.ingredients.first)
            let egg = try #require(line.ingredient)
            #expect(egg.name == "Яйцо" && line.quantity == 3)
            let purchase = try #require(context.fetch(FetchDescriptor<ShoppingItem>()).first)
            #expect(purchase.ingredient === egg && purchase.isPurchased)
            context.insert(PantryItem(ingredient: egg, quantity: 2, unit: "шт", expiresAt: date))
            context.insert(PantryItem(ingredient: egg, quantity: 1, unit: "шт"))
            try context.save()
        }

        try autoreleasepool {
            let container = try KitchenStore.make(configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
            let context = container.mainContext
            let egg = try #require(context.fetch(FetchDescriptor<Ingredient>()).first)
            #expect(egg.pantryItems.count == 2)
            let batch = try #require(egg.pantryItems.first { $0.expiresAt == date })
            #expect(batch.quantity == 2)
            context.delete(batch)
            try context.save()
            #expect(egg.pantryItems.count == 1 && egg.pantryItems.first?.quantity == 1)
            #expect(try context.fetch(FetchDescriptor<ShoppingItem>()).first?.quantity == 10)
        }
    }

    @Test("Ингредиент можно удалить только после последней партии")
    func denyIngredientDeletion() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        let milk = Ingredient(name: "Молоко")
        context.insert(milk)
        let batch = PantryItem(ingredient: milk, quantity: 500, unit: "мл")
        context.insert(batch)
        try context.save()
        #expect(throws: (any Error).self) { try IngredientDeletion.delete(milk, in: context) }
        #expect(batch.ingredient === milk && !milk.isDeleted)
        context.delete(batch)
        try context.save()
        try IngredientDeletion.delete(milk, in: context)
        #expect(try context.fetchCount(FetchDescriptor<Ingredient>()) == 0)
    }
}
