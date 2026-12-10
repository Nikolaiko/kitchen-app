import SwiftUI

struct CookingLogDetailView: View {
    let log: CookingLog
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                LabeledContent("Рецепт", value: log.recipeTitle)
                LabeledContent("Приготовлено", value: log.cookedAt.formatted(date: .abbreviated, time: .shortened))
                if let rating = log.rating { LabeledContent("Оценка", value: "\(rating) из 5") }
                if !log.notes.isEmpty { Section("Заметка") { Text(log.notes) } }
                if let photo = log.photo, let image = UIImage(data: photo) {
                    Section("Фото результата") {
                        Image(uiImage: image).resizable().scaledToFit()
                    }
                }
            }
            .navigationTitle("Приготовление")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Готово") { dismiss() } }
            }
        }
    }
}
