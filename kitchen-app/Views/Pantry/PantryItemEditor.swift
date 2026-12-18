import SwiftUI
import SwiftData

struct PantryItemEditor: View {
    private let item: PantryItem?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Ingredient.name) private var ingredients: [Ingredient]
    @State private var draft: PantryItemDraft
    @State private var isShowingIngredients = false
    @State private var errorMessage: String?

    init(item: PantryItem? = nil) {
        self.item = item
        _draft = State(initialValue: PantryItemDraft(item: item))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Продукт") {
                    Picker("Ингредиент", selection: $draft.ingredient) {
                        Text("Выберите").tag(nil as Ingredient?)
                        ForEach(ingredients) { ingredient in
                            Text(ingredient.name).tag(ingredient as Ingredient?)
                        }
                    }
                    .disabled(ingredients.isEmpty)
                    Button("Добавить ингредиент в справочник") {
                        isShowingIngredients = true
                    }
                }
                Section {
                    LabeledContent("Количество") {
                        TextField("Количество", text: $draft.quantityText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Единица") {
                        TextField("г, мл, шт", text: $draft.unit)
                            .textInputAutocapitalization(.never)
                            .multilineTextAlignment(.trailing)
                    }
                } header: {
                    Text("Остаток")
                } footer: {
                    Text("Укажите количество больше нуля и единицу измерения, например г, мл или шт.")
                }
                Section {
                    Toggle("Указать срок годности", isOn: $draft.hasExpiration)
                    if draft.hasExpiration {
                        DatePicker("Годен до", selection: $draft.expiresAt,
                                   displayedComponents: [.date, .hourAndMinute])
                    }
                } footer: {
                    Text("Если сроки годности разные, добавьте каждую партию отдельно.")
                }
            }
            .navigationTitle(item == nil ? "Новая партия" : "Изменить партию")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: save)
                        .disabled(!draft.canSave)
                }
            }
            .sheet(isPresented: $isShowingIngredients) {
                IngredientsView()
            }
            .onChange(of: ingredients) { _, available in
                if let selected = draft.ingredient, !available.contains(selected) {
                    draft.ingredient = nil
                }
            }
            .alert("Не удалось сохранить партию", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func save() {
        do {
            try draft.save(editing: item, in: modelContext)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview(traits: .sampleData) {
    PantryItemEditor()
}
