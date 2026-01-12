/// Các hằng số dùng chung trong ứng dụng
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Safety Check-in';
  static const String appVersion = '1.0.0';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String profileSubCollection = 'profile';
  static const String contactsSubCollection = 'contacts';
  static const String checkinsSubCollection = 'checkins';

  // Check-in Settings
  static const int defaultCheckinReminderHour = 8;
  static const int defaultCheckinReminderMinute = 0;
  static const int maxDaysWithoutCheckin = 3; // Số ngày không check-in trước khi cảnh báo
  static const int maxContacts = 5; // Số lượng người thân tối đa

  // Notification IDs
  static const int checkinReminderNotificationId = 1;
  static const String checkinReminderChannelId = 'checkin_reminder';
  static const String checkinReminderChannelName = 'Nhắc nhở Check-in';
  static const String checkinReminderChannelDescription = 'Nhắc nhở bạn check-in hàng ngày';

  // Storage Paths
  static const String profileImagesPath = 'profile_images';
}
