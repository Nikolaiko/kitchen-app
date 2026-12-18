//
//  KitchenAppMigrations.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 15.11.2026.
//

import Foundation
import SwiftData

enum KitchenAppMigrations: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [
            SchemaV1.self, SchemaV1_1.self, SchemaV2.self, SchemaV3_1.self,
            SchemaV3_2.self, SchemaV3_3.self, SchemaV3_4.self, SchemaV4.self, SchemaV5.self
        ]
    }

    static let renameStepTimer = MigrationStage.lightweight(
        fromVersion: SchemaV1.self,
        toVersion: SchemaV1_1.self
    )

    static let addingBasedOnToRecipe = MigrationStage.lightweight(
        fromVersion: SchemaV2.self,
        toVersion: SchemaV3_1.self
    )

    static let addingCategories = MigrationStage.lightweight(
        fromVersion: SchemaV3_1.self,
        toVersion: SchemaV3_2.self
    )

    static let addingShoppingItems = MigrationStage.lightweight(
        fromVersion: SchemaV3_2.self,
        toVersion: SchemaV3_3.self
    )

    static let addingInheritance = MigrationStage.lightweight(
        fromVersion: SchemaV3_3.self,
        toVersion: SchemaV3_4.self
    )

    static let addingInheritance_1 = MigrationStage.lightweight(
        fromVersion: SchemaV3_4.self,
        toVersion: SchemaV4.self
    )

    static let addingPantry = MigrationStage.lightweight(
        fromVersion: SchemaV4.self,
        toVersion: SchemaV5.self
    )

    static var stages: [MigrationStage] {
        [
            renameStepTimer, migrateTextIngridients, addingBasedOnToRecipe, addingCategories,
            addingShoppingItems, addingInheritance, addingInheritance_1, addingPantry
        ]
    }
}
