import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _pushNotifs = true;
  bool _emailNotifs = false;
  bool _showActivity = true;
  bool _personalizedAds = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader('Account'),
            _buildSettingsTile(context, 'Change Password',
                Icons.lock_outline_rounded, () {}),
            _buildSettingsTile(
                context, 'Email Address', Icons.mail_outline_rounded, () {}),
            _buildSettingsTile(
                context, 'Phone Number', Icons.phone_outlined, () {}),

            _sectionHeader('Notifications'),
            _buildSwitchTile(
              'Push Notifications',
              Icons.notifications_outlined,
              _pushNotifs,
              (v) => setState(() => _pushNotifs = v),
            ),
            _buildSwitchTile(
              'Email Notifications',
              Icons.mail_outline_rounded,
              _emailNotifs,
              (v) => setState(() => _emailNotifs = v),
            ),

            _sectionHeader('Privacy'),
            _buildSwitchTile(
              'Show Activity Status',
              Icons.visibility_outlined,
              _showActivity,
              (v) => setState(() => _showActivity = v),
            ),
            _buildSwitchTile(
              'Personalized Ads',
              Icons.ads_click_outlined,
              _personalizedAds,
              (v) => setState(() => _personalizedAds = v),
            ),
            _buildSettingsTile(
                context, 'Blocked Accounts', Icons.block_rounded, () {}),

            _sectionHeader('Data'),
            _buildSettingsTile(
                context, 'Download My Data', Icons.download_outlined, () {}),
            _buildSettingsTile(
              context,
              'Delete Account',
              Icons.delete_forever_outlined,
              () => _confirmDelete(context),
              color: Colors.red,
            ),

            const SizedBox(height: 32),
            Center(
              child: Text(
                'Pinboard v1.0.0',
                style: const TextStyle(color: AppTheme.textLight, fontSize: 12),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppTheme.textLight,
            letterSpacing: 1.2,
          ),
        ),
      );

  Widget _buildSettingsTile(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    return Container(
      color: Colors.white,
      child: ListTile(
        leading:
            Icon(icon, color: color ?? AppTheme.textDark, size: 22),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: color ?? AppTheme.textDark,
            fontSize: 15,
          ),
        ),
        trailing: const Icon(Icons.chevron_right_rounded,
            color: AppTheme.textLight),
        onTap: onTap,
      ),
    );
  }

  Widget _buildSwitchTile(
    String label,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return Container(
      color: Colors.white,
      child: SwitchListTile(
        secondary: Icon(icon, color: AppTheme.textDark, size: 22),
        title: Text(
          label,
          style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
              fontSize: 15),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primary,
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Account?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text(
            'This action is permanent and cannot be undone. All your pins and data will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textMid)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AppProvider>().logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
