import SwiftUI
import SwiftData

struct CategorySelectionView: View {
    @Binding var selection: Category?
    var title = "Категория"
    var noneTitle = "Без категории"
    var allowsCreation = true

    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Category.name) private var categories: [Category]
    @State private var isAdding = false
    @State private var didCreateCategory = false

    var body: some View {
        NavigationStack {
            List {
                Button {
                    selection = nil
                    dismiss()
                } label: {
                    selectionLabel(noneTitle, isSelected: selection == nil)
                }
                .tint(.primary)

                Section {
                    CategoryTree(categories: categories) { category in
                        Button {
                            selection = category
                            dismiss()
                        } label: {
                            selectionLabel(category.name, isSelected: selection == category)
                        }
                        .tint(.primary)
                    }
                }

                if allowsCreation {
                    Button("Создать категорию", systemImage: "plus") {
                        isAdding = true
                    }
                } else if categories.isEmpty {
                    Text("Категорий пока нет. Новая категория будет корневой.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
            }
            .sheet(isPresented: $isAdding, onDismiss: {
                if didCreateCategory { dismiss() }
            }) {
                AddCategoryView { category in
                    selection = category
                    didCreateCategory = true
                }
            }
        }
    }

    private func selectionLabel(_ name: String, isSelected: Bool) -> some View {
        HStack {
            Text(name)
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundStyle(.tint)
                    .accessibilityLabel("Выбрано")
            }
        }
        .contentShape(Rectangle())
    }
}
