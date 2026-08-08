import AppKit
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var octave = 4
    @Published var instrument = Instrument.grandPiano
    @Published private(set) var pressedKeyIDs: Set<Int> = []
    @Published private(set) var isRecording = false
    @Published private(set) var recordingDuration: TimeInterval = 0
    @Published var message: String?
    @Published var isInstrumentFinderPresented = false
    @Published var isSettingsPresented = false
    @Published var shortcutCaptureCommand: ShortcutCommand?

    let shortcutSettings = ShortcutSettings()
    let pianoLayout = PianoLayoutSettings()

    var panelWindowProvider: (() -> NSWindow?)?

    private let audio = PianoAudioEngine()
    private lazy var recorder = WindowRecorder { [weak self] event in
        Task { @MainActor in self?.handleRecordingEvent(event) }
    }
    private var activeNotes: [Int: UInt8] = [:]
    private var durationTimer: Timer?

    var octaveLabel: String { "C\(octave) to E\(octave + 1)" }

    func press(_ key: PianoKey) {
        guard !pressedKeyIDs.contains(key.id) else { return }
        let noteValue = 12 * (octave + 1) + key.semitone
        guard let note = UInt8(exactly: noteValue) else { return }
        pressedKeyIDs.insert(key.id)
        activeNotes[key.id] = note
        audio.play(note: note)
    }

    func release(_ key: PianoKey) {
        guard let note = activeNotes.removeValue(forKey: key.id) else { return }
        pressedKeyIDs.remove(key.id)
        audio.stop(note: note)
    }

    func stopAllNotes() {
        activeNotes.removeAll()
        pressedKeyIDs.removeAll()
        audio.stopAll()
    }

    func changeOctave(by amount: Int) {
        stopAllNotes()
        octave = min(7, max(1, octave + amount))
    }

    func selectInstrument(_ newInstrument: Instrument) {
        stopAllNotes()
        instrument = newInstrument
        audio.load(newInstrument)
        isInstrumentFinderPresented = false
    }

    func openInstrumentFinder() {
        stopAllNotes()
        isSettingsPresented = false
        shortcutCaptureCommand = nil
        isInstrumentFinderPresented = true
    }

    func openSettings() {
        stopAllNotes()
        isInstrumentFinderPresented = false
        isSettingsPresented = true
    }

    func closeOverlays() {
        shortcutCaptureCommand = nil
        isInstrumentFinderPresented = false
        isSettingsPresented = false
    }

    func beginShortcutCapture(_ command: ShortcutCommand) {
        shortcutCaptureCommand = command
    }

    func handleKeyEvent(_ event: NSEvent) -> Bool {
        if let captureCommand = shortcutCaptureCommand, event.type == .keyDown {
            let binding = KeyBinding(event: event)
            if captureCommand.isGlobal && !binding.hasStrongModifier {
                showMessage("Global shortcuts need Command, Option, or Control.")
                return true
            }
            if let duplicate = shortcutSettings.bindings.first(where: {
                $0.key != captureCommand && $0.value == binding
            }) {
                showMessage("That shortcut is already used for \(duplicate.key.title.lowercased()).")
                return true
            }
            shortcutSettings.set(binding, for: captureCommand)
            shortcutCaptureCommand = nil
            showMessage("Shortcut updated.")
            return true
        }

        if isInstrumentFinderPresented {
            guard event.type == .keyDown else { return false }
            if event.keyCode == 126 {
                NotificationCenter.default.post(name: .instrumentFinderMoveUp, object: nil)
                return true
            }
            if event.keyCode == 125 {
                NotificationCenter.default.post(name: .instrumentFinderMoveDown, object: nil)
                return true
            }
            if event.keyCode == 36 || event.keyCode == 76 {
                NotificationCenter.default.post(name: .instrumentFinderSelect, object: nil)
                return true
            }
            if shortcutSettings.binding(for: .findInstrument).matches(event) {
                isInstrumentFinderPresented = false
                return true
            }
            if shortcutSettings.binding(for: .hidePiano).matches(event) {
                isInstrumentFinderPresented = false
                return true
            }
            return false
        }

        if isSettingsPresented {
            guard event.type == .keyDown else { return false }
            if shortcutSettings.binding(for: .hidePiano).matches(event) {
                closeOverlays()
                return true
            }
            return false
        }

        guard event.type == .keyDown || event.type == .keyUp else { return false }
        if event.type == .keyDown,
           shortcutSettings.binding(for: .findInstrument).matches(event) {
            openInstrumentFinder()
            return true
        }
        if event.type == .keyDown,
           shortcutSettings.binding(for: .hidePiano).matches(event) {
            panelWindowProvider?()?.orderOut(nil)
            return true
        }
        if event.type == .keyDown,
           shortcutSettings.binding(for: .octaveDown).matches(event) {
            changeOctave(by: -1)
            return true
        }
        if event.type == .keyDown,
           shortcutSettings.binding(for: .octaveUp).matches(event) {
            changeOctave(by: 1)
            return true
        }
        guard KeyBinding.normalized(event.modifierFlags).isEmpty else { return false }
        guard let key = pianoLayout.key(for: event.keyCode) else { return false }
        if event.type == .keyDown {
            press(key)
        } else if event.type == .keyUp {
            release(key)
        }
        return true
    }

    func toggleRecording() {
        if isRecording {
            recorder.stop()
            return
        }
        guard let window = panelWindowProvider?() else {
            showMessage("The piano window is not available.")
            return
        }

        let savePanel = NSSavePanel()
        savePanel.title = "Save Piano Recording"
        savePanel.nameFieldStringValue = "Portable Piano \(Self.fileDateFormatter.string(from: Date())).mp4"
        savePanel.allowedContentTypes = [.mpeg4Movie]
        savePanel.canCreateDirectories = true
        savePanel.begin { [weak self, weak window] response in
            guard response == .OK, let url = savePanel.url, let window else { return }
            Task { @MainActor in
                do {
                    try await self?.recorder.start(windowID: CGWindowID(window.windowNumber), outputURL: url)
                } catch {
                    self?.showMessage(error.localizedDescription)
                }
            }
        }
    }

    func stopRecordingIfNeeded() {
        guard isRecording else { return }
        recorder.stop()
    }

    private func handleRecordingEvent(_ event: WindowRecorder.Event) {
        switch event {
        case .started:
            isRecording = true
            recordingDuration = 0
            durationTimer?.invalidate()
            durationTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
                Task { @MainActor in self?.recordingDuration += 0.2 }
            }
        case .finished(let url):
            isRecording = false
            durationTimer?.invalidate()
            durationTimer = nil
            recordingDuration = 0
            showMessage("Saved \(url.lastPathComponent)")
        case .failed(let text):
            isRecording = false
            durationTimer?.invalidate()
            durationTimer = nil
            showMessage(text)
        }
    }

    private func showMessage(_ text: String) {
        message = text
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(4))
            if self?.message == text { self?.message = nil }
        }
    }

    private static let fileDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH.mm.ss"
        return formatter
    }()
}
