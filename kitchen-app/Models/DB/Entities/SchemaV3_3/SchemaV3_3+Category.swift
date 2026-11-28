import SwiftData

extension SchemaV3_3 {

    @Model
    final class Category {
        var name: String
        var parent: Category?
        @Relationship(deleteRule: .nullify, inverse: \Category.parent)
        var children: [Category] = []
        @Relationship(deleteRule: .nullify, inverse: \Recipe.category)
        var recipes: [Recipe] = []

        init(name: String, parent: Category? = nil, children: [Category] = [], recipes: [Recipe] = []) {
            self.name = name
            self.parent = parent
            self.children = children
            self.recipes = recipes
        }
    }
}
