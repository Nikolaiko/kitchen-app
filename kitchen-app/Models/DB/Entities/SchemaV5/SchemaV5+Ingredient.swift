import SwiftData

extension SchemaV5 {
    @Model
    final class Ingredient {
        var name: String

        @Relationship(deleteRule: .deny, inverse: \RecipeIngredient.ingredient)
        var recipeIngredients: [RecipeIngredient] = []

        @Relationship(deleteRule: .deny, inverse: \PantryItem.ingredient)
        var pantryItems: [PantryItem] = []

        init(name: String) {
            self.name = name
        }
    }
}
