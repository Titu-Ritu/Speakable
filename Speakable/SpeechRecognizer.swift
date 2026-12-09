//
//  SpeechRecognizer.swift
//  Speakable
//
//  Records your voice to a file, then turns that file into text when you stop.
//

import SwiftUI
import Speech
import AVFoundation

@MainActor
@Observable
class SpeechRecognizer {
    var transcript = ""
    var isRecording = false
    var isTranscribing = false
    var errorText = ""
    var level = 0.0   // 0 = silent, 1 = loud

    private var recorder: AVAudioRecorder?
    private var meterTimer: Timer?
    private let fileURL = FileManager.default.temporaryDirectory.appendingPathComponent("recording.m4a")

    // MARK: - Start recording

    func start() async {
        errorText = ""
        transcript = ""

        let speechOK = await Self.askSpeechPermission()
        let micOK = await AVAudioApplication.requestRecordPermission()
        guard speechOK && micOK else {
            errorText = "Please allow Microphone and Speech Recognition in Settings."
            return
        }

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)

            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let recorder = try AVAudioRecorder(url: fileURL, settings: settings)
            recorder.isMeteringEnabled = true

            guard recorder.record() else {
                errorText = "Couldn't start the microphone."
                return
            }
            self.recorder = recorder
            isRecording = true

            // Check the volume 20 times a second (for the pulsing glow)
            meterTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.updateLevel()
                }
            }
        } catch {
            errorText = "Couldn't start recording: \(error.localizedDescription)"
        }
    }

    private func updateLevel() {
        guard let recorder, recorder.isRecording else { return }
        recorder.updateMeters()
        let decibels = recorder.averagePower(forChannel: 0)   // -160 = silent, 0 = very loud
        level = max(0, min(1, Double(decibels + 50) / 50))     // turn -50...0 into 0...1
    }

    // MARK: - Stop recording and turn it into text

    func stopAndTranscribe() async -> String {
        recorder?.stop()
        recorder = nil
        meterTimer?.invalidate()
        meterTimer = nil
        isRecording = false
        level = 0
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        isTranscribing = true
        let (text, problem) = await Self.transcribe(fileURL)
        isTranscribing = false

        // How long the recording was, to help find problems
        let seconds = (try? AVAudioPlayer(contentsOf: fileURL).duration) ?? 0

        transcript = text
        if text.isEmpty {
            errorText = "No words found. Recording length: \(String(format: "%.1f", seconds))s. \(problem)"
        }
        return text
    }

    // MARK: - Helpers (these run off the main thread)

    nonisolated private static func askSpeechPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    nonisolated private static func transcribe(_ url: URL) async -> (String, String) {
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US")) else {
            return ("", "Speech recognizer couldn't be created.")
        }
        guard recognizer.isAvailable else {
            return ("", "Speech recognition isn't available right now (check internet).")
        }
        let request = SFSpeechURLRecognitionRequest(url: url)
        request.shouldReportPartialResults = false   // only give us the final text

        return await withCheckedContinuation { continuation in
            recognizer.recognitionTask(with: request) { [recognizer] result, error in
                _ = recognizer   // keeps the recognizer alive until it's done
                if let result, result.isFinal {
                    continuation.resume(returning: (result.bestTranscription.formattedString, ""))
                } else if let error {
                    continuation.resume(returning: ("", "Speech error: \(error.localizedDescription)"))
                }
            }
        }
    }
}
