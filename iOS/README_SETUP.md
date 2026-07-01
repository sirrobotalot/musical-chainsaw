# Golf Swing Analyzer — iOS App Setup

## Prerequisites

- Mac with **Xcode 16** or later
- iPhone running **iOS 17** or later
- Anthropic API key from [console.anthropic.com](https://console.anthropic.com)

---

## 1. Create the Xcode Project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**, click Next
3. Fill in:
   - Product Name: `GolfSwingAnalyzer`
   - Interface: **SwiftUI**
   - Language: **Swift**
4. Choose a save location and click Create
5. Set minimum deployment target to **iOS 17.0**:  
   Click the project root → target → General → Minimum Deployments → iOS 17.0

---

## 2. Add the Source Files

1. In the Project Navigator, right-click the `GolfSwingAnalyzer` group folder
2. Select **Add Files to "GolfSwingAnalyzer"**
3. Select all `.swift` files from `iOS/GolfSwingAnalyzer/` in this repo
4. When prompted about `ContentView.swift`, choose **Replace**

The files to add:
```
GolfSwingAnalyzerApp.swift
ContentView.swift
AnalyzeView.swift
ResultView.swift
ClockView.swift
SettingsView.swift
CameraView.swift
AnalysisViewModel.swift
ClaudeService.swift
Models.swift
```

---

## 3. Add Privacy Permissions to Info.plist

The app needs camera and photo library access. Add these keys:

1. Click the project root → select the **GolfSwingAnalyzer** target → **Info** tab
2. Hover over any row and click **+**, then add:
   - Key: `NSCameraUsageDescription`  
     Value: `To photograph your golf swing`
   - Key: `NSPhotoLibraryUsageDescription`  
     Value: `To select a photo of your swing from your library`

---

## 4. Run on Your iPhone

1. Connect your iPhone via USB (or set up Wireless Pairing via Window → Devices and Simulators)
2. Select your device in the toolbar (top center of Xcode, where it says simulator name)
3. Press **Cmd+R** to build and run
4. First time: you'll need to trust the developer on your phone:  
   **Settings → General → VPN & Device Management → your Apple ID → Trust**

> **Note:** Camera requires a real device — the Simulator has no camera. You can test photo library selection in the Simulator.

---

## 5. Add Your API Key

1. Open the app on your phone
2. Tap the **Settings** tab
3. Paste your Anthropic API key (starts with `sk-ant-...`)
4. The key is stored locally in UserDefaults on your device only

---

## How It Works

- **Take Photo / Choose from Library** → select a backswing photo
- **Analyze** → sends the image to Claude Opus 4.8 with a clock-method prompt
- The animated clock hand swings to your detected position (6:00–12:00)
- Shows confidence, lead arm description, and a coaching tip

Each analysis costs roughly **$0.01–0.02** in API credits.

---

## Free Sideloading (No Apple Developer Account Needed)

Xcode lets you run apps on your personal device for free using your Apple ID:

1. Xcode → Preferences → Accounts → add your Apple ID
2. Select your device → Xcode will auto-assign a free development certificate
3. Apps signed this way expire after **7 days** and need to be re-run from Xcode

For permanent installation, enroll in the [Apple Developer Program](https://developer.apple.com/programs/) ($99/yr).
