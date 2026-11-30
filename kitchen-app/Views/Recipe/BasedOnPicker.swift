//
//  BasedOnPicker.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 30.11.2026.
//

import SwiftUI
import SwiftData

struct BasedOnPicker: View {

    @Binding
    var selection: DBRecipe?

    var excludedRecipe: DBRecipe? = nil

    @Query(sort: \DBRecipe.title)
    private var recipies: [DBRecipe]

    var body: some View {
        Picker("На основании: ", selection: $selection) {
            Text("Самостоятельный рецепт")
                .tag(nil as DBRecipe?)

            ForEach(recipies.filter { $0 != excludedRecipe }) { recipe in
                Text(recipe.title)
                    .tag(recipe as DBRecipe)
            }
        }
    }
}

