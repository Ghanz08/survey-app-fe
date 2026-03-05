# Survey Lokasi Objek

Flutter mobile application untuk survey lokasi objek dengan GPS tracking dan photo documentation.

## 📱 Features

### Surveyor Features

- ✅ Login & Authentication dengan JWT
- ✅ Dashboard dengan statistics (Total, Draft, Submitted surveys)
- ✅ Create survey dengan GPS auto-capture
- ✅ Upload foto dan dokumen
- ✅ Edit survey (hanya yang berstatus TERSIMPAN)
- ✅ Submit survey untuk kirim ke admin
- ✅ View survey list dengan filter dan search
- ✅ View survey detail

### Admin Features

- ✅ Admin dashboard dengan analytics
- ✅ View all surveys dari semua surveyor
- ✅ User management (CRUD)
- ✅ Dashboard statistics & charts
- ✅ Top surveyors leaderboard

## 🏗️ Architecture

```
lib/
├── config/          # API config, theme, constants
├── models/          # Data models (User, Survey)
├── services/        # API services & business logic
├── providers/       # State management (Provider)
├── screens/         # UI screens (Auth, Surveyor, Admin)
├── widgets/         # Reusable widgets
└── utils/           # Utilities & validators
```

## 🔧 Setup

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Backend API

Edit `lib/config/api_config.dart`:

```dart
static const String baseUrl = 'http://192.168.1.100:3000';
```

**Cara cek IP komputer:**

- Windows: `ipconfig` di Command Prompt
- Mac/Linux: `ifconfig` di Terminal
- Gunakan IP address dari WiFi/LAN (bukan 127.0.0.1)

### 3. Android Permissions

Permissions sudah di-setup di `android/app/src/main/AndroidManifest.xml`:

- ✅ Internet
- ✅ Location (GPS)
- ✅ Camera
- ✅ Storage

### 4. Run Application

```bash
# Run on connected device
flutter run

# Build APK for release
flutter build apk --release
```

APK akan ada di: `build/app/outputs/flutter-apk/app-release.apk`

## 🎨 Design System

- **Material Design 3**
- **Color Palette:**
  - Primary: Blue (#2196F3)
  - Secondary: Green (#4CAF50)
  - Accent: Orange (#FF9800)
  - Error: Red (#F44336)

## 📦 Dependencies

### Core

- `provider: ^6.1.1` - State management
- `http: ^1.1.0` - HTTP requests
- `shared_preferences: ^2.2.2` - Local storage

### Location & GPS

- `geolocator: ^10.1.0` - GPS coordinates
- `google_maps_flutter: ^2.5.0` - Maps integration

### Image & Files

- `image_picker: ^1.0.5` - Camera/Gallery
- `file_picker: ^6.1.1` - Document picker
- `cached_network_image: ^3.3.0` - Image caching

### UI Components

- `shimmer: ^3.0.0` - Loading skeleton
- `pull_to_refresh: ^2.0.0` - Pull to refresh
- `flutter_spinkit: ^5.2.0` - Loading indicators

## 🔐 Demo Accounts

### Admin

- Username: `admin`
- Password: `admin123`

### Surveyor

- Username: `surveyor1`
- Password: `surveyor123`

## 🚀 API Endpoints

Backend API must be running on `http://YOUR_IP:3000`

### Auth

- `POST /api/auth/login` - Login
- `GET /api/auth/me` - Get profile

### Survey

- `GET /api/survey` - Get surveys
- `GET /api/survey/:id` - Get survey detail
- `POST /api/survey` - Create survey
- `PUT /api/survey/:id` - Update survey
- `POST /api/survey/:id/submit` - Submit survey
- `DELETE /api/survey/:id` - Delete survey

### Users (Admin only)

- `GET /api/users` - Get all users
- `GET /api/users/:id` - Get user detail
- `POST /api/users` - Create user
- `PUT /api/users/:id` - Update user
- `DELETE /api/users/:id` - Delete user

### Dashboard (Admin only)

- `GET /api/dashboard/stats` - Overall statistics
- `GET /api/dashboard/monthly-trends` - Monthly trends
- `GET /api/dashboard/top-surveyors` - Top surveyors

## 🐛 Troubleshooting

### 1. Cannot connect to backend

**Solusi:**

- ✅ Pastikan backend running: `npm run dev`
- ✅ Gunakan IP address (bukan localhost)
- ✅ Check `android:usesCleartextTraffic="true"` di AndroidManifest.xml
- ✅ Backend dan device harus dalam jaringan WiFi yang sama

### 2. GPS tidak berfungsi

**Solusi:**

- ✅ Test di real device (emulator GPS tidak akurat)
- ✅ Enable Location/GPS di device settings
- ✅ Pastikan permissions sudah di-approve

### 3. Gradle build error

**Solusi:**

```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

## 📝 Development Status

### ✅ Phase 1: Basic Setup (COMPLETED)

- [x] Project structure
- [x] Dependencies setup
- [x] Config files (API, Theme, Constants)
- [x] Data models
- [x] API services
- [x] State management providers
- [x] Reusable widgets
- [x] Splash & Login screens
- [x] Android permissions

### 🚧 Phase 2: Surveyor Features (IN PROGRESS)

- [x] Surveyor home screen with stats
- [ ] Survey list with filters
- [ ] Survey detail screen
- [ ] Survey create with GPS
- [ ] Image picker & upload
- [ ] Survey edit functionality
- [ ] Survey submit

### ⏳ Phase 3: Admin Features (TODO)

- [ ] Admin dashboard
- [ ] User management (CRUD)
- [ ] All surveys view
- [ ] Analytics & charts
- [ ] Top surveyors

## 📄 License

Private project - All rights reserved

## 👥 Contact

Untuk pertanyaan atau bantuan, hubungi development team.
