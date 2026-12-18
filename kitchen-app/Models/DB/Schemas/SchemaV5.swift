import SwiftData

enum SchemaV5: VersionedSchema {
    static let versionIdentifier = Schema.Version(5, 0, 0)

    static var models: [any PersistentModel.Type] {
        [
            Recipe.self, Step.self, Tag.self, RecipeIngredient.self, Ingredient.self,
            Category.self, ShoppingItem.self, CookingLog.self, MealPlanEntry.self,
            RecipeMeal.self, CustomMeal.self, EatingOut.self, PantryItem.self
        ]
    }
}
