import SwiftUI
import SwiftData

struct AddCategoryView: View {
    var onCreated: (Category) -> Void = { _ in }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var name = ""
    @State private var parent: Category?
    @State private var saveError: String?

    var body: some View {
        NavigationStack {
            Form {
                TextField("Название", text: $name)
                CategoryPickerRow(
                    selection: $parent,
                    title: "Родительская категория",
                    noneTitle: "Без родителя",
                    allowsCreation: false
                )
            }
            .navigationTitle("Новая категория")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: save)
                        .disabled(trimmedName.isEmpty)
                }
            }
            .alert("Не удалось сохранить категорию", isPresented: Binding(
                get: { saveError != nil },
                set: { if !$0 { saveError = nil } }
            )) {
                Button("ОК", role: .cancel) { saveError = nil }
            } message: {
                Text(saveError ?? "")
            }
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func save() {
        guard !trimmedName.isEmpty else { return }
        // До нажатия «Сохранить» не создаём связей с объектами в контексте.
        let category = Category(name: trimmedName)
        modelContext.insert(category)
        category.parent = parent
        do {
            try modelContext.save()
            onCreated(category)
            dismiss()
        } catch {
            category.parent = nil
            modelContext.delete(category)
            saveError = error.localizedDescription
        }
    }
}

#Preview(traits: .sampleData) {
    AddCategoryView()
}
