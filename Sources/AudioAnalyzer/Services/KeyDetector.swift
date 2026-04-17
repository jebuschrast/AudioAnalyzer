import Foundation
import Accelerate

class KeyDetector {
    private let sampleRate: Double
    private var audioBuffer: [Float] = []
    private let bufferDuration: Double
    private var lastUpdateTime: Date = Date()
    private let updateInterval: TimeInterval
    private let fftSize: Int

    private let notes = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
    private let majorProfile: [Double] = [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88]
    private let minorProfile: [Double] = [6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17]

    private var currentChromagram: [Double] = Array(repeating: 0, count: 12)

    init(sampleRate: Double, updateInterval: Double = 2.0, bufferDuration: Double = 4.0, fftSize: Int = 8192) {
        self.sampleRate = sampleRate
        self.updateInterval = updateInterval
        self.bufferDuration = bufferDuration
        self.fftSize = fftSize
    }

    func getChromagram() -> [Double] {
        return currentChromagram
    }

    func processSamples(_ samples: [Float], completion: @escaping (String) -> Void) {
        // Rate limit updates
        let now = Date()
        guard now.timeIntervalSince(lastUpdateTime) >= updateInterval else { return }
        lastUpdateTime = now

        // Accumulate samples
        audioBuffer.append(contentsOf: samples)

        let maxBufferSize = Int(bufferDuration * sampleRate)
        if audioBuffer.count > maxBufferSize {
            audioBuffer.removeFirst(audioBuffer.count - maxBufferSize)
        }

        // Need enough data
        guard audioBuffer.count >= Int(sampleRate * 2) else { return }

        // Detect key
        if let key = detectKey() {
            completion(key)
        }
    }

    private func detectKey() -> String? {
        // Calculate chromagram (pitch class distribution)
        let chromagram = calculateChromagram()
        currentChromagram = chromagram

        // Use Krumhansl-Schmuckler algorithm
        let key = krumhanslSchmuckler(chromagram: chromagram)
        return key
    }

    private func calculateChromagram() -> [Double] {
        var chromagram = Array(repeating: 0.0, count: 12)

        // Process audio in chunks
        var offset = 0
        var count = 0

        while offset + fftSize <= audioBuffer.count {
            let chunk = Array(audioBuffer[offset..<offset+fftSize])
            let spectrum = performFFT(chunk, size: fftSize)

            // Map frequency bins to pitch classes
            for (binIndex, magnitude) in spectrum.enumerated() {
                let frequency = Double(binIndex) * sampleRate / Double(fftSize)
                if frequency < 80 || frequency > 5000 { continue }

                let pitchClass = frequencyToPitchClass(frequency)
                chromagram[pitchClass] += Double(magnitude)
            }

            offset += fftSize / 2
            count += 1
        }

        // Normalize
        if count > 0 {
            for i in 0..<12 {
                chromagram[i] /= Double(count)
            }
        }

        return chromagram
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

    private func frequencyToPitchClass(_ frequency: Double) -> Int {
        // Convert frequency to MIDI note number
        let midiNote = 69.0 + 12.0 * log2(frequency / 440.0)
        let pitchClass = Int(round(midiNote)) % 12
        return (pitchClass + 12) % 12
    }

    private func krumhanslSchmuckler(chromagram: [Double]) -> String {
        var bestCorrelation = -Double.infinity
        var bestKey = "—"

        // Normalize chromagram
        let sum = chromagram.reduce(0, +)
        let normalizedChroma = sum > 0 ? chromagram.map { $0 / sum } : chromagram

        // Test all 24 keys (12 major + 12 minor)
        for root in 0..<12 {
            // Major key
            let majorCorr = correlation(
                normalizedChroma,
                rotateProfile(majorProfile, by: root)
            )
            if majorCorr > bestCorrelation {
                bestCorrelation = majorCorr
                bestKey = notes[root]
            }

            // Minor key
            let minorCorr = correlation(
                normalizedChroma,
                rotateProfile(minorProfile, by: root)
            )
            if minorCorr > bestCorrelation {
                bestCorrelation = minorCorr
                bestKey = notes[root] + "m"
            }
        }

        return bestKey
    }

    private func correlation(_ x: [Double], _ y: [Double]) -> Double {
        let n = Double(x.count)
        let meanX = x.reduce(0, +) / n
        let meanY = y.reduce(0, +) / n

        var numerator = 0.0
        var denomX = 0.0
        var denomY = 0.0

        for i in 0..<x.count {
            let dx = x[i] - meanX
            let dy = y[i] - meanY
            numerator += dx * dy
            denomX += dx * dx
            denomY += dy * dy
        }

        return numerator / sqrt(denomX * denomY)
    }

    private func rotateProfile(_ profile: [Double], by steps: Int) -> [Double] {
        var rotated = profile
        for _ in 0..<steps {
            let first = rotated.removeFirst()
            rotated.append(first)
        }
        return rotated
    }
}
