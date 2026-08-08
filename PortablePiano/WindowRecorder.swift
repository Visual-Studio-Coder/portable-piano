import AVFoundation
import ScreenCaptureKit

final class WindowRecorder: NSObject, SCStreamDelegate, SCRecordingOutputDelegate {
    enum Event {
        case started
        case finished(URL)
        case failed(String)
    }

    private let eventHandler: (Event) -> Void
    private var stream: SCStream?
    private var recordingOutput: SCRecordingOutput?
    private var outputURL: URL?

    init(eventHandler: @escaping (Event) -> Void) {
        self.eventHandler = eventHandler
    }

    func start(windowID: CGWindowID, outputURL: URL) async throws {
        guard stream == nil else { return }

        let content = try await SCShareableContent.excludingDesktopWindows(
            false,
            onScreenWindowsOnly: true
        )
        guard let window = content.windows.first(where: { $0.windowID == windowID }) else {
            throw RecorderError.windowNotFound
        }

        let filter = SCContentFilter(desktopIndependentWindow: window)
        let configuration = SCStreamConfiguration()
        configuration.width = max(2, Int(filter.contentRect.width * CGFloat(filter.pointPixelScale)))
        configuration.height = max(2, Int(filter.contentRect.height * CGFloat(filter.pointPixelScale)))
        configuration.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        configuration.queueDepth = 5
        configuration.showsCursor = false
        configuration.capturesAudio = true
        configuration.excludesCurrentProcessAudio = false
        configuration.sampleRate = 48_000
        configuration.channelCount = 2

        let outputConfiguration = SCRecordingOutputConfiguration()
        outputConfiguration.outputURL = outputURL
        outputConfiguration.videoCodecType = .h264
        outputConfiguration.outputFileType = .mp4

        let recordingOutput = SCRecordingOutput(
            configuration: outputConfiguration,
            delegate: self
        )
        let stream = SCStream(filter: filter, configuration: configuration, delegate: self)

        try stream.addRecordingOutput(recordingOutput)
        self.outputURL = outputURL
        self.recordingOutput = recordingOutput
        self.stream = stream

        do {
            try await stream.startCapture()
        } catch {
            self.stream = nil
            self.recordingOutput = nil
            self.outputURL = nil
            throw error
        }
    }

    func stop() {
        guard let stream, let recordingOutput else { return }
        do {
            try stream.removeRecordingOutput(recordingOutput)
        } catch {
            eventHandler(.failed(error.localizedDescription))
        }

        Task {
            try? await stream.stopCapture()
            self.stream = nil
            self.recordingOutput = nil
        }
    }

    func recordingOutputDidStartRecording(_ recordingOutput: SCRecordingOutput) {
        eventHandler(.started)
    }

    func recordingOutput(_ recordingOutput: SCRecordingOutput, didFailWithError error: Error) {
        stream = nil
        self.recordingOutput = nil
        outputURL = nil
        eventHandler(.failed(error.localizedDescription))
    }

    func recordingOutputDidFinishRecording(_ recordingOutput: SCRecordingOutput) {
        let finishedURL = outputURL
        stream = nil
        self.recordingOutput = nil
        outputURL = nil
        if let finishedURL {
            eventHandler(.finished(finishedURL))
        }
    }

    func stream(_ stream: SCStream, didStopWithError error: Error) {
        self.stream = nil
        recordingOutput = nil
        outputURL = nil
        eventHandler(.failed(error.localizedDescription))
    }
}

private enum RecorderError: LocalizedError {
    case windowNotFound

    var errorDescription: String? {
        "Portable Piano could not find its window for recording. Keep the piano visible and try again."
    }
}
