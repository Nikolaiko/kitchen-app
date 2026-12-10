import SwiftUI
import SwiftData

enum MealPlanFilter: String, CaseIterable, Identifiable {
    case all = "Все", recipes = "Рецепты", custom = "Своя еда", eatingOut = "Вне дома"
    var id: Self { self }
    var predicate: Predicate<MealPlanEntry>? {
        switch self {
        case .all: return nil
        case .recipes: return #Predicate<MealPlanEntry> { $0 is RecipeMeal }
        case .custom: return #Predicate<MealPlanEntry> { $0 is CustomMeal }
        case .eatingOut: return #Predicate<MealPlanEntry> { $0 is EatingOut }
        }
    }
}

struct MealPlanView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var filter: MealPlanFilter = .all
    @State private var isAdding = false
    @State private var editingEntry: MealPlanEntry?
    @State private var cookingMeal: RecipeMeal?
    @State private var selectedLog: CookingLog?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Показать", selection: $filter) {
                    ForEach(MealPlanFilter.allCases) { filter in
                        Text(filter.rawValue).tag(filter)
                    }
                }
                .pickerStyle(.segmented)
                .padding()
                MealPlanEntriesView(
                    filter: filter,
                    onEdit: { editingEntry = $0 },
                    onCook: { cookingMeal = $0 },
                    onShowLog: { selectedLog = $0 }
                )
            }
            .navigationTitle("План питания")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Готово") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Button("Запланировать еду", systemImage: "plus") { isAdding = true }
                }
            }
            .sheet(isPresented: $isAdding) { MealPlanEntryEditor() }
            .sheet(item: $editingEntry) { entry in MealPlanEntryEditor(entry: entry) }
            .sheet(item: $cookingMeal) { meal in
                if let recipe = meal.recipe {
                    AddCookingLogView(recipe: recipe, plannedMeal: meal)
                }
            }
            .sheet(item: $selectedLog) { log in CookingLogDetailView(log: log) }
        }
    }
}

private struct MealPlanEntriesView: View {
    @Query private var entries: [MealPlanEntry]
    @Environment(\.modelContext) private var modelContext
    @State private var errorMessage: String?
    let onEdit: (MealPlanEntry) -> Void
    let onCook: (RecipeMeal) -> Void
    let onShowLog: (CookingLog) -> Void

    init(filter: MealPlanFilter, onEdit: @escaping (MealPlanEntry) -> Void,
         onCook: @escaping (RecipeMeal) -> Void, onShowLog: @escaping (CookingLog) -> Void) {
        // Общий запрос по базовой модели возвращает записи всех наследников.
        _entries = Query(filter: filter.predicate, sort: [SortDescriptor(\MealPlanEntry.plannedAt)])
        self.onEdit = onEdit
        self.onCook = onCook
        self.onShowLog = onShowLog
    }

    private var days: [Date] {
        Array(Set(entries.map { Calendar.current.startOfDay(for: $0.plannedAt) })).sorted()
    }

    var body: some View {
        List {
            ForEach(days, id: \.self) { day in
                Section(day.formatted(date: .abbreviated, time: .omitted)) {
                    ForEach(entries.filter { Calendar.current.isDate($0.plannedAt, inSameDayAs: day) }) { entry in
                        VStack(alignment: .leading, spacing: 10) {
                            Button { onEdit(entry) } label: { MealPlanRow(entry: entry) }
                                .buttonStyle(.plain)
                            if let meal = entry as? RecipeMeal {
                                if let log = meal.cookingLog {
                                    Button("Приготовлено — посмотреть запись", systemImage: "checkmark.circle.fill") {
                                        onShowLog(log)
                                    }
                                    .buttonStyle(.borderless)
                                } else if meal.recipe != nil {
                                    Button("Я приготовил", systemImage: "checkmark.circle") { onCook(meal) }
                                        .buttonStyle(.borderless)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                        .swipeActions {
                            Button("Удалить", systemImage: "trash", role: .destructive) { delete(entry) }
                            Button("Изменить", systemImage: "pencil") { onEdit(entry) }
                                .tint(.orange)
                        }
                    }
                }
            }
        }
        .overlay {
            if entries.isEmpty {
                ContentUnavailableView("Нет записей", systemImage: "calendar",
                    description: Text("Добавьте запись через «+» или выберите другой фильтр."))
            }
        }
        .alert("Не удалось удалить запись", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } }
        )) {
            Button("ОК", role: .cancel) { errorMessage = nil }
        } message: { Text(errorMessage ?? "") }
    }

    private func delete(_ entry: MealPlanEntry) {
        do {
            try modelContext.save()
            modelContext.delete(entry)
            do { try modelContext.save() }
            catch {
                modelContext.rollback()
                throw error
            }
        } catch { errorMessage = error.localizedDescription }
    }
}

private struct MealPlanRow: View {
    let entry: MealPlanEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.title).font(.headline)
                Spacer()
                Text(entry.plannedAt, style: .time).foregroundStyle(.secondary)
            }
            if let meal = entry as? RecipeMeal {
                Label("По рецепту · порций: \(meal.servings)", systemImage: "book")
                    .font(.subheadline)
                if meal.recipe == nil { Text("Рецепт удалён").foregroundStyle(.secondary) }
            } else if let custom = entry as? CustomMeal {
                Label("Своя еда", systemImage: "fork.knife").font(.subheadline)
                if let calories = custom.estimatedCalories {
                    Text("Примерно \(calories.formatted()) ккал").foregroundStyle(.secondary)
                }
            } else if let eatingOut = entry as? EatingOut {
                Label(eatingOut.placeName, systemImage: "storefront").font(.subheadline)
            }
            if !entry.notes.isEmpty {
                Text(entry.notes).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview(traits: .sampleData) {
    MealPlanView()
}
