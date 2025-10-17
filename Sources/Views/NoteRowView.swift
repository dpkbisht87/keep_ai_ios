import SwiftUI

struct NoteRowView: View {
    let note: Note

    private var outstandingCount: Int {
        note.checklist.filter { !$0.checked }.count
    }

    private var totalCount: Int {
        note.checklist.count
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(note.title)
                    .font(.headline)
                if totalCount > 0 {
                    Text("\(outstandingCount) of \(totalCount) items left")
                        .font(.subheadline)
                        .foregroundStyle(outstandingCount == 0 ? .green : .secondary)
                } else {
                    Text("No items yet")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .contentShape(Rectangle())
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        NoteRowView(note: PreviewData.sampleNote)
    }
}

