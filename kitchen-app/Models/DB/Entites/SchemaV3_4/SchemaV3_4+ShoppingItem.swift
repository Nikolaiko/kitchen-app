//
//  SchemaV3_3+ShopingItem.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 09.12.2026.
//

import SwiftData

extension SchemaV3_4 {
    @Model
    final class DBShoppingItem {
        var name: String
        var quantity: Double
        var unit: String
        var isPurchased: Bool = false

        @Relationship(inverse: \DBIngridient.shoppingItems)
        var ingiridient: DBIngridient?

        init(name: String,
             quantity: Double = 1,
             unit: String = "",
             ingiridient: DBIngridient? = nil
        ) {
            self.name = name
            self.quantity = quantity
            self.unit = unit
            self.ingiridient = ingiridient
        }
    }
}
