import Foundation
import SwiftData

extension SchemaV5 {
    @available(iOS 26, *)
    @Model
    final class EatingOut: MealPlanEntry {
        var placeName: String

        init(
            title: String,
            plannedAt: Date,
            placeName: String,
            notes: String = ""
        ) {
            self.placeName = placeName

            super.init(
                title: title,
                plannedAt: plannedAt,
                notes: notes
            )
        }
    }
}
