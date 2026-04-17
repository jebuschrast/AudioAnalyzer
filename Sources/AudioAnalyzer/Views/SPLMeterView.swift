import SwiftUI

struct SPLMeterView: View {
    let spl: Double
    let spectrumData: [Float]

    private var splColor: Color {
        switch spl {
        case 0..<40: return .green
        case 40..<70: return .yellow
        case 70..<90: return .orange
        default: return .red
        }
    }

    private var warningLevel: String {
        switch spl {
        case 0..<40: return "Quiet"
        case 40..<70: return "Moderate"
        case 70..<85: return "Loud"
        case 85..<100: return "Very Loud"
        default: return "Dangerous"
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "waveform.and.mic")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [splColor, splColor.opacity(0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text("SOUND LEVEL")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                Spacer()

                // Warning badge
                if spl >= 85 {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.caption)
                        Text(warningLevel)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(splColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(splColor.opacity(0.2))
                    .cornerRadius(8)
                }
            }

            // Visualization
            SPLVisualization(spectrumData: spectrumData, spl: spl)

            // SPL Display with progress bar
            VStack(spacing: 12) {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text(spl > 0 ? String(format: "%.1f", spl) : "—")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [splColor, splColor.opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .contentTransition(.numericText())

                    Text("dB")
                        .font(.title3)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                        .offset(y: -2)
                }

                // Progress bar with markers
                VStack(spacing: 4) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            // Background
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.gray.opacity(0.15))

                            // Level indicator
                            RoundedRectangle(cornerRadius: 8)
                                .fill(
                                    LinearGradient(
                                        colors: [.green, .yellow, .orange, .red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * CGFloat(min(spl / 120.0, 1.0)))
                                .animation(.easeOut(duration: 0.1), value: spl)

                            // Danger threshold marker (85 dB)
                            Rectangle()
                                .fill(Color.red.opacity(0.5))
                                .frame(width: 2)
                                .offset(x: geometry.size.width * (85.0 / 120.0))
                        }
                    }
                    .frame(height: 28)

                    // Scale markers
                    HStack {
                        Text("0")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("40")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Text("85")
                            .font(.caption2)
                            .fontWeight(.semibold)
                            .foregroundColor(.red.opacity(0.7))
                        Spacer()
                        Text("120")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color(.systemBackground))
                .shadow(color: splColor.opacity(0.2), radius: 20, x: 0, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [splColor.opacity(0.3), splColor.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }
}

#Preview {
    SPLMeterView(
        spl: 75.5,
        spectrumData: (0..<64).map { _ in Float.random(in: 0...50000) }
    )
    .padding()
    .background(Color(.systemGroupedBackground))
}
