import 'package:flutter/material.dart';
import '../../../models/user.dart';
import '../../../l10n/app_localizations.dart';

// Main View Widget
class AccountScreenView extends StatelessWidget {
  final User? user;
  final bool isDarkMode;
  final bool isVietnamese;
  final VoidCallback onToggleTheme;
  final VoidCallback onEditProfile;
  final VoidCallback onChangePassword;
  final VoidCallback onChangeLanguage;
  final VoidCallback onLogout;

  const AccountScreenView({
    super.key,
    required this.user,
    required this.isDarkMode,
    required this.isVietnamese,
    required this.onToggleTheme,
    required this.onEditProfile,
    required this.onChangePassword,
    required this.onChangeLanguage,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(localizations.translate('account')),
        elevation: 0,
      ),
      body: Column(
        children: [
          UserProfileHeader(user: user),
          const SizedBox(height: 8),
          ProfileMenuItem(
            icon: Icons.edit,
            title: localizations.translate('edit_profile'),
            onTap: onEditProfile,
          ),
          ProfileMenuItem(
            icon: Icons.lock,
            title: localizations.translate('change_password'),
            onTap: onChangePassword,
          ),
          const Divider(height: 1),
          ThemeToggleItem(
            isDarkMode: isDarkMode,
            onToggle: onToggleTheme,
          ),
          LanguageMenuItem(
            isVietnamese: isVietnamese,
            onTap: onChangeLanguage,
          ),
          const SizedBox(height: 16),
          LogoutButton(onLogout: onLogout),
        ],
      ),
    );
  }
}

// User Profile Header Widget
class UserProfileHeader extends StatelessWidget {
  final User? user;

  const UserProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: Colors.blue[100],
            child: Icon(Icons.person, size: 50, color: Colors.blue[800]),
          ),
          const SizedBox(height: 16),
          Text(
            user?.name ?? localizations.translate('user'),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            user?.email ?? 'email@example.com',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          UserRoleBadge(role: user?.role),
        ],
      ),
    );
  }
}

// User Role Badge Widget
class UserRoleBadge extends StatelessWidget {
  final UserRole? role;

  const UserRoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blue[100],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getRoleText(role, localizations),
        style: TextStyle(
          fontSize: 12,
          color: Colors.blue[800],
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getRoleText(UserRole? role, AppLocalizations localizations) {
    if (role == null) return 'User';
    switch (role) {
      case UserRole.admin:
        return localizations.translate('admin');
      case UserRole.manager:
        return 'Manager';
      case UserRole.customer:
        return localizations.translate('user');
    }
  }
}

// Profile Menu Item Widget
class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }
}

// Theme Toggle Item Widget
class ThemeToggleItem extends StatelessWidget {
  final bool isDarkMode;
  final VoidCallback onToggle;

  const ThemeToggleItem({
    super.key,
    required this.isDarkMode,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return SwitchListTile(
      secondary: Icon(
        isDarkMode ? Icons.dark_mode : Icons.light_mode,
      ),
      title: Text(localizations.translate('dark_mode')),
      value: isDarkMode,
      onChanged: (value) => onToggle(),
    );
  }
}

// Language Menu Item Widget
class LanguageMenuItem extends StatelessWidget {
  final bool isVietnamese;
  final VoidCallback onTap;

  const LanguageMenuItem({
    super.key,
    required this.isVietnamese,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return ListTile(
      leading: const Icon(Icons.language),
      title: Text(localizations.translate('language')),
      subtitle: Text(
        isVietnamese 
          ? localizations.translate('vietnamese')
          : localizations.translate('english'),
        style: const TextStyle(fontSize: 12),
      ),
      onTap: onTap,
    );
  }
}

// Logout Button Widget
class LogoutButton extends StatelessWidget {
  final VoidCallback onLogout;

  const LogoutButton({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: onLogout,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          icon: const Icon(Icons.logout),
          label: Text(
            localizations.translate('logout'),
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}

// Edit Profile Dialog
class EditProfileDialog extends StatelessWidget {
  final User? user;
  final VoidCallback onSave;

  const EditProfileDialog({
    super.key,
    required this.user,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final nameController = TextEditingController(text: user?.name ?? '');

    return AlertDialog(
      title: Text(localizations.translate('edit_profile')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: localizations.translate('full_name'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: TextEditingController(text: user?.email ?? ''),
              decoration: InputDecoration(
                labelText: localizations.translate('email'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.email),
              ),
              enabled: false,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(localizations.translate('cancel')),
        ),
        ElevatedButton(
          onPressed: onSave,
          child: Text(localizations.translate('save')),
        ),
      ],
    );
  }
}

// Change Password Dialog
class ChangePasswordDialog extends StatefulWidget {
  final VoidCallback onSave;

  const ChangePasswordDialog({super.key, required this.onSave});

  @override
  State<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<ChangePasswordDialog> {
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool obscureCurrent = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(localizations.translate('change_password')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentPasswordController,
              decoration: InputDecoration(
                labelText: localizations.translate('current_password'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(obscureCurrent ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => obscureCurrent = !obscureCurrent),
                ),
              ),
              obscureText: obscureCurrent,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: newPasswordController,
              decoration: InputDecoration(
                labelText: localizations.translate('new_password'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(obscureNew ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => obscureNew = !obscureNew),
                ),
              ),
              obscureText: obscureNew,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPasswordController,
              decoration: InputDecoration(
                labelText: localizations.translate('confirm_password'),
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  icon: Icon(obscureConfirm ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                ),
              ),
              obscureText: obscureConfirm,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(localizations.translate('cancel')),
        ),
        ElevatedButton(
          onPressed: () {
            if (newPasswordController.text != confirmPasswordController.text) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations.translate('password_mismatch')),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            if (newPasswordController.text.length < 6) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations.translate('password_too_short')),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            widget.onSave();
          },
          child: Text(localizations.translate('save')),
        ),
      ],
    );
  }
}

// Language Selection Dialog
class LanguageDialog extends StatelessWidget {
  final String currentLanguage;
  final ValueChanged<String> onLanguageSelected;

  const LanguageDialog({
    super.key,
    required this.currentLanguage,
    required this.onLanguageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(localizations.translate('language')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioListTile<String>(
            title: Text(localizations.translate('vietnamese')),
            value: 'vi',
            groupValue: currentLanguage,
            onChanged: (value) {
              if (value != null) {
                onLanguageSelected(value);
                Navigator.pop(context);
              }
            },
          ),
          RadioListTile<String>(
            title: Text(localizations.translate('english')),
            value: 'en',
            groupValue: currentLanguage,
            onChanged: (value) {
              if (value != null) {
                onLanguageSelected(value);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }
}

// Logout Confirmation Dialog
class LogoutConfirmDialog extends StatelessWidget {
  final VoidCallback onConfirm;

  const LogoutConfirmDialog({super.key, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(localizations.translate('confirm_logout')),
      content: Text(localizations.translate('logout_message')),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(localizations.translate('no')),
        ),
        ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: Text(localizations.translate('yes')),
        ),
      ],
    );
  }
}
