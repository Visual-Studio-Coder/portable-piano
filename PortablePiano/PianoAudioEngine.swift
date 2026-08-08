import AVFoundation
import AudioToolbox

final class PianoAudioEngine {
    private let engine = AVAudioEngine()
    private let sampler = AVAudioUnitSampler()
    private let soundBankURL = URL(fileURLWithPath: "/System/Library/Components/CoreAudio.component/Contents/Resources/gs_instruments.dls")

    init() {
        engine.attach(sampler)
        engine.connect(sampler, to: engine.mainMixerNode, format: nil)
        engine.mainMixerNode.outputVolume = 0.82
        load(.grandPiano)
        startEngine()
    }

    func load(_ instrument: Instrument) {
        do {
            try sampler.loadSoundBankInstrument(
                at: soundBankURL,
                program: instrument.midiProgram,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: UInt8(kAUSampler_DefaultBankLSB)
            )
        } catch {
            NSLog("Could not load instrument: \(error.localizedDescription)")
        }
    }

    func play(note: UInt8, velocity: UInt8 = 105) {
        startEngine()
        sampler.startNote(note, withVelocity: velocity, onChannel: 0)
    }

    func stop(note: UInt8) {
        sampler.stopNote(note, onChannel: 0)
    }

    func stopAll() {
        sampler.sendController(123, withValue: 0, onChannel: 0)
    }

    private func startEngine() {
        guard !engine.isRunning else { return }
        do {
            try engine.start()
        } catch {
            NSLog("Could not start audio: \(error.localizedDescription)")
        }
    }
}
