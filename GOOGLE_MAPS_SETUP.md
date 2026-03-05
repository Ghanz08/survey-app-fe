# Setup Google Maps API Key

## Cara Mendapatkan API Key

1. **Buka Google Cloud Console**
   - Kunjungi: https://console.cloud.google.com/

2. **Buat Project Baru** (jika belum punya)
   - Klik "Select a project" → "New Project"
   - Beri nama: "Survey App"
   - Klik "Create"

3. **Enable Maps SDK**
   - Di menu, pilih "APIs & Services" → "Library"
   - Cari dan enable:
     - ✅ Maps SDK for Android
     - ✅ Maps SDK for iOS (jika deploy ke iOS)

4. **Buat API Key**
   - Pilih "APIs & Services" → "Credentials"
   - Klik "Create Credentials" → "API Key"
   - Copy API key yang dihasilkan

5. **Restrict API Key** (Recommended untuk keamanan)
   - Klik API key yang baru dibuat
   - Di "Application restrictions":
     - Pilih "Android apps"
     - Tambahkan package name: `com.example.survey_app`
     - Tambahkan SHA-1 certificate fingerprint (dapat dari terminal)

   **Cara dapat SHA-1:**

   ```bash
   # Debug keystore (untuk development)
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

## Setup di Project

### Android

1. **Edit AndroidManifest.xml**

   File: `android/app/src/main/AndroidManifest.xml`

   Ganti `YOUR_API_KEY_HERE` dengan API key Anda:

   ```xml
   <meta-data
       android:name="com.google.android.geo.API_KEY"
       android:value="AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXX"/>
   ```

### iOS (Jika Deploy ke iOS)

1. **Edit AppDelegate.swift**

   File: `ios/Runner/AppDelegate.swift`

   Tambahkan import dan setup:

   ```swift
   import UIKit
   import Flutter
   import GoogleMaps  // Tambahkan ini

   @UIApplicationMain
   @objc class AppDelegate: FlutterAppDelegate {
     override func application(
       _ application: UIApplication,
       didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
     ) -> Bool {
       GMSServices.provideAPIKey("YOUR_API_KEY_HERE")  // Tambahkan ini
       GeneratedPluginRegistrant.register(with: self)
       return super.application(application, didFinishLaunchingWithOptions: launchOptions)
     }
   }
   ```

## Testing

1. **Build ulang project:**

   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Cek log jika map tidak muncul:**
   - Error "API key not valid": Key salah atau belum di-restrict dengan benar
   - Map abu-abu: Internet connection issue atau API belum di-enable

## Fitur Map di App

### Survey Create Screen

- **Ambil Lokasi GPS** → Map muncul dengan marker
- **Tap map** untuk adjust posisi marker
- Koordinat longitude/latitude auto-update

### Survey Detail Screen

- Map **read-only** (tidak bisa di-drag)
- Menampilkan lokasi survey yang sudah dibuat

### Survey Edit Screen

- Map **interactive** - bisa adjust marker
- Tap map untuk update koordinat
- Koordinat longitude/latitude auto-update

## Troubleshooting

### Map tidak muncul

1. Pastikan API key sudah diisi
2. Cek log untuk error message
3. Verifikasi Maps SDK sudah di-enable di console

### Map loading terus

- Cek koneksi internet
- Pastikan billing di Google Cloud Console sudah aktif (perlu credit card untuk verify, tapi ada free tier)

### Marker tidak muncul

- Koordinat GPS salah (longitude/latitude terbalik)
- Zoom level terlalu jauh

## Biaya

- **Free tier**: 28,000 dynamic map loads per month
- Survey app usage sangat kecil, gratis selamanya untuk penggunaan normal
- Info lengkap: https://mapsplatform.google.com/pricing/
