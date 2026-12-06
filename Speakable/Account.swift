//
//  Account.swift
//  MyApp
//
//  Created by Felix Cornejo on 12/6/26.
//

import SwiftUI
import Playgrounds

struct Account: View {
    @Environment(NotesStore.self) private var store
    
    var totalNotes: Int{
        store.notes.count
    }
    
    var notesThisWeek: Int {
        let weekAgo = Date().addingTimeInterval(-7*24*60*60)
        var count = 0
        for note in store.notes {
            if note.date > weekAgo{
                count += 1
            }
        }
        return count
    }
    
    var totalTodos: Int {
        var count = 0
        for note in store.notes {
            count += note.result.todos.count
        }
        return count
    }
    
    var completedTodos: Int{
        var count = 0
        for note in store.notes {
            count += note.donetodos.count
        }
        return count
    }
    
    var completionRate: Double {
        if totalTodos == 0 { return 0 }
        return Double(completedTodos) / Double(totalTodos)
    }
    
    var totalReminders: Int {
        var count = 0
        for note in store.notes{
            count += note.result.reminders.count
        }
        return count
    }
    
    var wordsSpoken: Int {
        var count = 0
        for note in store.notes{
            count += note.transcript.split(separator: " ").count
        }
        return count
    }
    
    var body: some View {
        NavigationStack{
            List{
                Section("Notes") {
                    StatRow(title: "Total notes:", value: "\(totalNotes)", icon :"note.text")
                    StatRow(title: "This Week:", value: "\(notesThisWeek)", icon :"calander")
                }
                Section("To-Do's") {
                    StatRow(title: "Total To-dos:", value: "\(totalTodos)", icon :"list.bullet")
                    StatRow(title: "This Week:", value: "\(completedTodos)", icon :"checkmark.square")
                }
                Section("Reminders") {
                    StatRow(title: "Total reminders:", value: "\(totalReminders)", icon :"bell")
                    StatRow(title: "Words Spoken:", value: "\(wordsSpoken)", icon :"waveform")
                }
            }
            .navigationTitle("Stats")
        }
        }
    }

struct StatRow: View{
    let title: String
    let value: String
    let icon: String
    
    var body: some View{
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text(value)
                .bold()
                .foregroundStyle(.blue)
        }
    }
}
#Preview {
    Account()
        .environment(NotesStore())
}

#Playground {
    
}
