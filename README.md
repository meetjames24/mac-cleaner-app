# Mac Cleaner App

A native macOS disk cleanup utility built with Swift and SwiftUI. Scans for junk files, caches, duplicates, and unused apps — then safely removes them to free up disk space.

![macOS](https://img.shields.io/badge/macOS-15.0%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.0-orange)
![License](https://img.shields.io/badge/License-MIT-green)

## Features

- **System Caches** — Cleans user and system-level cache files
- **Downloads** — Finds and removes old files in the Downloads folder
- **Trash** — Empties the system trash
- **Large Files** — Identifies files taking up significant disk space
- **Duplicates** — Hash-based duplicate file detection
- **Unused Apps** — Finds applications not opened in months
- **Browser Data** — Cleans Safari, Chrome, and Firefox caches
- **Mail Attachments** — Scans for large mail attachment files
- **Smart Recommendations** — Suggests what to clean based on scan results
- **Cleaning History** — Tracks how much space you've recovered over time

## Screenshots

The app features a premium SwiftUI interface with custom-drawn graphics, animated scan progress, and a responsive layout.

## Architecture

```
MacCleaner/
├── App/                  # App entry point
├── Graphics/             # Custom SwiftUI-drawn icons and illustrations
│   ├── AppLogo.swift
│   ├── CategoryIcons.swift
│   └── HeroIllustration.swift
├── Models/               # Data models
│   ├── CleanableItem.swift
│   ├── CleaningRecord.swift
│   └── Recommendation.swift
├── Services/             # Scanner modules and business logic
│   ├── BrowserScanner.swift
│   ├── CacheScanner.swift
│   ├── CleaningHistoryService.swift
│   ├── DownloadsScanner.swift
│   ├── DuplicateScanner.swift
│   ├── HelperConnection.swift
│   ├── LargeFileScanner.swift
│   ├── MailScanner.swift
│   ├── RecommendationEngine.swift
│   ├── ScannerService.swift
│   ├── TrashScanner.swift
│   └── UnusedAppScanner.swift
├── Theme/                # Design system and tokens
│   └── DesignSystem.swift
├── Utilities/            # Helper utilities
│   └── FileSize.swift
├── ViewModels/           # View models
│   └── CleanerViewModel.swift
└── Views/                # SwiftUI views
    ├── DashboardView.swift
    ├── MainView.swift
    ├── ScanResultsView.swift
    ├── SettingsView.swift
    └── SuccessView.swift

MacCleanerHelper/         # Privileged helper tool (XPC)
└── main.swift

Shared/                   # Shared protocol between app and helper
└── HelperProtocol.swift
```

## Getting Started

### Prerequisites

- macOS 15.0+
- Xcode 26+
- Apple Developer account (for code signing)

### Setup

1. Clone the repository:
   ```bash
   git clone https://github.com/meetjames24/mac-cleaner-app.git
   cd mac-cleaner-app
   ```

2. Open the Xcode project:
   ```bash
   open "Mac Cleaner App.xcodeproj"
   ```

3. Update the build settings:
   - Set your **Development Team** in the project build settings
   - Update the **Bundle Identifier** from `com.example.*` to your own reverse-domain identifier

4. Build and run (`Cmd+R`)

### Privileged Helper

The app includes an XPC-based privileged helper tool for system-level cleaning operations. To use it:

- Update the bundle identifiers in `HelperConnection.swift` and `MacCleanerHelper/main.swift`
- Configure the appropriate signing requirements in both Info.plist files
- The helper uses `SMJobBless` for secure installation

## Building for Distribution

A build and notarization script is included:

```bash
chmod +x build_and_notarize.sh
# Edit the script to set your Developer ID and bundle identifiers
./build_and_notarize.sh
```

## Security

- Hardened runtime enabled
- Minimum necessary entitlements
- Secure XPC communication with protocol validation
- App Sandbox can be enabled for Mac App Store distribution

## License

MIT License — see [LICENSE](LICENSE) for details.
