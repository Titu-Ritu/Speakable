import SwiftUI

struct AccountView: View {
    @Environment(NotesStore.self) private var store

    // MARK: - Stats

    var notesThisWeek: Int {
        let weekAgo = Date().addingTimeInterval(-7 * 24 * 60 * 60)
        var count = 0
        for note in store.notes {
            if note.date > weekAgo { count += 1 }
        }
        return count
    }

    var totalTodos: Int {
        var count = 0
        for note in store.notes { count += note.result.todos.count }
        return count
    }

    var completedTodos: Int {
        var count = 0
        for note in store.notes { count += note.doneTodos.count }
        return count
    }

    var completionRate: Double {
        if totalTodos == 0 { return 0 }
        return Double(completedTodos) / Double(totalTodos)
    }

    var totalReminders: Int {
        var count = 0
        for note in store.notes { count += note.result.reminders.count }
        return count
    }

    var wordsSpoken: Int {
        var count = 0
        for note in store.notes { count += note.transcript.split(separator: " ").count }
        return count
    }

    // MARK: - Screen

    var body: some View {
        NavigationStack {
            List {
                Section("Profile") {
                    ProfileRow(title: "Name", value: store.profile.name, icon: "person")
                    ProfileRow(title: "Birthday", value: store.profile.birthday, icon: "gift")
                    ProfileRow(title: "School", value: store.profile.school, icon: "graduationcap")
                    ProfileRow(title: "Email", value: store.profile.email, icon: "envelope")
                    ProfileRow(title: "Member since",
                               value: store.profile.createdAt.formatted(date: .abbreviated, time: .omitted),
                               icon: "calendar.badge.clock")
                }

                Section("Notes") {
                    StatRow(title: "Total notes", value: "\(store.notes.count)", icon: "note.text")
                    StatRow(title: "This week", value: "\(notesThisWeek)", icon: "calendar")
                }

                Section("To-Dos") {
                    StatRow(title: "Total to-dos", value: "\(totalTodos)", icon: "list.bullet")
                    StatRow(title: "Completed", value: "\(completedTodos)", icon: "checkmark.square")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Completion: \(Int(completionRate * 100))%")
                            .font(.subheadline)
                        ProgressView(value: completionRate)
                            .tint(.green)
                    }
                    .padding(.vertical, 4)
                }

                Section("Other") {
                    StatRow(title: "Reminders made", value: "\(totalReminders)", icon: "bell")
                    StatRow(title: "Words spoken", value: "\(wordsSpoken)", icon: "waveform")
                }
            }
            .navigationTitle("Profile")
        }
    }
}

// Shows "Not set" in gray when empty
struct ProfileRow: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text(value.isEmpty ? "Not set" : value)
                .foregroundStyle(value.isEmpty ? .tertiary : .secondary)
        }
    }
}

struct StatRow: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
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
    AccountView()
        .environment(NotesStore())
}
