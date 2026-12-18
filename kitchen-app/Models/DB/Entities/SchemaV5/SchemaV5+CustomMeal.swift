import Foundation
import SwiftData

extension SchemaV5 {
    @available(iOS 26, *)
    @Model
    final class CustomMeal: MealPlanEntry {
        var estimatedCalories: Double?

        init(
            title: String,
            plannedAt: Date,
            estimatedCalories: Double? = nil,
            notes: String = ""
        ) {
            self.estimatedCalories = estimatedCalories

            super.init(
                title: title,
                plannedAt: plannedAt,
                notes: notes
            )
        }
    }
}
