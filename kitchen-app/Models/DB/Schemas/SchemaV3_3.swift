//
//  SchemaV3_3.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 28.11.2026.
//

import Foundation
import SwiftData

enum SchemaV3_3: VersionedSchema {
    static let versionIdentifier: Schema.Version = Schema.Version(3, 0, 3)

    static var models: [any PersistentModel.Type] {
        [Recipe.self, Step.self, Tag.self, RecipeIngredient.self, Ingredient.self, Category.self, ShoppingItem.self]
    }
}
