import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:safety_checkin/core/constants/app_constants.dart';
import 'package:safety_checkin/models/user_profile.dart';
import 'package:safety_checkin/models/contact_person.dart';
import 'package:safety_checkin/models/checkin_record.dart';

part 'firestore_service.g.dart';

/// Service xử lý các thao tác với Firestore
@riverpod
FirestoreService firestoreService(FirestoreServiceRef ref) {
  return FirestoreService(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
  );
}

class FirestoreService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FirestoreService(this._firestore, this._auth);

  String? get _currentUserId => _auth.currentUser?.uid;

  // ==================== User Profile ====================

  /// Lấy hồ sơ người dùng
  Future<UserProfile?> getUserProfile() async {
    if (_currentUserId == null) return null;

    final doc = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId)
        .collection(AppConstants.profileSubCollection)
        .doc('data')
        .get();

    if (!doc.exists) return null;
    return UserProfile.fromJson(doc.data()!);
  }

  /// Stream theo dõi hồ sơ người dùng
  Stream<UserProfile?> watchUserProfile() {
    if (_currentUserId == null) {
      return Stream.value(null);
    }

    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.profileSubCollection)
        .doc('data')
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromJson(doc.data()!);
    });
  }

  /// Lưu/cập nhật hồ sơ người dùng
  Future<void> saveUserProfile(UserProfile profile) async {
    if (_currentUserId == null) {
      throw Exception('User chưa đăng nhập');
    }

    final now = DateTime.now();
    final profileToSave = profile.copyWith(
      uid: _currentUserId!,
      updatedAt: now,
      createdAt: profile.createdAt ?? now,
    );

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.profileSubCollection)
        .doc('data')
        .set(profileToSave.toJson(), SetOptions(merge: true));
  }

  // ==================== Contacts ====================

  /// Lấy danh sách người thân
  Future<List<ContactPerson>> getContacts() async {
    if (_currentUserId == null) return [];

    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId)
        .collection(AppConstants.contactsSubCollection)
        .orderBy('createdAt', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => ContactPerson.fromJson({
              ...doc.data(),
              'id': doc.id,
            }))
        .toList();
  }

  /// Stream theo dõi danh sách người thân
  Stream<List<ContactPerson>> watchContacts() {
    if (_currentUserId == null) {
      return Stream.value([]);
    }

    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.contactsSubCollection)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ContactPerson.fromJson({
                  ...doc.data(),
                  'id': doc.id,
                }))
            .toList());
  }

  /// Thêm người thân mới
  Future<String> addContact(ContactPerson contact) async {
    if (_currentUserId == null) {
      throw Exception('User chưa đăng nhập');
    }

    // Kiểm tra số lượng contacts
    final currentContacts = await getContacts();
    if (currentContacts.length >= AppConstants.maxContacts) {
      throw Exception('Đã đạt tối đa ${AppConstants.maxContacts} người thân');
    }

    final now = DateTime.now();
    final contactToSave = contact.copyWith(
      createdAt: now,
      updatedAt: now,
    );

    final docRef = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.contactsSubCollection)
        .add(contactToSave.toJson());

    return docRef.id;
  }

  /// Cập nhật người thân
  Future<void> updateContact(ContactPerson contact) async {
    if (_currentUserId == null || contact.id == null) {
      throw Exception('User chưa đăng nhập hoặc contact không hợp lệ');
    }

    final updatedContact = contact.copyWith(
      updatedAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.contactsSubCollection)
        .doc(contact.id!)
        .update(updatedContact.toJson());
  }

  /// Xóa người thân
  Future<void> deleteContact(String contactId) async {
    if (_currentUserId == null) {
      throw Exception('User chưa đăng nhập');
    }

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.contactsSubCollection)
        .doc(contactId)
        .delete();
  }

  // ==================== Check-in ====================

  /// Lấy lần check-in cuối cùng
  Future<CheckinRecord?> getLastCheckin() async {
    if (_currentUserId == null) return null;

    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId)
        .collection(AppConstants.checkinsSubCollection)
        .orderBy('checkinTime', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    return CheckinRecord.fromJson({
      ...doc.data(),
      'id': doc.id,
    });
  }

  /// Stream theo dõi lần check-in cuối cùng
  Stream<CheckinRecord?> watchLastCheckin() {
    if (_currentUserId == null) {
      return Stream.value(null);
    }

    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.checkinsSubCollection)
        .orderBy('checkinTime', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) return null;
      final doc = snapshot.docs.first;
      return CheckinRecord.fromJson({
        ...doc.data(),
        'id': doc.id,
      });
    });
  }

  /// Thực hiện check-in
  Future<String> performCheckin({
    double? latitude,
    double? longitude,
    String? address,
  }) async {
    if (_currentUserId == null) {
      throw Exception('User chưa đăng nhập');
    }

    final checkin = CheckinRecord(
      userId: _currentUserId!,
      checkinTime: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
      address: address,
    );

    final docRef = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId!)
        .collection(AppConstants.checkinsSubCollection)
        .add(checkin.toJson());

    return docRef.id;
  }

  /// Lấy lịch sử check-in
  Future<List<CheckinRecord>> getCheckinHistory({int limit = 30}) async {
    if (_currentUserId == null) return [];

    final snapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .doc(_currentUserId)
        .collection(AppConstants.checkinsSubCollection)
        .orderBy('checkinTime', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs
        .map((doc) => CheckinRecord.fromJson({
              ...doc.data(),
              'id': doc.id,
            }))
        .toList();
  }

  /// Lấy thông tin check-in để gửi cảnh báo (dùng trong Cloud Function)
  /// Trả về user info và last check-in time
  static Future<Map<String, dynamic>?> getUserCheckinInfoForAlert(
    FirebaseFirestore firestore,
    String userId,
  ) async {
    // Lấy profile
    final profileDoc = await firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.profileSubCollection)
        .doc('data')
        .get();

    if (!profileDoc.exists) return null;

    // Lấy contacts
    final contactsSnapshot = await firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.contactsSubCollection)
        .get();

    // Lấy last check-in
    final checkinSnapshot = await firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .collection(AppConstants.checkinsSubCollection)
        .orderBy('checkinTime', descending: true)
        .limit(1)
        .get();

    final lastCheckin = checkinSnapshot.docs.isNotEmpty
        ? checkinSnapshot.docs.first.data()
        : null;

    return {
      'profile': profileDoc.data(),
      'contacts': contactsSnapshot.docs.map((doc) => doc.data()).toList(),
      'lastCheckin': lastCheckin,
    };
  }
}
