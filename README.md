# Keep AI iOS Client

SwiftUI client for the Keep AI grocery note backend. The app lets you and your family share the same grocery checklist, tick items off from your phones, and see AI-backed refill predictions that already exist in the Spring Boot service.

## Features
- Browse every note that exists in the `/api/notes` backend.
- Create, rename, and delete lists.
- Add checklist items, reorder them, and swipe to delete.
- Toggle completion with server-side persistence (including purchase history logging on the backend).
- View AI predictions for items that are likely to run out soon.

## Project structure

```
keep_ai_ios/
├── Resources/
└── Sources/
    ├── App/                # App entry point
    ├── Models/             # Codable models shared with the backend
    ├── Networking/         # REST client
    ├── Utilities/          # Helpers (formatters, sample data, etc.)
    ├── ViewModels/         # ObservableObject view models
    └── Views/              # SwiftUI screens and components
```

The code is split so you can drag the `Sources` folder straight into an Xcode project. Previews rely on `MockNoteService`, so they render without hitting the backend.

## Getting started

1. **Create an iOS target**
   - Open Xcode 15 or newer and create a new *App* project (SwiftUI + Swift). Name it something like `KeepAI`.
   - Set the deployment target to iOS 16.0 or higher.

2. **Add the shared sources**
   - In Finder, drag the entire `keep_ai_ios/Sources` folder into Xcode’s Project navigator.
   - When prompted, choose *Copy items if needed* and add the files to the main app target.
   - Delete the default `ContentView.swift` and `AppNameApp.swift` files the template generated.

3. **Configure API access**
   - Edit your app target’s `Info.plist` and add:
     - `API_BASE_URL` (String) → the root of the backend (e.g. `http://localhost:8080` for the simulator, or `http://<your-mac-ip>:8080` for devices).
     - `App Transport Security Settings` → `Allow Arbitrary Loads` = `YES` (or add a domain-specific exception) so iOS will allow HTTP traffic to your local Spring Boot server.

4. **Run the backend**
   - From the root of this repo start the Spring Boot service (`./gradlew bootRun` inside `keep_ai`).
   - Ensure the API is reachable from the simulator/phone before launching the app.

5. **Build & run**
   - Select an iOS Simulator (or a device on the same network) and press **Run** in Xcode.
   - Pull to refresh, tap the plus button to create a list, and start adding items.

## Notes on deployment
- When testing on a real phone, the backend must be reachable via your LAN IP. Update `API_BASE_URL` accordingly (e.g. `http://192.168.1.23:8080`).
- For production you’ll want HTTPS; once the backend is behind TLS you can remove the ATS override.
- The backend stores data in memory right now, so restarting it will clear notes.

## Extending the app
- **Authentication:** Add sign-in and tie API requests to the current user once the backend supports it.
- **Push updates:** For real-time sync, consider exposing server-sent events or WebSockets and subscribe from the app.
- **Offline caching:** Persist notes locally with Core Data or SwiftData so shopping still works if your phone drops offline.
- **Testing:** The view models are pure Swift and can be unit tested by injecting a mock `NoteServiceProtocol`.

## Troubleshooting
- **Networking errors:** Double-check the base URL and ATS settings. iOS rejects plain `http` calls unless you add the override.
- **App can’t see backend on device:** Ensure both device and server are on the same Wi‑Fi, and the Mac firewall allows inbound connections on port `8080`.
- **Blank predictions section:** The backend only returns predictions once it has enough purchase history (checklist items toggled multiple times).

Happy shopping! 🛒

