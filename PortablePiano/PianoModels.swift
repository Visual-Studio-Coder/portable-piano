import Foundation

struct PianoKey: Identifiable, Hashable {
    let id: Int
    let semitone: Int
    let keyboardLabel: String
    let keyCode: UInt16?
    let isBlack: Bool
    let positionAfterWhiteIndex: Int?
}

struct Instrument: Identifiable, Hashable {
    let name: String
    let midiProgram: UInt8
    let category: String
    let symbol: String

    var id: UInt8 { midiProgram }

    static let all: [Instrument] = [
        // Piano
        item("Grand Piano", 0, "Piano", "pianokeys"),
        item("Bright Piano", 1, "Piano", "pianokeys"),
        item("Electric Grand Piano", 2, "Piano", "bolt.horizontal.circle"),
        item("Honky-tonk Piano", 3, "Piano", "pianokeys"),
        item("Electric Piano 1", 4, "Piano", "bolt.horizontal.circle"),
        item("Electric Piano 2", 5, "Piano", "bolt.horizontal.circle"),
        item("Harpsichord", 6, "Piano", "music.note"),
        item("Clavinet", 7, "Piano", "music.note"),

        // Tuned percussion
        item("Celesta", 8, "Mallets", "bell"),
        item("Glockenspiel", 9, "Mallets", "bell"),
        item("Music Box", 10, "Mallets", "shippingbox"),
        item("Vibraphone", 11, "Mallets", "waveform"),
        item("Marimba", 12, "Mallets", "waveform"),
        item("Xylophone", 13, "Mallets", "waveform"),
        item("Tubular Bells", 14, "Mallets", "bell"),

        // Organs
        item("Drawbar Organ", 16, "Organ", "slider.horizontal.3"),
        item("Percussive Organ", 17, "Organ", "slider.horizontal.3"),
        item("Rock Organ", 18, "Organ", "slider.horizontal.3"),
        item("Church Organ", 19, "Organ", "building.columns"),
        item("Reed Organ", 20, "Organ", "slider.horizontal.3"),
        item("Accordion", 21, "Organ", "waveform"),
        item("Harmonica", 22, "Organ", "waveform"),

        // Guitar and bass
        item("Nylon Guitar", 24, "Guitar", "guitars"),
        item("Steel Guitar", 25, "Guitar", "guitars"),
        item("Jazz Guitar", 26, "Guitar", "guitars"),
        item("Clean Guitar", 27, "Guitar", "guitars"),
        item("Muted Guitar", 28, "Guitar", "guitars"),
        item("Overdrive Guitar", 29, "Guitar", "guitars"),
        item("Distortion Guitar", 30, "Guitar", "guitars"),
        item("Acoustic Bass", 32, "Bass", "waveform"),
        item("Finger Bass", 33, "Bass", "waveform"),
        item("Pick Bass", 34, "Bass", "waveform"),
        item("Fretless Bass", 35, "Bass", "waveform"),
        item("Slap Bass", 36, "Bass", "waveform"),

        // Strings
        item("Violin", 40, "Strings", "music.note"),
        item("Viola", 41, "Strings", "music.note"),
        item("Cello", 42, "Strings", "music.note"),
        item("Contrabass", 43, "Strings", "music.note"),
        item("Tremolo Strings", 44, "Strings", "waveform"),
        item("Pizzicato Strings", 45, "Strings", "waveform"),
        item("Orchestral Harp", 46, "Strings", "music.note"),
        item("String Ensemble", 48, "Strings", "person.3"),

        // Brass
        item("Trumpet", 56, "Brass", "music.note"),
        item("Trombone", 57, "Brass", "music.note"),
        item("Tuba", 58, "Brass", "music.note"),
        item("Muted Trumpet", 59, "Brass", "music.note"),
        item("French Horn", 60, "Brass", "music.note"),
        item("Brass Section", 61, "Brass", "person.3"),

        // Reeds
        item("Soprano Saxophone", 64, "Reeds", "waveform"),
        item("Alto Saxophone", 65, "Reeds", "waveform"),
        item("Tenor Saxophone", 66, "Reeds", "waveform"),
        item("Baritone Saxophone", 67, "Reeds", "waveform"),
        item("Oboe", 68, "Reeds", "music.note"),
        item("English Horn", 69, "Reeds", "music.note"),
        item("Bassoon", 70, "Reeds", "music.note"),
        item("Clarinet", 71, "Reeds", "music.note"),

        // Pipes and synths
        item("Piccolo", 72, "Pipes", "wind"),
        item("Flute", 73, "Pipes", "wind"),
        item("Recorder", 74, "Pipes", "wind"),
        item("Pan Flute", 75, "Pipes", "wind"),
        item("Blown Bottle", 76, "Pipes", "wind"),
        item("Shakuhachi", 77, "Pipes", "wind"),
        item("Lead Square", 80, "Synth", "sparkles"),
        item("Lead Sawtooth", 81, "Synth", "sparkles"),
        item("Lead Calliope", 82, "Synth", "sparkles"),
        item("Lead Chiff", 83, "Synth", "sparkles"),
        item("Lead Charang", 84, "Synth", "sparkles"),
        item("Pad New Age", 88, "Synth", "sparkles"),
        item("Pad Warm", 89, "Synth", "sparkles"),
        item("Pad Choir", 91, "Synth", "sparkles")
    ]

    static let grandPiano = all[0]

    private static func item(
        _ name: String,
        _ midiProgram: UInt8,
        _ category: String,
        _ symbol: String
    ) -> Instrument {
        Instrument(name: name, midiProgram: midiProgram, category: category, symbol: symbol)
    }
}
