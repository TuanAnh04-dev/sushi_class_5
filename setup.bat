@echo off
echo === 1. Cai dat thu vien Flutter ===
call flutter pub get
echo === 2. Tao cau hinh nen tang Web va Android ===
call flutter create --platforms=web,android .
echo === 3. Khoi tao SQLite Web Worker ===
call dart run sqflite_common_ffi_web:setup
echo === 4. Sinh ma Riverpod Annotation ===
call dart run build_runner build --delete-conflicting-outputs
echo === HOAN TAT! Chay thu bang lenh: flutter run -d chrome ===
pause
