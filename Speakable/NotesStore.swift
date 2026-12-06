//
//  NotesStore.swift
//  MyApp
//
//  Created by Felix Cornejo on 12/5/26.
//
import SwiftUI


struct NoteResult: Codable {
    let title: String
    let summary: String
    let notes: [String]
    let todos: [String]
    let reminders: [ReminderItem]
}

struct ReminderItem: Codable{
    let title: String
    let when: String
}

struct SavedNote: Identifiable, Codable{
    var id = UUID()
    let transcript: String
    let result: NoteResult
    let date: Date
    var donetodos: Set<Int>=[]
}

struct ClaudeResponse: Codable{
    struct Block: Codable{
        let type: String
        let text: String?
    }
    let content: [Block]
}

func askClaude(_ prompt: String) async throws -> String{
    let apiKey = Secrets.ClaudeApiKey
    
    var request = URLRequest(url: URL(string: "https:/api.anthropic.com/v1/messages")!)
    request.httpMethod = "POST"
    request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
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
    
    let (data, _) = try await URLSession.shared.data(for: request)
    let decoded = try JSONDecoder().decode(ClaudeResponse.self, from: data)
    return decoded.content.first?.text ?? ""
}

@Observable
class NotesStore{
    var notes: [SavedNote]=[]
    var isLoading = false
    var errorText = ""
    
    func toggleTodo(_ index: Int, in note: SavedNote){
        guard let i = notes.firstIndex(where: { $0.id == note.id}) else {return}
        if notes[i].donetodos.contains(index){
            notes[i].donetodos.remove(index)
        }else{
            notes[i].donetodos.insert(index)
        }
    }
    
    func delete(_ note: SavedNote){
        notes.removeAll {
            $0.id==note.id
        }
    }
    
    func createNote(from transcript:String) async{
        isLoading = true
        errorText = ""
        let prompt = """
        Here is something I said out loud. It's a voice transcript, so it may have mistakes: \(transcript) Turn it into organized notes. Reply with ONLY JSON in exactly this shape, no other text: {"title": "short title", "summary": "1-2 sentences", "notes": ["..."], "todos": ["..."], "reminders": [{"title": "...", "when": "the time/date I said, or empty string"}]} Use an empty list for any section with nothing in it.
"""
        do {
            let reply = try await askClaude(prompt)
            let result = try parseResult(text: reply)
            notes.insert(SavedNote(transcript : transcript, result: result, date: Date()), at:0)
        }catch{
            errorText = "Something went wrong: \(error.localizedDescription)"
        }
        isLoading = false
    }
}

func parseResult( text: String) throws -> NoteResult{
    let cleaned = text
        .replacingOccurrences(of: "```json", with: "")
        .replacingOccurrences(of: "```", with: "")
        .trimmingCharacters(in: .whitespacesAndNewlines)
    return try JSONDecoder().decode(NoteResult.self, from: Data(cleaned.utf8))
}
