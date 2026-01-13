import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  bool get isVietnamese => locale.languageCode == 'vi';

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'account': 'Account',
      'edit_profile': 'Edit Profile',
      'change_password': 'Change Password',
      'dark_mode': 'Dark Mode',
      'language': 'Language',
      'vietnamese': 'Tiếng Việt',
      'english': 'English',
      'logout': 'Logout',
      'full_name': 'Full Name',
      'email': 'Email',
      'save': 'Save',
      'cancel': 'Cancel',
      'current_password': 'Current Password',
      'new_password': 'New Password',
      'confirm_password': 'Confirm Password',
      'update_success': 'Updated successfully!',
      'password_mismatch': 'Passwords do not match!',
      'password_too_short': 'Password must be at least 6 characters!',
      'confirm_logout': 'Confirm Logout',
      'logout_message': 'Are you sure you want to logout?',
      'yes': 'Yes',
      'no': 'No',
      'admin': 'Admin',
      'user': 'User',
      'tour': 'Tours',
    },
    'vi': {
      'account': 'Tài khoản',
      'edit_profile': 'Chỉnh sửa thông tin',
      'change_password': 'Đổi mật khẩu',
      'dark_mode': 'Chế độ tối',
      'language': 'Ngôn ngữ',
      'vietnamese': 'Tiếng Việt',
      'english': 'English',
      'logout': 'Đăng xuất',
      'full_name': 'Họ và tên',
      'email': 'Email',
      'save': 'Lưu',
      'cancel': 'Hủy',
      'current_password': 'Mật khẩu hiện tại',
      'new_password': 'Mật khẩu mới',
      'confirm_password': 'Xác nhận mật khẩu',
      'update_success': 'Cập nhật thành công!',
      'password_mismatch': 'Mật khẩu không khớp!',
      'password_too_short': 'Mật khẩu phải có ít nhất 6 ký tự!',
      'confirm_logout': 'Xác nhận đăng xuất',
      'logout_message': 'Bạn có chắc muốn đăng xuất?',
      'yes': 'Có',
      'no': 'Không',
      'admin': 'Quản trị viên',
      'user': 'Người dùng',
      'tour': 'Tour',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'vi'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
