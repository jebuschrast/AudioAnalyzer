# Building Audio Analyzer in Xcode

Complete instructions for building and testing the Audio Analyzer app.

## Prerequisites

- **macOS**: 14.0+ (Sonoma or later)
- **Xcode**: 15.0+ (download from Mac App Store)
- **Device**: iPhone/iPad with iOS 17.0+ or Apple Watch with watchOS 10.0+
- **Apple ID**: Required for physical device testing

## Method 1: Quick Setup (Recommended for Beginners)

### 1. Create New Xcode Project

```
File → New → Project
├── Platform: iOS
├── Template: App
└── Configure:
    ├── Product Name: AudioAnalyzer
    ├── Team: (Your Apple ID)
    ├── Organization Identifier: com.yourname
    ├── Interface: SwiftUI
    ├── Language: Swift
    └── Storage: None
```

Save location: `/Users/alejandro.ramirez/test/`

### 2. Remove Default Files

In Project Navigator:
- Delete `ContentView.swift` → Move to Trash
- Delete `AudioAnalyzerApp.swift` → Move to Trash

### 3. Add Source Files

```
Right-click "AudioAnalyzer" folder in navigator
→ Add Files to "AudioAnalyzer"...
→ Navigate to: AudioAnalyzer/Sources/AudioAnalyzer/
→ Select ALL folders and files
→ Options:
   ✓ Copy items if needed
   ✓ Create groups (not folder references)
   ✓ Add to targets: AudioAnalyzer
→ Click "Add"
```

### 4. Configure Permissions

**A. Select Project in navigator**
**B. Select "AudioAnalyzer" target (not project)**  
**C. Go to "Info" tab**
**D. Add these keys (click + button):**

| Key | Type | Value |
|-----|------|-------|
| Privacy - Microphone Usage Description | String | This app needs microphone access for audio analysis and music recognition. |
| Privacy - Apple Music Usage Description | String | This app identifies songs and provides Apple Music links. |

**E. Go to "Signing & Capabilities" tab**
**F. Click "+ Capability" → Add "Background Modes"**
**G. Check "Audio, AirPlay, and Picture in Picture"**

### 5. Build and Run

```
Top toolbar:
├── Scheme: AudioAnalyzer
└── Destination: iPhone 15 Pro (Simulator)

Press ⌘R (or Product → Run)
```

**First Launch:**
- Allow microphone access prompt
- Tap green play button (top right)
- Play music from another device/browser
- Watch real-time audio analysis!

## Method 2: Adding Watch App

### 1. Create Watch Target

```
File → New → Target
├── Platform: watchOS
├── Template: Watch App
└── Product Name: AudioAnalyzerWatch
```

### 2. Remove Default Watch Files

Delete these files Xcode created:
- `AudioAnalyzerWatchApp.swift` (in Watch folder)
- `ContentView.swift` (in Watch folder)

### 3. Add Watch Source Files

```
Right-click Watch app folder in navigator
→ Add Files to "AudioAnalyzerWatch"...
→ Navigate to: AudioAnalyzer/Sources/AudioAnalyzerWatch/
→ Select ALL folders and files
→ Options:
   ✓ Copy items if needed
   ✓ Create groups
   ✓ Add to targets: AudioAnalyzerWatch
→ Click "Add"
```

### 4. Configure Watch Permissions

Select **AudioAnalyzerWatch** target → Info tab → Add keys:

| Key | Value |
|-----|-------|
| Privacy - Microphone Usage Description | This app needs microphone access for audio analysis. |

### 5. Run on Watch

```
Top toolbar:
├── Scheme: AudioAnalyzerWatch
└── Destination: Apple Watch Series 9 (45mm)

Press ⌘R
```

Swipe between 5 views: BPM → Key → SPL → Controls → Settings

## Testing on Physical Devices

### iPhone/iPad

1. **Connect device** via USB cable
2. **Enable Developer Mode:**
   ```
   Settings → Privacy & Security → Developer Mode → ON
   Restart device
   ```
3. **Trust computer:** Unlock device, tap "Trust This Computer"
4. **Select device** in Xcode toolbar
5. **Run:** Press ⌘R

### Apple Watch

1. **Pair Watch** with iPhone (via Watch app)
2. **Enable Developer Mode on Watch:**
   ```
   Watch: Settings → Privacy & Security → Developer Mode → ON
   ```
3. **Connect iPhone** to Mac
4. **Select Watch** in Xcode toolbar (auto-detected via iPhone)
5. **Run:** Press ⌘R (installs on Watch via iPhone)

⚠️ **Audio input requires physical devices.** Simulators have limited/no mic access.

## Troubleshooting

### Build Errors

#### "Cannot find 'AudioSettings' in scope"

**Fix:** Ensure files are added to correct target
```
1. Select file in navigator
2. Right panel: File Inspector
3. Target Membership → ✓ AudioAnalyzer
```

#### "Module 'ShazamKit' not found"

