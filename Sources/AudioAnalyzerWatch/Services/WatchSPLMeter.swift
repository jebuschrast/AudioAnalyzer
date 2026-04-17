import Foundation
import Accelerate

class WatchSPLMeter {
    private let referenceAmplitude: Float = 0.00002
    private let calibrationOffset: Float = 0.0

    func calculateSPL(samples: [Float]) -> Double {
        guard !samples.isEmpty else { return 0.0 }

        var rms: Float = 0.0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(samples.count))

        guard rms > 0 else { return 0.0 }

        let db = 20.0 * log10(rms / referenceAmplitude) + calibrationOffset
        let clampedDB = max(0.0, min(120.0, db))

        return Double(clampedDB)
    }
}
