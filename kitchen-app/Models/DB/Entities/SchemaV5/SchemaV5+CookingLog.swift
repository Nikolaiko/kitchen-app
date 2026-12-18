import SwiftData
import Foundation

extension SchemaV5 {
    @Model
    final class CookingLog {
        var cookedAt: Date
        var rating: Int?
        var notes: String
        var plannedMeal: RecipeMeal?

        // Сохраняем название на момент приготовления.
        var recipeTitle: String
        var recipe: Recipe?

        @Attribute(.externalStorage)
        var photo: Data?

        init(
            recipe: Recipe,
            cookedAt: Date = .now,
            rating: Int? = nil,
            notes: String = "",
            photo: Data? = nil,
            plannedMeal: RecipeMeal? = nil
        ) {
            self.recipe = recipe
            self.recipeTitle = recipe.title
            self.cookedAt = cookedAt
            self.rating = rating
            self.notes = notes
            self.photo = photo
            self.plannedMeal = plannedMeal
        }
    }
}
