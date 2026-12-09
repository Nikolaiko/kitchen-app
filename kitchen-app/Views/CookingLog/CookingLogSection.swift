import SwiftUI
import SwiftData

struct CookingLogSection: View {
    let recipe: Recipe
    let onAdd: () -> Void

    var body: some View {
        Section("История приготовления") {
            Button("Я приготовил", systemImage: "checkmark.circle", action: onAdd)

            if recipe.cookingLogs.isEmpty {
                Text("Вы ещё не добавляли записи о приготовлении.")
                    .foregroundStyle(.secondary)
            }

            ForEach(recipe.cookingLogs.sorted { $0.cookedAt > $1.cookedAt }) { log in
                VStack(alignment: .leading, spacing: 8) {
                    Text(log.cookedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.headline)
                    if let rating = log.rating {
                        Label("\(rating) из 5", systemImage: "star.fill")
                            .foregroundStyle(.orange)
                    }
                    if !log.notes.isEmpty {
                        Text(log.notes)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let data = log.photo, let image = UIImage(data: data) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 200)
                            .clipShape(.rect(cornerRadius: 12))
                    }
                }
                .padding(.vertical, 4)
            }
        }
    }
}

#Preview(traits: .sampleData) {
    @Previewable @Query(sort: \Recipe.createdAt) var recipes: [Recipe]

    Form {
        if let recipe = recipes.first {
            CookingLogSection(recipe: recipe, onAdd: {})
        }
    }
}
