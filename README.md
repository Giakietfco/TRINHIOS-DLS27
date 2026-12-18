# TRINHIOS DLS27 — v0.4 UI stability pass

## Thay đổi
- Overlay đợi đến khi app có key window trước khi gắn nút.
- Nút TRI có thể kéo để đổi vị trí và được giới hạn trong safe area.
- Panel tự điều chỉnh theo kích thước cửa sổ và dùng scroll view.
- Tab Home / FPS / Camera / Privacy.
- FPS 30/60/120 hiện chỉ là lựa chọn giao diện, không tác động engine.

## Build
Yêu cầu macOS, Theos và iOS SDK:
```sh
make clean
make
```
Target: `DLS` / Bundle ID `com.firsttouch.dls7` / ARM64 / iOS 15+.

## Kiểm thử cần thực hiện trên thiết bị
1. Cài vào môi trường thử nghiệm phù hợp và mở DLS 27.030.
2. Xác nhận nút TRI xuất hiện sau khi app active.
3. Kéo nút, mở/đóng panel, chuyển tab, thử cuộn trên màn hình nhỏ.
4. Thử xoay màn hình và resume app; ghi lại crash log nếu có.

**Chưa được build hoặc chạy kiểm thử trên thiết bị trong môi trường hiện tại.** Đây là source project, không phải dylib đã biên dịch hay gói cài đặt.

## Ranh giới
Không có sửa memory, can thiệp PvP, bypass anti-cheat, né phát hiện, sửa telemetry hoặc thay đổi logic trận đấu. Tính năng thật chỉ được nối qua API/tài liệu được hỗ trợ.
