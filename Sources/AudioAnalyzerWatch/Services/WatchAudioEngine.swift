import AVFoundation
import Accelerate
import Combine
import WatchKit

class WatchAudioEngine: ObservableObject {
    @Published var currentBPM: Double = 0.0
    @Published var currentSPL: Double = 0.0
    @Published var currentKey: String = "—"
    @Published var isRunning: Bool = false
    @Published var beatPulse: Bool = false

    // Simplified visualization data for Watch
    @Published var waveformData: [Float] = Array(repeating: 0, count: 50)
    @Published var splLevel: Double = 0.0 // Normalized 0-1

    private var audioEngine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    private let sampleRate: Double = 44100.0

    // Settings
    private let settings = AudioSettings.shared

    // Analysis components
    private var bpmDetector: WatchBPMDetector?
    private var splMeter: WatchSPLMeter?
    private var keyDetector: WatchKeyDetector?

    private var lastBeatTime: Date = Date()

    init() {
        setupAudioEngine()
        setupAnalysisComponents()
    }

    private func setupAnalysisComponents() {
        // Use settings with Watch-optimized defaults
        let fftSize = settings.cpuPowerSaving ? 2048 : min(settings.fftSize, 4096)
        bpmDetector = WatchBPMDetector(sampleRate: sampleRate)
        splMeter = WatchSPLMeter()
        keyDetector = WatchKeyDetector(sampleRate: sampleRate)
    }

    func requestMicrophonePermission() {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            if granted {
                print("Microphone permission granted")
            } else {
                print("Microphone permission denied")
            }
        }
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        guard let engine = audioEngine else { return }

        inputNode = engine.inputNode
        let format = inputNode?.outputFormat(forBus: 0)

        let bufferSize = AVAudioFrameCount(min(settings.bufferSize, 2048))
        inputNode?.installTap(onBus: 0, bufferSize: bufferSize, format: format) { [weak self] buffer, time in
            self?.processAudioBuffer(buffer)
        }
    }

    func start() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [])
            try audioSession.setActive(true)

            try audioEngine?.start()
            isRunning = true
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    func stop() {
        audioEngine?.stop()
        inputNode?.removeTap(onBus: 0)
        isRunning = false

        try? AVAudioSession.sharedInstance().setActive(false)
    }

    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }

        let frameLength = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: channelData[0], count: frameLength))

        // Update waveform (simplified for Watch)
        updateWaveformData(samples)

        // Process SPL in real-time
        if let spl = splMeter?.calculateSPL(samples: samples) {
            DispatchQueue.main.async { [weak self] in
                self?.currentSPL = spl
                self?.splLevel = min(spl / 120.0, 1.0)
            }
        }

        // Process BPM (less frequently)
        bpmDetector?.processSamples(samples) { [weak self] bpm in
            DispatchQueue.main.async {
                self?.currentBPM = bpm
                self?.updateBeatPulse(bpm: bpm)
            }
        }

        // Process Key Detection (least frequently)
        keyDetector?.processSamples(samples) { [weak self] key in
            DispatchQueue.main.async {
                self?.currentKey = key
            }
        }
    }

    private func updateWaveformData(_ samples: [Float]) {
        let stride = max(1, samples.count / 50)
        var downsampled: [Float] = []

        for i in stride(from: 0, to: samples.count, by: stride) {
            if i < samples.count {
                downsampled.append(samples[i])
            }
        }

        while downsampled.count < 50 {
            downsampled.append(0)
        }
        if downsampled.count > 50 {
            downsampled = Array(downsampled.prefix(50))
        }

        DispatchQueue.main.async { [weak self] in
            self?.waveformData = downsampled
        }
    }

    private func updateBeatPulse(bpm: Double) {
        guard bpm > 0 else { return }

        let beatInterval = 60.0 / bpm
        let now = Date()
        let timeSinceLastBeat = now.timeIntervalSince(lastBeatTime)

        if timeSinceLastBeat >= beatInterval {
            beatPulse = true
            lastBeatTime = now

            // Haptic feedback on beat (if enabled)
            if settings.enableHapticFeedback {
                let hapticType: WKHapticType = settings.hapticIntensity > 0.7 ? .click : .notification
                WKInterfaceDevice.current().play(hapticType)
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.beatPulse = false
            }
        }
    }

    deinit {
        stop()
    }
}
