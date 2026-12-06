import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        TabView{
            NoteView()
                .tabItem{
                    Image(systemName: "list.clipboard")
                }
            CreateView()
                .tabItem{
                    Image(systemName: "plus.circle.fill")
                }
            Account()
                .tabItem{
                    Image(systemName: "person")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(NotesStore())
}

#Playground {
    
}
