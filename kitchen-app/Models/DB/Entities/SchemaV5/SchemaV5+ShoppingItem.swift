import SwiftData

extension SchemaV5 {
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
