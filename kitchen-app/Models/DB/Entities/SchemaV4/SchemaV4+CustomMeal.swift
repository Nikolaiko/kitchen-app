//
//  SchemaV4+CustomMeal.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 08.12.2026.
//

import Foundation
import SwiftData

extension SchemaV4 {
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
