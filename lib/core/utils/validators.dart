class Validators {
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static final _phoneRegex = RegExp(r'^0?5\d{9}$');

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'E-posta adresi gereklidir';
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return 'Geçerli bir e-posta adresi girin';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Şifre gereklidir';
    }
    if (value.length < 6) {
      return 'Şifre en az 6 karakter olmalıdır';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Şifre tekrarı gereklidir';
    }
    if (value != password) {
      return 'Şifreler eşleşmiyor';
    }
    return null;
  }

  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ad soyad gereklidir';
    }
    if (value.trim().length < 3) {
      return 'Ad soyad en az 3 karakter olmalıdır';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Telefon numarası gereklidir';
    }
    final normalized = normalizePhone(value);
    if (!_phoneRegex.hasMatch(normalized)) {
      return 'Geçerli bir telefon numarası girin (05XX XXX XX XX)';
    }
    return null;
  }

  static String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[\s\-()]'), '');
  }

  static String? otp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Doğrulama kodu gereklidir';
    }
    if (value.trim().length != 6) {
      return 'Doğrulama kodu 6 haneli olmalıdır';
    }
    return null;
  }
}
