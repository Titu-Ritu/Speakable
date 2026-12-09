import SwiftUI

struct CreateView: View {
    @Environment(NotesStore.self) private var store
    @State private var speech = SpeechRecognizer()

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                Button {
                    if speech.isRecording {
                        finishRecording()
                    } else {
                        store.statusText = ""
                        Task { await speech.start() }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill((speech.isRecording ? Color.red : Color.blue).opacity(0.2))
                            .frame(width: 160, height: 160)
                            .scaleEffect(speech.isRecording ? 1 + speech.level * 0.6 : 1)

                        Image(systemName: speech.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                            .font(.system(size: 120))
                            .foregroundStyle(speech.isRecording ? .red : .blue)
                            .scaleEffect(1 + speech.level * 0.15)
                    }
                    .animation(.easeOut(duration: 0.1), value: speech.level)
                }
                .disabled(store.isLoading || speech.isTranscribing)

                if speech.isTranscribing {
                    ProgressView("Listening back...")
                } else if store.isLoading {
                    ProgressView("Making your note...")
                } else {
                    Text(speech.isRecording ? "Listening... tap to stop" : "Tap to record")
                        .foregroundStyle(.secondary)
                    Text("Mic level: \(speech.level, specifier: "%.2f")")
                }

                if !store.statusText.isEmpty {
                    Text(store.statusText).foregroundStyle(.green)
                }
                if !speech.errorText.isEmpty {
                    Text(speech.errorText).foregroundStyle(.red)
                }
                if !store.errorText.isEmpty {
                    ScrollView {
                        Text(store.errorText).foregroundStyle(.red)
                    }
                    .frame(maxHeight: 200)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("New Note")
            .task {
                await store.requestReminderAccess()
            }
        }
    }

    func finishRecording() {
        Task {
            let text = await speech.stopAndTranscribe()
            if !text.isEmpty {
                await store.process(text)
            }
        }
    }
}

#Preview {
    CreateView()
        .environment(NotesStore())
}
