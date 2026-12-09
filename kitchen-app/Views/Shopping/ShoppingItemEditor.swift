//
//  ShoppingItemEditor.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 09.12.2026.
//

import SwiftUI
import SwiftData

struct ShoppingItemEditor: View {
    private let item: DBShoppingItem?

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    @Query(sort: \DBIngridient.name) private var ingredients: [DBIngridient]

    @State private var name: String
    @State private var quantityText: String
    @State private var unit: String
    @State private var ingredient: DBIngridient?
    @State private var errorMessage: String?

    init(item: DBShoppingItem? = nil) {
        self.item = item

        _name = State(initialValue: item?.name ?? "")
        _quantityText = State(initialValue: item.map { $0.quantity > 0 ? String($0.quantity) : "" } ?? "1")
        _unit = State(initialValue: item?.unit ?? "шт")
        _ingredient = State(initialValue: item?.ingiridient)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Название покупки", text: $name)
                    TextField("Количество", text: $quantityText)
                        .keyboardType(.decimalPad)
                    TextField("Единица: г, мл, шт…", text: $unit)
                }
                Section {
                    Picker("Ингридиент", selection: $ingredient) {
                        Text("No Ingridient").tag(nil as DBIngridient?)
                        ForEach(ingredients) { item in
                            Text(item.name).tag(item as DBIngridient?)
                        }
                    }
                    .onChange(of: ingredient) { _, selected in
                        if let selected { name = selected.name }
                    }
                }
            }
            .navigationTitle( item == nil ? "New" : "Edit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: save)
                        .disabled(!canSave)
                }
            }
            .alert("Не удалось сохранить покупку", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var quantity: Double? {
        let text = quantityText.trimmingCharacters(in: .whitespacesAndNewlines)
        // Как и у ингредиентов рецепта, 0 означает неизвестное количество.
        if text.isEmpty { return 0 }
        guard let value = Double(text.replacingOccurrences(of: ",", with: ".")),
              value.isFinite, value > 0 else { return nil }
        return value
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && quantity != nil
        && (ingredient == nil || ingredients.contains { $0 == ingredient })
    }

    private func save() {
        guard canSave, let quantity else { return }
        let target = item ?? DBShoppingItem(name: "")
        let previous = (target.name, target.quantity, target.unit, target.ingiridient)

        if item == nil { modelContext.insert(target) }

        target.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        target.quantity = quantity
        target.unit = unit.trimmingCharacters(in: .whitespacesAndNewlines)
        target.ingiridient = ingredient

        do {
            try modelContext.save()
            dismiss()
        } catch {
            if item == nil {
                modelContext.delete(target)
            } else {
                (target.name, target.quantity, target.unit, target.ingiridient) = previous
            }
            errorMessage = error.localizedDescription
        }
    }
}
