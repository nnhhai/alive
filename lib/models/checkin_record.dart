import 'package:freezed_annotation/freezed_annotation.dart';

part 'checkin_record.freezed.dart';
part 'checkin_record.g.dart';

/// Model đại diện cho một lần check-in
@freezed
class CheckinRecord with _$CheckinRecord {
  const factory CheckinRecord({
    /// ID của check-in (document ID trong Firestore)
    @JsonKey(name: 'id') String? id,
    
    /// User ID
    required String userId,
    
    /// Thời gian check-in
    @JsonKey(name: 'checkinTime') required DateTime checkinTime,
    
    /// Vĩ độ (tùy chọn)
    double? latitude,
    
    /// Kinh độ (tùy chọn)
    double? longitude,
    
    /// Địa chỉ (tùy chọn, có thể reverse geocode từ lat/lng)
    String? address,
  }) = _CheckinRecord;

  factory CheckinRecord.fromJson(Map<String, dynamic> json) =>
      _$CheckinRecordFromJson(json);
}
