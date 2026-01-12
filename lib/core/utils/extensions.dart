/// Extension methods hữu ích
extension DateTimeExtension on DateTime {
  /// Format DateTime thành string theo định dạng Việt Nam
  String toVietnameseString() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/${year} ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }
}

extension StringExtension on String {
  /// Kiểm tra email hợp lệ
  bool isValidEmail() {
    return contains('@') && contains('.');
  }

  /// Kiểm tra số điện thoại hợp lệ (đơn giản)
  bool isValidPhone() {
    return RegExp(r'^[0-9]{10,11}$').hasMatch(replaceAll(RegExp(r'[^0-9]'), ''));
  }
}
