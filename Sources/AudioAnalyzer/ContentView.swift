import SwiftUI

struct ContentView: View {
    @StateObject private var audioEngine = AudioEngine()
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Status indicator
                    if audioEngine.isRunning {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(Color.red)
                                .frame(width: 8, height: 8)
                                .opacity(0.8)
                                .animation(.easeInOut(duration: 1).repeatForever(), value: audioEngine.isRunning)

                            Text("Recording")
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.red.opacity(0.1))
                        .cornerRadius(20)
                    }

                    // BPM Display
                    BPMView(
                        bpm: audioEngine.currentBPM,
                        waveformData: audioEngine.waveformData,
                        beatPulse: audioEngine.beatPulse
                    )

                    // Key Display
                    KeyView(
                        key: audioEngine.currentKey,
                        chromagramData: audioEngine.chromagramData
                    )

                    // SPL Meter Display
                    SPLMeterView(
                        spl: audioEngine.currentSPL,
                        spectrumData: audioEngine.spectrumData
                    )

                    // Shazam Integration
                    ShazamResultView(
                        song: audioEngine.recognizedSong,
                        isEnabled: audioEngine.isShazamEnabled,
                        onToggle: {
                            audioEngine.toggleShazam()
                        }
                    )

                    Spacer(minLength: 20)
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [
                        Color(.systemGroupedBackground),
                        Color(.systemGroupedBackground).opacity(0.8)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Audio Analyzer")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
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
                                .frame(width: 56, height: 56)
                                .shadow(color: (audioEngine.isRunning ? .red : .green).opacity(0.4), radius: 8)

                            Image(systemName: audioEngine.isRunning ? "stop.fill" : "play.fill")
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .onAppear {
                audioEngine.requestMicrophonePermission()
            }
        }
    }
}

#Preview {
    ContentView()
}
