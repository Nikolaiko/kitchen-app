import SwiftUI
import SwiftData

struct ContentView: View {

    @Environment(\.modelContext)
    private var modelContext: ModelContext

    @Query(sort: \DBRecipe.createdAt, order: .reverse)
    private var recipes: [DBRecipe]

    @State
    private var path: [DBRecipe] = []

    @State
    private var isAdding: Bool = false

    @State
    private var isShowingTags: Bool = false

    @State
    private var isShowingIngredients = false

    @State
    private var isShowingShoppingItems = false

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
                        Button {
                            modelContext.delete(recipe)
                        } label: {
                            Text("Удалить")
                        }

                        Button {
                            path.append(recipe)
                        } label: {
                            Text("Изменить")
                        }
                    }
            }
            .navigationTitle("Рецепты")
            .navigationDestination(for: DBRecipe.self) { recipe in
                EditRecipeView(recipe: recipe)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Добавить рецепт") {
                        isAdding = true
                    }
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button("Добавить тэг") {
                        isShowingTags = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Ингредиенты", systemImage: "carrot") {
                        isShowingIngredients = true
                    }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Покупки", systemImage: "cart") {
                        isShowingShoppingItems = true
                    }
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            AddRecipeView()
        }
        .sheet(isPresented: $isShowingTags) {
            TagsView()
        }
        .sheet(isPresented: $isShowingIngredients) {
            IngridientView()
        }
        .sheet(isPresented: $isShowingShoppingItems) {
            ShoppingListView()
        }
    }
}

#Preview {
    let container = try! ModelContainer(
        for: DBRecipe.self,
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )

    container.mainContext.insert(DBRecipe(title: "Борщ"))

    return ContentView()
        .modelContainer(container)
}

