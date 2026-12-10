import Foundation
import SwiftData
import Testing
@testable import kitchen_app

@Suite("План питания", .serialized)
@MainActor
struct MealPlanTests {
    @Test("Черновики создают три типа, общий запрос и фильтры видят наследников")
    func createAndQueryAllTypes() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        let recipe = Recipe(title: "Омлет")
        context.insert(recipe)
        try context.save()
        var draft = MealPlanDraft(recipe: recipe)
        draft.servings = 3
        draft.plannedAt = Date(timeIntervalSince1970: 100)
        let meal = try #require(try draft.save(editing: nil, in: context) as? RecipeMeal)
        #expect(recipe.plannedMeals.contains(meal))
        draft.kind = .custom
        draft.title = "Бутерброд"
        draft.caloriesText = "250,5"
        draft.plannedAt = Date(timeIntervalSince1970: 200)
        try draft.save(editing: nil, in: context)
        draft.kind = .eatingOut
        draft.title = "Ужин"
        draft.placeName = "Кафе"
        draft.plannedAt = Date(timeIntervalSince1970: 300)
        try draft.save(editing: nil, in: context)
        let entries = try context.fetch(FetchDescriptor<MealPlanEntry>(sortBy: [SortDescriptor(\MealPlanEntry.plannedAt)]))
        #expect(entries.map(\.title) == ["Омлет", "Бутерброд", "Ужин"])
        #expect(entries[0] is RecipeMeal && entries[1] is CustomMeal && entries[2] is EatingOut)
        for filter in [MealPlanFilter.recipes, .custom, .eatingOut] {
            #expect(try context.fetchCount(FetchDescriptor<MealPlanEntry>(predicate: filter.predicate)) == 1)
        }
        #expect(try context.fetch(FetchDescriptor<RecipeMeal>()).first?.servings == 3)
        #expect(try context.fetch(FetchDescriptor<CustomMeal>()).first?.estimatedCalories == 250.5)
        #expect(try context.fetch(FetchDescriptor<EatingOut>()).first?.placeName == "Кафе")
    }

    @Test("Редактирование отделено от модели; неверные значения не сохраняются")
    func validateAndEditDraft() throws {
        let container = try KitchenStore.make(inMemory: true)
        let context = container.mainContext
        var draft = MealPlanDraft()
        #expect(!draft.canSave(editing: nil))
        draft.kind = .custom
        draft.title = "Обед"
        draft.caloriesText = "-1"
        #expect(!draft.canSave(editing: nil))
        draft.caloriesText = "nan"
        #expect(!draft.canSave(editing: nil))
        draft.caloriesText = ""
        let entry = try draft.save(editing: nil, in: context)
        var edit = MealPlanDraft(entry: entry)
        edit.title = "Другой обед"
        #expect(entry.title == "Обед")
        #expect(try context.fetchCount(FetchDescriptor<MealPlanEntry>()) == 1)
        edit.caloriesText = "350"
        try edit.save(editing: entry, in: context)
        #expect(entry.title == "Другой обед")
        #expect((entry as? CustomMeal)?.estimatedCalories == 350)
        edit.kind = .eatingOut
        edit.placeName = "Кафе"
        #expect(throws: (any Error).self) { try edit.save(editing: entry, in: context) }
        #expect(entry is CustomMeal)
    }

    @Test("Приготовление связывает план и историю; повторная запись запрещена")
    func completePlanAndDeleteIt() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipe = Recipe(title: "Омлет")
                let other = Recipe(title: "Суп")
                context.insert(recipe)
                context.insert(other)
                let meal = RecipeMeal(recipe: recipe, plannedAt: .now)
                context.insert(meal)
                try context.save()
                #expect(throws: (any Error).self) {
                    try CookingLogActions.add(recipe: other, plannedMeal: meal, cookedAt: .now,
                                              rating: nil, notes: "", photo: nil, in: context)
                }
                let log = try CookingLogActions.add(recipe: recipe, plannedMeal: meal, cookedAt: .now,
                                                     rating: 5, notes: "Получилось", photo: nil, in: context)
                #expect(meal.cookingLog === log && log.plannedMeal === meal && log.recipe === recipe)
                #expect(throws: (any Error).self) {
                    try CookingLogActions.add(recipe: recipe, plannedMeal: meal, cookedAt: .now,
                                              rating: nil, notes: "", photo: nil, in: context)
                }
                var edit = MealPlanDraft(entry: meal)
                edit.recipe = other
                #expect(throws: (any Error).self) { try edit.save(editing: meal, in: context) }
                #expect(meal.recipe === recipe)
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let meal = try #require(context.fetch(FetchDescriptor<MealPlanEntry>()).first)
                #expect((meal as? RecipeMeal)?.cookingLog?.notes == "Получилось")
                context.delete(meal)
                try context.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let log = try #require(context.fetch(FetchDescriptor<CookingLog>()).first)
                #expect(log.plannedMeal == nil && log.recipe?.title == "Омлет")
                #expect(try context.fetchCount(FetchDescriptor<MealPlanEntry>()) == 0)
            }
        }
    }

    @Test("V3.4 → V4 сохраняет существующую историю и даёт добавить план")
    func migrateFromCookingLogSchema() throws {
        try withStore { url in
            try autoreleasepool {
                let container = try KitchenStore.make(schema: SchemaV3_4.self, migrationPlan: nil,
                    configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
                let recipe = SchemaV3_4.Recipe(title: "Каша")
                container.mainContext.insert(recipe)
                container.mainContext.insert(SchemaV3_4.CookingLog(recipe: recipe, rating: 4, notes: "Вкусно"))
                try container.mainContext.save()
            }
            try autoreleasepool {
                let container = try open(url)
                let context = container.mainContext
                let recipe = try #require(context.fetch(FetchDescriptor<Recipe>()).first)
                #expect(recipe.title == "Каша" && recipe.cookingLogs.first?.rating == 4)
                #expect(recipe.cookingLogs.first?.plannedMeal == nil)
                #expect(try context.fetchCount(FetchDescriptor<MealPlanEntry>()) == 0)
                try MealPlanDraft(recipe: recipe).save(editing: nil, in: context)
            }
            try autoreleasepool {
                let container = try open(url)
                let meal = try #require(container.mainContext.fetch(FetchDescriptor<RecipeMeal>()).first)
                #expect(meal.recipe?.title == "Каша")
            }
        }
    }

    private func open(_ url: URL) throws -> ModelContainer {
        try KitchenStore.make(configuration: ModelConfiguration(url: url, cloudKitDatabase: .none))
    }
    private func withStore(_ body: (URL) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try body(directory.appendingPathComponent("mealplan.store"))
    }
}
