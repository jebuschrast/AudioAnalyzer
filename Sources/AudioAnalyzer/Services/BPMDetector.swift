import Foundation
import Accelerate

class BPMDetector {
    private let sampleRate: Double
    private var audioBuffer: [Float] = []
    private let bufferDuration: Double
    private let minBPM: Double
    private let maxBPM: Double
    private var lastUpdateTime: Date = Date()
    private let updateInterval: TimeInterval

    init(sampleRate: Double, updateInterval: Double = 1.5, minBPM: Double = 60.0, maxBPM: Double = 200.0, bufferDuration: Double = 3.0) {
        self.sampleRate = sampleRate
        self.updateInterval = updateInterval
        self.minBPM = minBPM
        self.maxBPM = maxBPM
        self.bufferDuration = bufferDuration
    }

    func processSamples(_ samples: [Float], completion: @escaping (Double) -> Void) {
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

        // Need enough data to analyze
        guard audioBuffer.count >= Int(sampleRate) else { return }

        // Detect BPM
        if let bpm = detectBPM() {
            completion(bpm)
        }
    }

    private func detectBPM() -> Double? {
        // Calculate energy envelope using RMS in windows
        let windowSize = 512
        let hopSize = 256
        var envelope: [Float] = []

        var i = 0
        while i + windowSize <= audioBuffer.count {
            let window = Array(audioBuffer[i..<i+windowSize])
            let rms = calculateRMS(window)
            envelope.append(rms)
            i += hopSize
        }

        guard envelope.count > 10 else { return nil }

        // Apply autocorrelation to find periodicity
        let bpm = autocorrelationBPM(envelope: envelope, hopSize: hopSize)
        return bpm
    }

    private func calculateRMS(_ samples: [Float]) -> Float {
        var sum: Float = 0.0
        vDSP_measqv(samples, 1, &sum, vDSP_Length(samples.count))
        return sqrt(sum / Float(samples.count))
    }

    private func autocorrelationBPM(envelope: [Float], hopSize: Int) -> Double? {
        let n = envelope.count
        guard n > 10 else { return nil }

        // Calculate autocorrelation
        var autocorr: [Float] = Array(repeating: 0, count: n)

        for lag in 0..<n {
            var sum: Float = 0.0
            for i in 0..<(n - lag) {
                sum += envelope[i] * envelope[i + lag]
            }
            autocorr[lag] = sum
        }

        // Find peaks in autocorrelation within BPM range
        let samplesPerWindow = Double(hopSize) / sampleRate
        let minLag = Int(60.0 / (maxBPM * samplesPerWindow))
        let maxLag = Int(60.0 / (minBPM * samplesPerWindow))

        guard minLag < maxLag && maxLag < n else { return nil }

        // Find the maximum peak in valid range (skip lag 0)
        var maxValue: Float = 0.0
        var maxLag = minLag

        for lag in minLag...min(maxLag, n-1) {
            if autocorr[lag] > maxValue {
                maxValue = autocorr[lag]
                maxLag = lag
            }
        }

        // Convert lag to BPM
        let period = Double(maxLag) * samplesPerWindow
        let bpm = 60.0 / period

        // Validate BPM range
        if bpm >= minBPM && bpm <= maxBPM {
            return round(bpm * 10) / 10 // Round to 1 decimal
        }

        return nil
    }
}
