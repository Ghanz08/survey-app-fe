class AppConstants {
  // App Info
  static const String appName = 'Survey Lokasi Objek';
  static const String appVersion = '1.0.0';

  // User Roles
  static const int roleAdmin = 1;
  static const int roleSurveyor = 2;

  // Survey Status
  static const String statusDraft = 'TERSIMPAN';
  static const String statusSubmitted = 'TERKIRIM';

  // Local Storage Keys
  static const String keyJwtToken = 'jwt_token';
  static const String keyUserData = 'user_data';
  static const String keyRememberMe = 'remember_me';

  // Validation
  static const int maxImageSizeMB = 2;
  static const int maxImageSizeBytes = maxImageSizeMB * 1024 * 1024;
  static const double gpsAccuracyThreshold = 20.0; // meters

  // Pagination
  static const int defaultPageSize = 10;
  static const int defaultDashboardLimit = 5;

  // Date Format
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy HH:mm';
  static const String apiDateFormat = 'yyyy-MM-dd';

  // Error Messages
  static const String errorNetwork = 'Tidak ada koneksi internet';
  static const String errorServer = 'Terjadi kesalahan pada server';
  static const String errorUnauthorized =
      'Sesi anda telah berakhir. Silakan login kembali.';
  static const String errorNotFound = 'Data tidak ditemukan';
  static const String errorInvalidInput = 'Input tidak valid';
  static const String errorGpsDisabled =
      'GPS tidak aktif. Mohon aktifkan GPS anda.';
  static const String errorGpsPermission =
      'Izin akses lokasi diperlukan untuk menggunakan fitur ini.';
  static const String errorCameraPermission =
      'Izin akses kamera diperlukan untuk mengambil foto.';
  static const String errorStoragePermission =
      'Izin akses storage diperlukan untuk memilih file.';

  // Success Messages
  static const String successLogin = 'Login berhasil';
  static const String successLogout = 'Logout berhasil';
  static const String successSurveyCreated = 'Survey berhasil disimpan';
  static const String successSurveyUpdated = 'Survey berhasil diupdate';
  static const String successSurveySubmitted = 'Survey berhasil dikirim';
  static const String successSurveyDeleted = 'Survey berhasil dihapus';
  static const String successUserCreated = 'User berhasil dibuat';
  static const String successUserUpdated = 'User berhasil diupdate';
  static const String successUserDeleted = 'User berhasil dihapus';

  // Info Messages
  static const String infoNoData = 'Belum ada data';
  static const String infoNoSurveys = 'Belum ada survey';
  static const String infoNoUsers = 'Belum ada user';
  static const String infoLoadingData = 'Memuat data...';
  static const String infoPullToRefresh = 'Tarik untuk refresh';

  // Image Config
  static const List<String> allowedImageExtensions = ['jpg', 'jpeg', 'png'];
  static const List<String> allowedDocumentExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
  ];

  // API Timeouts
  static const int connectTimeout = 30; // seconds
  static const int receiveTimeout = 30; // seconds
}
