# 🚀 Setup Guide - Survey Lokasi Objek

Panduan lengkap untuk setup dan menjalankan aplikasi Survey Lokasi Objek.

## 📋 Prerequisites

### 1. Install Flutter SDK

**Windows:**

```bash
# Download Flutter SDK dari https://flutter.dev/docs/get-started/install/windows
# Extract ke C:\src\flutter
# Tambahkan ke PATH: C:\src\flutter\bin
```

**Mac:**

```bash
# Install dengan Homebrew
brew install flutter

# Atau download manual dari https://flutter.dev/docs/get-started/install/macos
```

**Verify Installation:**

```bash
flutter doctor
```

### 2. Setup Android Studio / VS Code

**Android Studio:**

1. Download dari https://developer.android.com/studio
2. Install Android SDK
3. Install Flutter & Dart plugins

**VS Code:**

1. Install Flutter extension
2. Install Dart extension

### 3. Setup Android Device

**Physical Device (Recommended):**

1. Enable Developer Options
2. Enable USB Debugging
3. Connect via USB
4. Verify: `flutter devices`

**Emulator:**

1. Open Android Studio > AVD Manager
2. Create new virtual device
3. Start emulator
4. Verify: `flutter devices`

## 🔧 Project Setup

### Step 1: Clone/Open Project

```bash
cd /path/to/survey_app
```

### Step 2: Install Dependencies

```bash
flutter pub get
```

**Expected output:**

```
Got dependencies!
```

### Step 3: Configure Backend API

1. **Start Backend Server**

   ```bash
   cd /path/to/backend
   npm run dev
   ```

2. **Get Your IP Address**

   **Windows:**

   ```bash
   ipconfig
   # Look for "IPv4 Address" under your WiFi/Ethernet adapter
   # Example: 192.168.1.100
   ```

   **Mac/Linux:**

   ```bash
   ifconfig
   # Look for "inet" under en0 (WiFi) or en1 (Ethernet)
   # Example: 192.168.1.100
   ```

3. **Update API Config**

   Edit `lib/config/api_config.dart`:

   ```dart
   static const String baseUrl = 'http://192.168.1.100:3000';
   //                                    ^^^^^^^^^^^^
   //                              GANTI dengan IP Anda!
   ```

### Step 4: Verify Android Permissions

Check `android/app/src/main/AndroidManifest.xml`:

```xml
<!-- Permissions sudah di-setup -->
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<!-- etc... -->

<application
    android:usesCleartextTraffic="true"
    ...
```

## ▶️ Running the App

### Development Mode

```bash
# Make sure device is connected
flutter devices

# Run app
flutter run

# Or with hot reload
flutter run --hot
```

### Debug Mode (with console logs)

```bash
flutter run --debug
```

### Release Mode (optimized)

```bash
flutter run --release
```

## 📱 Build APK

### Debug APK

```bash
flutter build apk --debug
```

APK location: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (Production)

```bash
flutter build apk --release
```

APK location: `build/app/outputs/flutter-apk/app-release.apk`

**Install APK to device:**

```bash
# Via ADB
adb install build/app/outputs/flutter-apk/app-release.apk

# Or copy APK to device and install manually
```

## 🧪 Testing the App

### Step 1: Test Backend Connection

1. Run the app
2. Check splash screen loads
3. Navigate to login screen

### Step 2: Test Login

**Admin Account:**

- Username: `admin`
- Password: `admin123`

**Surveyor Account:**

- Username: `surveyor1`
- Password: `surveyor123`

### Step 3: Test Surveyor Features

1. Login sebagai surveyor
2. Check dashboard statistics
3. Try navigating between tabs (Home, Surveys, Profile)

### Step 4: Test Admin Features

1. Logout
2. Login sebagai admin
3. Check admin dashboard
4. Navigate between tabs

## 🐛 Common Issues & Solutions

### Issue 1: "Gradle build failed"

**Solution:**

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue 2: "Cannot connect to backend"

**Symptoms:**

- Login error
- "Tidak ada koneksi internet"

**Solution:**

