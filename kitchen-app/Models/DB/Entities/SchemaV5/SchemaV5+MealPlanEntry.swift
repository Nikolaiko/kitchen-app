import Foundation
import SwiftData

extension SchemaV5 {

    @Model
    class MealPlanEntry {
        var title: String
        var plannedAt: Date
        var notes: String

        init(
            title: String,
            plannedAt: Date,
            notes: String = ""
        ) {
            self.title = title
            self.plannedAt = plannedAt
            self.notes = notes
        }
    }
}
