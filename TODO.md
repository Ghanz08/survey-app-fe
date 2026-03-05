# 📋 TODO & Development Roadmap

## ✅ COMPLETED - Phase 1: Basic Setup

- [x] Project structure setup
- [x] Install all dependencies (40+ packages)
- [x] Setup config files:
  - [x] API Config (`api_config.dart`)
  - [x] App Theme (`app_theme.dart`)
  - [x] Constants (`constants.dart`)
- [x] Create data models:
  - [x] User Model (`user_model.dart`)
  - [x] Survey Model (`survey_model.dart`)
  - [x] API Response Model (`api_response_model.dart`)
- [x] Implement services:
  - [x] API Service base (`api_service.dart`)
  - [x] Auth Service (`auth_service.dart`)
  - [x] Survey Service (`survey_service.dart`)
  - [x] Location Service (`location_service.dart`)
  - [x] User Service (`user_service.dart`)
  - [x] Dashboard Service (`dashboard_service.dart`)
- [x] Setup state management:
  - [x] Auth Provider (`auth_provider.dart`)
  - [x] Survey Provider (`survey_provider.dart`)
  - [x] User Provider (`user_provider.dart`)
- [x] Create reusable widgets:
  - [x] Custom Button (`custom_button.dart`)
  - [x] Custom TextField (`custom_text_field.dart`)
  - [x] Survey Card (`survey_card.dart`)
  - [x] Stat Card (`stat_card.dart`)
  - [x] Loading Widget (`loading_widget.dart`)
  - [x] Empty State Widget (`empty_state_widget.dart`)
- [x] Implement authentication screens:
  - [x] Splash Screen with auto-login check
  - [x] Login Screen with validation
- [x] Create home screens:
  - [x] Surveyor Home Screen (basic)
  - [x] Admin Home Screen (basic)
- [x] Setup Android permissions
- [x] Create utilities:
  - [x] Validators (`validators.dart`)
- [x] Update main app files
- [x] Write comprehensive README.md
- [x] Write detailed SETUP_GUIDE.md

---

## 🚧 IN PROGRESS - Phase 2: Surveyor Features

### Survey List Screen

- [ ] Create `survey_list_screen.dart`
- [ ] Implement survey list with pagination
- [ ] Add filter by status (All / Draft / Submitted)
- [ ] Add search functionality
- [ ] Implement pull-to-refresh
- [ ] Add swipe-to-delete for draft surveys
- [ ] Handle empty state
- [ ] Add loading states

### Survey Detail Screen

- [ ] Create `survey_detail_screen.dart`
- [ ] Display all survey information
- [ ] Show photo & document preview
- [ ] Add status badge (TERSIMPAN/TERKIRIM)
- [ ] Show GPS coordinates
- [ ] Add map view (optional)
- [ ] Implement action buttons:
  - [ ] Edit button (for TERSIMPAN only)
  - [ ] Submit button (for TERSIMPAN only)
  - [ ] Delete button (for TERSIMPAN only)

### Survey Create Screen

- [ ] Create `survey_create_screen.dart`
- [ ] Implement GPS auto-capture:
  - [ ] Get current location button
  - [ ] Show coordinates display
  - [ ] Validate GPS accuracy
  - [ ] Show accuracy status
  - [ ] Handle GPS permission
- [ ] Implement photo capture:
  - [ ] Camera integration
  - [ ] Gallery picker
  - [ ] Image compression (max 2MB)
  - [ ] Image preview
  - [ ] Image cropping
- [ ] Implement document picker:
  - [ ] File picker (PDF/Images)
  - [ ] File size validation
  - [ ] File preview
- [ ] Create form fields:
  - [ ] Longitude X (auto-filled)
  - [ ] Latitude Y (auto-filled)
  - [ ] Alamat Google Maps (optional)
  - [ ] Alamat Keterangan (required)
  - [ ] Dokumen Keterangan (optional)
- [ ] Form validation
- [ ] Implement save as draft
- [ ] Implement submit directly
- [ ] Handle upload errors
- [ ] Show upload progress

