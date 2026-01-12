# Quick Start Guide

## 🚀 Bắt đầu nhanh trong 5 phút

### 1. Cài đặt Dependencies

```bash
flutter pub get
```

### 2. Setup Firebase (Lần đầu)

#### a. Tạo Firebase Project
1. Vào [Firebase Console](https://console.firebase.google.com/)
2. Tạo project mới
3. Bật Authentication → Email/Password
4. Tạo Firestore Database

#### b. Thêm Apps
- **Android**: Tải `google-services.json` → đặt vào `android/app/`
- **iOS**: Tải `GoogleService-Info.plist` → đặt vào `ios/Runner/`

#### c. Generate firebase_options.dart
```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

#### d. Uncomment Firebase init trong main.dart
Mở `lib/main.dart` và uncomment:
```dart
import 'package:safety_checkin/firebase_options.dart';

// Trong main():
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

### 3. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Deploy Firestore Rules

```bash
firebase deploy --only firestore:rules
```

### 5. Chạy App

```bash
flutter run
```

## ✅ Done!

Bây giờ bạn có thể:
- Đăng ký tài khoản mới
- Đăng nhập
- Tạo hồ sơ
- Thêm người thân
- Check-in hàng ngày

## 📝 Setup Cloud Functions (Tùy chọn - cho tính năng cảnh báo)

Nếu muốn sử dụng tính năng tự động gửi SMS/Email cảnh báo:

```bash
cd functions
npm install

# Cấu hình Twilio
firebase functions:config:set twilio.account_sid="YOUR_SID" twilio.auth_token="YOUR_TOKEN" twilio.phone_number="YOUR_NUMBER"

# Cấu hình Email
firebase functions:config:set email.user="your-email@gmail.com" email.password="your-app-password"

# Deploy
firebase deploy --only functions
```

## 🐛 Troubleshooting

**Lỗi: "firebase_options.dart not found"**
→ Chạy `flutterfire configure`

**Lỗi: "Build runner failed"**
→ Chạy `flutter pub run build_runner clean` rồi build lại

**Lỗi: "Permission denied"**
→ Kiểm tra Firestore rules đã deploy chưa

Xem `SETUP.md` để biết chi tiết hơn!
