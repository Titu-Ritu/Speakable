# Speakable 🎙️

An iPhone app that turns your voice into organized notes. Tap the mic, say what's on your mind, and tap stop. Claude turns it into a note with a summary, to-do list, and reminders, and adds the reminders to your calendar.

## VIDEO DEMONSTRATION

## Demo

[![Watch the demo](https://img.youtube.com/vi/FvZv4paVVfQ/maxresdefault.jpg)](https://www.youtube.com/watch?v=FvZv4paVVfQ)
## Features

- **One-tap voice notes**: record, stop, and the note is created automatically
- **AI organization**: Claude splits what you said into notes, to-dos, and reminders
- **Smart profile**: personal info you mention (name, birthday, school, email) goes to your profile instead of a note
- **To-do checklists**: check items off with a strikethrough
- **Reminders**: each reminder becomes a phone notification and a calendar event (works with Google Calendar)
- **Stats**: total notes, to-dos completed, reminders, and words spoken
- **Saves automatically**: notes and profile stay after closing the app

## Built With

- Swift and SwiftUI
- Apple Speech framework (speech-to-text)
- Claude API by Anthropic (note organization)
- EventKit (calendar) and UserNotifications (reminders)

## Requirements

- Xcode 27 or later
- An iPhone running iOS 27.2 or later (the microphone doesn't work reliably in the Simulator)
- A Claude API key from [console.anthropic.com](https://console.anthropic.com)

## Setup

1. Clone or download this repo and open `Speakable.xcodeproj` in Xcode.
2. Inside the `Speakable` folder, create a file named `Secrets.swift`:

   ```swift
   enum Secrets {
       static let claudeAPIKey = "YOUR_API_KEY_HERE"
   }
   ```

   This file is in `.gitignore`, so your key never gets uploaded.
3. Go to **Speakable target → Signing & Capabilities** and choose your Apple ID as the **Team**. Change the **Bundle Identifier** if Xcode asks.
4. Plug in your iPhone, select it at the top of Xcode, and press **▶**.
5. On the iPhone, allow **Microphone**, **Speech Recognition**, **Notifications**, and **Calendar** when asked.

> **Tip:** Use the app directly on the phone, not through screen mirroring. iOS blocks the mic while the phone is mirrored.

### Google Calendar (optional)

Reminders go to your iPhone's default calendar. To send them to Google Calendar:
1. **Settings → Apps → Calendar → Calendar Accounts → Add Account → Google**
2. **Settings → Apps → Calendar → Default Calendar** → choose your Google calendar

## How It Works

1. `SpeechRecognizer` records your voice to an audio file.
2. When you tap stop, Apple's speech recognition turns the recording into text.
3. `NotesStore` sends the text to Claude with instructions to reply in JSON.
4. The JSON is decoded into a note and profile updates, which are saved on the device.
5. `ReminderScheduler` creates a notification and calendar event for each reminder.

## Project Structure

| File | What it does |
|---|---|
| `MyApp.swift` | App entry point; creates the shared store |
| `ContentView.swift` | Tab bar (Notes, Create, Profile) |
| `Create.swift` | Record button screen |
| `NOTESView.swift` | Grid of notes and the note detail screen |
| `Account.swift` | Profile info and stats |
| `NotesStore.swift` | Data, Claude API calls, and saving |
| `SpeechRecognizer.swift` | Microphone recording and speech-to-text |
| `ReminderScheduler.swift` | Notifications and calendar events |

## Privacy

- Notes and profile data are stored only on your phone.
- Your recording is converted to text by Apple's speech recognition, and that text is sent to the Claude API to make the note.
- This project puts the API key inside the app, which is fine for personal testing. A public release would need a backend server to keep the key private.
