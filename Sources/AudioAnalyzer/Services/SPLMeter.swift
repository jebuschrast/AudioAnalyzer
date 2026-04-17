import Foundation
import Accelerate

class SPLMeter {
    // Reference pressure in Pascal (20 micropascals)
    private let referenceAmplitude: Float = 0.00002

    private let calibrationOffset: Float
    private let useAWeighting: Bool

    init(calibrationOffset: Float = 0.0, useAWeighting: Bool = false) {
        self.calibrationOffset = calibrationOffset
        self.useAWeighting = useAWeighting
    }

    func calculateSPL(samples: [Float]) -> Double {
        guard !samples.isEmpty else { return 0.0 }

        // Calculate RMS (Root Mean Square) amplitude
        var rms: Float = 0.0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(samples.count))

        // Prevent log of zero
        guard rms > 0 else { return 0.0 }

        // Convert to dB SPL: 20 * log10(RMS / reference)
        let db = 20.0 * log10(rms / referenceAmplitude) + calibrationOffset

        // Clamp to reasonable range (0-120 dB)
        let clampedDB = max(0.0, min(120.0, db))

        return Double(clampedDB)
    }

    // A-weighted SPL calculation (more perceptually accurate)
    func calculateSPLAWeighted(samples: [Float], sampleRate: Double) -> Double {
        guard !samples.isEmpty else { return 0.0 }

        let fftSize = samples.count
        let spectrum = performFFT(samples, size: fftSize)

        // Apply A-weighting to frequency bins
        var weightedSum: Float = 0.0

        for (binIndex, magnitude) in spectrum.enumerated() {
            let frequency = Double(binIndex) * sampleRate / Double(fftSize)
            let weight = aWeighting(frequency: frequency)
            let weightedMagnitude = magnitude * Float(weight)
            weightedSum += weightedMagnitude * weightedMagnitude
        }

        let rms = sqrt(weightedSum / Float(spectrum.count))

        guard rms > 0 else { return 0.0 }

        let db = 20.0 * log10(rms / referenceAmplitude) + calibrationOffset
        let clampedDB = max(0.0, min(120.0, db))

        return Double(clampedDB)
    }

    private func performFFT(_ samples: [Float], size: Int) -> [Float] {
        var realInput = samples
        var imaginaryInput = [Float](repeating: 0, count: size)

        var splitComplex = DSPSplitComplex(
            realp: &realInput,
            imagp: &imaginaryInput
        )

        let log2n = vDSP_Length(log2(Double(size)))
        guard let fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2)) else {
            return []
        }

        vDSP_fft_zip(fftSetup, &splitComplex, 1, log2n, FFTDirection(FFT_FORWARD))

        var magnitudes = [Float](repeating: 0, count: size/2)
        vDSP_zvabs(&splitComplex, 1, &magnitudes, 1, vDSP_Length(size/2))

        vDSP_destroy_fftsetup(fftSetup)
        return magnitudes
    }

    // A-weighting filter approximation
    private func aWeighting(frequency: Double) -> Double {
        let f = frequency
        let f2 = f * f
        let f4 = f2 * f2

        let numerator = 12194.0 * 12194.0 * f4
        let denominator = (f2 + 20.6 * 20.6) * sqrt((f2 + 107.7 * 107.7) * (f2 + 737.9 * 737.9)) * (f2 + 12194.0 * 12194.0)

        let weight = numerator / denominator
        return weight
    }
}
