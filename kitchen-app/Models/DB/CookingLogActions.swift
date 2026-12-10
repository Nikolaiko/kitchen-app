import Foundation
import SwiftData

@MainActor
enum CookingLogActions {
    @discardableResult
    static func add(recipe: Recipe, plannedMeal: RecipeMeal? = nil,
                    cookedAt: Date, rating: Int?, notes: String, photo: Data?,
                    in context: ModelContext) throws -> CookingLog {
        guard !recipe.isDeleted else { throw LogError.deletedRecipe }
        if let plannedMeal {
            guard !plannedMeal.isDeleted, plannedMeal.recipe == recipe else { throw LogError.changedPlan }
            guard plannedMeal.cookingLog == nil else { throw LogError.alreadyCooked }
        }
        let log = CookingLog(recipe: recipe, cookedAt: cookedAt, rating: rating,
                             notes: notes, photo: photo, plannedMeal: plannedMeal)
        context.insert(log)
        do {
            try context.save()
            return log
        } catch {
            log.plannedMeal = nil
            log.recipe = nil
            context.delete(log)
            throw error
        }
    }

    private enum LogError: LocalizedError {
        case deletedRecipe, changedPlan, alreadyCooked
        var errorDescription: String? {
            switch self {
            case .deletedRecipe: "Этот рецепт удалён. Закройте форму и выберите другой рецепт."
            case .changedPlan: "Пункт плана изменён или удалён. Откройте его заново."
            case .alreadyCooked: "Приготовление для этого пункта плана уже записано."
            }
        }
    }
}
