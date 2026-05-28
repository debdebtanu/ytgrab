# YTGrab Flutter APK — Build Guide

## What this is
A personal YouTube downloader Android app built with Flutter.
Uses `youtube_explode_dart` — no server, no API key, works fully on-device.

---

## How to build the APK (free, no PC needed using GitHub + Codemagic)

### Option A: Build with Codemagic (Easiest — Free)

1. **Upload this project to GitHub**
   - Create a free account at github.com
   - Create a new repository (call it `ytgrab`)
   - Upload all these files keeping the folder structure

2. **Sign up at codemagic.io** (free tier builds Flutter APKs)
   - Connect your GitHub account
   - Select your `ytgrab` repo
   - Choose "Flutter App" → Android
   - Set build type to "debug" (no signing needed for personal use)
   - Click **Start Build**
   - Download the APK when done (~5–10 min)

3. **Install on your phone**
   - Enable "Install from unknown sources" in Android Settings
   - Open the APK to install

---

### Option B: Build locally (if you have a PC)

```bash
# Install Flutter: https://flutter.dev/docs/get-started/install
flutter pub get
flutter build apk --release
# APK will be at: build/app/outputs/flutter-apk/app-release.apk
```

---

## File Structure
```
ytgrab_flutter/
├── lib/
│   ├── main.dart                    # App entry point + theme
│   ├── models/
│   │   └── download_item.dart       # Data models
│   ├── services/
│   │   └── downloader_service.dart  # YouTube download logic
│   ├── screens/
│   │   ├── home_screen.dart         # Main screen
│   │   └── history_screen.dart      # Download history
│   └── widgets/
│       ├── video_info_card.dart     # Video thumbnail + info
│       ├── format_selector.dart     # Format picker grid
│       └── download_progress.dart  # Progress bar widget
├── android/
│   ├── app/
│   │   ├── build.gradle
│   │   └── src/main/AndroidManifest.xml
│   ├── build.gradle
│   └── settings.gradle
└── pubspec.yaml
```

---

## Features
- Paste YouTube URL → fetches video info automatically
- Shows video thumbnail, title, channel, duration
- Pick from available resolutions (1080p, 720p, 480p, 360p)
- Audio-only download (M4A)
- Live progress bar with download speed
- Download history with open-file support
- Files saved to: `Downloads/YTGrab/`
- Share sheet integration (share YouTube link directly to app)

---

## Notes
- Requires Android 5.0+ (API 21+)
- Needs internet connection to fetch/download
- No external API or server needed
- `youtube_explode_dart` extracts streams directly from YouTube
