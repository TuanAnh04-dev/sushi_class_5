# Hệ Thống Ôn Tập & Đánh Giá Đa Môn Lớp 5 (Chân Trời Sáng Tạo)

## Hướng dẫn cài đặt & Chạy nhanh (Đã fix sạch lỗi SDK 3.14 & FilePicker)

1. Giải nén thư mục `lop5_ontap_damon_app`.
2. Mở Terminal tại thư mục dự án (hoặc bấm đúp `setup.bat` trên Windows) và chạy lần lượt:
   ```bash
   flutter pub get
   flutter create --platforms=web,android .
   dart run sqflite_common_ffi_web:setup
   dart run build_runner build --delete-conflicting-outputs
   ```
   *(Lưu ý: Nếu lệnh `flutter create` tạo ra file `test/widget_test.dart` báo lỗi tên `MyApp`, hãy xóa file `test/widget_test.dart` đó đi).*

3. **Chạy Web App / PWA (Chrome):**
   ```bash
   flutter run -d chrome
   ```

4. **Chạy trên Android:**
   ```bash
   flutter run
   ```
