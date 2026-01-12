/// Các chuỗi text dùng trong ứng dụng (tiếng Việt)
class AppStrings {
  AppStrings._();

  // Common
  static const String loading = 'Đang tải...';
  static const String error = 'Có lỗi xảy ra';
  static const String retry = 'Thử lại';
  static const String save = 'Lưu';
  static const String cancel = 'Hủy';
  static const String delete = 'Xóa';
  static const String edit = 'Chỉnh sửa';
  static const String add = 'Thêm';
  static const String confirm = 'Xác nhận';
  static const String logout = 'Đăng xuất';

  // Auth
  static const String login = 'Đăng nhập';
  static const String register = 'Đăng ký';
  static const String email = 'Email';
  static const String password = 'Mật khẩu';
  static const String confirmPassword = 'Xác nhận mật khẩu';
  static const String forgotPassword = 'Quên mật khẩu?';
  static const String dontHaveAccount = 'Chưa có tài khoản?';
  static const String alreadyHaveAccount = 'Đã có tài khoản?';

  // Profile
  static const String profile = 'Hồ sơ';
  static const String name = 'Họ và tên';
  static const String age = 'Tuổi';
  static const String address = 'Địa chỉ';
  static const String profilePicture = 'Ảnh đại diện';
  static const String editProfile = 'Chỉnh sửa hồ sơ';

  // Contacts
  static const String contacts = 'Người thân';
  static const String addContact = 'Thêm người thân';
  static const String editContact = 'Chỉnh sửa người thân';
  static const String contactName = 'Họ và tên';
  static const String phoneNumber = 'Số điện thoại';
  static const String contactEmail = 'Email';
  static const String maxContactsReached = 'Bạn đã thêm tối đa 5 người thân';
  static const String noContacts = 'Chưa có người thân nào';

  // Check-in
  static const String checkin = 'Check-in';
  static const String checkinNow = 'Check-in ngay';
  static const String lastCheckin = 'Check-in cuối cùng';
  static const String checkinSuccess = 'Check-in thành công!';
  static const String neverCheckedIn = 'Chưa check-in lần nào';

  // Settings
  static const String settings = 'Cài đặt';
  static const String notifications = 'Thông báo';
  static const String enableNotifications = 'Bật thông báo';
  static const String checkinReminderTime = 'Thời gian nhắc nhở';
  static const String checkinHistory = 'Lịch sử check-in';

  // Errors
  static const String errorEmailInvalid = 'Email không hợp lệ';
  static const String errorPasswordTooShort = 'Mật khẩu phải có ít nhất 6 ký tự';
  static const String errorPasswordMismatch = 'Mật khẩu không khớp';
  static const String errorFieldRequired = 'Trường này là bắt buộc';
  static const String errorNetwork = 'Lỗi kết nối mạng';
  static const String errorUnknown = 'Lỗi không xác định';
}
