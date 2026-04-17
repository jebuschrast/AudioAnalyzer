import SwiftUI

struct WatchSettingsView: View {
    @ObservedObject var settings = AudioSettings.shared
    @Environment(\.dismiss) var dismiss

    var body: some View {
        List {
            // Presets
            Section("Presets") {
                Button("Balanced") {
                    settings.applyPreset(.balanced)
                }

                Button("High Quality") {
                    settings.applyPreset(.highQuality)
                }

                Button("Performance") {
                    settings.applyPreset(.performance)
                }

                Button("Battery Saver") {
                    settings.applyPreset(.batterySaver)
                }
            }

            // Quick Settings
            Section("Audio") {
                NavigationLink("FFT Size: \(settings.fftSize)") {
                    FFTSizePicker(selection: $settings.fftSize)
                }

                NavigationLink("Updates") {
                    UpdateIntervalSettings()
                }
            }

            // BPM Range
            Section("BPM Range") {
                HStack {
                    Text("Min")
                    Spacer()
                    Text("\(Int(settings.minBPM))")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Max")
                    Spacer()
                    Text("\(Int(settings.maxBPM))")
                        .foregroundColor(.secondary)
                }
            }

            // Haptics
            Section("Haptics") {
                Toggle("Beat Feedback", isOn: $settings.enableHapticFeedback)

                HStack {
                    Text("Intensity")
                    Spacer()
                    Text("\(Int(settings.hapticIntensity * 100))%")
                        .foregroundColor(.secondary)
                }
            }

            // Power
            Section("Power") {
                Toggle("Power Saving", isOn: $settings.cpuPowerSaving)
            }

            // Reset
            Section {
                Button("Reset to Defaults") {
                    settings.resetToDefaults()
                }
                .foregroundColor(.red)
            }
        }
        .navigationTitle("Settings")
    }
}

struct FFTSizePicker: View {
    @Binding var selection: Int
    @Environment(\.dismiss) var dismiss

    let sizes = [2048, 4096, 8192, 16384]

    var body: some View {
        List {
            ForEach(sizes, id: \.self) { size in
                Button(action: {
                    selection = size
                    dismiss()
                }) {
                    HStack {
                        Text("\(size)")
                        Spacer()
                        if selection == size {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle("FFT Size")
    }
}

struct UpdateIntervalSettings: View {
    @ObservedObject var settings = AudioSettings.shared

    var body: some View {
        List {
            Section("BPM Update") {
                HStack {
                    Text("Interval")
                    Spacer()
                    Text("\(settings.bpmUpdateInterval, specifier: "%.1f")s")
                        .foregroundColor(.secondary)
                }

                VStack {
                    Slider(value: $settings.bpmUpdateInterval, in: 0.5...5.0, step: 0.5)
                }
            }

            Section("Key Update") {
                HStack {
                    Text("Interval")
                    Spacer()
                    Text("\(settings.keyUpdateInterval, specifier: "%.1f")s")
                        .foregroundColor(.secondary)
                }

                VStack {
                    Slider(value: $settings.keyUpdateInterval, in: 0.5...5.0, step: 0.5)
                }
            }
        }
        .navigationTitle("Updates")
    }
}

#Preview {
    NavigationStack {
        WatchSettingsView()
    }
}
