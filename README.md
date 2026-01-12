# Safety Check-in App

Ứng dụng di động cross-platform (iOS & Android) giúp người sống một mình đảm bảo an toàn bằng cách check-in hàng ngày.

## Tính năng chính

- ✅ Đăng ký / Đăng nhập bằng Firebase Auth
- ✅ Quản lý hồ sơ cá nhân
- ✅ Quản lý danh sách người thân (tối đa 5 người)
- ✅ Check-in hàng ngày
- ✅ Thông báo nhắc nhở check-in
- ✅ Tự động gửi cảnh báo SMS/Email khi không check-in > 3 ngày

## Công nghệ sử dụng

- **Flutter**: 3.24+
- **State Management**: Riverpod 2.x
- **Navigation**: go_router
- **Backend**: Firebase (Auth, Firestore, Cloud Functions)
- **Models**: freezed + json_serializable
- **Notifications**: flutter_local_notifications

## Cấu trúc thư mục

```
lib/
├── core/               # constants, theme, utils, di
├── features/           # các tính năng theo clean architecture
│   ├── auth/
│   ├── profile/
│   ├── contacts/
│   ├── checkin/
│   └── settings/
├── models/            # data models
├── services/          # firebase services, notification service
└── main.dart
```

## Setup

### 1. Cài đặt dependencies

```bash
flutter pub get
```

### 2. Setup Firebase

1. Tạo project Firebase mới tại [Firebase Console](https://console.firebase.google.com/)
2. Thêm iOS và Android apps vào project
3. Tải file config:
   - Android: `google-services.json` → đặt vào `android/app/`
   - iOS: `GoogleService-Info.plist` → đặt vào `ios/Runner/`
4. Chạy FlutterFire CLI để generate `firebase_options.dart`:
   ```bash
   flutterfire configure
   ```

### 3. Generate code

Sau khi tạo models với freezed, chạy:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 4. Setup Cloud Functions

Xem thư mục `functions/` để setup Cloud Functions cho tính năng gửi SMS/Email cảnh báo.

## Development

```bash
# Run app
flutter run

# Generate code
flutter pub run build_runner watch

# Run tests
flutter test
```

## License

Private project
