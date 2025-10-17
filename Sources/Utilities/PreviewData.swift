import Foundation

enum PreviewData {
    static let sampleItems: [ChecklistItem] = [
        ChecklistItem(serverID: 1, text: "Milk", checked: false),
        ChecklistItem(serverID: 2, text: "Eggs", checked: true),
        ChecklistItem(serverID: 3, text: "Bread", checked: false)
    ]

    static let sampleNote: Note = {
        Note(serverID: 1,
             title: "Household Groceries",
             checklist: sampleItems,
             createdAt: Date(),
             updatedAt: Date())
    }()

    static let samplePredictions: [ItemPrediction] = [
        ItemPrediction(itemID: 2,
                       itemText: "Eggs",
                       predictedOutOfStockAt: Calendar.current.date(byAdding: .day, value: 1, to: Date()),
                       confidence: 0.65,
                       rationale: "Based on 3 restock cycles; average depletion in 36 hours")
    ]
}

struct MockNoteService: NoteServiceProtocol {
    var notes: [Note] = [PreviewData.sampleNote]

    func fetchNotes() async throws -> [Note] {
        notes
    }

    func fetchNote(withID id: Int64) async throws -> Note {
        notes.first { $0.serverID == id } ?? PreviewData.sampleNote
    }

    func createNote(title: String, checklist: [ChecklistItem]) async throws -> Note {
        Note(serverID: Int64(notes.count + 1), title: title, checklist: checklist)
    }

    func updateNote(id: Int64, title: String, checklist: [ChecklistItem]) async throws -> Note {
        Note(serverID: id, title: title, checklist: checklist, createdAt: Date(), updatedAt: Date())
    }

    func deleteNote(id: Int64) async throws {}

    func toggleChecklistItem(noteID: Int64, itemID: Int64) async throws -> ChecklistItem {
        ChecklistItem(serverID: itemID, text: "Updated Item", checked: true)
    }

    func fetchPredictions(forNote id: Int64) async throws -> [ItemPrediction] {
        PreviewData.samplePredictions
    }
}

