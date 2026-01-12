# Hướng dẫn Build và Generate Code

## 1. Cài đặt Dependencies

```bash
flutter pub get
```

## 2. Generate Code với Build Runner

Sau khi tạo các models và controllers, bạn cần chạy build_runner để generate code:

```bash
# Generate một lần
flutter pub run build_runner build --delete-conflicting-outputs

# Hoặc chạy watch mode (tự động generate khi có thay đổi)
flutter pub run build_runner watch --delete-conflicting-outputs
```

### Các file sẽ được generate:

- `*.g.dart` - Code cho json_serializable và riverpod_generator
- `*.freezed.dart` - Code cho freezed models

## 3. Thứ tự Generate

Nếu gặp lỗi dependency, hãy generate theo thứ tự:

1. **Models trước** (vì các file khác phụ thuộc vào models):
   ```bash
   # Generate models
   flutter pub run build_runner build --delete-conflicting-outputs lib/models/
   ```

2. **Services và Providers**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs lib/services/ lib/core/di/
   ```

3. **Features**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs lib/features/
   ```

4. **Router**:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs lib/core/router/
   ```

## 4. Clean và Rebuild

Nếu gặp lỗi, thử clean trước:

```bash
# Clean generated files
flutter pub run build_runner clean

# Rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

## 5. Lỗi thường gặp

### Lỗi: "Part file not found"
- Đảm bảo đã thêm `part 'filename.g.dart';` và `part 'filename.freezed.dart';` (nếu dùng freezed) vào đầu file

### Lỗi: "Type not found"
- Kiểm tra import statements
- Đảm bảo đã generate models trước khi generate các file khác

### Lỗi: "Conflicting outputs"
- Thêm flag `--delete-conflicting-outputs` vào lệnh build_runner

## 6. Kiểm tra Generated Files

Sau khi generate, kiểm tra các file `.g.dart` và `.freezed.dart` đã được tạo trong cùng thư mục với file source.

## 7. Gitignore

Các file generated đã được thêm vào `.gitignore`, không cần commit chúng lên git.
