//
//  Create.swift
//  MyApp
//
//  Created by Felix Cornejo on 12/5/26.
//

import SwiftUI
import Playgrounds

struct CreateView: View {
    @Environment(NotesStore.self) private var store
    
    @State private var transcript = ""
    @State private var savedMessage = ""
    
    
    var body: some View {
        NavigationStack{
            VStack(alignment: .leading, spacing: 15){
                Text("Tap the box, then tap 🎤 on the keyboard to start talking." )
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextEditor(text: $transcript)
                    .frame(height:200)
                    .border(.gray.opacity(0.4))
                Button(store.isLoading ? "Thinking..." : "Make Notes"){
                    Task{
                        await store.createNote(from: transcript)
                        if store.errorText.isEmpty{
                            transcript = ""
                            savedMessage = "Saved! Check the Notes Tab."
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(transcript.isEmpty || store.isLoading)
                if !store.errorText.isEmpty{
                    Text(store.errorText).foregroundStyle(.red)
                }
                if !savedMessage.isEmpty {
                    Text(savedMessage)
                        .foregroundStyle(.green)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("New Note")
        }
    }
}

#Preview {
    CreateView()
        .environment(NotesStore())
}

#Playground {
}