### Survey Edit Screen

- [ ] Create `survey_edit_screen.dart`
- [ ] Pre-fill form with existing data
- [ ] Reuse form from create screen
- [ ] Check if status is TERSIMPAN
- [ ] Show error if already TERKIRIM
- [ ] Update GPS location (optional)
- [ ] Replace photo/document
- [ ] Handle update errors

### Profile Screen

- [ ] Create `profile_screen.dart` for surveyor
- [ ] Display user information
- [ ] Show user statistics
- [ ] Add change password feature (optional)
- [ ] Add app version info
- [ ] Add link to API documentation
- [ ] Implement logout

### Integration & Testing

- [ ] Test create survey flow
- [ ] Test edit survey flow
- [ ] Test submit survey flow
- [ ] Test delete survey flow
- [ ] Test GPS accuracy
- [ ] Test image upload
- [ ] Test document upload
- [ ] Test offline handling
- [ ] Test error scenarios

---

## ⏳ TODO - Phase 3: Admin Features

### Admin Dashboard Screen

- [ ] Create `dashboard_analytics_screen.dart`
- [ ] Implement statistics cards:
  - [ ] Total Users (Admin & Surveyor)
  - [ ] Total Surveys
  - [ ] Surveys by status
  - [ ] Today/Week/Month stats
- [ ] Add charts:
  - [ ] Monthly trends (line chart)
  - [ ] Status distribution (pie chart)
  - [ ] Surveys by surveyor (bar chart)
- [ ] Top 5 Surveyors leaderboard
- [ ] Recent surveys list
- [ ] Implement refresh data

### Admin Survey List Screen

- [ ] Create `admin_survey_list_screen.dart`
- [ ] List ALL surveys from all surveyors
- [ ] Filter by:
  - [ ] Surveyor
  - [ ] Status
  - [ ] Date range
- [ ] Search functionality
- [ ] Export to Excel/CSV (optional)
- [ ] Tap to view detail (read-only)
- [ ] Admin can delete any survey
- [ ] Pagination support

### User Management Screens

- [ ] Create `user_management_screen.dart`
- [ ] List all users:
  - [ ] Show username
  - [ ] Show role badge
  - [ ] Show contact info
  - [ ] Show survey count
- [ ] Search users
- [ ] Create user button (FAB)
- [ ] Tap to edit user
- [ ] Swipe to delete (cannot delete self)
- [ ] Create `user_create_screen.dart`:
  - [ ] Username field
  - [ ] Password field
  - [ ] No HP field (required)
  - [ ] KTP field (required)
  - [ ] Alamat field
  - [ ] Keterangan field
  - [ ] Role dropdown (Admin/Surveyor)
  - [ ] Form validation
  - [ ] Submit & create user
- [ ] Create `user_edit_screen.dart`:
  - [ ] Pre-fill form
  - [ ] Password field (optional for update)
  - [ ] Update user info
  - [ ] Prevent editing own role (optional)

### Admin Profile Screen

- [ ] Create `admin_profile_screen.dart`
- [ ] Display admin info
- [ ] App settings (optional)
- [ ] System information
- [ ] Logout functionality

---

## 🎨 TODO - Phase 4: Polish & Enhancements

### UI/UX Improvements

- [ ] Add smooth animations:
  - [ ] Page transitions
  - [ ] Card animations
  - [ ] Button ripple effects
- [ ] Add shimmer loading skeletons
- [ ] Implement pull-to-refresh everywhere
- [ ] Add custom splash screen with logo
- [ ] Add app icon (use `flutter_launcher_icons`)
- [ ] Improve form validation messages
- [ ] Add success/error snackbars
- [ ] Add confirmation dialogs
- [ ] Improve empty states

### Error Handling

- [ ] Handle network errors gracefully
- [ ] Handle JWT token expiration
- [ ] Add auto-logout on 401
- [ ] Handle server errors (500, etc)
- [ ] Validate form inputs
- [ ] Handle GPS errors
- [ ] Handle camera errors
- [ ] Handle file upload errors
- [ ] Add retry mechanisms
- [ ] Show user-friendly error messages

