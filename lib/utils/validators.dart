class Validators {
  // Email validator
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  // Required field validator
  static String? required(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Field"} tidak boleh kosong';
    }
    return null;
  }

  // Username validator
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return 'Username tidak boleh kosong';
    }

    if (value.length < 3) {
      return 'Username minimal 3 karakter';
    }

    return null;
  }

  // Password validator
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }

    return null;
  }

  // Phone number validator
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor HP tidak boleh kosong';
    }

    final phoneRegex = RegExp(r'^[0-9]{10,13}$');

    if (!phoneRegex.hasMatch(value)) {
      return 'Format nomor HP tidak valid (10-13 digit)';
    }

    return null;
  }

  // KTP validator
  static String? ktp(String? value) {
    if (value == null || value.isEmpty) {
      return 'KTP tidak boleh kosong';
    }

    if (value.length != 16) {
      return 'KTP harus 16 digit';
    }

    final ktpRegex = RegExp(r'^[0-9]{16}$');

    if (!ktpRegex.hasMatch(value)) {
      return 'Format KTP tidak valid';
    }

    return null;
  }

  // Confirm password validator
  static String? confirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }

    if (value != password) {
      return 'Password tidak cocok';
    }

    return null;
  }

  // Minimum length validator
  static String? minLength(String? value, int length, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Field"} tidak boleh kosong';
    }

    if (value.length < length) {
      return '${fieldName ?? "Field"} minimal $length karakter';
    }

    return null;
  }

  // Maximum length validator
  static String? maxLength(String? value, int length, {String? fieldName}) {
    if (value != null && value.length > length) {
      return '${fieldName ?? "Field"} maksimal $length karakter';
    }

    return null;
  }

  // Number validator
  static String? number(String? value, {String? fieldName}) {
    if (value == null || value.isEmpty) {
      return '${fieldName ?? "Field"} tidak boleh kosong';
    }

    if (double.tryParse(value) == null) {
      return '${fieldName ?? "Field"} harus berupa angka';
    }

    return null;
  }
}
