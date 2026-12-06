import SwiftUI

@main struct MyApp: App {
    @State private var store = NotesStore()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(store)
        }
    }
}
