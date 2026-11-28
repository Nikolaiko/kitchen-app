import SwiftData

@MainActor
enum ShoppingListActions {
    @discardableResult
    static func addIngredients(of recipe: Recipe, in context: ModelContext) throws -> Int {
        let items = recipe.orderedIngredients.compactMap { entry -> ShoppingItem? in
            guard let ingredient = entry.ingredient else { return nil }
            return ShoppingItem(
                name: ingredient.name,
                quantity: entry.quantity,
                unit: entry.unit,
                ingredient: ingredient
            )
        }
        for item in items { context.insert(item) }
        do {
            try context.save()
            return items.count
        } catch {
            for item in items { context.delete(item) }
            throw error
        }
    }
}
