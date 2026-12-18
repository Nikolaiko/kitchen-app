import UIKit
import SwiftData

extension SchemaV5 {
    @Model
    final class Tag {
        var name: String

        var recipes: [Recipe]

        @Attribute(.transformable(by: TagColorTransform.self))
        var color: UIColor?

        init(name: String, recipes: [Recipe] = [], color: UIColor? = .systemBlue) {
            self.name = name
            self.recipes = recipes
            self.color = color
        }
    }
}
