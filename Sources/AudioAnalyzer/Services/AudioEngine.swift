import AVFoundation
import Accelerate
import Combine
import ShazamKit

class AudioEngine: ObservableObject {
    @Published var currentBPM: Double = 0.0
    @Published var currentKey: String = "—"
    @Published var currentSPL: Double = 0.0
    @Published var isRunning: Bool = false

    // Visualization data
    @Published var waveformData: [Float] = []
    @Published var chromagramData: [Double] = Array(repeating: 0, count: 12)
    @Published var spectrumData: [Float] = []
    @Published var beatPulse: Bool = false

    // Shazam integration
    @Published var recognizedSong: SHMatchedMediaItem?
    @Published var isShazamEnabled: Bool = false
    @Published var shazamError: String?

    private var audioEngine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    private let sampleRate: Double = 44100.0

    // Settings
    private let settings = AudioSettings.shared
    private var settingsCancellable: AnyCancellable?

    // Analysis components
    private var bpmDetector: BPMDetector?
    private var keyDetector: KeyDetector?
    private var splMeter: SPLMeter?

    // Shazam session
    private var shazamSession: SHSession?

    // Visualization helpers
    private var waveformBuffer: [Float] = []
    private var lastBeatTime: Date = Date()

    init() {
        setupAudioEngine()
        setupAnalysisComponents()
        setupShazam()
        observeSettings()
    }

    private func setupAnalysisComponents() {
        bpmDetector = BPMDetector(
            sampleRate: sampleRate,
            updateInterval: settings.bpmUpdateInterval,
            minBPM: settings.minBPM,
            maxBPM: settings.maxBPM,
            bufferDuration: settings.bufferDuration
        )
        keyDetector = KeyDetector(
            sampleRate: sampleRate,
            updateInterval: settings.keyUpdateInterval,
            bufferDuration: settings.bufferDuration,
            fftSize: settings.fftSize
        )
        splMeter = SPLMeter(
            calibrationOffset: settings.splCalibrationOffset,
            useAWeighting: settings.useAWeighting
        )
    }

    private func observeSettings() {
        settingsCancellable = settings.objectWillChange.sink { [weak self] _ in
            // Recreate components when settings change
            self?.setupAnalysisComponents()
        }
    }

    private func setupShazam() {
        shazamSession = SHSession()
        shazamSession?.delegate = self
    }

    func toggleShazam() {
        isShazamEnabled.toggle()
        if !isShazamEnabled {
            recognizedSong = nil
            shazamError = nil
        }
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

        let bufferSize = AVAudioFrameCount(settings.bufferSize)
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

        // Reset audio session
        try? AVAudioSession.sharedInstance().setActive(false)
    }

    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }

        let frameLength = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: channelData[0], count: frameLength))

        // Update waveform visualization data
        updateWaveformData(samples)

        // Update spectrum data for SPL visualization
        updateSpectrumData(samples)

        // Process Shazam if enabled
        if isShazamEnabled {
            shazamSession?.matchStreamingBuffer(buffer, at: nil)
        }

        // Process SPL in real-time
        DispatchQueue.main.async { [weak self] in
            self?.currentSPL = self?.splMeter?.calculateSPL(samples: samples) ?? 0.0
        }

        // Process BPM (less frequently)
        bpmDetector?.processSamples(samples) { [weak self] bpm in
            DispatchQueue.main.async {
                self?.currentBPM = bpm
                self?.updateBeatPulse(bpm: bpm)
            }
        }

        // Process Key Detection (less frequently) and get chromagram
        keyDetector?.processSamples(samples) { [weak self] key in
            DispatchQueue.main.async {
                self?.currentKey = key
            }
        }

        // Get chromagram data for visualization
        if let chromagram = keyDetector?.getChromagram() {
            DispatchQueue.main.async { [weak self] in
                self?.chromagramData = chromagram
            }
        }
    }

    private func updateWaveformData(_ samples: [Float]) {
        let points = settings.waveformPoints
        let stride = max(1, samples.count / points)
        var downsampled: [Float] = []

        for i in stride(from: 0, to: samples.count, by: stride) {
            if i < samples.count {
                downsampled.append(samples[i])
            }
        }

        // Pad or trim to exact points
        while downsampled.count < points {
            downsampled.append(0)
        }
        if downsampled.count > points {
            downsampled = Array(downsampled.prefix(points))
        }

        DispatchQueue.main.async { [weak self] in
            self?.waveformData = downsampled
        }
    }

    private func updateSpectrumData(_ samples: [Float]) {
        // Perform FFT for frequency spectrum
        let fftSize = min(samples.count, 2048)
        var realInput = Array(samples.prefix(fftSize))
        var imaginaryInput = [Float](repeating: 0, count: fftSize)

        var splitComplex = DSPSplitComplex(
            realp: &realInput,
            imagp: &imaginaryInput
        )

        let log2n = vDSP_Length(log2(Double(fftSize)))
        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else { return }

        vDSP_fft_zip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))

        var magnitudes = [Float](repeating: 0, count: fftSize/2)
        vDSP_zvabs(&splitComplex, 1, &magnitudes, 1, vDSP_Length(fftSize/2))

        vDSP_destroy_fftsetup(fftSetup)

        // Downsample to configured frequency bands
        let bandCount = settings.spectrumBands
        let stride = max(1, magnitudes.count / bandCount)
        var bands: [Float] = []

        for i in stride(from: 0, to: min(magnitudes.count, bandCount * stride), by: stride) {
            if i < magnitudes.count {
                bands.append(magnitudes[i])
            }
        }

        // Pad to exact band count
        while bands.count < bandCount {
            bands.append(0)
        }
        if bands.count > bandCount {
            bands = Array(bands.prefix(bandCount))
        }

        DispatchQueue.main.async { [weak self] in
            self?.spectrumData = bands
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

            // Reset pulse after short duration
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.beatPulse = false
            }
        }
    }

    deinit {
        stop()
    }
}

// MARK: - SHSessionDelegate
extension AudioEngine: SHSessionDelegate {
    func session(_ session: SHSession, didFind match: SHMatch) {
        DispatchQueue.main.async { [weak self] in
            if let mediaItem = match.mediaItems.first {
                self?.recognizedSong = mediaItem
                self?.shazamError = nil
                print("🎵 Song recognized: \(mediaItem.title ?? "Unknown") by \(mediaItem.artist ?? "Unknown")")
            }
        }
    }

    func session(_ session: SHSession, didNotFindMatchFor signature: SHSignature, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            if let error = error {
                self?.shazamError = error.localizedDescription
                print("❌ Shazam error: \(error.localizedDescription)")
            }
        }
    }
}
