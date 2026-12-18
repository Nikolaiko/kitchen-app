import Foundation
import SwiftData

@MainActor
struct PantryItemDraft {
    var ingredient: Ingredient?
    var quantityText: String
    var unit: String
    var hasExpiration: Bool
    var expiresAt: Date

    init(item: PantryItem? = nil) {
        ingredient = item?.ingredient
        quantityText = item.map { String($0.quantity) } ?? "1"
        unit = item?.unit ?? "шт"
        hasExpiration = item?.expiresAt != nil
        expiresAt = item?.expiresAt ?? Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
    }

    var quantity: Double? {
        let text = quantityText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let value = Double(text.replacingOccurrences(of: ",", with: ".")),
              value.isFinite, value > 0 else { return nil }
        return value
    }

    private var trimmedUnit: String {
        unit.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var canSave: Bool {
        ingredient?.isDeleted == false && quantity != nil && !trimmedUnit.isEmpty
    }

    func save(editing item: PantryItem?, in context: ModelContext) throws {
        guard canSave, let ingredient, ingredient.modelContext === context,
              let quantity, item?.isDeleted != true,
              item == nil || item?.modelContext === context else { throw DraftError.invalidFields }

        try context.save()
        let expiration = hasExpiration ? expiresAt : nil
        if let item {
            item.ingredient = ingredient
            item.quantity = quantity
            item.unit = trimmedUnit
            item.expiresAt = expiration
        } else {
            context.insert(PantryItem(ingredient: ingredient, quantity: quantity,
                                      unit: trimmedUnit, expiresAt: expiration))
        }
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }

    private enum DraftError: LocalizedError {
        case invalidFields

        var errorDescription: String? {
            "Выберите ингредиент, укажите количество больше нуля и единицу измерения."
        }
    }
}
