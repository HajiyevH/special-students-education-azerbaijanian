# Deployment Guide - Azerbaijani AAC App

## Quick Deploy to iPhone

### Prerequisites
1. **iPhone Requirements:**
   - iOS 18.6.2 or later
   - Developer Mode enabled (Settings > Privacy & Security > Developer Mode)
   - Device unlocked
   - Trust this computer (if prompted)

2. **Mac Requirements:**
   - Xcode 16.2+ installed
   - Flutter SDK installed
   - USB cable connection to iPhone

### One-Command Deployment

Simply run the deployment script from the project root:

```bash
./deploy_to_iphone.sh
```

This script will:
- ✅ Detect connected iPhone automatically
- ✅ Install dependencies
- ✅ Build the app
- ✅ Deploy to device
- ✅ Launch automatically

### Deploy in Release Mode

For production/testing builds:

```bash
./deploy_to_iphone.sh --release
```

Release mode:
- Faster performance
- Smaller app size
- No debug logs
- Better for real-world testing

---

## Manual Deployment

If you prefer manual control:

### Step 1: Check Connected Devices
```bash
flutter devices
```

Look for your iPhone in the output:
```
Hajiaga's iPhone (mobile) • 00008130-001808CA269A001C • ios • iOS 18.6.2
```

### Step 2: Deploy
```bash
cd app
flutter run -d <DEVICE_ID>
```

Replace `<DEVICE_ID>` with your device ID from step 1.

---

## Troubleshooting

### Issue: "No iPhone connected"
**Solution:**
1. Connect iPhone via USB cable
2. Unlock the device
3. If prompted "Trust This Computer?", tap "Trust"
4. Enable Developer Mode:
   - Settings > Privacy & Security > Developer Mode
   - Toggle ON
   - Restart iPhone

### Issue: "Xcode build failed due to concurrent builds"
**Solution:** 
- Flutter automatically retries (2s, 4s delays)
- If persists, close Xcode app and re-run

### Issue: "Code signing error"
**Solution:**
1. Open `app/ios/Runner.xcworkspace` in Xcode
2. Select "Runner" project
3. Go to "Signing & Capabilities"
4. Select your Apple Developer team
5. Ensure "Automatically manage signing" is checked

### Issue: "Audio playback error: (-11850) Operation Stopped"
**Note:** This is expected for user-recorded audio that doesn't exist yet.
- Bundled audio files work correctly
- User can record new audio in Admin mode

### Issue: "Xcode is taking longer than expected"
**Solution:**
- This is normal on first build (can take 2-3 minutes)
- Subsequent builds are much faster (10-20 seconds)
- Keep device unlocked during installation

---

## Build Variants

### Debug Build (Default)
```bash
flutter run -d <DEVICE_ID>
```
- Hot reload enabled
- Debug logs visible
- Larger app size
- Best for development

### Release Build
```bash
flutter run -d <DEVICE_ID> --release
```
- Optimized performance
- Smaller app size
- No hot reload
- Best for testing/production

### Profile Build
```bash
flutter run -d <DEVICE_ID> --profile
```
- Performance profiling enabled
- Best for performance testing

---

## Clean Build

If you encounter persistent issues:

```bash
cd app
flutter clean
flutter pub get
flutter run -d <DEVICE_ID>
```

This removes all build artifacts and starts fresh.

---

## Wireless Deployment (Optional)

After first cable deployment, you can enable wireless debugging:

### Enable on Device:
1. Settings > Developer
2. Enable "Pair with Xcode via network"
3. Wait for Mac to detect device

### Deploy Wirelessly:
```bash
flutter devices  # Check wireless device appears
flutter run -d <WIRELESS_DEVICE_ID>
```

**Note:** Device must be on same Wi-Fi network as Mac.

---

## Build for Distribution

### Ad Hoc Distribution (TestFlight):
```bash
cd app
flutter build ipa --release
```

Output: `build/ios/iphoneos/Runner.app`

### App Store Distribution:
1. Open Xcode
2. Product > Archive
3. Upload to App Store Connect

---

## Device Logs

### View Real-Time Logs:
```bash
flutter logs
```

### Filter Logs:
```bash
flutter logs | grep "flutter:"
```

### iOS System Logs:
```bash
# Install ios-deploy first
brew install ios-deploy

# View system logs
ios-deploy --debug
```

---

## Performance Tips

### Faster Builds:
- Keep device connected between builds
- Use `--release` flag for final testing only
- Close unnecessary apps on Mac

### Reduce Build Time:
- Don't run `flutter clean` unless necessary
- Keep Xcode closed (Flutter manages builds)
- Use wired connection (faster than wireless)

---

## Permissions Required

The app requests these iOS permissions (configured in `Info.plist`):

- **Microphone:** For audio recording in Admin mode
- **Photos:** For selecting images for cards
- **Camera:** For taking photos of cards

First launch will prompt user to grant these permissions.

---

## Next Steps After Deployment

1. **Test Core Features:**
   - Tap cards to play audio
   - Build phrases with sentence bar
   - Test visual feedback animations

2. **Admin Mode:**
   - Navigate to Admin > Kartlar (Cards)
   - Try adding a new card
   - Record audio
   - Upload image

3. **Settings:**
   - Change grid size (1-4 columns)
   - Toggle labels on/off
   - Test animations toggle

4. **Backup/Restore:**
   - Create a backup
   - Export to Files app
   - Test restore functionality

---

## Support

For issues not covered here:

1. Check Flutter doctor: `flutter doctor -v`
2. Check Xcode version: `xcodebuild -version`
3. Check iOS version on device
4. Review build logs for specific errors

---

**Last Updated:** February 4, 2026  
**Tested With:**
- Flutter 3.38.9
- Xcode 16.2
- iOS 18.6.2
