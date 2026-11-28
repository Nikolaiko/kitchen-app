import SwiftUI
import SwiftData

struct CategoriesView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    @State private var isAdding = false
    @State private var deleteError: String?

    var body: some View {
        NavigationStack {
            List {
                CategoryTree(categories: categories) { category in
                    Label(category.name, systemImage: "folder")
                        .swipeActions {
                            Button("Удалить", systemImage: "trash", role: .destructive) {
                                delete(category)
                            }
                        }
                }
            }
            .overlay {
                if categories.isEmpty {
                    ContentUnavailableView(
                        "Категорий пока нет",
                        systemImage: "folder",
                        description: Text("Нажмите «+», чтобы создать первую категорию.")
                    )
                }
            }
            .navigationTitle("Категории")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Готово") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Создать категорию", systemImage: "plus") {
                        isAdding = true
                    }
                }
            }
            .sheet(isPresented: $isAdding) {
                AddCategoryView()
            }
            .alert("Не удалось удалить категорию", isPresented: Binding(
                get: { deleteError != nil },
                set: { if !$0 { deleteError = nil } }
            )) {
                Button("ОК", role: .cancel) { deleteError = nil }
            } message: {
                Text(deleteError ?? "")
            }
        }
    }

    private func delete(_ category: Category) {
        modelContext.delete(category)
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            deleteError = error.localizedDescription
        }
    }
}

#Preview(traits: .sampleData) {
    CategoriesView()
}
