import Foundation

struct AppConfig {
    /// Base URL for the backend, e.g. `http://192.168.1.10:8080`
    let apiRootURL: URL

    static var shared: AppConfig = {
        if let override = Bundle.main.object(forInfoDictionaryKey: "API_BASE_URL") as? String,
           let url = URL(string: override) {
            return AppConfig(apiRootURL: url)
        }

        // Default to localhost for the simulator. Replace with LAN IP for physical devices.
        return AppConfig(apiRootURL: URL(string: "http://localhost:8080")!)
    }()

    var notesBaseURL: URL {
        apiRootURL.appendingPathComponent("api/notes")
    }
}

