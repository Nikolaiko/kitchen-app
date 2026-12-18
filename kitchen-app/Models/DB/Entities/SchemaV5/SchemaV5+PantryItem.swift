import Foundation
import SwiftData

extension SchemaV5 {
    /// Одна партия продукта со своим количеством и сроком годности.
    @Model
    final class PantryItem {
        var ingredient: Ingredient?
        var quantity: Double
        var unit: String
        var expiresAt: Date?

        init(ingredient: Ingredient, quantity: Double, unit: String, expiresAt: Date? = nil) {
            self.ingredient = ingredient
            self.quantity = quantity
            self.unit = unit
            self.expiresAt = expiresAt
        }
    }
}
