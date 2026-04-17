import SwiftUI
import WatchKit

struct WatchBPMView: View {
    @ObservedObject var audioEngine: WatchAudioEngine

    var body: some View {
        VStack(spacing: 8) {
            // Title
            Text("BPM")
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            Spacer()

            // BPM Display with pulse
            ZStack {
                // Pulse rings
                if audioEngine.beatPulse {
                    ForEach(0..<2, id: \.self) { index in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 3
                            )
                            .scaleEffect(audioEngine.beatPulse ? 1.5 + Double(index) * 0.3 : 1.0)
                            .opacity(audioEngine.beatPulse ? 0.0 : 0.8)
                            .animation(
                                .easeOut(duration: 0.4).delay(Double(index) * 0.1),
                                value: audioEngine.beatPulse
                            )
                    }
                }

                // BPM Number
                VStack(spacing: 2) {
                    Text(audioEngine.currentBPM > 0 ? String(format: "%.0f", audioEngine.currentBPM) : "—")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .contentTransition(.numericText())

                    if audioEngine.currentBPM > 0 {
                        Text("beats/min")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            Spacer()

            // Mini waveform
            if audioEngine.isRunning {
                MiniWaveform(data: audioEngine.waveformData)
                    .stroke(
                        LinearGradient(
                            colors: [.cyan, .blue],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 2
                    )
                    .frame(height: 30)
            }

            // Status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(audioEngine.isRunning ? Color.green : Color.gray)
                    .frame(width: 6, height: 6)

                Text(audioEngine.isRunning ? "Recording" : "Paused")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

struct MiniWaveform: Shape {
    let data: [Float]

    func path(in rect: CGRect) -> Path {
        var path = Path()

        guard !data.isEmpty else { return path }

        let stepX = rect.width / CGFloat(data.count - 1)
        let midY = rect.midY

        for (index, value) in data.enumerated() {
            let x = CGFloat(index) * stepX
            let normalizedValue = CGFloat(abs(value))
            let y = midY - (normalizedValue * rect.height / 2)

            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        return path
    }
}

#Preview {
    WatchBPMView(audioEngine: WatchAudioEngine())
}
