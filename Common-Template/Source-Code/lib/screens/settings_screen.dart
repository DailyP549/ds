import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/edit_profile_dialog.dart';
import '../widgets/section_title.dart';

/// Editable farmer profile, appearance preference and demo data reset.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final FarmController controller;

  Future<void> _openEditProfile(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (_) => EditProfileDialog(
        initialName: controller.farmerName,
        initialLocation: controller.location,
        initialLanguage: controller.language,
        onSave: (name, location, language) {
          controller.updateProfile(
            farmerName: name,
            location: location,
            language: language,
          );
        },
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the sample crops, tasks, transactions and profile. '
          'Your theme preference will stay the same.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-reset-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await controller.resetToDemoData();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Demo data restored')),
      );
  }

  Future<void> _copyBackup(BuildContext context) async {
    final json = controller.exportJson();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Backup JSON copied to clipboard')),
      );
  }

  Future<void> _openRestoreDialog(BuildContext context) async {
    final textController = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final raw = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Restore from JSON'),
        content: TextField(
          key: const Key('restore-json-field'),
          controller: textController,
          minLines: 4,
          maxLines: 8,
          decoration: const InputDecoration(
            labelText: 'Backup JSON',
            hintText: 'Paste a backup copied from AgriSmart...',
            alignLabelWithHint: true,
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('restore-json-submit'),
            onPressed: () =>
                Navigator.of(dialogContext).pop(textController.text),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
    textController.dispose();
    if (raw == null || raw.trim().isEmpty) return;
    final ok = await controller.importJson(raw);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ok
                ? 'Backup restored successfully'
                : 'Invalid JSON backup — nothing changed',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Settings'),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const _IconBadge(icon: Icons.person_outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Farmer profile',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.5,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      key: const Key('edit-profile-button'),
                      onPressed: () => _openEditProfile(context),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _ProfileRow(
                  icon: Icons.badge_outlined,
                  label: 'Name',
                  value: controller.farmerName,
                ),
                _ProfileRow(
                  icon: Icons.location_on_outlined,
                  label: 'Location',
                  value: controller.location,
                ),
                _ProfileRow(
                  icon: Icons.translate,
                  label: 'Language',
                  value: controller.language,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const _IconBadge(icon: Icons.palette_outlined),
                    const SizedBox(width: 10),
                    Text(
                      'Appearance',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Choose how AgriSmart looks on this device.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    key: const Key('theme-mode-selector'),
                    showSelectedIcon: false,
                    segments: const <ButtonSegment<ThemeMode>>[
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                    ],
                    selected: <ThemeMode>{controller.themeMode},
                    onSelectionChanged: (selection) {
                      controller.setThemeMode(selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    const _IconBadge(icon: Icons.backup_outlined),
                    const SizedBox(width: 10),
                    Text(
                      'Offline backup',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Copy or restore all your farm records as JSON.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('copy-backup-button'),
                        onPressed: () => _copyBackup(context),
                        icon: const Icon(Icons.copy_outlined, size: 17),
                        label: const Text('Copy JSON'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('restore-backup-button'),
                        onPressed: () => _openRestoreDialog(context),
                        icon: const Icon(Icons.restore_page_outlined, size: 17),
                        label: const Text('Restore'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          key: const Key('reset-demo-button'),
          onPressed: () => _confirmReset(context),
          icon: const Icon(Icons.restore, size: 18),
          label: const Text('Reset demo data'),
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'AgriSmart version 1.0',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Demo profile details can be customized when account and cloud '
          'services are connected.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Crops, tasks, finances, profile and theme are stored on this device.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 19, color: colors.primary),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 17, color: colors.onSurfaceVariant),
          const SizedBox(width: 7),
          SizedBox(
            width: 68,
            child: Text(
              label,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12.5,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
