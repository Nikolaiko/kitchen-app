//
//  SchemaV3_3+ShopingItem.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 28.11.2026.
//

import SwiftData

extension SchemaV3_3 {
    @Model
    final class ShoppingItem {
        var name: String
        var quantity: Double
        var unit: String
        var isPurchased: Bool = false

        @Relationship(inverse: nil)
        var ingredient: Ingredient?

        init(
            name: String,
            quantity: Double = 1,
            unit: String = "",
            ingredient: Ingredient? = nil
        ) {
            self.name = name
            self.quantity = quantity
            self.unit = unit
            self.ingredient = ingredient
        }
    }
}
