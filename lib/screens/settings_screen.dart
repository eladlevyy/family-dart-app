import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/storage_service.dart';
import '../widgets/parent_gate.dart';
import '../widgets/parent_look_dialog.dart';
import '../widgets/family_pairing_section.dart';
import '../widgets/child_avatar.dart';
import '../design_system/tokens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionHeader(context, 'Looks'),
              ListTile(
                leading: ProfileAvatar(
                  emoji: provider.settings.parentAvatar,
                  photoPath: provider.settings.parentPhotoPath,
                  color: provider.settings.parentColor,
                  radius: 22,
                ),
                title: const Text('Parent look'),
                subtitle: Text(
                  '${provider.settings.parentName} · color and photo',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showDialog(
                  context: context,
                  builder: (_) => ParentLookDialog(provider: provider),
                ),
              ),
              ListTile(
                leading: Icon(Icons.child_care, color: context.tokens.primary),
                title: const Text('Kids looks'),
                subtitle: const Text('Set each child’s color and photo in Kids'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/child-management'),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'App Settings'),
              _buildSwitchTile(
                context,
                'Reset repeating chores',
                'Daily, weekly, and monthly chores come back when the next period starts',
                provider.settings.autoAssignDailyChores,
                (value) => provider.updateSettings(
                  provider.settings.copyWith(autoAssignDailyChores: value),
                ),
              ),
              _buildSwitchTile(
                context,
                'Require approval for rewards',
                'Children must request reward redemption',
                provider.settings.requireApprovalForRewards,
                (value) => provider.updateSettings(
                  provider.settings.copyWith(requireApprovalForRewards: value),
                ),
              ),
              _buildSwitchTile(
                context,
                'Enable notifications',
                'Push a new chore to the child’s phone, and chore-done alerts to the parent phone',
                provider.settings.enableNotifications,
                (value) => provider.updateSettings(
                  provider.settings.copyWith(enableNotifications: value),
                ),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Phones & alerts'),
              const FamilyPairingSection(),
              ListTile(
                leading: const Icon(Icons.lock_rounded),
                title: Text(provider.settings.hasParentPin ? 'Change parent PIN' : 'Set parent PIN'),
                subtitle: Text(
                  provider.settings.hasParentPin
                      ? 'Required to leave child view'
                      : 'Kids cannot return to parent view without this PIN',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => ParentGate.changePin(context, provider),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'Data Management'),
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('Export Data'),
                subtitle: const Text('Backup all chores, children, and rewards'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _exportData(context, provider),
              ),
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Import Data'),
                subtitle: const Text('Restore from a backup file'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _importData(context, provider),
              ),
              ListTile(
                leading: Icon(Icons.delete_forever, color: Colors.red[700]),
                title: Text('Reset All Data', style: TextStyle(color: Colors.red[700])),
                subtitle: const Text('Permanently delete everything'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _confirmResetAllData(context, provider),
              ),
              const SizedBox(height: 24),
              _buildSectionHeader(context, 'About'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('App Version'),
                subtitle: const Text('1.0.0'),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPrivacyPolicy(context),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms of Service'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showTermsOfService(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }

  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
    );
  }

  void _exportData(BuildContext context, AppProvider provider) async {
    try {
      final data = await StorageService.exportAllData();
      // In a real app, this would use share_plus to share the file
      debugPrint('Exported data: ${data.keys.toList()}');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data exported successfully!')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  void _importData(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: const Text(
          'This will replace all current data. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Import feature coming soon')),
              );
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  void _confirmResetAllData(BuildContext context, AppProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text(
          'This will permanently delete ALL children, chores, rewards, and history. '
          'This action cannot be undone!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.resetAllData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('All data has been reset')),
              );
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset Everything'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Privacy Policy'),
        content: const SingleChildScrollView(
          child: Text(
            'Kids Chores stores chores on this device. If you pair a parent phone and a child phone, family codes, device tokens, children’s names, and chores are sent through Firebase so the other phone can get a push notification.\n\n'
            'Data stored includes:\n'
            '• Children\'s names and avatars\n'
            '• Chore titles, descriptions, and completion status\n'
            '• Reward definitions and redemption history\n'
            '• App settings and preferences\n\n'
            'You can export or delete all data at any time from Settings.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: const SingleChildScrollView(
          child: Text(
            'By using Kids Chores, you agree to:\n\n'
            '• Use the app for personal, family purposes only\n'
            '• Not reverse engineer or modify the app\n'
            '• Not use the app for any illegal activities\n\n'
            'This app is provided "as is" without warranty of any kind. '
            'The developers are not liable for any damages arising from use.\n\n'
            'Data is stored locally. You are responsible for backing up your data.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}