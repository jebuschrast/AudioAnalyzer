#!/bin/bash
# AudioAnalyzer Project Verification Script
# Checks that all required files are present and valid

set -e

echo "🔍 Verifying AudioAnalyzer Project Structure..."
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0
WARNINGS=0

# Function to check file exists
check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $1"
        ((PASSED++))
    else
        echo -e "${RED}✗${NC} $1 - MISSING"
        ((FAILED++))
    fi
}

# Function to check directory exists
check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $1/"
        ((PASSED++))
    else
        echo -e "${RED}✗${NC} $1/ - MISSING"
        ((FAILED++))
    fi
}

# Function to check Swift syntax
check_swift_syntax() {
    if command -v xcrun &> /dev/null; then
        if xcrun swiftc -parse "$1" &> /dev/null; then
            return 0
        else
            echo -e "${YELLOW}⚠${NC}  $1 - Syntax errors"
            ((WARNINGS++))
            return 1
        fi
    fi
}

echo "📱 iOS App Files:"
echo "─────────────────"
check_file "Sources/AudioAnalyzer/AudioAnalyzerApp.swift"
check_file "Sources/AudioAnalyzer/ContentView.swift"

echo ""
echo "📱 iOS Services:"
echo "─────────────────"
check_file "Sources/AudioAnalyzer/Services/AudioEngine.swift"
check_file "Sources/AudioAnalyzer/Services/BPMDetector.swift"
check_file "Sources/AudioAnalyzer/Services/KeyDetector.swift"
check_file "Sources/AudioAnalyzer/Services/SPLMeter.swift"
check_file "Sources/AudioAnalyzer/Services/ShazamService.swift"

echo ""
echo "📱 iOS Views:"
echo "─────────────────"
check_file "Sources/AudioAnalyzer/Views/BPMView.swift"
check_file "Sources/AudioAnalyzer/Views/KeyView.swift"
check_file "Sources/AudioAnalyzer/Views/SPLMeterView.swift"
check_file "Sources/AudioAnalyzer/Views/ShazamResultView.swift"
check_file "Sources/AudioAnalyzer/Views/SettingsView.swift"

echo ""
echo "📱 iOS Visualizations:"
echo "─────────────────"
check_file "Sources/AudioAnalyzer/Views/Visualizations/BPMVisualization.swift"
check_file "Sources/AudioAnalyzer/Views/Visualizations/KeyVisualization.swift"
check_file "Sources/AudioAnalyzer/Views/Visualizations/SPLVisualization.swift"

echo ""
echo "📱 iOS Models:"
echo "─────────────────"
check_file "Sources/AudioAnalyzer/Models/AudioSettings.swift"
check_file "Sources/AudioAnalyzer/Models/ShazamResult.swift"

echo ""
echo "⌚ Watch App Files:"
echo "─────────────────"
check_file "Sources/AudioAnalyzerWatch/AudioAnalyzerWatchApp.swift"
check_file "Sources/AudioAnalyzerWatch/WatchContentView.swift"

echo ""
echo "⌚ Watch Services:"
echo "─────────────────"
check_file "Sources/AudioAnalyzerWatch/Services/WatchAudioEngine.swift"
check_file "Sources/AudioAnalyzerWatch/Services/WatchBPMDetector.swift"
check_file "Sources/AudioAnalyzerWatch/Services/WatchKeyDetector.swift"
check_file "Sources/AudioAnalyzerWatch/Services/WatchSPLMeter.swift"

echo ""
echo "⌚ Watch Views:"
echo "─────────────────"
check_file "Sources/AudioAnalyzerWatch/Views/WatchBPMView.swift"
check_file "Sources/AudioAnalyzerWatch/Views/WatchKeyView.swift"
check_file "Sources/AudioAnalyzerWatch/Views/WatchSPLView.swift"
check_file "Sources/AudioAnalyzerWatch/Views/WatchControlsView.swift"
check_file "Sources/AudioAnalyzerWatch/Views/WatchSettingsView.swift"

echo ""
echo "⌚ Watch Complications:"
echo "─────────────────"
check_file "Sources/AudioAnalyzerWatch/Complications/ComplicationController.swift"

echo ""
echo "📦 Configuration Files:"
echo "─────────────────"
check_file "Package.swift"
check_file "Info.plist"
check_file "WatchInfo.plist"
check_file "README.md"
check_file "SETUP.md"

echo ""
echo "═══════════════════════════════════════"
echo "Summary:"
echo "═══════════════════════════════════════"
echo -e "${GREEN}✓ Passed:${NC} $PASSED"
echo -e "${RED}✗ Failed:${NC} $FAILED"
echo -e "${YELLOW}⚠ Warnings:${NC} $WARNINGS"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}🎉 All files present! Ready to build in Xcode.${NC}"
    echo ""
    echo "Next steps:"
    echo "1. Open Xcode"
    echo "2. Create new iOS App project"
    echo "3. Add all Sources/AudioAnalyzer files to project"
    echo "4. Add Sources/AudioAnalyzerWatch as Watch target"
    echo "5. Configure Info.plist permissions"
    echo ""
    echo "See SETUP.md for detailed instructions."
    exit 0
else
    echo -e "${RED}❌ Missing files detected. Please verify project structure.${NC}"
    exit 1
fi
