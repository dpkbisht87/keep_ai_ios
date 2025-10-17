import Foundation

protocol NoteServiceProtocol {
    func fetchNotes() async throws -> [Note]
    func fetchNote(withID id: Int64) async throws -> Note
    func createNote(title: String, checklist: [ChecklistItem]) async throws -> Note
    func updateNote(id: Int64, title: String, checklist: [ChecklistItem]) async throws -> Note
    func deleteNote(id: Int64) async throws
    func toggleChecklistItem(noteID: Int64, itemID: Int64) async throws -> ChecklistItem
    func fetchPredictions(forNote id: Int64) async throws -> [ItemPrediction]
}

struct NoteService: NoteServiceProtocol {
    private let session: URLSession
    private let config: AppConfig
    private let jsonEncoder: JSONEncoder
    private let jsonDecoder: JSONDecoder

    init(config: AppConfig = .shared, session: URLSession = .shared) {
        self.config = config
        self.session = session

        jsonEncoder = JSONEncoder()
        jsonDecoder = JSONDecoder()
    }

    func fetchNotes() async throws -> [Note] {
        let request = try makeRequest(path: "")
        return try await perform(request, expecting: [Note].self)
    }

    func fetchNote(withID id: Int64) async throws -> Note {
        let request = try makeRequest(path: "\(id)")
        return try await perform(request, expecting: Note.self)
    }

    func createNote(title: String, checklist: [ChecklistItem]) async throws -> Note {
        var request = try makeRequest(path: "", method: "POST")
        let payload = Note(serverID: nil, title: title, checklist: checklist)
        request.httpBody = try encode(payload)
        return try await perform(request, expecting: Note.self)
    }

    func updateNote(id: Int64, title: String, checklist: [ChecklistItem]) async throws -> Note {
        var request = try makeRequest(path: "\(id)", method: "PUT")
        let payload = Note(serverID: id, title: title, checklist: checklist)
        request.httpBody = try encode(payload)
        return try await perform(request, expecting: Note.self)
    }

    func deleteNote(id: Int64) async throws {
        let request = try makeRequest(path: "\(id)", method: "DELETE")
        _ = try await perform(request, expecting: EmptyResponse.self)
    }

    func toggleChecklistItem(noteID: Int64, itemID: Int64) async throws -> ChecklistItem {
        let path = "\(noteID)/checklist/\(itemID)/toggle"
        let request = try makeRequest(path: path, method: "PATCH")
        return try await perform(request, expecting: ChecklistItem.self)
    }

    func fetchPredictions(forNote id: Int64) async throws -> [ItemPrediction] {
        let request = try makeRequest(path: "\(id)/guess")
        return try await perform(request, expecting: [ItemPrediction].self)
    }
}

private extension NoteService {
    struct EmptyResponse: Decodable {}

    func makeRequest(path: String, method: String = "GET") throws -> URLRequest {
        guard var components = URLComponents(url: config.notesBaseURL, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }

        let trimmedPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if !trimmedPath.isEmpty {
            components.path = components.path.appending("/\(trimmedPath)")
        }

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    func encode<T: Encodable>(_ value: T) throws -> Data {
        do {
            return try jsonEncoder.encode(value)
        } catch {
            throw APIError.encodingFailed
        }
    }

    func perform<T: Decodable>(_ request: URLRequest, expecting type: T.Type) async throws -> T {
        do {
            let (data, response) = try await session.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.unknown
            }

            switch httpResponse.statusCode {
            case 200..<300:
                if T.self == EmptyResponse.self {
                    return EmptyResponse() as! T
                }

                do {
                    return try jsonDecoder.decode(T.self, from: data)
                } catch {
                    throw APIError.decodingFailed
                }
            default:
                let message = String(data: data, encoding: .utf8)
                throw APIError.server(statusCode: httpResponse.statusCode, message: message)
            }
        } catch let error as APIError {
            throw error
        } catch let error as URLError {
            throw APIError.network(error)
        } catch {
            throw APIError.unknown
        }
    }
}
