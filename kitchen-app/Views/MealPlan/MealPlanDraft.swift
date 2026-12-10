import Foundation
import SwiftData

enum MealKind: String, CaseIterable, Identifiable {
    case recipe, custom, eatingOut
    var id: Self { self }
    var title: String {
        switch self {
        case .recipe: "По рецепту"
        case .custom: "Своя еда"
        case .eatingOut: "Вне дома"
        }
    }
}

@MainActor
struct MealPlanDraft {
    var kind: MealKind
    var title: String
    var plannedAt: Date
    var notes: String
    var recipe: Recipe?
    var servings: Int
    var caloriesText: String
    var placeName: String

    init(entry: MealPlanEntry? = nil, recipe: Recipe? = nil) {
        let meal = entry as? RecipeMeal
        self.kind = entry is EatingOut ? .eatingOut : entry is CustomMeal ? .custom : .recipe
        self.recipe = meal?.recipe ?? recipe
        self.title = entry?.title ?? recipe?.title ?? ""
        self.plannedAt = entry?.plannedAt ?? .now
        self.notes = entry?.notes ?? ""
        self.servings = meal?.servings ?? recipe?.servings ?? 1
        self.caloriesText = (entry as? CustomMeal)?.estimatedCalories.map { String($0) } ?? ""
        self.placeName = (entry as? EatingOut)?.placeName ?? ""
    }

    var calories: Double? {
        Double(caloriesText.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: ",", with: "."))
    }

    func canSave(editing entry: MealPlanEntry?) -> Bool {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        switch kind {
        case .recipe:
            return servings > 0 && (recipe != nil || entry is RecipeMeal) && recipe?.isDeleted != true
        case .custom:
            return caloriesText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || (calories.map { $0.isFinite && $0 >= 0 } ?? false)
        case .eatingOut:
            return !placeName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    @discardableResult
    func save(editing entry: MealPlanEntry?, in context: ModelContext) throws -> MealPlanEntry {
        guard canSave(editing: entry), entry?.isDeleted != true else { throw DraftError.invalidFields }
        if let entry {
            guard (kind == .recipe && entry is RecipeMeal)
                    || (kind == .custom && entry is CustomMeal)
                    || (kind == .eatingOut && entry is EatingOut) else { throw DraftError.invalidFields }
        }
        if let meal = entry as? RecipeMeal, meal.cookingLog != nil, meal.recipe != recipe {
            throw DraftError.completedMeal
        }
        // Форма хранит значения отдельно от модели. Отмена не меняет базу.
        // Перед сохранением фиксируем прежние изменения, чтобы rollback отменил только эту операцию.
        try context.save()
        let result: MealPlanEntry
        if let entry {
            result = entry
        } else {
            // Вставляем конкретный тип наследника; общий запрос ниже использует базовую модель.
            switch kind {
            case .recipe:
                guard let recipe else { throw DraftError.invalidFields }
                let meal = RecipeMeal(recipe: recipe, plannedAt: plannedAt, servings: servings)
                context.insert(meal)
                result = meal
            case .custom:
                let meal = CustomMeal(title: title, plannedAt: plannedAt)
                context.insert(meal)
                result = meal
            case .eatingOut:
                let meal = EatingOut(title: title, plannedAt: plannedAt, placeName: placeName)
                context.insert(meal)
                result = meal
            }
        }
        result.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        result.plannedAt = plannedAt
        result.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        if let meal = result as? RecipeMeal {
            meal.recipe = recipe
            meal.servings = servings
        } else if let custom = result as? CustomMeal {
            custom.estimatedCalories = calories
        } else if let eatingOut = result as? EatingOut {
            eatingOut.placeName = placeName.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        do {
            try context.save()
            return result
        } catch {
            context.rollback()
            throw error
        }
    }

    private enum DraftError: LocalizedError {
        case invalidFields, completedMeal
        var errorDescription: String? {
            switch self {
            case .invalidFields: "Проверьте название и заполнение полей выбранного типа записи."
            case .completedMeal: "У приготовленного блюда нельзя заменить рецепт: с ним уже связана история приготовления."
            }
        }
    }
}
