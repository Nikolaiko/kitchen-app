import SwiftUI
import SwiftData
import PhotosUI

struct AddCookingLogView: View {
    let recipe: Recipe

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var cookedAt = Date.now
    @State private var rating: Int?
    @State private var notes = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var isLoadingPhoto = false
    @State private var errorMessage: String?

    var body: some View {
        let photoButtonTitle = photoData == nil ? "Добавить фото" : "Заменить фото"

        NavigationStack {
            Form {
                Section {
                    LabeledContent("Рецепт", value: recipe.title)
                    DatePicker(
                        "Когда приготовили",
                        selection: $cookedAt,
                        in: ...Date.now,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    Picker("Оценка", selection: $rating) {
                        Text("Без оценки").tag(nil as Int?)
                        ForEach(1...5, id: \.self) { value in
                            Text("\(value) из 5").tag(value as Int?)
                        }
                    }
                }

                Section("Заметка") {
                    TextField("Что получилось, что изменить в следующий раз…", text: $notes, axis: .vertical)
                        .lineLimit(3...8)
                }

                Section("Фото результата") {
                    if let photoData, let image = UIImage(data: photoData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 240)
                            .clipShape(.rect(cornerRadius: 12))
                    }

                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label(photoButtonTitle, systemImage: "photo")
                    }

                    if isLoadingPhoto {
                        ProgressView("Загрузка фото…")
                    }
                    if photoData != nil || isLoadingPhoto {
                        Button("Убрать фото", role: .destructive) {
                            photoItem = nil
                            photoData = nil
                            isLoadingPhoto = false
                        }
                    }
                }
            }
            .navigationTitle("Я приготовил")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Отмена") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Сохранить", action: save)
                        .disabled(isLoadingPhoto)
                }
            }
            .onChange(of: photoItem) { _, item in
                isLoadingPhoto = item != nil
            }
            .task(id: photoItem) { await loadPhoto() }
            .alert("История приготовления", isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button("ОК", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private func loadPhoto() async {
        guard let photoItem else { return }
        do {
            let data = try await photoItem.loadTransferable(type: Data.self)
            guard !Task.isCancelled else { return }
            if let data, UIImage(data: data) != nil {
                photoData = data
            } else {
                errorMessage = "Не удалось прочитать выбранное фото. Попробуйте другое изображение."
            }
        } catch {
            guard !Task.isCancelled else { return }
            errorMessage = "Не удалось загрузить фото: \(error.localizedDescription)"
        }
        isLoadingPhoto = false
    }

    private func save() {
        guard !isLoadingPhoto else { return }
        guard !recipe.isDeleted else {
            errorMessage = "Этот рецепт уже удалён. Закройте форму и выберите другой рецепт."
            return
        }
        // Создаём модель только при сохранении: отмена формы не оставляет запись в истории.
        let log = CookingLog(
            recipe: recipe,
            cookedAt: cookedAt,
            rating: rating,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            photo: photoData
        )
        modelContext.insert(log)
        do {
            try modelContext.save()
            dismiss()
        } catch {
            log.recipe = nil
            modelContext.delete(log)
            errorMessage = error.localizedDescription
        }
    }
}

#Preview(traits: .sampleData) {
    @Previewable @Query(sort: \Recipe.createdAt) var recipes: [Recipe]

    if let recipe = recipes.first {
        AddCookingLogView(recipe: recipe)
    }
}
