//
//  NOTESView.swift
//  MyApp
//
//  Created by Felix Cornejo on 12/5/26.
//
import SwiftUI
import Playgrounds

struct NoteView: View {
    @Environment(NotesStore.self) private var store
    
    let columns: [GridItem]=[GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible()),]
    
    var body: some View {
        NavigationStack{
            ScrollView{
                if store.notes.isEmpty{
                    Text("No notes yet. Make one in the Create tab.")
                        .foregroundStyle(.secondary)
                        .padding(.top, 100)
                }
                
                LazyVGrid(columns: columns, spacing: 16){
                    ForEach(store.notes){ note in
                        NavigationLink{
                            NoteDetailView(note: note)
                        } label: {
                            NoteCard(note: note)
                        }
                        .buttonStyle(.plain)
                        .contextMenu{
                            Button(role: .destructive) {
                                store.delete(note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Notes")
        }
    }
}

struct NoteCard: View {
    let note: SavedNote
    
    var body: some View{
        VStack(alignment: .leading, spacing: 8){
            Text(note.result.title)
                .font(.headline)
                .fontWeight(.bold)
                .lineLimit(2)
            Text(note.result.summary)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineLimit(4)
            Spacer()
            Text(note.date, style: .date)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 15))
    }
}

struct NoteDetailView: View{
    let note: SavedNote
    @Environment(NotesStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var showingConfirm = false
    
    var donetodos: Set<Int> {
        store.notes.first(where: { $0.id == note.id})?.donetodos ?? []
    }
    
    var body: some View{
        ScrollView{
            VStack(alignment: .leading, spacing: 12){
                Text(note.result.summary)
                NoteSection(heading: "Notes", items: note.result.notes)
                if !note.result.todos.isEmpty{
                    VStack(alignment: .leading, spacing: 8){
                        Text("To-Do List")
                            .font(.headline)
                        
                        ForEach(note.result.todos.indices, id: \.self) { i in
                            let isDone = donetodos.contains(i)
                            Button {
                                store.toggleTodo( i, in: note)
                            }label: {
                                HStack(alignment: .top){
                                    Image(systemName: isDone ? "checkmark.square.fill" : "square")
                                        .foregroundStyle(isDone ? .green : .secondary)
                                    Text(note.result.todos[i])
                                        .strikethrough(isDone)
                                        .foregroundStyle(isDone ? .secondary : .primary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                NoteSection(heading: "Reminders", items: note.result.reminders.map{ r in
                    r.when.isEmpty ? r.title: "\(r.title) (\(r.when))"
                })
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle(note.result.title)
        .toolbar {
            Button(role: .destructive){
                showingConfirm = true
            } label: {
                Image(systemName: "trash")
            }
        }
        .confirmationDialog("Delete This Note?", isPresented: $showingConfirm) {
            Button(role: .destructive){
                store.delete(note)
                dismiss()
            }
        }
    }
}

struct NoteSection: View {
    
    let heading: String
    let items: [String]
    
    var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 4){
                Text(heading)
                    .font(.headline)
                ForEach(items, id:\.self){ item in
                    Text("• \(item)")
                }
            }
        }
    }
}

#Preview {
    NoteView()
        .environment(NotesStore())
}

#Playground {
    
}
