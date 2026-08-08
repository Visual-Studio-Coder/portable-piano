import Combine
import Foundation

final class PianoLayoutSettings: ObservableObject {
    @Published private(set) var whiteKeyText: String
    @Published private(set) var blackKeyText: String

    init() {
        let savedWhiteKeys = UserDefaults.standard.string(forKey: Self.whiteDefaultsKey)
        let savedBlackKeys = UserDefaults.standard.string(forKey: Self.blackDefaultsKey)
        if savedWhiteKeys == "ASDFGHJK", savedBlackKeys == "WETYU" {
            whiteKeyText = Self.defaultWhiteKeys
            blackKeyText = Self.defaultBlackKeys
            save()
        } else {
            whiteKeyText = savedWhiteKeys ?? Self.defaultWhiteKeys
            blackKeyText = savedBlackKeys ?? Self.defaultBlackKeys
        }
    }

    var whiteKeys: [PianoKey] {
        effectiveWhiteCharacters.enumerated().map { index, character in
            let pitchClasses = [0, 2, 4, 5, 7, 9, 11]
            let semitone = (index / pitchClasses.count) * 12 + pitchClasses[index % pitchClasses.count]
            return PianoKey(
                id: semitone,
                semitone: semitone,
                keyboardLabel: String(character),
                keyCode: Self.keyCodes[character],
                isBlack: false,
                positionAfterWhiteIndex: nil
            )
        }
    }

    var blackKeys: [PianoKey] {
        let whites = whiteKeys
        let assignments = effectiveBlackCharacters
        var result: [PianoKey] = []
        var assignmentIndex = 0

        for index in whites.indices.dropLast() {
            guard whites[index + 1].semitone - whites[index].semitone == 2 else { continue }
            let character = assignmentIndex < assignments.count ? assignments[assignmentIndex] : nil
            let semitone = whites[index].semitone + 1
            result.append(
                PianoKey(
                    id: semitone,
                    semitone: semitone,
                    keyboardLabel: character.map(String.init) ?? "",
                    keyCode: character.flatMap { Self.keyCodes[$0] },
                    isBlack: true,
                    positionAfterWhiteIndex: index
                )
            )
            assignmentIndex += 1
        }
        return result
    }

    var keys: [PianoKey] { whiteKeys + blackKeys }

    func key(for keyCode: UInt16) -> PianoKey? {
        keys.first { $0.keyCode == keyCode }
    }

    func updateWhiteKeys(_ text: String) {
        let cleaned = Self.sanitize(text, excluding: [])
        whiteKeyText = cleaned
        let whiteCharacters = Set(cleaned)
        blackKeyText = Self.sanitize(blackKeyText, excluding: whiteCharacters)
        save()
    }

    func updateBlackKeys(_ text: String) {
        blackKeyText = Self.sanitize(text, excluding: Set(effectiveWhiteCharacters))
        save()
    }

    func reset() {
        whiteKeyText = Self.defaultWhiteKeys
        blackKeyText = Self.defaultBlackKeys
        save()
    }

    private var effectiveWhiteCharacters: [Character] {
        let characters = Array(whiteKeyText)
        return characters.isEmpty ? Array(Self.defaultWhiteKeys) : characters
    }

    private var effectiveBlackCharacters: [Character] {
        Array(blackKeyText)
    }

    private func save() {
        UserDefaults.standard.set(whiteKeyText, forKey: Self.whiteDefaultsKey)
        UserDefaults.standard.set(blackKeyText, forKey: Self.blackDefaultsKey)
    }

    private static func sanitize(_ text: String, excluding excluded: Set<Character>) -> String {
        var seen = excluded
        return String(
            text.uppercased().filter { character in
                guard keyCodes[character] != nil, !seen.contains(character) else { return false }
                seen.insert(character)
                return true
            }.prefix(12)
        )
    }

    private static let defaultWhiteKeys = "ASDFGHJKL;"
    private static let defaultBlackKeys = "WETYUOP"
    private static let whiteDefaultsKey = "pianoLayout.whiteKeys.v1"
    private static let blackDefaultsKey = "pianoLayout.blackKeys.v1"

    private static let keyCodes: [Character: UInt16] = [
        "A": 0, "S": 1, "D": 2, "F": 3, "H": 4, "G": 5,
        "Z": 6, "X": 7, "C": 8, "V": 9, "B": 11,
        "Q": 12, "W": 13, "E": 14, "R": 15, "Y": 16, "T": 17,
        "1": 18, "2": 19, "3": 20, "4": 21, "6": 22, "5": 23,
        "=": 24, "9": 25, "7": 26, "-": 27, "8": 28, "0": 29,
        "]": 30, "O": 31, "U": 32, "[": 33, "I": 34, "P": 35,
        "L": 37, "J": 38, "'": 39, "K": 40, ";": 41, "\\": 42,
        ",": 43, "/": 44, "N": 45, "M": 46, ".": 47, "`": 50
    ]
}
