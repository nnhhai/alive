import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_constants.dart';
import 'package:safety_checkin/core/constants/app_strings.dart';
import 'package:safety_checkin/features/auth/presentation/auth_controller.dart';
import 'package:safety_checkin/features/settings/presentation/settings_controller.dart';
import 'package:safety_checkin/services/notification_service.dart';

part 'settings_screen.g.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  TimeOfDay? _reminderTime;

  @override
  void initState() {
    super.initState();
    // Load saved reminder time
    _loadReminderTime();
  }

  Future<void> _loadReminderTime() async {
    // TODO: Load from shared preferences or Firestore
    setState(() {
      _reminderTime = const TimeOfDay(
        hour: AppConstants.defaultCheckinReminderHour,
        minute: AppConstants.defaultCheckinReminderMinute,
      );
    });
  }

  Future<void> _selectReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ??
          const TimeOfDay(
            hour: AppConstants.defaultCheckinReminderHour,
            minute: AppConstants.defaultCheckinReminderMinute,
          ),
    );

    if (picked != null) {
      setState(() {
        _reminderTime = picked;
      });

      // Save và schedule notification
      final settingsController = ref.read(settingsControllerProvider.notifier);
      await settingsController.setReminderTime(
        hour: picked.hour,
        minute: picked.minute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationEnabled = ref.watch(notificationEnabledProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: ListView(
        children: [
          // Notifications section
          ListTile(
            leading: const Icon(Icons.notifications),
            title: const Text(AppStrings.notifications),
            subtitle: const Text(AppStrings.enableNotifications),
            trailing: Switch(
              value: notificationEnabled.value ?? false,
              onChanged: (value) async {
                final settingsController =
                    ref.read(settingsControllerProvider.notifier);
                await settingsController.setNotificationEnabled(value);
              },
            ),
          ),
          const Divider(),

          // Reminder time
          ListTile(
            leading: const Icon(Icons.access_time),
            title: const Text(AppStrings.checkinReminderTime),
            subtitle: Text(
              _reminderTime != null
                  ? '${_reminderTime!.hour.toString().padLeft(2, '0')}:${_reminderTime!.minute.toString().padLeft(2, '0')}'
                  : 'Chưa thiết lập',
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: _selectReminderTime,
          ),
          const Divider(),

          // Check-in history
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text(AppStrings.checkinHistory),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => context.push('/checkin-history'),
          ),
          const Divider(),

          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              AppStrings.logout,
              style: TextStyle(color: Colors.red),
            ),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Đăng xuất'),
                  content: const Text('Bạn có chắc muốn đăng xuất?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text(AppStrings.cancel),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text(
                        AppStrings.logout,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );

              if (confirmed == true && mounted) {
                final authController = ref.read(authControllerProvider.notifier);
                await authController.logout();
                if (mounted) {
                  context.go('/login');
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

/// Provider để check notification enabled
@riverpod
FutureOr<bool?> notificationEnabled(NotificationEnabledRef ref) async {
  final notificationService = ref.read(notificationServiceProvider);
  return notificationService.isNotificationEnabled();
}
