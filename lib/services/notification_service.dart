import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_constants.dart';

part 'notification_service.g.dart';

/// Service xử lý local notifications
@riverpod
NotificationService notificationService(NotificationServiceRef ref) {
  return NotificationService();
}

class NotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  /// Khởi tạo notification service
  Future<bool> initialize() async {
    if (_initialized) return true;

    // Initialize timezone
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Ho_Chi_Minh'));

    // Request permission
    final status = await Permission.notification.request();
    if (!status.isGranted) {
      return false;
    }

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Create notification channel for Android
    await _createNotificationChannel();

    _initialized = true;
    return true;
  }

  /// Tạo notification channel cho Android
  Future<void> _createNotificationChannel() async {
    const androidChannel = AndroidNotificationChannel(
      AppConstants.checkinReminderChannelId,
      AppConstants.checkinReminderChannelName,
      description: AppConstants.checkinReminderChannelDescription,
      importance: Importance.high,
      playSound: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  /// Xử lý khi user tap vào notification
  void _onNotificationTapped(NotificationResponse response) {
    // Có thể navigate đến màn hình check-in
    // TODO: Implement navigation logic
  }

  /// Lên lịch nhắc nhở check-in hàng ngày
  Future<void> scheduleDailyCheckinReminder({
    required int hour,
    required int minute,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    // Hủy reminder cũ nếu có
    await cancelCheckinReminder();

    // Tạo thời gian reminder (hôm nay)
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Nếu thời gian đã qua trong ngày hôm nay, lên lịch cho ngày mai
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // Lên lịch notification hàng ngày
    await _notifications.zonedSchedule(
      AppConstants.checkinReminderNotificationId,
      'Nhắc nhở Check-in',
      'Đừng quên check-in hôm nay để đảm bảo an toàn nhé!',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.checkinReminderChannelId,
          AppConstants.checkinReminderChannelName,
          channelDescription: AppConstants.checkinReminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Lặp lại mỗi ngày vào cùng giờ
    );
  }

  /// Hủy reminder check-in
  Future<void> cancelCheckinReminder() async {
    await _notifications.cancel(AppConstants.checkinReminderNotificationId);
  }

  /// Kiểm tra xem notification có được bật không
  Future<bool> isNotificationEnabled() async {
    final status = await Permission.notification.status;
    return status.isGranted;
  }

  /// Hiển thị notification ngay lập tức (test)
  Future<void> showInstantNotification({
    required String title,
    required String body,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch % 100000,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.checkinReminderChannelId,
          AppConstants.checkinReminderChannelName,
          channelDescription: AppConstants.checkinReminderChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}
