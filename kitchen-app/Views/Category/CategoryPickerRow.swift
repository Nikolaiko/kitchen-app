import SwiftUI

struct CategoryPickerRow: View {
    @Binding var selection: Category?
    var title = "Категория"
    var noneTitle = "Без категории"
    var allowsCreation = true

    @State private var isSelecting = false

    var body: some View {
        Button {
            isSelecting = true
        } label: {
            HStack {
                Text(title)
                    .foregroundStyle(.primary)
                Spacer()
                Text(selection?.name ?? noneTitle)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $isSelecting) {
            CategorySelectionView(
                selection: $selection,
                title: title,
                noneTitle: noneTitle,
                allowsCreation: allowsCreation
            )
        }
    }
}
