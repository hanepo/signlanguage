import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';

/// Settings Screen
/// Centered "Settings" header, list of setting rows, accessibility toggles,
/// red Logout/Delete account at bottom
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _authService = AuthService();
  bool _notificationsEnabled = true;
  bool _highContrastMode = false;
  bool _largeTextMode = false;
  bool _hapticFeedbackEnabled = true;

  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),
                // Account Section
                _buildSectionTitle('Account', textScaleFactor),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context: context,
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  onTap: () => _showSnackBar(context, 'Edit Profile'),
                  textScaleFactor: textScaleFactor,
                ),
                _buildSettingTile(
                  context: context,
                  icon: Icons.email_outlined,
                  title: 'Email Address',
                  subtitle: 'learner@example.com',
                  onTap: () => _showSnackBar(context, 'Change Email'),
                  textScaleFactor: textScaleFactor,
                ),
                const SizedBox(height: 28),
                // Preferences Section
                _buildSectionTitle('Preferences', textScaleFactor),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  context: context,
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Receive lesson reminders',
                  value: _notificationsEnabled,
                  onChanged: (value) {
                    setState(() => _notificationsEnabled = value);
                  },
                  textScaleFactor: textScaleFactor,
                ),
                _buildSettingTile(
                  context: context,
                  icon: Icons.language_rounded,
                  title: 'Language',
                  subtitle: 'English',
                  onTap: () => _showSnackBar(context, 'Change Language'),
                  textScaleFactor: textScaleFactor,
                ),
                _buildSwitchTile(
                  context: context,
                  icon: Icons.vibration_rounded,
                  title: 'Haptic Feedback',
                  subtitle: 'Vibrate on interactions',
                  value: _hapticFeedbackEnabled,
                  onChanged: (value) {
                    setState(() => _hapticFeedbackEnabled = value);
                  },
                  textScaleFactor: textScaleFactor,
                ),
                const SizedBox(height: 28),
                // Accessibility Section
                _buildSectionTitle('Accessibility', textScaleFactor),
                const SizedBox(height: 12),
                _buildSwitchTile(
                  context: context,
                  icon: Icons.contrast_rounded,
                  title: 'High Contrast Mode',
                  subtitle: 'Enhanced visual clarity',
                  value: _highContrastMode,
                  onChanged: (value) {
                    setState(() => _highContrastMode = value);
                    // TODO: Apply high contrast theme
                    _showSnackBar(
                      context,
                      'High contrast mode ${value ? "enabled" : "disabled"}',
                    );
                  },
                  textScaleFactor: textScaleFactor,
                ),
                _buildSwitchTile(
                  context: context,
                  icon: Icons.text_fields_rounded,
                  title: 'Large Text',
                  subtitle: 'Increase text size',
                  value: _largeTextMode,
                  onChanged: (value) {
                    setState(() => _largeTextMode = value);
                    // TODO: Apply large text scaling
                    _showSnackBar(
                      context,
                      'Large text mode ${value ? "enabled" : "disabled"}',
                    );
                  },
                  textScaleFactor: textScaleFactor,
                ),
                _buildSettingTile(
                  context: context,
                  icon: Icons.accessibility_new_rounded,
                  title: 'Screen Reader',
                  subtitle: 'Configure voice guidance',
                  onTap: () => _showSnackBar(context, 'Screen Reader Settings'),
                  textScaleFactor: textScaleFactor,
                ),
                const SizedBox(height: 28),
                // About Section
                _buildSectionTitle('About', textScaleFactor),
                const SizedBox(height: 12),
                _buildSettingTile(
                  context: context,
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: 'v1.0.0 (Build 1)',
                  onTap: null,
                  textScaleFactor: textScaleFactor,
                ),
                _buildSettingTile(
                  context: context,
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'Read our privacy terms',
                  onTap: () => _showSnackBar(context, 'Privacy Policy'),
                  textScaleFactor: textScaleFactor,
                ),
                _buildSettingTile(
                  context: context,
                  icon: Icons.help_outline_rounded,
                  title: 'Help & Support',
                  subtitle: 'Get assistance',
                  onTap: () => _showSnackBar(context, 'Help & Support'),
                  textScaleFactor: textScaleFactor,
                ),
                const SizedBox(height: 32),
                // Danger Zone - Logout and Delete
                _buildDangerTile(
                  context: context,
                  icon: Icons.logout_rounded,
                  title: 'Logout',
                  onTap: () => _showConfirmDialog(
                    context,
                    'Logout',
                    'Are you sure you want to logout?',
                    () async {
                      await _authService.signOut();
                      if (context.mounted) {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/login',
                          (route) => false,
                        );
                      }
                    },
                  ),
                  textScaleFactor: textScaleFactor,
                ),
                const SizedBox(height: 12),
                _buildDangerTile(
                  context: context,
                  icon: Icons.delete_forever_rounded,
                  title: 'Delete Account',
                  onTap: () => _showConfirmDialog(
                    context,
                    'Delete Account',
                    'This action cannot be undone. All your data will be permanently deleted.',
                    () {
                      // TODO: Implement account deletion
                      _showSnackBar(context, 'Account deletion requested');
                    },
                  ),
                  textScaleFactor: textScaleFactor,
                  isDeletion: true,
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, double textScaleFactor) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18 * textScaleFactor,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0B2B6A),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    required double textScaleFactor,
  }) {
    return Semantics(
      label: '$title, $subtitle',
      button: onTap != null,
      enabled: onTap != null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF0B2B6A).withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0B2B6A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFF0B2B6A), size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 15 * textScaleFactor,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF0B2B6A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13 * textScaleFactor,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF7D7D86),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Color(0xFF7D7D86),
                    size: 16,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required double textScaleFactor,
  }) {
    return Semantics(
      label: '$title, $subtitle, ${value ? "enabled" : "disabled"}',
      toggled: value,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF0B2B6A).withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFF0B2B6A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF0B2B6A), size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15 * textScaleFactor,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0B2B6A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13 * textScaleFactor,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF7D7D86),
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: const Color(0xFF7366FF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDangerTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required double textScaleFactor,
    bool isDeletion = false,
  }) {
    final dangerColor =
        isDeletion ? const Color(0xFFFF3B30) : const Color(0xFFFF8A2B);

    return Semantics(
      label: title,
      button: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: dangerColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: dangerColor.withOpacity(0.3), width: 1),
            ),
            child: Row(
              children: [
                Icon(icon, color: dangerColor, size: 24),
                const SizedBox(width: 14),
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 15 * textScaleFactor,
                    fontWeight: FontWeight.w700,
                    color: dangerColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String title,
    String message,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            title,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0B2B6A),
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: const Color(0xFF7D7D86),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF7D7D86),
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: Text(
                'Confirm',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFF3B30),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
