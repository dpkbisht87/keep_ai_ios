import SwiftUI

struct ChecklistItemRow: View {
    let item: ChecklistItem
    let toggle: () -> Void

    var body: some View {
        Button {
            toggle()
        } label: {
            HStack {
                Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.checked ? Color.green : Color.secondary)
                    .imageScale(.large)
                Text(item.text)
                    .foregroundStyle(item.checked ? .secondary : .primary)
                    .strikethrough(item.checked, color: .secondary)
                Spacer()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        ChecklistItemRow(item: PreviewData.sampleItems.first!) {}
    }
}

