import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../l10n/gen/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_color_theme.dart';

String _colorThemeLabel(AppLocalizations t, AppColorTheme c) {
  switch (c) {
    case AppColorTheme.teal:
      return t.colorTeal;
    case AppColorTheme.indigo:
      return t.colorIndigo;
    case AppColorTheme.purple:
      return t.colorPurple;
    case AppColorTheme.orange:
      return t.colorOrange;
    case AppColorTheme.rose:
      return t.colorRose;
    case AppColorTheme.green:
      return t.colorGreen;
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  late final TextEditingController _nameController;
  String _version = '';
  PermissionStatus? _notifStatus;
  PermissionStatus? _batteryStatus;
  int? _pendingCount;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final settings = context.read<SettingsProvider>();
    _nameController = TextEditingController(text: settings.userName);
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = info.version);
    });
    _refreshReminderStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when returning from system settings.
    if (state == AppLifecycleState.resumed) {
      _refreshReminderStatus();
    }
  }

  void _refreshReminderStatus() {
    if (!NotificationService.isSupported) return;
    _refreshNotifStatus();
    _refreshBatteryStatus();
    _refreshPendingCount();
  }

  Future<void> _refreshPendingCount() async {
    final count = await NotificationService.instance.pendingCount();
    if (mounted) setState(() => _pendingCount = count);
  }

  Future<void> _refreshNotifStatus() async {
    final status = await Permission.notification.status;
    if (mounted) setState(() => _notifStatus = status);
  }

  Future<void> _refreshBatteryStatus() async {
    final status = await Permission.ignoreBatteryOptimizations.status;
    if (mounted) setState(() => _batteryStatus = status);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(t.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionLabel(t.profileSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: t.nameLabel,
                  hintText: t.namePlaceholder,
                  border: InputBorder.none,
                ),
                onChanged: (v) => context.read<SettingsProvider>().setUserName(v),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(t.languageSection),
          Card(
            child: Column(
              children: [
                RadioListTile<Locale>(
                  title: Text(t.languageArabic),
                  value: const Locale('ar'),
                  groupValue: settings.locale,
                  onChanged: (l) => l == null
                      ? null
                      : context.read<SettingsProvider>().setLocale(l),
                ),
                RadioListTile<Locale>(
                  title: Text(t.languageEnglish),
                  value: const Locale('en'),
                  groupValue: settings.locale,
                  onChanged: (l) => l == null
                      ? null
                      : context.read<SettingsProvider>().setLocale(l),
                ),
                RadioListTile<Locale>(
                  title: Text(t.languageGerman),
                  value: const Locale('de'),
                  groupValue: settings.locale,
                  onChanged: (l) => l == null
                      ? null
                      : context.read<SettingsProvider>().setLocale(l),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(t.colorThemeSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Wrap(
                spacing: 14,
                runSpacing: 10,
                children: AppColorTheme.values.map((c) {
                  final selected = settings.colorTheme == c;
                  return GestureDetector(
                    onTap: () => context.read<SettingsProvider>().setColorTheme(c),
                    child: Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: c.seed,
                            shape: BoxShape.circle,
                            border: selected
                                ? Border.all(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    width: 3)
                                : null,
                          ),
                          child: selected
                              ? const Icon(Icons.check, color: Colors.white, size: 18)
                              : null,
                        ),
                        const SizedBox(height: 4),
                        Text(_colorThemeLabel(t, c), style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(t.appearanceSection),
          Card(
            child: Column(
              children: [
                RadioListTile<ThemeMode>(
                  title: Text(t.themeSystem),
                  value: ThemeMode.system,
                  groupValue: settings.themeMode,
                  onChanged: (m) => m == null
                      ? null
                      : context.read<SettingsProvider>().setThemeMode(m),
                ),
                RadioListTile<ThemeMode>(
                  title: Text(t.themeLight),
                  value: ThemeMode.light,
                  groupValue: settings.themeMode,
                  onChanged: (m) => m == null
                      ? null
                      : context.read<SettingsProvider>().setThemeMode(m),
                ),
                RadioListTile<ThemeMode>(
                  title: Text(t.themeDark),
                  value: ThemeMode.dark,
                  groupValue: settings.themeMode,
                  onChanged: (m) => m == null
                      ? null
                      : context.read<SettingsProvider>().setThemeMode(m),
                ),
              ],
            ),
          ),
          if (NotificationService.isSupported) ...[
            const SizedBox(height: 20),
            _SectionLabel(t.notificationsSection),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(t.notificationsEnabled),
                    value: settings.notificationsEnabled,
                    onChanged: (v) =>
                        context.read<SettingsProvider>().setNotificationsEnabled(v),
                  ),
                  ListTile(
                    leading: Icon(
                      _notifStatus == PermissionStatus.granted
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      color: _notifStatus == PermissionStatus.granted
                          ? Colors.green
                          : Colors.red,
                    ),
                    title: Text(t.notificationStatusLabel),
                    subtitle: Text(_notifStatusLabel(t)),
                    onTap: () async {
                      if (_notifStatus == PermissionStatus.permanentlyDenied) {
                        await openAppSettings();
                      } else {
                        await Permission.notification.request();
                      }
                      _refreshNotifStatus();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.settings_applications_outlined),
                    title: Text(t.openNotificationSettings),
                    onTap: () => openAppSettings(),
                  ),
                  ListTile(
                    leading: Icon(
                      _batteryStatus == PermissionStatus.granted
                          ? Icons.battery_charging_full
                          : Icons.battery_alert_outlined,
                      color: _batteryStatus == PermissionStatus.granted
                          ? Colors.green
                          : Colors.red,
                    ),
                    title: Text(t.batteryOptimizationLabel),
                    subtitle: Text(
                      _batteryStatus == PermissionStatus.granted
                          ? t.batteryOptimizationGranted
                          : '${t.batteryOptimizationNotGranted}\n${t.batteryOptimizationHint}',
                    ),
                    isThreeLine: _batteryStatus != PermissionStatus.granted,
                    onTap: () async {
                      await Permission.ignoreBatteryOptimizations.request();
                      _refreshBatteryStatus();
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      t.batteryOptimizationOemHint,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.pending_actions_outlined),
                    title: Text(t.pendingRemindersLabel),
                    subtitle: Text(_pendingCount == null
                        ? '…'
                        : t.pendingRemindersCount(_pendingCount!)),
                    trailing: IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _refreshPendingCount,
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(t.testNotificationButton),
                    onTap: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await NotificationService.instance.showTestNotification(
                            t.testNotificationTitle, t.testNotificationBody);
                        messenger.showSnackBar(
                          SnackBar(content: Text(t.testNotificationSent)),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text(t.testNotificationFailed(e.toString()))),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
          if (_version.isNotEmpty) ...[
            const SizedBox(height: 20),
            _SectionLabel(t.aboutSection),
            Card(
              child: ListTile(
                title: Text(t.appVersion),
                trailing: Text(_version),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _notifStatusLabel(AppLocalizations t) {
    switch (_notifStatus) {
      case PermissionStatus.granted:
        return t.notifStatusGranted;
      case PermissionStatus.permanentlyDenied:
        return t.notifStatusPermanentlyDenied;
      case PermissionStatus.denied:
      case PermissionStatus.restricted:
      case PermissionStatus.limited:
        return t.notifStatusDenied;
      default:
        return t.notifStatusUnknown;
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
      ),
    );
  }
}
