import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../auth/login_screen.dart';
import '../../services/auth_service.dart';
import '../../providers/theme_provider.dart';
import '../../providers/locale_provider.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/account_screen_widgets.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    return AccountScreenView(
      user: user,
      isDarkMode: themeProvider.isDarkMode,
      isVietnamese: localeProvider.isVietnamese,
      onToggleTheme: () => themeProvider.toggleTheme(),
      onEditProfile: () => _handleEditProfile(context),
      onChangePassword: () => _handleChangePassword(context),
      onChangeLanguage: () => _handleChangeLanguage(context, localeProvider),
      onLogout: () => _handleLogout(context),
    );
  }

  void _handleEditProfile(BuildContext context) {
    final user = AuthService.currentUser;
    final localizations = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => EditProfileDialog(
        user: user,
        onSave: () {
          // TODO: Cập nhật vào database
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizations.translate('update_success')),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _handleChangePassword(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    showDialog(
      context: context,
      builder: (context) => ChangePasswordDialog(
        onSave: () {
          // TODO: Cập nhật mật khẩu vào database
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(localizations.translate('update_success')),
              backgroundColor: Colors.green,
            ),
          );
        },
      ),
    );
  }

  void _handleChangeLanguage(BuildContext context, LocaleProvider localeProvider) {
    showDialog(
      context: context,
      builder: (context) => LanguageDialog(
        currentLanguage: localeProvider.locale.languageCode,
        onLanguageSelected: (language) => localeProvider.setLocale(language),
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => LogoutConfirmDialog(
        onConfirm: () {
          AuthService.logout();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (route) => false,
          );
        },
      ),
    );
  }
}