### Performance Optimizations

- [ ] Implement image caching
- [ ] Optimize image sizes before upload
- [ ] Add pagination for long lists
- [ ] Lazy load images
- [ ] Cache API responses
- [ ] Reduce unnecessary rebuilds
- [ ] Optimize GPS accuracy checks
- [ ] Profile app performance

### Offline Support (Optional)

- [ ] Detect internet connectivity
- [ ] Cache draft surveys locally
- [ ] Queue uploads for offline
- [ ] Sync when online
- [ ] Show offline indicator

### Security Enhancements

- [ ] Implement secure token storage
- [ ] Add token refresh mechanism
- [ ] Encrypt sensitive data
- [ ] Add biometric authentication (optional)
- [ ] Implement session timeout

### Testing

- [ ] Write unit tests for services
- [ ] Write widget tests for screens
- [ ] Write integration tests
- [ ] Test on multiple devices
- [ ] Test different Android versions
- [ ] Test with slow network
- [ ] Test offline scenarios
- [ ] Test GPS accuracy in different locations

### Documentation

- [ ] Add inline code comments
- [ ] Document API endpoints
- [ ] Create API integration guide
- [ ] Add architecture diagram
- [ ] Document state management flow
- [ ] Create user manual
- [ ] Add screenshots to README

---

## 🔮 Future Enhancements (Nice to Have)

### Maps Integration

- [ ] Show survey location on map
- [ ] Interactive map for location picking
- [ ] View all surveys on map
- [ ] Cluster markers for multiple surveys
- [ ] Route to survey location

### Advanced Features

- [ ] Offline map caching
- [ ] Voice notes for surveys
- [ ] Video recording support
- [ ] Multiple photos per survey
- [ ] Survey templates
- [ ] Bulk operations
- [ ] Advanced filters & sorting
- [ ] Export reports (PDF)
- [ ] Push notifications
- [ ] Real-time updates (WebSocket)

### Admin Analytics

- [ ] Advanced charts & graphs
- [ ] Custom date range reports
- [ ] Surveyor performance metrics
- [ ] Export analytics to Excel
- [ ] Schedule automated reports
- [ ] Heatmap visualization

### Multi-platform

- [ ] iOS version
- [ ] Web version (admin panel)
- [ ] Desktop version (optional)

---

## 📊 Current Progress

**Overall Progress: ~40%**

✅ Phase 1: Basic Setup - **100% COMPLETE**
🚧 Phase 2: Surveyor Features - **30% COMPLETE**
⏳ Phase 3: Admin Features - **0% NOT STARTED**
⏳ Phase 4: Polish & Testing - **0% NOT STARTED**

---

## 🎯 Priority Order

1. **HIGH PRIORITY** - Complete Phase 2 (MVP functionality)
   - Survey List Screen
   - Survey Create with GPS
   - Survey Detail Screen
   - Image Upload

2. **MEDIUM PRIORITY** - Complete Phase 3 (Admin features)
   - Admin Dashboard
   - User Management
   - All Surveys View

3. **LOW PRIORITY** - Phase 4 (Polish & improvements)
   - UI/UX enhancements
   - Performance optimizations
   - Advanced testing

---

## 📝 Notes

### Before Starting Phase 2:

1. ✅ Test login with both accounts
2. ✅ Verify backend connection
3. ✅ Test on real device
4. ✅ Check GPS permissions
5. ✅ Verify image picker works

### Technical Decisions Made:

- **State Management**: Provider (chosen untuk simplicity)
- **HTTP Client**: Standard `http` package (bisa upgrade ke Dio nanti)
- **Image Picker**: `image_picker` package
- **GPS**: `geolocator` package
- **Local Storage**: `shared_preferences` + `flutter_secure_storage`

### Known Limitations:

- Belum ada offline support
- Belum ada push notifications
- Belum ada real-time updates
- Maps integration masih optional

---

**Last Updated**: Phase 1 Completed
**Next Milestone**: Complete Survey CRUD operations (Phase 2)
