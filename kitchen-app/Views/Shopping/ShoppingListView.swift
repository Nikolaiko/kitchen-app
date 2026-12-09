//
//  ShoppingView.swift
//  kitchen-app
//
//  Created by Nikolai Baklanov on 09.12.2026.
//

import Foundation
import SwiftUI
import SwiftData

struct ShoppingListView: View {

    @Environment(\.dismiss)
    private var dismiss

    @Environment(\.modelContext)
    private var modelContext

    @Query(sort: \DBShoppingItem.name)
    private var items: [DBShoppingItem]

    @State private var isAdding = false

    @State private var editingItem: DBShoppingItem?

    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List {
                if items.contains(where: { !$0.isPurchased }) {
                    Section("Купить") {
                        ForEach(items.filter { !$0.isPurchased }) { item in
                            row(item)
                        }
                    }
                }
                if items.contains(where: \.isPurchased) {
                    Section("Куплено") {
                        ForEach(items.filter(\.isPurchased)) { item in
                            row(item)
                        }
                    }
                }
            }
            .overlay {
                if items.isEmpty {
                    ContentUnavailableView(
                        "Empty list",
                        systemImage: "cart",
                        description: Text("Add Item")
                    )
                }
            }
            .navigationTitle("Shopping Items")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Готово") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Добавить покупку", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) {
                ShoppingItemEditor()
            }
            .sheet(item: $editingItem) { item in
                ShoppingItemEditor(item: item)
            }
            .alert("Не удалось сохранить изменения", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func row(_ item: DBShoppingItem) -> some View {
        Button {
            togglePurchased(item)
        } label: {
            HStack {
                Image(systemName: item.isPurchased ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isPurchased ? Color.green : Color.secondary)
                Text(item.name)
                    .strikethrough(item.isPurchased)
                Spacer()
                if item.quantity > 0 {
                    Text("\(item.quantity.formatted()) \(item.unit)")
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(item.isPurchased ? "Куплено" : "Нужно купить")
        .swipeActions {
            Button("Удалить", systemImage: "trash", role: .destructive) { delete(item) }
            Button("Изменить", systemImage: "pencil") { editingItem = item }
                .tint(.orange)
        }
    }

    private func togglePurchased(_ item: DBShoppingItem) {
        item.isPurchased.toggle()
        do {
            try modelContext.save()
        } catch {
            item.isPurchased.toggle()
            errorMessage = error.localizedDescription
        }
    }

    private func delete(_ item: DBShoppingItem) {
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
