# Hướng dẫn Setup Safety Check-in App

## 1. Cài đặt Dependencies

```bash
flutter pub get
```

## 2. Setup Firebase

### Bước 1: Tạo Firebase Project

1. Truy cập [Firebase Console](https://console.firebase.google.com/)
2. Tạo project mới với tên "Safety Check-in" (hoặc tên bạn muốn)
3. Bật Authentication với Email/Password
4. Tạo Firestore Database (chọn chế độ production)

### Bước 2: Thêm Apps vào Firebase

#### Android:
1. Trong Firebase Console, chọn "Add app" → Android
2. Nhập package name (ví dụ: `com.example.safety_checkin`)
3. Tải file `google-services.json`
4. Đặt file vào `android/app/`

#### iOS:
1. Trong Firebase Console, chọn "Add app" → iOS
2. Nhập Bundle ID
3. Tải file `GoogleService-Info.plist`
4. Đặt file vào `ios/Runner/`

### Bước 3: Generate firebase_options.dart

```bash
# Cài đặt FlutterFire CLI (nếu chưa có)
dart pub global activate flutterfire_cli

# Generate firebase_options.dart
flutterfire configure
```

Sau khi chạy lệnh trên, file `lib/firebase_options.dart` sẽ được tạo tự động.

### Bước 4: Uncomment Firebase initialization trong main.dart

Mở `lib/main.dart` và uncomment các dòng:

```dart
import 'package:safety_checkin/firebase_options.dart';

// Trong main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

## 3. Deploy Firestore Security Rules

```bash
firebase deploy --only firestore:rules
```

## 4. Setup Cloud Functions

### Bước 1: Cài đặt Node.js dependencies

```bash
cd functions
npm install
```

### Bước 2: Cấu hình Twilio (cho SMS)

1. Đăng ký tài khoản tại [Twilio](https://www.twilio.com/)
2. Lấy Account SID, Auth Token và Phone Number
3. Cấu hình trong Firebase:

```bash
firebase functions:config:set twilio.account_sid="YOUR_ACCOUNT_SID"
firebase functions:config:set twilio.auth_token="YOUR_AUTH_TOKEN"
firebase functions:config:set twilio.phone_number="YOUR_PHONE_NUMBER"
```

### Bước 3: Cấu hình Email (Gmail SMTP)

```bash
firebase functions:config:set email.user="your-email@gmail.com"
firebase functions:config:set email.password="your-app-password"
```

**Lưu ý**: Với Gmail, bạn cần tạo App Password (không phải mật khẩu thường):
1. Vào Google Account → Security
2. Bật 2-Step Verification
3. Tạo App Password cho "Mail"

### Bước 4: Deploy Cloud Functions

```bash
firebase deploy --only functions
```

## 5. Generate Code (Freezed, Riverpod)

Sau khi setup xong, chạy build_runner để generate code:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Hoặc chạy watch mode để tự động generate khi có thay đổi:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## 6. Chạy App

```bash
# Android
flutter run

# iOS
flutter run -d ios
```

## 7. Testing

### Test Authentication:
1. Đăng ký tài khoản mới
2. Đăng nhập với tài khoản vừa tạo

### Test Check-in:
1. Tạo profile
2. Thêm người thân
3. Thực hiện check-in
4. Kiểm tra lịch sử check-in

### Test Notifications:
1. Vào Settings → Bật notifications
2. Thiết lập thời gian nhắc nhở
3. Chờ đến giờ nhắc nhở (hoặc test bằng cách thay đổi thời gian hệ thống)

### Test Cloud Function:
1. Không check-in trong 3 ngày
2. Cloud Function sẽ tự động gửi SMS/Email cảnh báo đến người thân

## Troubleshooting

### Lỗi: "firebase_options.dart not found"
- Chạy `flutterfire configure` để generate file

### Lỗi: "Permission denied" khi truy cập Firestore
- Kiểm tra Firestore security rules đã được deploy chưa
- Đảm bảo user đã đăng nhập

### Lỗi: "Functions config not found"
- Đảm bảo đã cấu hình Twilio và Email config
- Chạy `firebase functions:config:get` để kiểm tra

### Lỗi: "Build runner failed"
- Xóa các file generated cũ: `flutter pub run build_runner clean`
- Chạy lại: `flutter pub run build_runner build --delete-conflicting-outputs`

## Cấu trúc Database

```
users/
  {userId}/
    profile/
      data/          # UserProfile
    contacts/
      {contactId}/   # ContactPerson
    checkins/
      {checkinId}/   # CheckinRecord
```

## Security Rules

- Chỉ user đã đăng nhập mới có thể truy cập dữ liệu
- User chỉ có thể đọc/ghi dữ liệu của chính mình
- Không có quyền truy cập dữ liệu của user khác
