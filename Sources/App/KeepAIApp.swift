import SwiftUI

@main
struct KeepAIApp: App {
    @StateObject private var viewModel = NoteListViewModel()

    var body: some Scene {
        WindowGroup {
            NoteListView(viewModel: viewModel)
        }
    }
}

