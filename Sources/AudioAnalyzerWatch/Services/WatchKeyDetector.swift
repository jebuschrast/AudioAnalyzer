import Foundation
import Accelerate

class WatchKeyDetector {
    private let sampleRate: Double
    private var audioBuffer: [Float] = []
    private let bufferDuration: Double = 3.0 // Shorter for Watch
    private var lastUpdateTime: Date = Date()
    private let updateInterval: TimeInterval = 3.0 // Less frequent updates

    private let notes = ["C", "C♯", "D", "D♯", "E", "F", "F♯", "G", "G♯", "A", "A♯", "B"]
    private let majorProfile: [Double] = [6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88]
    private let minorProfile: [Double] = [6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17]

    private var currentChromagram: [Double] = Array(repeating: 0, count: 12)

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func processSamples(_ samples: [Float], completion: @escaping (String) -> Void) {
        let now = Date()
        guard now.timeIntervalSince(lastUpdateTime) >= updateInterval else { return }
        lastUpdateTime = now

        audioBuffer.append(contentsOf: samples)

        let maxBufferSize = Int(bufferDuration * sampleRate)
        if audioBuffer.count > maxBufferSize {
            audioBuffer.removeFirst(audioBuffer.count - maxBufferSize)
        }

        guard audioBuffer.count >= Int(sampleRate * 1.5) else { return }

        if let key = detectKey() {
            completion(key)
        }
    }

    private func detectKey() -> String? {
        let chromagram = calculateChromagram()
        currentChromagram = chromagram

        let key = krumhanslSchmuckler(chromagram: chromagram)
        return key
    }

    private func calculateChromagram() -> [Double] {
        let fftSize = 4096 // Smaller FFT for Watch performance
        var chromagram = Array(repeating: 0.0, count: 12)

        var offset = 0
        var count = 0

        while offset + fftSize <= audioBuffer.count {
            let chunk = Array(audioBuffer[offset..<offset+fftSize])
            let spectrum = performFFT(chunk, size: fftSize)

            for (binIndex, magnitude) in spectrum.enumerated() {
                let frequency = Double(binIndex) * sampleRate / Double(fftSize)
                if frequency < 80 || frequency > 5000 { continue }

                let pitchClass = frequencyToPitchClass(frequency)
                chromagram[pitchClass] += Double(magnitude)
            }

            offset += fftSize / 2
            count += 1
        }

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
        let midiNote = 69.0 + 12.0 * log2(frequency / 440.0)
        let pitchClass = Int(round(midiNote)) % 12
        return (pitchClass + 12) % 12
    }

    private func krumhanslSchmuckler(chromagram: [Double]) -> String {
        var bestCorrelation = -Double.infinity
        var bestKey = "—"

        let sum = chromagram.reduce(0, +)
        let normalizedChroma = sum > 0 ? chromagram.map { $0 / sum } : chromagram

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
