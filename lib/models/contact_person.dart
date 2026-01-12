import 'package:freezed_annotation/freezed_annotation.dart';

part 'contact_person.freezed.dart';
part 'contact_person.g.dart';

/// Model đại diện cho người thân được thêm vào danh sách
@freezed
class ContactPerson with _$ContactPerson {
  const factory ContactPerson({
    /// ID của contact (document ID trong Firestore)
    @JsonKey(name: 'id') String? id,
    
    /// Họ và tên
    required String name,
    
    /// Số điện thoại
    required String phoneNumber,
    
    /// Email (tùy chọn)
    String? email,
    
    /// Thời gian tạo
    @JsonKey(name: 'createdAt') @Default(null) DateTime? createdAt,
    
    /// Thời gian cập nhật lần cuối
    @JsonKey(name: 'updatedAt') @Default(null) DateTime? updatedAt,
  }) = _ContactPerson;

  factory ContactPerson.fromJson(Map<String, dynamic> json) =>
      _$ContactPersonFromJson(json);
}