**Fix:** Check deployment target
```
Project → Target → General → Deployment Info
iOS Deployment Target: 17.0
```

#### Framework linking errors

**Fix:** Xcode auto-links, but manual check:
```
Project → Target → General → Frameworks, Libraries...
Should see: AVFoundation, Accelerate, ShazamKit
If missing: Click + → Add framework
```

### Runtime Issues

#### No microphone permission

**Simulator:**
```
Hardware → Audio Input → [Select device]
```

**Physical Device:**
```
Settings → Privacy & Security → Microphone → AudioAnalyzer → ON
```

#### No audio detected

- Check device volume (must be unmuted)
- Test with loud music or clapping
- SPL meter should show 40-80 dB for speech

#### Shazam not recognizing songs

- Requires internet connection
- Only works on physical devices
- Audio must be from external source (not same device)
- Wait 10-15 seconds for recognition

#### Watch app won't install

- Ensure watchOS 10.0+
- Watch must be unlocked
- Try: Unpair and re-pair Watch
- Check: Watch app on iPhone → General → Background App Refresh → ON

### Performance Issues

#### High CPU / Battery Drain

Open Settings (gear icon) → Apply preset:
- **Battery Saver** (lowest CPU)
- **Performance** (balanced)
- **Balanced** (default)

Or manually adjust:
- FFT Size: 2048-4096 (lower = faster)
- Update Intervals: 3-5 seconds (longer = less frequent)
- Enable "CPU Power Saving"

#### Laggy visualizations

- Reduce Waveform Points: 50
- Reduce Spectrum Bands: 32
- Enable "CPU Power Saving"

## Debugging

### View Console Output

```
View → Debug Area → Show Debug Area (⇧⌘Y)
```

Look for debug messages:
- `🎵 Song recognized: [title] by [artist]`
- `❌ Shazam error: [reason]`
- `Failed to start audio engine: [error]`

### Set Breakpoints

Useful locations:
- `AudioEngine.processAudioBuffer()` - Audio processing
- `BPMDetector.detectBPM()` - BPM detection logic
- `KeyDetector.calculateChromagram()` - Key detection
- `SettingsView` - Check settings values

### Profile Performance

```
Product → Profile (⌘I)
├── Choose: Time Profiler (CPU usage)
│          or Allocations (memory usage)
└── Record while using app
```

### Check Audio Session

```bash
# Terminal - View audio logs
log stream --predicate 'subsystem == "com.apple.coreaudio"' --level debug
```

## Advanced: Command Line Build

```bash
# Navigate to project
cd /Users/alejandro.ramirez/test/AudioAnalyzer

# Build iOS target
xcodebuild -scheme AudioAnalyzer \
           -destination 'platform=iOS Simulator,name=iPhone 15 Pro' \
           clean build

# Build Watch target
xcodebuild -scheme AudioAnalyzerWatch \
           -destination 'platform=watchOS Simulator,name=Apple Watch Series 9 (45mm)' \
           clean build

# Run tests (if configured)
xcodebuild test -scheme AudioAnalyzer \
                -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
```

## Project Structure Validation

Run verification script:
```bash
cd AudioAnalyzer
chmod +x verify_project.sh
./verify_project.sh
```

Should output: "🎉 All files present! Ready to build in Xcode."

## File Checklist

Essential files for iOS target:
- [ ] `AudioAnalyzerApp.swift` - App entry point
- [ ] `ContentView.swift` - Main view
- [ ] `AudioEngine.swift` - Core audio processing
- [ ] `AudioSettings.swift` - Settings model
- [ ] `Info.plist` - Permissions

Essential files for Watch target:
- [ ] `AudioAnalyzerWatchApp.swift` - Watch entry point
- [ ] `WatchContentView.swift` - Watch main view
- [ ] `WatchAudioEngine.swift` - Watch audio engine
- [ ] `WatchInfo.plist` - Watch permissions

## Next Steps After Building

1. **Test all features:**
   - BPM detection with music
   - Key detection with clear melodies
   - SPL meter with various sound levels
   - Shazam with recognizable songs
   - Settings adjustments

2. **Optimize settings:**
   - Find balance between quality and performance
   - Test battery impact over time
   - Adjust for your specific use case

3. **Deploy (optional):**
   - Archive: Product → Archive
   - Distribute via TestFlight
   - Submit to App Store (requires $99/year Developer Program)

## Resources

- **Documentation:** See README.md for full feature list
- **Quick Start:** See QUICKSTART.md for 5-minute setup
- **Detailed Setup:** See SETUP.md for comprehensive guide

## Support

Common questions:
- **"Can I use this in a real app?"** - Yes! It's fully functional
- **"Do I need a Developer Account?"** - Only for physical device testing and App Store
- **"Can I customize it?"** - Yes! All code is modifiable
- **"Is Shazam free?"** - Yes, ShazamKit is free (no API key needed)

---

**Happy building! 🎵 ⌚ 📱**
