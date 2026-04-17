import SwiftUI

struct WatchSPLView: View {
    @ObservedObject var audioEngine: WatchAudioEngine

    private var splColor: Color {
        switch audioEngine.currentSPL {
        case 0..<40: return .green
        case 40..<70: return .yellow
        case 70..<90: return .orange
        default: return .red
        }
    }

    private var warningLevel: String {
        switch audioEngine.currentSPL {
        case 0..<40: return "Quiet"
        case 40..<70: return "Moderate"
        case 70..<85: return "Loud"
        case 85..<100: return "Very Loud"
        default: return "Dangerous"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            // Title
            Text("SOUND LEVEL")
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            Spacer()

            // Circular gauge
            ZStack {
                // Background circle
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)

                // Progress circle
                Circle()
                    .trim(from: 0, to: audioEngine.splLevel)
                    .stroke(
                        splColor,
                        style: StrokeStyle(lineWidth: 20, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.2), value: audioEngine.splLevel)

                // Center content
                VStack(spacing: 4) {
                    Text(audioEngine.currentSPL > 0 ? String(format: "%.0f", audioEngine.currentSPL) : "—")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(splColor)
                        .contentTransition(.numericText())

                    Text("dB")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxHeight: .infinity)
            .padding()

            Spacer()

            // Warning level
            HStack(spacing: 4) {
                if audioEngine.currentSPL >= 85 {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.caption2)
                        .foregroundColor(splColor)
                }

                Text(warningLevel)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(splColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(splColor.opacity(0.15))
            .cornerRadius(12)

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

#Preview {
    WatchSPLView(audioEngine: WatchAudioEngine())
}
