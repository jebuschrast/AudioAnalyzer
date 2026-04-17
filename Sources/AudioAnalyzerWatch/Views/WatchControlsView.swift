import SwiftUI

struct WatchControlsView: View {
    @ObservedObject var audioEngine: WatchAudioEngine

    var body: some View {
        VStack(spacing: 16) {
            // App title
            Text("Audio Analyzer")
                .font(.headline)
                .fontWeight(.bold)

            Spacer()

            // Play/Stop button
            Button(action: {
                if audioEngine.isRunning {
                    audioEngine.stop()
                } else {
                    audioEngine.start()
                }
            }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: audioEngine.isRunning ?
                                    [.red, .red.opacity(0.8)] :
                                    [.green, .green.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 80, height: 80)

                    Image(systemName: audioEngine.isRunning ? "stop.fill" : "play.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.white)
                }
            }
            .buttonStyle(.plain)

            Text(audioEngine.isRunning ? "Stop Recording" : "Start Recording")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Spacer()

            // Quick stats
            if audioEngine.isRunning {
                VStack(spacing: 8) {
                    HStack {
                        Label {
                            Text("\(audioEngine.currentBPM > 0 ? String(format: "%.0f", audioEngine.currentBPM) : "—") BPM")
                                .font(.caption2)
                        } icon: {
                            Image(systemName: "waveform")
                                .foregroundColor(.cyan)
                        }

                        Spacer()

                        Label {
                            Text("\(audioEngine.currentKey)")
                                .font(.caption2)
                        } icon: {
                            Image(systemName: "music.note")
                                .foregroundColor(.purple)
                        }
                    }

                    HStack {
                        Label {
                            Text("\(audioEngine.currentSPL > 0 ? String(format: "%.0f", audioEngine.currentSPL) : "—") dB")
                                .font(.caption2)
                        } icon: {
                            Image(systemName: "speaker.wave.2")
                                .foregroundColor(.orange)
                        }

                        Spacer()
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding()
    }
}

#Preview {
    WatchControlsView(audioEngine: WatchAudioEngine())
}
