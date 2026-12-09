import SwiftUI
import Playgrounds

struct ContentView: View {
    @State private var selectedTab = 1
    
    var body: some View {
        TabView(selection: $selectedTab){
            NoteView()
                .tabItem{
                    Image(systemName: "list.clipboard")
                }
                .tag(0)
            CreateView()
                .tabItem{
                    Image(systemName: "plus.circle.fill")
                }
                .tag(1)
            AccountView()
                .tabItem{
                    Image(systemName: "person")
                }
                .tag(2)
        }
    }
}

#Preview {
    ContentView()
        .environment(NotesStore())
}

#Playground {
    
}
