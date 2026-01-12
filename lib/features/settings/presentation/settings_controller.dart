import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/services/notification_service.dart';

part 'settings_controller.g.dart';

/// Controller quản lý settings
@riverpod
class SettingsController extends _$SettingsController {
  @override
  FutureOr<void> build() {
    // Không cần initial state
  }

  /// Bật/tắt notification
  Future<void> setNotificationEnabled(bool enabled) async {
    final notificationService = ref.read(notificationServiceProvider);
    if (enabled) {
      await notificationService.initialize();
      // Schedule reminder với thời gian mặc định nếu chưa có
      await notificationService.scheduleDailyCheckinReminder(
        hour: 8,
        minute: 0,
      );
    } else {
      await notificationService.cancelCheckinReminder();
    }
  }

  /// Thiết lập thời gian nhắc nhở
  Future<void> setReminderTime({
    required int hour,
    required int minute,
  }) async {
    final notificationService = ref.read(notificationServiceProvider);
    await notificationService.initialize();
    await notificationService.scheduleDailyCheckinReminder(
      hour: hour,
      minute: minute,
    );
  }
}