1. ✅ Check backend is running: `npm run dev`
2. ✅ Verify IP address is correct in `api_config.dart`
3. ✅ Phone and computer in same WiFi network
4. ✅ Check `android:usesCleartextTraffic="true"` in AndroidManifest.xml
5. ✅ Try ping IP from phone browser: `http://192.168.1.100:3000`

### Issue 3: "GPS Permission Denied"

**Solution:**

1. Go to Phone Settings > Apps > Survey Lokasi Objek
2. Permissions > Location > Allow
3. Restart app

### Issue 4: "Camera Permission Denied"

**Solution:**

1. Go to Phone Settings > Apps > Survey Lokasi Objek
2. Permissions > Camera > Allow
3. Restart app

### Issue 5: "Dependency version conflict"

**Solution:**

```bash
flutter pub upgrade --major-versions
flutter pub get
```

### Issue 6: "Hot reload not working"

**Solution:**

```bash
# Stop app (Ctrl+C)
flutter clean
flutter run
```

## 📊 Performance Tips

### 1. Enable Performance Overlay

```bash
flutter run --profile
```

### 2. Check App Size

```bash
flutter build apk --release --analyze-size
```

### 3. Debug Memory Issues

```bash
flutter run --profile --trace-skia
```

## 🔍 Debugging Tools

### 1. Flutter DevTools

```bash
# Run app first
flutter run

# In another terminal
flutter pub global activate devtools
flutter pub global run devtools
```

### 2. View Console Logs

```bash
flutter logs
```

### 3. Inspect Widget Tree

```bash
# In VS Code: Cmd+Shift+P > "Flutter: Inspect Widget"
# In Android Studio: Flutter Inspector tab
```

## 📝 Development Workflow

### 1. Hot Reload (Fast)

- Save file (Ctrl+S / Cmd+S)
- Or press `r` in terminal
- Changes reflected immediately

### 2. Hot Restart (Medium)

- Press `R` in terminal
- Restarts app but keeps state

### 3. Full Restart (Slow)

- Press `Ctrl+C` to stop
- Run `flutter run` again

## 🎯 Next Steps

### Phase 2: Complete Surveyor Features

1. [ ] Implement Survey List screen
2. [ ] Implement Survey Detail screen
3. [ ] Implement Survey Create with GPS
4. [ ] Implement Image picker & upload
5. [ ] Test end-to-end survey creation

### Phase 3: Complete Admin Features

1. [ ] Implement Admin Dashboard with charts
2. [ ] Implement User Management (CRUD)
3. [ ] Implement All Surveys view
4. [ ] Add analytics & statistics

### Phase 4: Polish & Testing

1. [ ] Add error handling & validation
2. [ ] Add loading states & animations
3. [ ] Add pull to refresh
4. [ ] Test offline scenarios
5. [ ] Fix bugs & optimize performance

## 📚 Useful Commands

```bash
# Check Flutter version
flutter --version

# List all devices
flutter devices

# Clean build files
flutter clean

# Update dependencies
flutter pub get

# Upgrade dependencies
flutter pub upgrade

# Check for outdated packages
flutter pub outdated

# Analyze code
flutter analyze

# Format code
flutter format .

# Run tests
flutter test

# Build app bundle (for Play Store)
flutter build appbundle
```

## 🆘 Getting Help

### 1. Check Console Output

Most errors are shown in terminal with detailed stack trace.

### 2. Flutter Doctor

```bash
flutter doctor -v
```

Shows system configuration and potential issues.

### 3. Clean and Rebuild

```bash
flutter clean
flutter pub get
flutter run
```

Fixes most dependency issues.

### 4. Check Backend API

Open browser and test:

```
http://YOUR_IP:3000/
http://YOUR_IP:3000/api-docs
```

Should show API documentation.

## ✅ Checklist Before Release

- [ ] Backend API configured correctly
- [ ] All permissions working (GPS, Camera, Storage)
- [ ] Login works for Admin & Surveyor
- [ ] Can create survey with GPS
- [ ] Can upload photo & document
- [ ] Can edit & submit survey
- [ ] Admin can view all surveys
- [ ] Admin can manage users
- [ ] No console errors
- [ ] APK builds successfully
- [ ] App tested on real device

---

**Happy Coding! 🚀**

Jika ada pertanyaan atau issue, silakan hubungi tim development.
