import SwiftUI

struct NoteDetailView: View {
    @StateObject private var viewModel: NoteDetailViewModel
    @State private var isPresentingNewItem = false
    @State private var newItemText = ""
    @State private var isPresentingRename = false
    @State private var renameTitle = ""

    init(note: Note,
         service: NoteServiceProtocol = NoteService(),
         onNoteUpdated: @escaping (Note) -> Void) {
        _viewModel = StateObject(wrappedValue: NoteDetailViewModel(note: note,
                                                                   service: service,
                                                                   onNoteUpdated: onNoteUpdated))
    }

    var body: some View {
        List {
            if !viewModel.predictions.isEmpty {
                Section("Likely Needed Soon") {
                    ForEach(viewModel.predictions) { prediction in
                        PredictionRowView(prediction: prediction)
                    }
                }
            }

            Section {
                if viewModel.note.checklist.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checklist")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                        Text("No items yet")
                            .font(.headline)
                        Text("Add groceries as you think of them.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 32)
                } else {
                    ForEach(viewModel.note.checklist) { item in
                        ChecklistItemRow(item: item) {
                            Task {
                                await viewModel.toggle(item: item)
                            }
                        }
                    }
                    .onDelete { offsets in
                        Task {
                            await viewModel.deleteItems(at: offsets)
                        }
                    }
                    .onMove { source, destination in
                        Task {
                            await viewModel.moveItems(from: source, to: destination)
                        }
                    }
                }
            } header: {
                Text("Items")
            } footer: {
                if viewModel.isSaving {
                    ProgressView("Saving changes…")
                        .progressViewStyle(.circular)
                }
            }
        }
        .navigationTitle(viewModel.note.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                EditButton()
                Menu {
                    Button {
                        renameTitle = viewModel.note.title
                        isPresentingRename = true
                    } label: {
                        Label("Rename List", systemImage: "pencil")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                Button {
                    isPresentingNewItem = true
                    newItemText = ""
                } label: {
                    Label("Add Item", systemImage: "plus.circle.fill")
                }
                .disabled(viewModel.isSaving)
            }
        }
        .task {
            await viewModel.reloadNote()
            await viewModel.loadPredictions()
        }
        .refreshable {
            await viewModel.reloadNote()
            await viewModel.loadPredictions()
        }
        .sheet(isPresented: $isPresentingNewItem) {
            NavigationStack {
                AddChecklistItemView(text: $newItemText,
                                     onCancel: { isPresentingNewItem = false },
                                     onSave: addNewItem)
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $isPresentingRename) {
            NavigationStack {
                NoteTitleFormView(title: $renameTitle,
                                  heading: "Rename List",
                                  prompt: "Choose a new name for the list.",
                                  onCancel: { isPresentingRename = false },
                                  onSave: renameList)
            }
            .presentationDetents([.medium])
        }
        .alert(item: $viewModel.error) { error in
            Alert(title: Text("Update failed"),
                  message: Text(error.message),
                  dismissButton: .default(Text("OK")))
        }
    }
}

private extension NoteDetailView {
    func addNewItem(text: String) {
        let trimmed = text.trimmed
        guard !trimmed.isEmpty else { return }

        Task {
            await viewModel.addItem(text: trimmed)
            await MainActor.run {
                isPresentingNewItem = false
            }
        }
    }

    func renameList(to newTitle: String) {
        let trimmed = newTitle.trimmed
        guard !trimmed.isEmpty else { return }

        Task {
            await viewModel.rename(to: trimmed)
            await MainActor.run {
                isPresentingRename = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        NoteDetailView(note: PreviewData.sampleNote,
                       service: MockNoteService()) { _ in }
    }
}
