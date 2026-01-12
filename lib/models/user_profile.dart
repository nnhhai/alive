import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Model đại diện cho hồ sơ người dùng
@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    /// User ID (Firebase Auth UID)
    required String uid,
    
    /// Họ và tên
    required String name,
    
    /// Tuổi
    int? age,
    
    /// Địa chỉ
    String? address,
    
    /// URL ảnh đại diện
    String? profileImageUrl,
    
    /// Email (lấy từ Firebase Auth)
    required String email,
    
    /// Thời gian tạo hồ sơ
    @JsonKey(name: 'createdAt') @Default(null) DateTime? createdAt,
    
    /// Thời gian cập nhật lần cuối
    @JsonKey(name: 'updatedAt') @Default(null) DateTime? updatedAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
