import Foundation

@MainActor
final class NoteListViewModel: ObservableObject {
    @Published private(set) var notes: [Note] = []
    @Published var isLoading = false
    @Published var error: ViewError?

    private let service: NoteServiceProtocol

    init(service: NoteServiceProtocol = NoteService()) {
        self.service = service
    }

    func refresh() {
        Task {
            await loadNotes()
        }
    }

    func loadNotes() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let remoteNotes = try await service.fetchNotes()
            notes = remoteNotes.sorted(by: noteComparator)
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    func createNote(withTitle title: String) async {
        do {
            let newNote = try await service.createNote(title: title, checklist: [])
            merge(note: newNote)
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    func delete(note: Note) async {
        guard let noteID = note.serverID else {
            notes.removeAll { $0.id == note.id }
            return
        }

        do {
            try await service.deleteNote(id: noteID)
            notes.removeAll { $0.serverID == noteID }
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    func merge(note: Note) {
        if let serverID = note.serverID,
           let index = notes.firstIndex(where: { $0.serverID == serverID }) {
            notes[index] = note
        } else if let index = notes.firstIndex(where: { $0.id == note.id }) {
            notes[index] = note
        } else {
            notes.append(note)
        }

        notes.sort(by: noteComparator)
    }

    func rename(note: Note, to newTitle: String) async {
        guard let noteID = note.serverID else {
            let updated = Note(serverID: nil,
                               title: newTitle,
                               checklist: note.checklist,
                               createdAt: note.createdAt,
                               updatedAt: note.updatedAt)
            merge(note: updated)
            return
        }

        do {
            let updatedNote = try await service.updateNote(id: noteID, title: newTitle, checklist: note.checklist)
            merge(note: updatedNote)
        } catch {
            self.error = ViewError(message: error.localizedDescription)
        }
    }

    private func noteComparator(lhs: Note, rhs: Note) -> Bool {
        switch (lhs.updatedAt, rhs.updatedAt) {
        case let (l?, r?):
            return l > r
        case (_?, nil):
            return true
        case (nil, _?):
            return false
        default:
            return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
        }
    }
}
