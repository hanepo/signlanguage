# SignLink - Quick Start Guide

## 🚀 Running the App

### Prerequisites
- ✅ Flutter SDK installed (3.0.0+)
- ✅ Android Studio / Xcode (for emulators)
- ✅ Physical Android device (recommended for camera testing)
- ✅ USB debugging enabled on Android device

### Step 1: Install Dependencies
```bash
flutter pub get
```

### Step 2: Check Connected Devices
```bash
flutter devices
```

Expected output:
```
Found 2 devices:
  Android SDK built for x86 (mobile) • emulator-5554
  SAMSUNG SM-G950F (mobile)           • 1234567890ABCDEF
```

### Step 3: Run on Device
```bash
# Run on specific device
flutter run -d <device_id>

# Example:
flutter run -d 1234567890ABCDEF

# Or run on first available device
flutter run
```

### Step 4: Grant Camera Permission
1. App will show "Camera Permission Required" screen
2. Tap "Open Settings"
3. Enable Camera permission
4. Return to app - camera preview should appear

---

## 📱 Testing Camera Features

### Camera Preview
- **Expected:** Live camera feed showing your face/surroundings
- **Resolution:** High (typically 1920x1080 or similar)
- **FPS:** 10-20 FPS shown in debug overlay

### Debug Overlay (Top Right)
- **FPS:** Real-time frames per second
- **Frames:** Total frame count
- **Res:** Camera resolution (e.g., 1920x1080)

### Camera Controls (Bottom)
- **Flip Button:** Switch between front/back camera
- **Settings Button:** (Placeholder for future features)

---

## 🧪 Verification Checklist

### ✅ Task 1 Complete
- [ ] App launches without crashes
- [ ] Camera permission request appears
- [ ] After granting permission, live preview shows
- [ ] Debug overlay displays FPS/frames/resolution
- [ ] Flip button switches camera (if device has multiple)
- [ ] App doesn't crash when backgrounded
- [ ] Camera reinitializes when app resumes

### ⏳ Task 2A (Next - MediaPipe)
- [ ] Platform channel setup (TODO)
- [ ] Hand landmarks extraction (TODO)
- [ ] 21-point hand tracking (TODO)
- [ ] Landmark visualization overlay (TODO)

---

## 🎯 Current Features

### Working Now ✅
1. **Home Screen** - Hero card, upcoming lessons, recap
2. **Lectures Screen** - Unit 1 course content
3. **Settings Screen** - Accessibility toggles, account management
4. **Camera Screen** - Live preview with debug overlay ⭐ NEW!

### Coming Soon 🚧
- MediaPipe hand tracking (Task 2A)
- Sign classification (Task 3)
- Firebase lessons (Task 5)
- Translation overlay (Task 6)

---

## 🐛 Troubleshooting

### Camera Won't Initialize
**Problem:** Black screen or "Initializing Camera..." stuck

**Solutions:**
1. Check camera permission in device settings
2. Close other apps using camera
3. Restart app
4. Check logcat: `flutter logs`

### Low FPS
**Problem:** FPS counter shows <10 FPS

**Possible Causes:**
- Device CPU too slow
- Other apps running in background
- Debug mode (release mode is faster)

**Solution:**
```bash
flutter run --release
```

### Permission Denied Loop
**Problem:** Permission screen keeps appearing

**Solution:**
1. Uninstall app completely
2. Reinstall: `flutter install`
3. Grant permission when prompted

### Build Errors
**Problem:** Gradle build fails or iOS build fails

**Solution:**
```bash
# Clean build cache
flutter clean

# Reinstall dependencies
flutter pub get

# Rebuild
flutter run
```

---

## 📊 Performance Expectations

### Development Mode
- FPS: 10-15 FPS
- Build time: 30-60 seconds
- Hot reload: 1-3 seconds

### Release Mode
- FPS: 15-25 FPS
- Build time: 3-5 minutes
- App size: ~30-50 MB

---

## 🔥 Hot Reload Tips

While developing, use hot reload to see changes instantly:

1. **Hot Reload:** `r` in terminal (updates UI, preserves state)
2. **Hot Restart:** `R` in terminal (restarts app, loses state)
3. **Quit:** `q` in terminal

**Note:** Camera controller requires hot restart (R) to reinitialize

---

## 📝 Testing on Emulator

### Android Emulator
⚠️ **Camera preview works but uses simulated camera**
- Create AVD with "Add Front Camera" enabled
- Preview shows animated test pattern, not real camera

### iOS Simulator
⚠️ **Camera NOT supported in iOS Simulator**
- Simulator doesn't have camera hardware
- Must test on physical iPhone/iPad

**Recommendation:** Use physical Android device for best testing experience

---

## 🎬 What You Should See

### 1. App Launch
- SignLink logo splash screen (TODO: add splash)
- Bottom navigation with 4 tabs

### 2. Home Screen
- Greeting with profile avatar
- Purple "Intro to BIM" hero card
- Horizontal scrolling upcoming lessons
- Orange recap card

### 3. Camera Translate Screen (NEW!)
- Navy blue background
- Live camera preview (full screen)
- Debug overlay (top right, black semi-transparent)
- Two control buttons (bottom)

### 4. Settings Screen
- User profile section
- Accessibility toggles (High Contrast, Large Text)
- Logout/Delete buttons

---

## 🆘 Getting Help

### Check Logs
```bash
flutter logs
```

### Check Device Logs (Android)
```bash
adb logcat | grep Flutter
```

### Analyze Code
```bash
flutter analyze
```

### Check Dependencies
```bash
flutter doctor -v
```

---

## ✅ Success Indicators

You'll know Task 1 is working when:
1. ✅ Camera preview shows live feed
2. ✅ FPS counter updates every frame
3. ✅ Frame counter increments continuously
4. ✅ Resolution displays correctly (e.g., 1920x1080)
5. ✅ Flip button switches between cameras
6. ✅ No crashes when backgrounding app

**All working? Task 1 Complete! 🎉**

Proceed to Task 2A (MediaPipe) in IMPLEMENTATION_GUIDE.md

---

**Last Updated:** November 4, 2025  
**Status:** Task 1 Complete ✅  
**Next:** Task 2A - MediaPipe Hand Tracking
