//
//  Recipe.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 13.10.2026.
//

import SwiftData
import UIKit

extension SchemaV4 {
    @Model
    final class Recipe {
        var title: String = ""
        var summary: String = ""
        var servings: Int = 2
        var cookingMinutes: Int = 0
        var ingredientsText: String = ""
        var isFavorite: Bool = false
        var createdAt: Date = Date.now
        var difficulty: Difficulty = Difficulty.easy
        var equipment: [String] = []

        var nutrition: Nutrition?

        var category: Category?

        var basedOn: Recipe?

        @Relationship(deleteRule: .nullify, inverse: \RecipeMeal.recipe)
        var plannedMeals: [RecipeMeal] = []

        @Relationship(deleteRule: .nullify, inverse: \Recipe.basedOn)
        var variations: [Recipe] = []

        var thumbnail: UIImage? {
            guard let coverPhoto else { return nil }
            if let thumbnailCache, thumbnailCache.source == coverPhoto {
                return thumbnailCache.image
            }
            let image = UIImage(data: coverPhoto)?.preparingThumbnail(of: CGSize(width: 120, height: 120))
            thumbnailCache = image.map { (coverPhoto, $0) }
            return image
        }

        @Attribute(.externalStorage)
        var coverPhoto: Data?

        @Transient
        private var thumbnailCache: (source: Data, image: UIImage)? = nil

        @Relationship(deleteRule: .nullify, inverse: \CookingLog.recipe)
        var cookingLogs: [CookingLog] = []

        @Relationship(deleteRule: .cascade, inverse: \Step.recipe)
        var steps: [Step] = []

        var orderedStep: [Step] {
            steps.sorted { $0.position < $1.position }
        }

        @Relationship(inverse: \Tag.recipes)
        var tags: [Tag] = []

        @Relationship(deleteRule: .cascade, inverse: \RecipeIngredient.recipe)
        var ingredients: [RecipeIngredient] = []

        var orderedIngredients: [RecipeIngredient] {
            ingredients.sorted { $0.position < $1.position }
        }

        init(title: String = "",
             summary: String = "",
             servings: Int = 2,
             cookingMinutes: Int = 0,
             ingredientsText: String = "",
             equipment: [String] = [],
             difficulty: Difficulty = .easy,
             nutrition: Nutrition? = Nutrition.zero,
             coverPhoto: Data? = nil)
        {
            self.title = title
            self.summary = summary
            self.servings = servings
            self.cookingMinutes = cookingMinutes
            self.ingredientsText = ingredientsText
            self.nutrition = nutrition
            self.difficulty = difficulty
            self.coverPhoto = coverPhoto
            self.equipment = equipment
        }
    }
}
