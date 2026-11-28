import SwiftUI

struct CategoryTree<Row: View>: View {
    let categories: [Category]
    @ViewBuilder var row: (Category) -> Row

    var body: some View {
        OutlineGroup(
            categories.filter { $0.parent == nil },
            children: \.outlineChildren,
            content: row
        )
    }
}

extension Category {
    // OutlineGroup отличает лист дерева от раскрывающегося узла по nil.
    var outlineChildren: [Category]? {
        children.isEmpty ? nil : children.sorted {
            $0.name.localizedStandardCompare($1.name) == .orderedAscending
        }
    }
}
