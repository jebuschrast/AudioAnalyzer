# Xcode Setup Guide

Complete guide to building and testing Audio Analyzer in Xcode.

## Quick Setup (Recommended)

### Option 1: Create Xcode Project from Template

1. **Open Xcode** (requires Xcode 15+ and macOS 14+)

2. **Create New Project**:
   - File → New → Project
   - Choose **iOS** → **App**
   - Click **Next**

3. **Configure Project**:
   - Product Name: `AudioAnalyzer`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Include Tests: ✓
   - Click **Next** and save in: `/Users/alejandro.ramirez/test/`

4. **Add Source Files**:
   - Delete the default `ContentView.swift` and `AudioAnalyzerApp.swift` that Xcode created
   - In Xcode Project Navigator, right-click on `AudioAnalyzer` folder
   - Select **Add Files to "AudioAnalyzer"...**
   - Navigate to `AudioAnalyzer/Sources/AudioAnalyzer/`
   - Select all `.swift` files and folders
   - ✓ Check "Copy items if needed"
   - ✓ Check "Create groups"
   - Click **Add**

5. **Configure Info.plist**:
   - Select your project in the navigator
   - Select the **AudioAnalyzer** target
   - Go to **Info** tab
   - Click **+** to add new keys:
     - `NSMicrophoneUsageDescription`: "This app needs microphone access to analyze audio for BPM, key detection, sound level measurements, and music recognition."
     - `NSAppleMusicUsageDescription`: "This app uses music recognition to identify songs and provide links to Apple Music."
   - Go to **Signing & Capabilities** tab
   - Click **+ Capability**
   - Add **Background Modes** → Enable **Audio**

6. **Add watchOS Target**:
   - File → New → Target
   - Choose **watchOS** → **Watch App**
   - Click **Next**
   - Product Name: `AudioAnalyzerWatch`
   - Click **Finish**
   - Delete default files Xcode created
   - Add files from `AudioAnalyzer/Sources/AudioAnalyzerWatch/` (same process as step 4)
   - Configure WatchInfo.plist keys (same as step 5)

## Build & Run

### iOS App

1. **Select Target**: 
   - Top toolbar: Select **AudioAnalyzer** scheme
   - Choose **iPhone 15 Pro** simulator or your physical device

2. **Build**: 
   - Product → Build (`⌘B`)
   - Wait for build to complete

3. **Run**:
   - Product → Run (`⌘R`)
   - Grant microphone permission when prompted
   - Tap the green play button to start audio analysis

4. **Test Features**:
   - Play music from another device/speaker
   - Watch BPM, Key, and SPL update in real-time
   - Toggle Shazam to identify songs
   - Tap settings icon (top left) to adjust parameters

### watchOS App

1. **Requirements**:
   - Xcode must have watchOS simulator installed
   - Or pair a physical Apple Watch

2. **Select Target**:
   - Top toolbar: Select **AudioAnalyzerWatch** scheme  
   - Choose **Apple Watch Series 9 (45mm)** or your watch

3. **Run**:
   - Product → Run (`⌘R`)
   - Watch app launches on simulator/watch
   - Swipe between 5 views: BPM → Key → SPL → Controls → Settings

## Testing on Physical Devices

### iOS Device

1. **Connect iPhone** via USB
2. **Enable Developer Mode** (iOS 16+):
   - Settings → Privacy & Security → Developer Mode → ON
   - Restart device when prompted
3. **Trust Computer**: Unlock device, tap "Trust"
4. **Select Device**: Choose your iPhone from device menu
5. **Run**: `⌘R`

### Apple Watch

1. **Pair Watch** with your iPhone (via Watch app)
2. **Enable Developer Mode** on Watch:
   - Settings → Privacy & Security → Developer Mode → ON
3. **Connect iPhone** to Mac
4. **Select Watch**: Xcode should auto-detect paired watch
5. **Run**: `⌘R` (installs on watch via iPhone)

⚠️ **Note**: Audio input requires physical devices. Simulators have limited mic access.

## Troubleshooting

### Build Errors

**"Cannot find 'AudioSettings' in scope"**
- Make sure `AudioSettings.swift` is in Models folder and added to target
- Project Navigator → Select file → File Inspector → Target Membership → ✓ AudioAnalyzer

**"Module 'ShazamKit' not found"**
- ShazamKit requires iOS 15.0+
- Check Deployment Target: Project Settings → General → Deployment Info → iOS 17.0

**Missing framework errors**
- Xcode should auto-link frameworks, but manually add if needed:
- Project → Target → General → Frameworks, Libraries, and Embedded Content
- Click **+** → Add: AVFoundation, Accelerate, ShazamKit, WatchKit (Watch only)

### Runtime Issues

**"Microphone permission denied"**
- Simulator: Hardware → Toggle Microphone
- Device: Settings → Privacy & Security → Microphone → AudioAnalyzer → ON

**"No audio detected"**
- Check system volume (must be unmuted)
- Test with loud music or clapping
- SPL meter should show 40-80 dB for normal speech

**Shazam not working**
- Requires internet connection
- Only works on physical devices (not simulator)
- Audio must be from external source (speaker, not same device)

**Watch app not installing**
- Ensure Watch is on watchOS 10.0+
- Check Watch is unlocked
- Unpair and re-pair Watch if persistent issues

### Performance Issues

**High CPU usage**
- Open Settings → Apply "Battery Saver" preset
- Reduce FFT size to 4096 or 2048
- Increase update intervals to 3-5 seconds

**Laggy visualizations**
- Reduce waveform points to 50
- Reduce spectrum bands to 32
- Enable "CPU Power Saving"

## Advanced: Manual Project Setup

If you prefer full control, create project manually:

1. **Create Workspace**: File → New → Workspace
2. **Add Package**: Add `Package.swift` as local package
3. **Create App Targets**: Manually configure iOS and watchOS app targets
4. **Link Libraries**: Add package products as dependencies

This is more complex but gives full Xcode project configuration control.

## Debugging Tips

### Print Statements
- Check Xcode console for debug output
- Look for: "🎵 Song recognized", "❌ Shazam error"

### Breakpoints
- Set breakpoints in `AudioEngine.processAudioBuffer()` to debug audio processing
- Set breakpoints in detector classes to verify settings are applied

### Instruments
- Profile with Time Profiler to check CPU usage
- Use Allocations to monitor memory usage
- Energy Log to check battery impact

### Console Commands
```bash
# View crash logs
log show --predicate 'process == "AudioAnalyzer"' --last 1h

# Check audio session
log show --predicate 'subsystem == "com.apple.coreaudio"' --last 5m
```

## Next Steps

1. **Customize**: Edit `AudioSettings.swift` to add your own parameters
2. **Extend**: Add new features like metronome, tuner, recording
3. **Deploy**: Archive and submit to App Store (requires Developer Account)

## Resources

- [Xcode Documentation](https://developer.apple.com/xcode/)
- [ShazamKit Guide](https://developer.apple.com/documentation/shazamkit)
- [watchOS Development](https://developer.apple.com/watchos/)
- [Audio Session Programming](https://developer.apple.com/documentation/avfoundation/avaudiosession)
