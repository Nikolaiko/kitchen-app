//
//  SchemaV3_4.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 09.12.2026.
//

import Foundation
import SwiftData

enum SchemaV3_4: VersionedSchema {
    static let versionIdentifier: Schema.Version = Schema.Version(3, 0, 4)

    static var models: [any PersistentModel.Type] {
        [DBRecipe.self, DBStep.self, DBTag.self, DBRecipeIngridient.self, DBIngridient.self, DBShoppingItem.self]
    }
}
