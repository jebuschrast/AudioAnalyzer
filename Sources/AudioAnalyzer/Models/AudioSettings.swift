import Foundation
import Combine

class AudioSettings: ObservableObject {
    static let shared = AudioSettings()

    private let defaults = UserDefaults.standard

    // FFT Settings
    @Published var fftSize: Int {
        didSet { defaults.set(fftSize, forKey: "fftSize") }
    }

    // Buffer Settings
    @Published var bufferSize: Int {
        didSet { defaults.set(bufferSize, forKey: "bufferSize") }
    }

    @Published var bufferDuration: Double {
        didSet { defaults.set(bufferDuration, forKey: "bufferDuration") }
    }

    // Update Frequencies
    @Published var bpmUpdateInterval: Double {
        didSet { defaults.set(bpmUpdateInterval, forKey: "bpmUpdateInterval") }
    }

    @Published var keyUpdateInterval: Double {
        didSet { defaults.set(keyUpdateInterval, forKey: "keyUpdateInterval") }
    }

    // BPM Range
    @Published var minBPM: Double {
        didSet { defaults.set(minBPM, forKey: "minBPM") }
    }

    @Published var maxBPM: Double {
        didSet { defaults.set(maxBPM, forKey: "maxBPM") }
    }

    // SPL Settings
    @Published var splCalibrationOffset: Float {
        didSet { defaults.set(splCalibrationOffset, forKey: "splCalibrationOffset") }
    }

    @Published var useAWeighting: Bool {
        didSet { defaults.set(useAWeighting, forKey: "useAWeighting") }
    }

    // Haptic Settings (Watch)
    @Published var enableHapticFeedback: Bool {
        didSet { defaults.set(enableHapticFeedback, forKey: "enableHapticFeedback") }
    }

    @Published var hapticIntensity: Double {
        didSet { defaults.set(hapticIntensity, forKey: "hapticIntensity") }
    }

    // Visualization Settings
    @Published var waveformPoints: Int {
        didSet { defaults.set(waveformPoints, forKey: "waveformPoints") }
    }

    @Published var spectrumBands: Int {
        didSet { defaults.set(spectrumBands, forKey: "spectrumBands") }
    }

    // Performance Settings
    @Published var enableBackgroundProcessing: Bool {
        didSet { defaults.set(enableBackgroundProcessing, forKey: "enableBackgroundProcessing") }
    }

    @Published var cpuPowerSaving: Bool {
        didSet { defaults.set(cpuPowerSaving, forKey: "cpuPowerSaving") }
    }

    private init() {
        // Load saved values or use defaults
        self.fftSize = defaults.object(forKey: "fftSize") as? Int ?? 8192
        self.bufferSize = defaults.object(forKey: "bufferSize") as? Int ?? 4096
        self.bufferDuration = defaults.object(forKey: "bufferDuration") as? Double ?? 4.0

        self.bpmUpdateInterval = defaults.object(forKey: "bpmUpdateInterval") as? Double ?? 1.5
        self.keyUpdateInterval = defaults.object(forKey: "keyUpdateInterval") as? Double ?? 2.0

        self.minBPM = defaults.object(forKey: "minBPM") as? Double ?? 60.0
        self.maxBPM = defaults.object(forKey: "maxBPM") as? Double ?? 200.0

        self.splCalibrationOffset = defaults.object(forKey: "splCalibrationOffset") as? Float ?? 0.0
        self.useAWeighting = defaults.object(forKey: "useAWeighting") as? Bool ?? false

        self.enableHapticFeedback = defaults.object(forKey: "enableHapticFeedback") as? Bool ?? true
        self.hapticIntensity = defaults.object(forKey: "hapticIntensity") as? Double ?? 1.0

        self.waveformPoints = defaults.object(forKey: "waveformPoints") as? Int ?? 100
        self.spectrumBands = defaults.object(forKey: "spectrumBands") as? Int ?? 64

        self.enableBackgroundProcessing = defaults.object(forKey: "enableBackgroundProcessing") as? Bool ?? false
        self.cpuPowerSaving = defaults.object(forKey: "cpuPowerSaving") as? Bool ?? false
    }

    func resetToDefaults() {
        fftSize = 8192
        bufferSize = 4096
        bufferDuration = 4.0

        bpmUpdateInterval = 1.5
        keyUpdateInterval = 2.0

        minBPM = 60.0
        maxBPM = 200.0

        splCalibrationOffset = 0.0
        useAWeighting = false

        enableHapticFeedback = true
        hapticIntensity = 1.0

        waveformPoints = 100
        spectrumBands = 64

        enableBackgroundProcessing = false
        cpuPowerSaving = false
    }

    // Preset configurations
    func applyPreset(_ preset: Preset) {
        switch preset {
        case .balanced:
            resetToDefaults()
        case .highQuality:
            fftSize = 16384
            bufferDuration = 6.0
            bpmUpdateInterval = 1.0
            keyUpdateInterval = 1.5
            waveformPoints = 200
            spectrumBands = 128
            cpuPowerSaving = false
        case .performance:
            fftSize = 4096
            bufferDuration = 2.0
            bpmUpdateInterval = 2.0
            keyUpdateInterval = 3.0
            waveformPoints = 50
            spectrumBands = 32
            cpuPowerSaving = true
        case .batterySaver:
            fftSize = 2048
            bufferDuration = 1.5
            bpmUpdateInterval = 3.0
            keyUpdateInterval = 4.0
            waveformPoints = 50
            spectrumBands = 32
            cpuPowerSaving = true
            enableBackgroundProcessing = false
        }
    }

    enum Preset: String, CaseIterable {
        case balanced = "Balanced"
        case highQuality = "High Quality"
        case performance = "Performance"
        case batterySaver = "Battery Saver"
    }
}
