import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repository.dart';
import '../../state/providers.dart';
import '../../util/format.dart';
import '../common.dart';
import '../help.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(repositoryProvider);
    final reminderOn = ref.watch(settingProvider(SettingKey.reminderEnabled)).value == 'true';
    final reminderTime = ref.watch(settingProvider(SettingKey.reminderTime)).value ?? '21:00';
    final lockOn = ref.watch(settingProvider(SettingKey.lockEnabled)).value == 'true';
    final lastBackup = DateTime.tryParse(ref.watch(settingProvider(SettingKey.lastBackupAt)).value ?? '');
    final themeMode = ref.watch(settingProvider(SettingKey.themeMode)).value ?? 'system';

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan'), actions: const [HelpButton(Help.settings)]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 56),
        children: [
          const SectionHeader('Tampilan'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 'system', label: Text('Otomatis')),
                ButtonSegment(value: 'light', label: Text('Terang')),
                ButtonSegment(value: 'dark', label: Text('Gelap')),
              ],
              selected: {themeMode},
              onSelectionChanged: (v) => repo.setSetting(SettingKey.themeMode, v.first),
            ),
          ),
          const SectionHeader('Anggaran'),
          _Group([
            _NavRow(
              icon: Icons.category_outlined,
              title: 'Kelompok & pos anggaran',
              onTap: () => context.push('/settings/envelopes'),
            ),
            _NavRow(
              icon: Icons.edit_note_rounded,
              title: 'Rencana gaji & alokasi',
              onTap: () => context.push('/settings/plan'),
            ),
            _NavRow(
              icon: Icons.account_balance_outlined,
              title: 'Tujuan transfer',
              onTap: () => context.push('/settings/destinations'),
            ),
          ]),
          const SectionHeader('Pengingat & keamanan'),
          _Group([
            SwitchListTile(
              secondary: IconBadge(Icons.notifications_outlined),
              title: const Text('Pengingat harian'),
              subtitle: reminderOn ? null : const Text('Mati'),
              value: reminderOn,
              onChanged: (v) async {
                if (v) await ref.read(reminderProvider).requestPermission();
                await repo.setSetting(SettingKey.reminderEnabled, '$v');
              },
            ),
            if (reminderOn)
              ListTile(
                leading: const SizedBox(width: 40),
                title: const Text('Jam'),
                trailing: Text(reminderTime, style: Theme.of(context).textTheme.titleMedium),
                onTap: () async {
                  final parts = reminderTime.split(':');
                  final t = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay(hour: int.tryParse(parts[0]) ?? 21, minute: int.tryParse(parts[1]) ?? 0),
                  );
                  if (t == null) return;
                  String two(int x) => x.toString().padLeft(2, '0');
                  await repo.setSetting(SettingKey.reminderTime, '${two(t.hour)}:${two(t.minute)}');
                },
              ),
            SwitchListTile(
              secondary: IconBadge(Icons.fingerprint_rounded),
              title: const Text('Kunci aplikasi'),
              subtitle: const Text('Sidik jari / PIN HP'),
              value: lockOn,
              onChanged: (v) async {
                final lock = ref.read(appLockProvider);
                if (v) {
                  if (!await lock.isSupported()) {
                    if (context.mounted) showMessage(context, 'HP ini belum mengatur sidik jari/PIN layar.');
                    return;
                  }
                  if (!await lock.authenticate()) return;
                }
                await repo.setSetting(SettingKey.lockEnabled, '$v');
              },
            ),
          ]),
          const SectionHeader('Data'),
          _Group([
            _NavRow(
              icon: Icons.backup_outlined,
              title: 'Backup & pulihkan',
              subtitle: lastBackup == null ? 'Belum pernah backup' : 'Terakhir ${formatDateTime(lastBackup)}',
              warn: lastBackup == null,
              onTap: () => context.push('/settings/backup'),
            ),
            _NavRow(
              icon: Icons.history_toggle_off_rounded,
              title: 'Data lebih dari 1 tahun',
              onTap: () => context.push('/settings/retention'),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Text(
              'Asisten Keuangan Bulanan · v1.0.0\nData tersimpan hanya di HP ini. Rajin-rajin backup ya.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rows grouped in one rounded card.
class _Group extends StatelessWidget {
  const _Group(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(children: children),
  );
}

class _NavRow extends StatelessWidget {
  const _NavRow({required this.icon, required this.title, required this.onTap, this.subtitle, this.warn = false});
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool warn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: IconBadge(icon),
      title: Text(title),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              style: warn ? TextStyle(color: scheme.error, fontWeight: FontWeight.w600) : null,
            ),
      trailing: Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
      onTap: onTap,
    );
  }
}
