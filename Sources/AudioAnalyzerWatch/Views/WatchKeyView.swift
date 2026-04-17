import SwiftUI

struct WatchKeyView: View {
    @ObservedObject var audioEngine: WatchAudioEngine

    private var keyColor: Color {
        if audioEngine.currentKey == "—" {
            return .gray
        }
        // Different colors for major vs minor
        return audioEngine.currentKey.contains("m") ? .purple : .pink
    }

    var body: some View {
        VStack(spacing: 8) {
            // Title
            Text("MUSICAL KEY")
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            Spacer()

            // Key display with animated background
            ZStack {
                // Animated background circle
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                keyColor.opacity(0.3),
                                keyColor.opacity(0.1),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 80
                        )
                    )
                    .scaleEffect(audioEngine.currentKey != "—" ? 1.1 : 1.0)
                    .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: audioEngine.currentKey)

                // Key text
                VStack(spacing: 8) {
                    Text(audioEngine.currentKey)
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .foregroundColor(keyColor)
                        .contentTransition(.interpolate)

                    if audioEngine.currentKey != "—" {
                        Text(audioEngine.currentKey.contains("m") ? "minor" : "major")
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundColor(.secondary)
                            .textCase(.uppercase)
                    }
                }
            }
            .frame(maxHeight: .infinity)

            Spacer()

            // Note indicator circles
            if audioEngine.currentKey != "—" {
                HStack(spacing: 4) {
                    ForEach(0..<5, id: \.self) { index in
                        Circle()
                            .fill(keyColor.opacity(0.6))
                            .frame(width: 6, height: 6)
                            .scaleEffect(Double.random(in: 0.8...1.2))
                            .animation(
                                .easeInOut(duration: 1.5)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                                value: audioEngine.currentKey
                            )
                    }
                }
                .padding(.bottom, 4)
            }

            // Status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(audioEngine.isRunning ? Color.green : Color.gray)
                    .frame(width: 6, height: 6)

                Text(audioEngine.isRunning ? "Listening" : "Paused")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
    }
}

#Preview {
    WatchKeyView(audioEngine: WatchAudioEngine())
}
