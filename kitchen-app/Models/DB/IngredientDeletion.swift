import Foundation
import SwiftData

@MainActor
enum IngredientDeletion {
    static func delete(_ ingredient: Ingredient, in context: ModelContext) throws {
        // .deny дополняем явной проверкой: используемый в рецептах ингредиент не удаляем.
        guard ingredient.recipeIngredients.isEmpty else {
            throw DeletionError.usedInRecipes(ingredient.name)
        }
        guard ingredient.pantryItems.isEmpty else {
            throw DeletionError.usedInPantry(ingredient.name)
        }

        // Сохраняем предыдущие правки до операции, чтобы rollback не отменил их.
        // Заодно новый ингредиент получает постоянный persistentModelID.
        try context.save()
        let id = ingredient.persistentModelID
        let items = try context.fetch(FetchDescriptor<ShoppingItem>(
            predicate: #Predicate { $0.ingredient?.persistentModelID == id }
        ))

        // У однонаправленной связи нет обратной стороны для автоматической очистки.
        // Название и количество хранятся в ShoppingItem и остаются после удаления.
        for item in items {
            item.ingredient = nil
        }
        context.delete(ingredient)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private enum DeletionError: LocalizedError {
        case usedInRecipes(String)
        case usedInPantry(String)

        var errorDescription: String? {
            switch self {
            case .usedInRecipes(let name):
                "Ингредиент «\(name)» используется в рецептах. Сначала уберите его из их состава."
            case .usedInPantry(let name):
                "Сначала удалите все партии продукта «\(name)» из кладовки."
            }
        }
    }
}
