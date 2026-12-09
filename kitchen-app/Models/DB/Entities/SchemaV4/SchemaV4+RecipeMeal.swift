//
//  SchemaV4+RecipeMeal.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 08.12.2026.
//

import Foundation
import SwiftData

extension SchemaV4 {
    @available(iOS 26, *)
    @Model
    final class RecipeMeal: MealPlanEntry {
        var recipe: Recipe?
        var servings: Int

        @Relationship(
            deleteRule: .nullify,
            inverse: \CookingLog.plannedMeal
        )
        var cookingLog: CookingLog?

        init(
            recipe: Recipe,
            plannedAt: Date,
            servings: Int = 1,
            notes: String = ""
        ) {
            self.recipe = recipe
            self.servings = servings

            super.init(
                title: recipe.title,
                plannedAt: plannedAt,
                notes: notes
            )
        }
    }
}
