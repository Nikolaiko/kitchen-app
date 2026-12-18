import SwiftUI
import SwiftData

struct PantryView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \PantryItem.expiresAt) private var items: [PantryItem]
    @State private var isAdding = false
    @State private var editingItem: PantryItem?
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List(items) { item in
                Button {
                    editingItem = item
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.ingredient?.name ?? "Без ингредиента")
                            expirationLabel(for: item)
                                .font(.caption)
                        }
                        Spacer()
                        Text("\(item.quantity.formatted()) \(item.unit)")
                            .foregroundStyle(.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .swipeActions {
                    Button("Удалить", systemImage: "trash", role: .destructive) { delete(item) }
                    Button("Изменить", systemImage: "pencil") { editingItem = item }
                        .tint(.orange)
                }
            }
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView("Кладовка пуста", systemImage: "cabinet",
                        description: Text("Нажмите «+», чтобы добавить первую партию продукта."))
                }
            }
            .navigationTitle("Кладовка")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Готово") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Добавить партию", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) {
                PantryItemEditor()
            }
            .sheet(item: $editingItem) { item in
                PantryItemEditor(item: item)
            }
            .alert("Не удалось удалить партию", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    @ViewBuilder
    private func expirationLabel(for item: PantryItem) -> some View {
        if let date = item.expiresAt {
            TimelineView(.explicit([Date.now, date].sorted())) { timeline in
                if date <= timeline.date {
                    Text("Срок истёк \(date.formatted(date: .abbreviated, time: .shortened))")
                        .foregroundStyle(.red)
                } else {
                    Text("Годен до \(date.formatted(date: .abbreviated, time: .shortened))")
                        .foregroundStyle(.secondary)
                }
            }
        } else {
            Text("Срок не указан").foregroundStyle(.secondary)
        }
    }

    private func delete(_ item: PantryItem) {
        do {
            try modelContext.save()
            modelContext.delete(item)
            do {
                try modelContext.save()
            } catch {
                modelContext.rollback()
                throw error
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#Preview(traits: .sampleData) {
    PantryView()
}
