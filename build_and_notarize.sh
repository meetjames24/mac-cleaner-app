#!/bin/bash

# Build and Notarize Script for Mac Cleaner

APP_NAME="MacCleaner"
BUNDLE_ID="com.yourcompany.MacCleaner"
DEVELOPER_ID="Developer ID Application: Your Name (TEAMID)"
APP_PATH="./build/Release/$APP_NAME.app"
ZIP_PATH="./build/Release/$APP_NAME.zip"

echo "Step 1: Cleaning..."
xcodebuild clean -project MacCleaner.xcodeproj -scheme MacCleaner

echo "Step 2: Archiving and Building..."
xcodebuild archive -project MacCleaner.xcodeproj -scheme MacCleaner -archivePath ./build/MacCleaner.xcarchive
xcodebuild -exportArchive -archivePath ./build/MacCleaner.xcarchive -exportOptionsPlist exportOptions.plist -exportPath ./build/Release

echo "Step 3: Codesigning Helper Tool..."
codesign --force --options runtime --sign "$DEVELOPER_ID" "$APP_PATH/Contents/Library/PrivilegedHelperTools/com.yourcompany.MacCleanerHelper"

echo "Step 4: Codesigning Main App..."
codesign --force --options runtime --deep --sign "$DEVELOPER_ID" "$APP_PATH"

echo "Step 5: Creating Zip for Notarization..."
ditto -c -k --keepParent "$APP_PATH" "$ZIP_PATH"

echo "Step 6: Notarizing..."
xcrun notarytool submit "$ZIP_PATH" --keychain-profile "notary-profile" --wait

echo "Step 7: Stapling Notarization Ticket..."
xcrun stapler staple "$APP_PATH"

echo "Step 8: Creating DMG..."
# You would typically use a tool like create-dmg or hdiutil here
hdiutil create -volname "$APP_NAME" -srcfolder "$APP_PATH" -ov -format UDZO "$APP_NAME.dmg"

echo "Done!"
