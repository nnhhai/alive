import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/services/firestore_service.dart';

part 'checkin_controller.g.dart';

/// Controller quản lý check-in
@riverpod
class CheckinController extends _$CheckinController {
  @override
  FutureOr<void> build() {
    // Không cần initial state
  }

  /// Thực hiện check-in
  Future<bool> performCheckin({
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    try {
      final firestoreService = ref.read(firestoreServiceProvider);
      await firestoreService.performCheckin(
        latitude: latitude,
        longitude: longitude,
        address: address,
      );
      return true;
    } catch (e) {
      return false;
    }
  }
}
