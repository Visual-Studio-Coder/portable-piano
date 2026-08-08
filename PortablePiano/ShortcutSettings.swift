import AppKit
import Carbon.HIToolbox
import Combine

enum ShortcutCommand: String, CaseIterable, Codable, Identifiable {
    case showPiano
    case findInstrument
    case octaveDown
    case octaveUp
    case hidePiano

    var id: String { rawValue }

    var title: String {
        switch self {
        case .showPiano: "Show or hide piano"
        case .findInstrument: "Find an instrument"
        case .octaveDown: "Lower octave"
        case .octaveUp: "Raise octave"
        case .hidePiano: "Hide piano"
        }
    }

    var systemImage: String {
        switch self {
        case .showPiano: "pianokeys"
        case .findInstrument: "magnifyingglass"
        case .octaveDown: "arrow.left"
        case .octaveUp: "arrow.right"
        case .hidePiano: "escape"
        }
    }

    var isGlobal: Bool {
        self == .showPiano || self == .findInstrument
    }
}

struct KeyBinding: Codable, Equatable {
    let keyCode: UInt16
    let modifierRawValue: UInt
    let keyLabel: String

    var modifiers: NSEvent.ModifierFlags {
        NSEvent.ModifierFlags(rawValue: modifierRawValue)
    }

    var displayText: String {
        var text = ""
        if modifiers.contains(.control) { text += "⌃" }
        if modifiers.contains(.option) { text += "⌥" }
        if modifiers.contains(.shift) { text += "⇧" }
        if modifiers.contains(.command) { text += "⌘" }
        return text + keyLabel
    }

    var carbonModifiers: UInt32 {
        var value: UInt32 = 0
        if modifiers.contains(.control) { value |= UInt32(controlKey) }
        if modifiers.contains(.option) { value |= UInt32(optionKey) }
        if modifiers.contains(.shift) { value |= UInt32(shiftKey) }
        if modifiers.contains(.command) { value |= UInt32(cmdKey) }
        return value
    }

    var hasStrongModifier: Bool {
        !modifiers.intersection([.command, .option, .control]).isEmpty
    }

    func matches(_ event: NSEvent) -> Bool {
        keyCode == event.keyCode && modifiers == Self.normalized(event.modifierFlags)
    }

    init(event: NSEvent) {
        keyCode = event.keyCode
        let normalizedModifiers = Self.normalized(event.modifierFlags)
        modifierRawValue = normalizedModifiers.rawValue
        keyLabel = Self.label(for: event)
    }

    init(keyCode: UInt16, modifiers: NSEvent.ModifierFlags, label: String) {
        self.keyCode = keyCode
        modifierRawValue = Self.normalized(modifiers).rawValue
        keyLabel = label
    }

    static func normalized(_ flags: NSEvent.ModifierFlags) -> NSEvent.ModifierFlags {
        flags.intersection([.command, .option, .shift, .control])
    }

    private static func label(for event: NSEvent) -> String {
        let specialKeys: [UInt16: String] = [
            36: "↩", 48: "⇥", 49: "Space", 51: "⌫", 53: "Esc",
            115: "Home", 116: "Page Up", 117: "⌦", 119: "End", 121: "Page Down",
            123: "←", 124: "→", 125: "↓", 126: "↑",
            122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6",
            98: "F7", 100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12"
        ]
        if let specialKey = specialKeys[event.keyCode] { return specialKey }
        let characters = event.charactersIgnoringModifiers?.trimmingCharacters(in: .whitespacesAndNewlines)
        return characters?.uppercased().isEmpty == false ? characters!.uppercased() : "Key \(event.keyCode)"
    }
}

final class ShortcutSettings: ObservableObject {
    @Published private(set) var bindings: [ShortcutCommand: KeyBinding] {
        didSet { save() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.defaultsKey),
           let saved = try? JSONDecoder().decode([ShortcutCommand: KeyBinding].self, from: data) {
            bindings = Self.defaultBindings.merging(saved) { _, savedValue in savedValue }
        } else {
            bindings = Self.defaultBindings
        }
    }

    func binding(for command: ShortcutCommand) -> KeyBinding {
        bindings[command] ?? Self.defaultBindings[command]!
    }

    func set(_ binding: KeyBinding, for command: ShortcutCommand) {
        bindings[command] = binding
    }

    func reset() {
        bindings = Self.defaultBindings
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(bindings) else { return }
        UserDefaults.standard.set(data, forKey: Self.defaultsKey)
    }

    private static let defaultsKey = "keyboardShortcuts.v1"
    private static let defaultBindings: [ShortcutCommand: KeyBinding] = [
        .showPiano: KeyBinding(keyCode: 35, modifiers: [.command, .shift], label: "P"),
        .findInstrument: KeyBinding(keyCode: 34, modifiers: [.command, .shift], label: "I"),
        .octaveDown: KeyBinding(keyCode: 123, modifiers: [], label: "←"),
        .octaveUp: KeyBinding(keyCode: 124, modifiers: [], label: "→"),
        .hidePiano: KeyBinding(keyCode: 53, modifiers: [], label: "Esc")
    ]
}
