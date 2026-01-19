# Mac Cleaner App

A native macOS cleaning utility built with Swift and SwiftUI.

## Features

- **System Caches**: Cleans user and system-level cache files.
- **Downloads**: Finds and removes old files in the Downloads folder.
- **Trash**: Empties the system trash.
- **Large Files**: Identifies files taking up significant space.
- **Duplicates**: Hash-based duplicate detection.
- **Unused Apps**: Finds applications not opened in months.
- **Browser Data**: Cleans Safari, Chrome, and Firefox caches.
- **Privileged Helper**: Includes an XPC-based helper for system-level operations.

## Architecture

- **SwiftUI**: Modern, native user interface.
- **XPC Services**: Secure communication between the main app and the privileged helper.
- **SMJobBless**: Apple's recommended way to install privileged helpers.

## Setup for Development

1. Open `MacCleaner.xcodeproj` (to be generated/imported).
2. Update the `BUNDLE_ID` and `DEVELOPER_ID` in the build settings and `Info.plist`.
3. Ensure you have a valid Apple Developer License for signing and notarization.
4. The privileged helper tool requires specific signing requirements in both the app's `Info.plist` and the helper's `Info.plist`.

## Building and Distribution

Use the provided `build_and_notarize.sh` script to automate the signing and notarization workflow.

```bash
chmod +x build_and_notarize.sh
./build_and_notarize.sh
```

## Security

The app follows macOS security best practices:
- Hardened runtime enabled.
- Minimum necessary entitlements.
- Secure XPC communication with protocol validation.
