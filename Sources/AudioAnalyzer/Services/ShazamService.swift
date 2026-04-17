import Foundation
import ShazamKit
import AVFoundation

class ShazamService: NSObject, ObservableObject {
    @Published var recognizedSong: SHMatchedMediaItem?
    @Published var isListening: Bool = false
    @Published var matchError: String?

    private var session: SHSession?
    private let audioEngine = AVAudioEngine()

    override init() {
        super.init()
        session = SHSession()
        session?.delegate = self
    }

    func startListening() {
        guard !isListening else { return }

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [])
            try audioSession.setActive(true)

            let inputNode = audioEngine.inputNode
            let recordingFormat = inputNode.outputFormat(forBus: 0)

            inputNode.installTap(onBus: 0, bufferSize: 2048, format: recordingFormat) { [weak self] buffer, _ in
                self?.session?.matchStreamingBuffer(buffer, at: nil)
            }

            audioEngine.prepare()
            try audioEngine.start()

            isListening = true
            matchError = nil
        } catch {
            matchError = "Failed to start listening: \(error.localizedDescription)"
            print("ShazamKit error: \(error)")
        }
    }

    func stopListening() {
        guard isListening else { return }

        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()

        isListening = false
    }

    func reset() {
        recognizedSong = nil
        matchError = nil
    }
}

// MARK: - SHSessionDelegate
extension ShazamService: SHSessionDelegate {
    func session(_ session: SHSession, didFind match: SHMatch) {
        DispatchQueue.main.async { [weak self] in
            if let mediaItem = match.mediaItems.first {
                self?.recognizedSong = mediaItem
                print("Song recognized: \(mediaItem.title ?? "Unknown")")
            }
        }
    }

    func session(_ session: SHSession, didNotFindMatchFor signature: SHSignature, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            if let error = error {
                self?.matchError = "No match found: \(error.localizedDescription)"
            } else {
                self?.matchError = "No match found"
            }
            print("No match found: \(error?.localizedDescription ?? "Unknown error")")
        }
    }
}
