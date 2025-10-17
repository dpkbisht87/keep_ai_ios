import Foundation

struct Note: Identifiable, Codable, Hashable {
    let id: String
    var serverID: Int64?
    var title: String
    var checklist: [ChecklistItem]
    var createdAt: Date?
    var updatedAt: Date?

    private static func makeIdentifier(from serverID: Int64?, fallback: UUID = UUID()) -> String {
        if let serverID {
            return "server-\(serverID)"
        }
        return "local-\(fallback.uuidString)"
    }

    init(id: UUID = UUID(),
         serverID: Int64? = nil,
         title: String,
         checklist: [ChecklistItem] = [],
         createdAt: Date? = nil,
         updatedAt: Date? = nil) {
        self.serverID = serverID
        self.title = title
        self.checklist = checklist
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.id = Note.makeIdentifier(from: serverID, fallback: id)
    }

    enum CodingKeys: String, CodingKey {
        case serverID = "id"
        case title
        case checklist
        case createdAt
        case updatedAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let serverID = try container.decodeIfPresent(Int64.self, forKey: .serverID)
        let title = try container.decode(String.self, forKey: .title)
        let checklist = try container.decodeIfPresent([ChecklistItem].self, forKey: .checklist) ?? []

        var createdAt: Date?
        if let rawCreatedAt = try container.decodeIfPresent(String.self, forKey: .createdAt) {
            createdAt = DateParser.date(from: rawCreatedAt)
        }

        var updatedAt: Date?
        if let rawUpdatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt) {
            updatedAt = DateParser.date(from: rawUpdatedAt)
        }

        self.init(serverID: serverID,
                  title: title,
                  checklist: checklist,
                  createdAt: createdAt,
                  updatedAt: updatedAt)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(serverID, forKey: .serverID)
        try container.encode(title, forKey: .title)
        try container.encode(checklist, forKey: .checklist)
    }
}

struct ChecklistItem: Identifiable, Codable, Hashable {
    let id: String
    var serverID: Int64?
    var text: String
    var checked: Bool

    private static func makeIdentifier(from serverID: Int64?, fallback: UUID = UUID()) -> String {
        if let serverID {
            return "server-\(serverID)"
        }
        return "local-\(fallback.uuidString)"
    }

    init(id: UUID = UUID(),
         serverID: Int64? = nil,
         text: String,
         checked: Bool) {
        self.serverID = serverID
        self.text = text
        self.checked = checked
        self.id = ChecklistItem.makeIdentifier(from: serverID, fallback: id)
    }

    enum CodingKeys: String, CodingKey {
        case serverID = "id"
        case text
        case checked
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let serverID = try container.decodeIfPresent(Int64.self, forKey: .serverID)
        let text = try container.decode(String.self, forKey: .text)
        let checked = try container.decode(Bool.self, forKey: .checked)
        self.init(serverID: serverID, text: text, checked: checked)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encodeIfPresent(serverID, forKey: .serverID)
        try container.encode(text, forKey: .text)
        try container.encode(checked, forKey: .checked)
    }
}

