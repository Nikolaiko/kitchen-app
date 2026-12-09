//
//  MigrationsPlan.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 20.11.2026.
//

import Foundation
import SwiftData

enum MigrationsPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [SchemaV1.self, SchemaV1_1.self, SchemaV2.self, SchemaV3_1.self, SchemaV3_2.self, SchemaV3_3.self, SchemaV3_4.self]
    }

    static let renamStepTime = MigrationStage.lightweight(fromVersion: SchemaV1.self, toVersion: SchemaV1_1.self)

    static let addBasedOn = MigrationStage.lightweight(fromVersion: SchemaV2.self, toVersion: SchemaV3_1.self)
    static let addBasedOnWithRelationshipTag = MigrationStage.lightweight(fromVersion: SchemaV3_1.self, toVersion: SchemaV3_2.self)
    static let oneSidedRel_1 = MigrationStage.lightweight(fromVersion: SchemaV3_2.self, toVersion: SchemaV3_3.self)
    static let oneSidedRel_2 = MigrationStage.lightweight(fromVersion: SchemaV3_3.self, toVersion: SchemaV3_4.self)

    static var stages: [MigrationStage] {
        [renamStepTime, ingridientMigrationStep, addBasedOn, addBasedOnWithRelationshipTag, oneSidedRel_1, oneSidedRel_2]
    }
}
