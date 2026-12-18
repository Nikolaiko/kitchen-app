import SwiftUI
import SwiftData

struct ContentView: View {
    @Query(sort: \Recipe.createdAt, order: .reverse)
    private var recipes: [Recipe]

    @Environment(\.modelContext)
    private var modelContext

    @State
    private var isAddingRecipe = false

    @State
    private var isShowingTags = false

    @State
    private var isShowingIngredients = false

    @State
    private var isShowingCategories = false

    @State
    private var isShowingShoppingList = false

    @State
    private var isShowingPantry = false

    @State
    private var isShowingMealPlan = false

    @State
    private var path: [Recipe] = []

    var body: some View {
        NavigationStack(path: $path) {
            List(recipes) { recipe in
                HStack {
                    if let thumbnail = recipe.thumbnail {
                        Image(uiImage: thumbnail)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 44, height: 44)
                            .clipShape(.rect(cornerRadius: 8))
                    }
                    Text(recipe.title)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button("Удалить", systemImage: "trash", role: .destructive) {
                        modelContext.delete(recipe)
                    }

                    Button("Изменить", systemImage: "pencil") {
                        path.append(recipe)
                    }
                    .tint(.orange)
                }

            }
            .navigationTitle("Рецепты")
            .navigationDestination(for: Recipe.self) { recipe in
                EditRecipeView(recipe: recipe)
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Добавить тэг") {
                        isShowingTags = true
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Добавить рецепт") {
                        isAddingRecipe = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Ингредиенты", systemImage: "carrot") {
                        isShowingIngredients = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Категории", systemImage: "folder") {
                        isShowingCategories = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Кладовка", systemImage: "cabinet") {
                        isShowingPantry = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Покупки", systemImage: "cart") {
                        isShowingShoppingList = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("План питания", systemImage: "calendar") {
                        isShowingMealPlan = true
                    }
                }
            }
        }
        .sheet(isPresented: $isAddingRecipe) {
            AddRecipeView()
        }
        .sheet(isPresented: $isShowingTags) {
            TagsView()
        }
        .sheet(isPresented: $isShowingIngredients) {
            IngredientsView()
        }
        .sheet(isPresented: $isShowingCategories) {
            CategoriesView()
        }
        .sheet(isPresented: $isShowingShoppingList) {
            ShoppingListView()
        }
        .sheet(isPresented: $isShowingPantry) {
            PantryView()
        }
        .sheet(isPresented: $isShowingMealPlan) {
            MealPlanView()
        }
    }
}

#Preview(traits: .sampleData) {
    ContentView()
}
