import Foundation

enum APIError: LocalizedError, Equatable {
    case invalidURL
    case decodingFailed
    case encodingFailed
    case network(URLError)
    case server(statusCode: Int, message: String?)
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The server URL is invalid."
        case .decodingFailed:
            return "Unable to decode the response from the server."
        case .encodingFailed:
            return "Unable to encode data for the request."
        case .network(let urlError):
            return urlError.localizedDescription
        case .server(let statusCode, let message):
            if let message, !message.isEmpty {
                return "Server error (\(statusCode)): \(message)"
            }
            return "Server error (\(statusCode))."
        case .unknown:
            return "An unknown error occurred."
        }
    }
}

