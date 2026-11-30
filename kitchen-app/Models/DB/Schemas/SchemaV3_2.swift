//
//  SchemaV3_2.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 30.11.2026.
//


import Foundation
import SwiftData

enum SchemaV3_2: VersionedSchema {
    static let versionIdentifier: Schema.Version = Schema.Version(3, 0, 2)

    static var models: [any PersistentModel.Type] {
        [DBRecipe.self, DBStep.self, DBTag.self, DBRecipeIngridient.self, DBIngridient.self]
    }
}

