# Quick Start Guide - Building Audio Analyzer in Xcode

## 5-Minute Setup

### Step 1: Create Xcode Project

1. Open **Xcode** (15.0 or later)
2. **File → New → Project**
3. Select **iOS** → **App**
4. Configure:
   - Product Name: `AudioAnalyzer`
   - Interface: **SwiftUI**
   - Language: **Swift**
5. Save in `/Users/alejandro.ramirez/test/`

### Step 2: Add Source Files

1. Delete Xcode's default files:
   - `ContentView.swift`
   - `AudioAnalyzerApp.swift`

2. In Project Navigator, right-click `AudioAnalyzer` folder:
   - **Add Files to "AudioAnalyzer"...**
   - Navigate to: `AudioAnalyzer/Sources/AudioAnalyzer/`
   - Select **all folders** (Services, Views, Models)
   - ✓ **Copy items if needed**
   - ✓ **Create groups**
   - Click **Add**

### Step 3: Configure Permissions

1. Select project in navigator → Select **AudioAnalyzer** target
2. **Info** tab → Click **+** to add:

```
NSMicrophoneUsageDescription
Value: This app needs microphone access for audio analysis and music recognition.

NSAppleMusicUsageDescription  
Value: This app identifies songs and provides Apple Music links.
```

3. **Signing & Capabilities** tab:
   - Click **+ Capability**
   - Add **Background Modes** → Check **Audio**

### Step 4: Build & Run

1. Select target: **AudioAnalyzer** → **iPhone 15 Pro** (simulator)
2. Press **⌘R** (or Product → Run)
3. Wait for build...
4. App launches → Grant microphone permission
5. Tap **green play button** → Start analyzing!

## Testing Features

### BPM Detection
- Play music from Spotify/YouTube
- Watch BPM value update every 1-2 seconds
- See circular waveform pulse with beat

### Key Detection
- Classical music works best
- Shows key like "C", "Am", "F♯"
- Chromagram wheel shows pitch distribution

### SPL Meter
- Clap hands → Should show 80-100 dB
- Normal speech → 40-60 dB  
- Loud music → 90-110 dB
- Spectrum bars show frequency content

### Shazam
- Toggle **ON** in Shazam card
- Play recognizable song from speaker
- Wait 5-10 seconds
- Album art and song info appears
- Tap buttons to open in Apple Music/Shazam

### Settings
- Tap **gear icon** (top left)
- Try presets: **High Quality**, **Battery Saver**
- Adjust FFT size to see quality/performance tradeoff
- Change BPM range for specific use cases

## Common Issues

**"No audio detected"**
→ Simulator has no mic. Play loud music or use physical device.

**"Build failed"**
→ Check all files are added to target (File Inspector → Target Membership)

**"Permission denied"**
→ Simulator: Hardware → Toggle Microphone
→ Device: Settings → Privacy → Microphone → AudioAnalyzer → ON

**Shazam not working**
→ Requires physical device (doesn't work in simulator)
→ Audio must be from external source (speaker, not device)

## Physical Device Testing

### iPhone
1. Connect via USB
2. Settings → Privacy & Security → Developer Mode → ON
3. Unlock phone → Trust computer
4. Xcode: Select your device from device menu
5. Press ⌘R

### Apple Watch (Optional)

1. Create Watch target:
   - File → New → Target
   - **Watch App** → Name: `AudioAnalyzerWatch`
   - Add files from `AudioAnalyzer/Sources/AudioAnalyzerWatch/`

2. Pair Watch with iPhone (Watch app)

3. Enable Developer Mode on Watch:
   - Settings → Privacy & Security → Developer Mode → ON

4. Select **AudioAnalyzerWatch** scheme → Your watch → ⌘R

## Project Files Overview

```
AudioAnalyzer/
├── Sources/
│   ├── AudioAnalyzer/              # iOS App (add to iOS target)
│   │   ├── AudioAnalyzerApp.swift
│   │   ├── ContentView.swift
│   │   ├── Services/               # Audio processing
│   │   ├── Views/                  # UI components
│   │   └── Models/                 # Data models
│   │
│   └── AudioAnalyzerWatch/         # Watch App (add to Watch target)
│       ├── AudioAnalyzerWatchApp.swift
│       ├── WatchContentView.swift
│       ├── Services/               # Watch services
│       └── Views/                  # Watch UI
│
├── Info.plist                      # iOS permissions
├── WatchInfo.plist                 # Watch permissions
├── Package.swift                   # SPM config
└── README.md                       # Full documentation
```

## Performance Tips

If app is laggy or hot:
1. Open **Settings** (gear icon)
2. Select **Battery Saver** preset
3. Or manually:
   - FFT Size → 2048 or 4096
   - Update Intervals → 3-5 seconds
   - Enable **CPU Power Saving**

## Next Steps

- ✓ Read **SETUP.md** for detailed troubleshooting
- ✓ Read **README.md** for feature documentation  
- ✓ Customize settings for your use case
- ✓ Deploy to TestFlight (requires Developer Account)

## Need Help?

Check console output for error messages:
- View → Debug Area → Show Debug Area
- Look for: "Failed to start audio engine", "Permission denied", etc.

Common fixes:
- Clean Build Folder: Product → Clean Build Folder (⇧⌘K)
- Reset Simulator: Device → Erase All Content and Settings
- Restart Xcode if build issues persist

---

**You're ready to go! Press ⌘R and start analyzing audio! 🎵**
