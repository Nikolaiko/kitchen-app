//
//  SchemaV4.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 08.12.2026.
//

import Foundation
import SwiftData

enum SchemaV4: VersionedSchema {
    static let versionIdentifier: Schema.Version = Schema.Version(4, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Recipe.self, Step.self, Tag.self, RecipeIngredient.self, Ingredient.self, Category.self, ShoppingItem.self, CookingLog.self, MealPlanEntry.self, RecipeMeal.self, CustomMeal.self, EatingOut.self]
    }
}

