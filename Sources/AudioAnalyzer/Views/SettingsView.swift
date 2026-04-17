import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings = AudioSettings.shared
    @Environment(\.dismiss) var dismiss
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                // Presets Section
                Section {
                    Picker("Preset", selection: Binding(
                        get: { AudioSettings.Preset.balanced },
                        set: { settings.applyPreset($0) }
                    )) {
                        ForEach(AudioSettings.Preset.allCases, id: \.self) { preset in
                            Text(preset.rawValue).tag(preset)
                        }
                    }
                    .pickerStyle(.menu)
                } header: {
                    Label("Quick Presets", systemImage: "slider.horizontal.3")
                } footer: {
                    Text("Choose a preset or customize settings below")
                }

                // FFT Settings
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("FFT Size")
                            Spacer()
                            Text("\(settings.fftSize)")
                                .foregroundColor(.secondary)
                        }
                        Picker("", selection: $settings.fftSize) {
                            Text("2048").tag(2048)
                            Text("4096").tag(4096)
                            Text("8192").tag(8192)
                            Text("16384").tag(16384)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Buffer Size")
                            Spacer()
                            Text("\(settings.bufferSize)")
                                .foregroundColor(.secondary)
                        }
                        Picker("", selection: $settings.bufferSize) {
                            Text("1024").tag(1024)
                            Text("2048").tag(2048)
                            Text("4096").tag(4096)
                            Text("8192").tag(8192)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Buffer Duration")
                            Spacer()
                            Text("\(settings.bufferDuration, specifier: "%.1f")s")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $settings.bufferDuration, in: 1...10, step: 0.5)
                    }
                } header: {
                    Label("Processing", systemImage: "waveform.circle")
                } footer: {
                    Text("Higher FFT size = better accuracy, more CPU usage")
                }

                // Update Intervals
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("BPM Update")
                            Spacer()
                            Text("\(settings.bpmUpdateInterval, specifier: "%.1f")s")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $settings.bpmUpdateInterval, in: 0.5...5.0, step: 0.5)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Key Update")
                            Spacer()
                            Text("\(settings.keyUpdateInterval, specifier: "%.1f")s")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $settings.keyUpdateInterval, in: 0.5...5.0, step: 0.5)
                    }
                } header: {
                    Label("Update Frequency", systemImage: "clock")
                } footer: {
                    Text("Longer intervals save battery but update less frequently")
                }

                // BPM Range
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Minimum BPM")
                            Spacer()
                            Text("\(Int(settings.minBPM))")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $settings.minBPM, in: 30...100, step: 5)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Maximum BPM")
                            Spacer()
                            Text("\(Int(settings.maxBPM))")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $settings.maxBPM, in: 100...250, step: 10)
                    }
                } header: {
                    Label("BPM Detection Range", systemImage: "metronome")
                } footer: {
                    Text("Narrow range for more accurate detection")
                }

                // SPL Settings
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Calibration Offset")
                            Spacer()
                            Text("\(settings.splCalibrationOffset, specifier: "%+.1f") dB")
                                .foregroundColor(.secondary)
                        }
                        Slider(value: Binding(
                            get: { Double(settings.splCalibrationOffset) },
                            set: { settings.splCalibrationOffset = Float($0) }
                        ), in: -20...20, step: 0.5)
                    }

                    Toggle("A-Weighting Filter", isOn: $settings.useAWeighting)
                } header: {
                    Label("Sound Level", systemImage: "speaker.wave.3")
                } footer: {
                    Text("A-weighting mimics human hearing perception. Calibrate offset using a reference SPL meter")
                }

                // Visualization
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Waveform Points")
                            Spacer()
                            Text("\(settings.waveformPoints)")
                                .foregroundColor(.secondary)
                        }
                        Picker("", selection: $settings.waveformPoints) {
                            Text("50").tag(50)
                            Text("100").tag(100)
                            Text("200").tag(200)
                        }
                        .pickerStyle(.segmented)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Spectrum Bands")
                            Spacer()
                            Text("\(settings.spectrumBands)")
                                .foregroundColor(.secondary)
                        }
                        Picker("", selection: $settings.spectrumBands) {
                            Text("32").tag(32)
                            Text("64").tag(64)
                            Text("128").tag(128)
                        }
                        .pickerStyle(.segmented)
                    }
                } header: {
                    Label("Visualization", systemImage: "waveform.path")
                } footer: {
                    Text("More points = smoother visuals, more processing")
                }

                // Performance
                Section {
                    Toggle("Background Processing", isOn: $settings.enableBackgroundProcessing)

                    Toggle("CPU Power Saving", isOn: $settings.cpuPowerSaving)
                } header: {
                    Label("Performance", systemImage: "cpu")
                } footer: {
                    Text("Power saving reduces quality but extends battery life")
                }

                // Reset
                Section {
                    Button(role: .destructive) {
                        showResetAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.counterclockwise")
                            Text("Reset All Settings")
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .alert("Reset Settings", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    settings.resetToDefaults()
                }
            } message: {
                Text("This will reset all settings to their default values.")
            }
        }
    }
}

#Preview {
    SettingsView()
}
