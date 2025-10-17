import SwiftUI

struct NoteListView: View {
    @ObservedObject var viewModel: NoteListViewModel

    @State private var isPresentingAddNote = false
    @State private var newNoteTitle = ""
    @State private var isPresentingRenameSheet = false
    @State private var noteBeingEdited: Note?

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.notes.isEmpty {
                    emptyState
                } else {
                    noteList
                }
            }
            .navigationTitle("Grocery Lists")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isPresentingAddNote = true
                        newNoteTitle = ""
                    } label: {
                        Label("Add List", systemImage: "plus")
                    }
                }
            }
            .task {
                if viewModel.notes.isEmpty {
                    await viewModel.loadNotes()
                }
            }
            .refreshable {
                await viewModel.loadNotes()
            }
            .overlay {
                if viewModel.isLoading && viewModel.notes.isEmpty {
                    ProgressView("Loading")
                }
            }
        }
        .alert(item: $viewModel.error) { error in
            Alert(title: Text("Something went wrong"), message: Text(error.message), dismissButton: .default(Text("OK")))
        }
        .sheet(isPresented: $isPresentingAddNote) {
            NavigationStack {
                NoteTitleFormView(title: $newNoteTitle,
                                  heading: "New List",
                                  prompt: "What should we call this grocery list?",
                                  onCancel: { isPresentingAddNote = false },
                                  onSave: addNote)
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $isPresentingRenameSheet) {
            if let note = noteBeingEdited {
                NavigationStack {
                    NoteTitleFormView(title: Binding(
                        get: { newNoteTitle },
                        set: { newNoteTitle = $0 }),
                                      heading: "Rename List",
                                      prompt: "Update the list name",
                                      onCancel: {
                                          isPresentingRenameSheet = false
                                          noteBeingEdited = nil
                                      },
                                      onSave: { renameNote(note: note, to: $0) })
                }
                .presentationDetents([.medium])
            }
        }
    }
}

private extension NoteListView {
    var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "cart")
                .font(.system(size: 48))
                .foregroundStyle(.secondary)
            Text("No lists yet")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Create a grocery list to get started.")
                .foregroundStyle(.secondary)
            Button {
                isPresentingAddNote = true
            } label: {
                Label("Create List", systemImage: "plus.circle.fill")
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
    }

    var noteList: some View {
        List {
            ForEach(viewModel.notes) { note in
                NavigationLink {
                    NoteDetailView(note: note) { updatedNote in
                        viewModel.merge(note: updatedNote)
                    }
                } label: {
                    NoteRowView(note: note)
                }
                .contextMenu {
                    Button {
                        noteBeingEdited = note
                        newNoteTitle = note.title
                        isPresentingRenameSheet = true
                    } label: {
                        Label("Rename", systemImage: "pencil.line")
                    }

                    Button(role: .destructive) {
                        Task {
                            await viewModel.delete(note: note)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        Task {
                            await viewModel.delete(note: note)
                        }
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    func addNote(title: String) {
        let trimmed = title.trimmed
        guard !trimmed.isEmpty else { return }

        Task {
            await viewModel.createNote(withTitle: trimmed)
        }
        isPresentingAddNote = false
    }

    func renameNote(note: Note, to title: String) {
        let trimmed = title.trimmed
        guard !trimmed.isEmpty else { return }

        Task {
            await viewModel.rename(note: note, to: trimmed)
            await MainActor.run {
                isPresentingRenameSheet = false
                noteBeingEdited = nil
            }
        }
    }
}

#Preview {
    NoteListView(viewModel: {
        let viewModel = NoteListViewModel(service: MockNoteService())
        viewModel.merge(note: PreviewData.sampleNote)
        return viewModel
    }())
}
