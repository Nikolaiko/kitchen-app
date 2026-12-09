//
//  SchemaV4+MealPlanEntry.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 08.12.2026.
//

import Foundation
import SwiftData

extension SchemaV4 {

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
