import SwiftUI

struct AddChecklistItemView: View {
    @Binding var text: String
    let onCancel: () -> Void
    let onSave: (String) -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Form {
            Section("Item") {
                TextField("e.g. Bananas", text: $text)
                    .focused($isFocused)
                    .submitLabel(.done)
            } footer: {
                Text("Add groceries or household items you and your partner need.")
            }
        }
        .navigationTitle("Add Item")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: onCancel)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    onSave(text)
                }
                .disabled(text.trimmed.isEmpty)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isFocused = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        AddChecklistItemView(text: .constant("Milk"), onCancel: {}, onSave: { _ in })
    }
}

