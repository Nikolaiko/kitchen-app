import SwiftUI
import SwiftData

struct MealPlanEntryEditor: View {
    let entry: MealPlanEntry?
    @State private var draft: MealPlanDraft
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Recipe.title) private var recipes: [Recipe]
    @State private var errorMessage: String?

    init(entry: MealPlanEntry? = nil, recipe: Recipe? = nil) {
        self.entry = entry
        _draft = State(initialValue: MealPlanDraft(entry: entry, recipe: recipe))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if entry == nil {
                        Picker("Тип", selection: $draft.kind) {
                            ForEach(MealKind.allCases) { kind in
                                Text(kind.title).tag(kind)
                            }
                        }
                    } else {
                        LabeledContent("Тип", value: draft.kind.title)
                    }
                    TextField("Название", text: $draft.title)
                    DatePicker("Когда", selection: $draft.plannedAt, displayedComponents: [.date, .hourAndMinute])
                }
                switch draft.kind {
                case .recipe:
                    Section {
                        Picker("Рецепт", selection: $draft.recipe) {
                            Text("Выберите рецепт").tag(nil as Recipe?)
                            ForEach(recipes) { recipe in
                                Text(recipe.title).tag(recipe as Recipe?)
                            }
                        }
                        .disabled((entry as? RecipeMeal)?.cookingLog != nil)
                        .onChange(of: draft.recipe) { _, recipe in
                            if let recipe {
                                draft.title = recipe.title
                                draft.servings = max(1, recipe.servings)
                            }
                        }
                        Stepper("Порций: \(draft.servings)", value: $draft.servings, in: 1...100)
                    } footer: {
                        if (entry as? RecipeMeal)?.cookingLog != nil {
                            Text("Приготовление уже записано. Рецепт этой записи изменить нельзя.")
                        } else if recipes.isEmpty {
                            Text("Сначала добавьте рецепт на главном экране или выберите другой тип записи.")
                        } else if entry is RecipeMeal && draft.recipe == nil {
                            Text("Исходный рецепт удалён. Можно выбрать другой или сохранить запись без него.")
                        }
                    }
                case .custom:
                    Section {
                        TextField("Примерная калорийность, ккал", text: $draft.caloriesText)
                            .keyboardType(.decimalPad)
                    } footer: {
                        Text("Оставьте поле пустым, если калорийность неизвестна.")
                    }
                case .eatingOut:
                    Section {
                        TextField("Название заведения", text: $draft.placeName)
                    }
                }
                Section("Заметка") {
                    TextField("Что нужно учесть…", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle(entry == nil ? "Запланировать еду" : "Изменить план")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить") {
                        do {
                            try draft.save(editing: entry, in: modelContext)
                            dismiss()
                        } catch { errorMessage = error.localizedDescription }
                    }
                    .disabled(!draft.canSave(editing: entry))
                }
            }
            .alert("Не удалось сохранить план", isPresented: Binding(
                get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: { Text(errorMessage ?? "") }
        }
    }
}

#Preview(traits: .sampleData) {
    MealPlanEntryEditor()
}
