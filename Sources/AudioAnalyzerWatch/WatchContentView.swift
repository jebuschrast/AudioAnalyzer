import SwiftUI

struct WatchContentView: View {
    @StateObject private var audioEngine = WatchAudioEngine()
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // BPM View
            WatchBPMView(audioEngine: audioEngine)
                .tag(0)

            // Key View
            WatchKeyView(audioEngine: audioEngine)
                .tag(1)

            // SPL Meter View
            WatchSPLView(audioEngine: audioEngine)
                .tag(2)

            // Controls View
            WatchControlsView(audioEngine: audioEngine)
                .tag(3)

            // Settings View
            NavigationStack {
                WatchSettingsView()
            }
            .tag(4)
        }
        .tabViewStyle(.page)
        .onAppear {
            audioEngine.requestMicrophonePermission()
        }
    }
}

#Preview {
    WatchContentView()
}
