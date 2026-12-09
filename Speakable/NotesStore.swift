import SwiftUI

// MARK: - What Claude sends back

struct NoteResult: Codable {
    let title: String
    let summary: String
    let notes: [String]
    let todos: [String]
    let reminders: [ReminderItem]
}

struct ReminderItem: Codable {
    let title: String
    let when: String   // how the user said it, e.g. "Monday at 9am"
    let date: String   // exact time, e.g. "2026-12-08T09:00:00", or ""
}

struct ProfileUpdate: Codable {
    let name: String
    let birthday: String
    let school: String
    let email: String
}

struct ClaudeResult: Codable {
    let profile: ProfileUpdate
    let note: NoteResult?   // nil if you only gave profile info
}

// MARK: - What the app saves

struct SavedNote: Identifiable, Codable {
    var id = UUID()
    let transcript: String
    let result: NoteResult
    let date: Date
    var doneTodos: Set<Int> = []
}

struct Profile: Codable {
    var name = ""
    var birthday = ""
    var school = ""
    var email = ""
    var createdAt = Date()
}

// MARK: - Talking to Claude

struct ClaudeResponse: Codable {
    struct Block: Codable {
        let type: String
        let text: String?
    }
    let content: [Block]
}

func askClaude(_ prompt: String) async throws -> String {
    var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
    request.httpMethod = "POST"
    request.setValue(Secrets.ClaudeApiKey, forHTTPHeaderField: "x-api-key")
    request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
    request.setValue("application/json", forHTTPHeaderField: "content-type")

    let body: [String: Any] = [
        "model": "claude-sonnet-5-5",
        "max_tokens": 2048,
        "messages": [
            ["role": "user", "content": prompt]
        ]
    ]
    request.httpBody = try JSONSerialization.data(withJSONObject: body)

    let (data, response) = try await URLSession.shared.data(for: request)
    if let http = response as? HTTPURLResponse, http.statusCode != 200 {
        let message = String(data: data, encoding: .utf8) ?? "Unknown error"
        throw NSError(domain: "Claude", code: http.statusCode,
                      userInfo: [NSLocalizedDescriptionKey: message])
    }
    let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
    return decoded.content.first?.text ?? ""
}

// MARK: - The shared store

@Observable
class NotesStore {
    var notes: [SavedNote] = []
    var profile = Profile()
    var isLoading = false
    var errorText = ""
    var statusText = ""

    private let scheduler = ReminderScheduler()

    init() {
        load()
    }

    // Called when the user stops recording
    func process(_ transcript: String) async {
        let text = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.isEmpty {
            statusText = "Didn't catch anything. Try again."
            return
        }

        isLoading = true
        errorText = ""
        statusText = ""
        var reply = ""

        do {
            reply = try await askClaude(makePrompt(text))
            let result = try parseResult(reply)

            updateProfile(with: result.profile)

            if let note = result.note {
                notes.insert(SavedNote(transcript: text, result: note, date: Date()), at: 0)
                for reminder in note.reminders {
                    await scheduler.schedule(reminder)
                }
                statusText = "Note saved! Check the Notes tab."
            } else {
                statusText = "Profile updated!"
            }
            save()
        } catch {
            errorText = "Something went wrong:\n\(error)\n\n\(reply)"
        }
        isLoading = false
    }

    func makePrompt(_ transcript: String) -> String {
        let now = Date()
        let readable = now.formatted(date: .complete, time: .shortened)
        let exact = ReminderScheduler.format(now)

        return """
        Right now it is \(readable) (\(exact)) in the user's local time.

        Here is something the user said out loud. It's a voice transcript, so it may have mistakes:

        \(transcript)

        Split it into two parts:
        1. PROFILE: facts about the user themself: their name, birthday, school, or email. These go ONLY in "profile", never in the note.
        2. NOTE: everything else: notes, to-dos, and reminders.

        Reply with ONLY JSON, no other text, in exactly this shape:
        {"profile": {"name": "", "birthday": "", "school": "", "email": ""}, "note": {"title": "short title", "summary": "1-2 sentences", "notes": ["..."], "todos": ["..."], "reminders": [{"title": "...", "when": "how the user said it", "date": "yyyy-MM-ddTHH:mm:ss"}]}}

        Rules:
        - Use "" for any profile field the user didn't mention.
        - If the user ONLY gave profile info, set "note" to null.
        - For each reminder, work out the exact date and time from the current time above. If they gave a day but no time, use 09:00:00. If they gave no day or time, use "" for date.
        - Use [] for any empty list.
        """
    }

    func parseResult(_ text: String) throws -> ClaudeResult {
        let cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return try JSONDecoder().decode(ClaudeResult.self, from: Data(cleaned.utf8))
    }

    // Only fill in fields Claude actually found
    func updateProfile(with update: ProfileUpdate) {
        if !update.name.isEmpty { profile.name = update.name }
        if !update.birthday.isEmpty { profile.birthday = update.birthday }
        if !update.school.isEmpty { profile.school = update.school }
        if !update.email.isEmpty { profile.email = update.email }
    }

    func requestReminderAccess() async {
        await scheduler.requestAccess()
    }

    func delete(_ note: SavedNote) {
        notes.removeAll { $0.id == note.id }
        save()
    }

    func toggleTodo(_ index: Int, in note: SavedNote) {
        guard let i = notes.firstIndex(where: { $0.id == note.id }) else { return }
        if notes[i].doneTodos.contains(index) {
            notes[i].doneTodos.remove(index)
        } else {
            notes[i].doneTodos.insert(index)
        }
        save()
    }

    // MARK: - Saving (so nothing disappears when the app closes)

    func save() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: "notes")
        }
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: "profile")
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: "notes"),
           let saved = try? JSONDecoder().decode([SavedNote].self, from: data) {
            notes = saved
        }
        if let data = UserDefaults.standard.data(forKey: "profile"),
           let saved = try? JSONDecoder().decode(Profile.self, from: data) {
            profile = saved
        } else {
            save()   // first launch: locks in the account creation date
        }
    }
}
