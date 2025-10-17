import SwiftUI

struct NoteTitleFormView: View {
    @Binding var title: String
    let heading: String
    let prompt: String
    let onCancel: () -> Void
    let onSave: (String) -> Void

    @FocusState private var isFocused: Bool

    var body: some View {
        Form {
            Section(heading) {
                TextField("List name", text: $title)
                    .focused($isFocused)
                    .submitLabel(.done)
            } footer: {
                Text(prompt)
            }
        }
        .navigationTitle(heading)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", action: onCancel)
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save") {
                    onSave(title)
                }
                .disabled(title.trimmed.isEmpty)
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
        NoteTitleFormView(title: .constant("Weekly Shop"),
                          heading: "New List",
                          prompt: "Give your list a descriptive name",
                          onCancel: {},
                          onSave: { _ in })
    }
}

