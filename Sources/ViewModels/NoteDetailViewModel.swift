import Foundation

@MainActor
final class NoteDetailViewModel: ObservableObject {
    @Published private(set) var note: Note
    @Published var predictions: [ItemPrediction] = []
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var error: ViewError?

    private let service: NoteServiceProtocol
    private let onNoteUpdated: (Note) -> Void

    init(note: Note,
         service: NoteServiceProtocol = NoteService(),
         onNoteUpdated: @escaping (Note) -> Void) {
        self.note = note
        self.service = service
        self.onNoteUpdated = onNoteUpdated
    }

    func refresh() {
        Task {
            await reloadNote()
        }
    }

    func reloadNote() async {
        guard let noteID = note.serverID else { return }

        isLoading = true
        defer { isLoading = false }

        do {
            let latest = try await service.fetchNote(withID: noteID)
            apply(updatedNote: latest)
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    func rename(to newTitle: String) async {
        await persist(title: newTitle, checklist: note.checklist)
    }

    func addItem(text: String) async {
        var updatedChecklist = note.checklist
        updatedChecklist.append(ChecklistItem(text: text, checked: false))
        await persist(title: note.title, checklist: updatedChecklist)
    }

    func deleteItems(at offsets: IndexSet) async {
        var updatedChecklist = note.checklist
        updatedChecklist.remove(atOffsets: offsets)
        await persist(title: note.title, checklist: updatedChecklist)
    }

    func toggle(item: ChecklistItem) async {
        guard let index = note.checklist.firstIndex(where: { $0.id == item.id }) else {
            return
        }

        if let noteID = note.serverID, let itemID = item.serverID {
            do {
                let updatedItem = try await service.toggleChecklistItem(noteID: noteID, itemID: itemID)
                var updatedChecklist = note.checklist
                updatedChecklist[index] = updatedItem
                applyChecklist(updatedChecklist)
                await reloadNote()
                await loadPredictions()
            } catch {
                self.error = ViewError(message: error.localizedDescription)
            }
        } else {
            var updatedChecklist = note.checklist
            var mutableItem = updatedChecklist[index]
            mutableItem.checked.toggle()
            updatedChecklist[index] = mutableItem
            await persist(title: note.title, checklist: updatedChecklist)
        }
    }

    func moveItems(from source: IndexSet, to destination: Int) async {
        var updatedChecklist = note.checklist
        updatedChecklist.move(fromOffsets: source, toOffset: destination)
        await persist(title: note.title, checklist: updatedChecklist)
    }

    func loadPredictions() async {
        guard let noteID = note.serverID else {
            predictions = []
            return
        }

        do {
            predictions = try await service.fetchPredictions(forNote: noteID)
        } catch {
            // Predictions are non-critical; surface error once
            if predictions.isEmpty {
                self.error = ViewError(message: "Unable to load predictions: \(error.localizedDescription)")
            }
        }
    }
}

private extension NoteDetailViewModel {
    func persist(title: String, checklist: [ChecklistItem]) async {
        guard let noteID = note.serverID else {
            self.error = ViewError(message: "This note has not been synced with the server yet.")
            return
        }

        isSaving = true
        defer { isSaving = false }

        do {
            let updatedNote = try await service.updateNote(id: noteID, title: title, checklist: checklist)
            apply(updatedNote: updatedNote)
            await loadPredictions()
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    func apply(updatedNote: Note) {
        note = updatedNote
        onNoteUpdated(updatedNote)
    }

    func applyChecklist(_ checklist: [ChecklistItem]) {
        note = Note(serverID: note.serverID,
                    title: note.title,
                    checklist: checklist,
                    createdAt: note.createdAt,
                    updatedAt: note.updatedAt)
    }
}
