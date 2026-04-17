import Foundation
import Accelerate

class WatchBPMDetector {
    private let sampleRate: Double
    private var audioBuffer: [Float] = []
    private let bufferDuration: Double = 2.5
    private let minBPM: Double = 60.0
    private let maxBPM: Double = 200.0
    private var lastUpdateTime: Date = Date()
    private let updateInterval: TimeInterval = 2.0

    init(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    func processSamples(_ samples: [Float], completion: @escaping (Double) -> Void) {
        let now = Date()
        guard now.timeIntervalSince(lastUpdateTime) >= updateInterval else { return }
        lastUpdateTime = now

        audioBuffer.append(contentsOf: samples)

        let maxBufferSize = Int(bufferDuration * sampleRate)
        if audioBuffer.count > maxBufferSize {
            audioBuffer.removeFirst(audioBuffer.count - maxBufferSize)
        }

        guard audioBuffer.count >= Int(sampleRate) else { return }

        if let bpm = detectBPM() {
            completion(bpm)
        }
    }

    private func detectBPM() -> Double? {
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

        var autocorr: [Float] = Array(repeating: 0, count: n)

        for lag in 0..<n {
            var sum: Float = 0.0
            for i in 0..<(n - lag) {
                sum += envelope[i] * envelope[i + lag]
            }
            autocorr[lag] = sum
        }

        let samplesPerWindow = Double(hopSize) / sampleRate
        let minLag = Int(60.0 / (maxBPM * samplesPerWindow))
        let maxLag = Int(60.0 / (minBPM * samplesPerWindow))

        guard minLag < maxLag && maxLag < n else { return nil }

        var maxValue: Float = 0.0
        var maxLag = minLag

        for lag in minLag...min(maxLag, n-1) {
            if autocorr[lag] > maxValue {
                maxValue = autocorr[lag]
                maxLag = lag
            }
        }

        let period = Double(maxLag) * samplesPerWindow
        let bpm = 60.0 / period

        if bpm >= minBPM && bpm <= maxBPM {
            return round(bpm * 10) / 10
        }

        return nil
    }
}
