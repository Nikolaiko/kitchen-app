//
//  SchemaV3_4+CookingLog.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 08.12.2026.
//

import SwiftData
import Foundation

extension SchemaV3_4 {
    @Model
    final class CookingLog {
        var cookedAt: Date
        var rating: Int?
        var notes: String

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
            photo: Data? = nil
        ) {
            self.recipe = recipe
            self.recipeTitle = recipe.title
            self.cookedAt = cookedAt
            self.rating = rating
            self.notes = notes
            self.photo = photo
        }
    }
}
