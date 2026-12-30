# tCamKit – tóm tắt kế hoạch sản phẩm

Gọi tắt khi trao đổi: **tCC** (phân biệt tCK = tCleanKit). Giao diện, tài liệu, commit luôn ghi tên thật **tCamKit**.
Bản PRD đầy đủ do chủ dự án giữ; file này ghi các quyết định để phát triển.

## Định vị

Người dùng có camera nhiều hãng (Hikvision / Ezviz, Dahua / KBVision / Imou, Tapo, Yoosee…) phải mở nhiều app của hãng.
tCamKit gộp lại: **một cửa sổ xem mọi camera**, kèm công cụ tìm camera, ghi hình, tạo đường dẫn RTSP, tính ổ cứng.
Đối tượng: gia đình, cửa hàng, văn phòng nhỏ, kỹ thuật viên lắp camera. Không thay NVR chuyên nghiệp (ghi 24/7 nhiều kênh, AI).

## Phạm vi theo giai đoạn

| GĐ | Nội dung | Trạng thái |
|---|---|---|
| 0.1 | Khung tKit (tGKIT, tKit Link, bản quyền TCC / TKS, tự cập nhật, CI, phát hành `tCamKit-releases`, bản web) · tLive lưới 1/4/9/16 + chụp ảnh + ghi MP4 · tScan (WS-Discovery + quét cổng) · tRec · tTool (RTSP, kiểm tra luồng, tính ổ) · nhập .tcc / .m3u / .csv / .xml SmartPSS-DSS · CLI | ✔ |
| 0.2 | MCP (`--mcp`, `tcc_mcpclients`), menu chuột phải (mở URL RTSP), PTZ ONVIF (xoay / zoom), nhóm camera, lưu bố cục lưới | kế hoạch |
| 0.3 | Xem lại từ đầu ghi qua ONVIF Profile G / RTSP playback theo giờ, gom cảnh báo chuyển động (ONVIF events) | kế hoạch |
| 0.4 | tCam Gateway (bản dòng lệnh chạy nền / Docker): ghi liên tục, xem từ xa qua WebRTC (go2rtc), phát hiện người / xe | ý tưởng |
| 0.6 | Lưới nhẹ (luồng phụ, hình / giây theo số ô, GPU, tạm dừng khi ẩn) · một cửa sổ · menu chuột phải Explorer · máy chủ MCP chỉ đọc + Thêm vào mọi trợ lý AI | ✔ |
| 0.7 | Gom cảnh báo từ camera (ONVIF events / ISAPI / Dahua) · kiểm tra sức khoẻ đầu ghi (chỉ đọc) + báo cáo bàn giao · xem lại nhiều kênh đồng bộ · sơ đồ mặt bằng · nối tNetKit / tFolderAudit | ✔ |
| 0.8 | Gateway ghi trước sự kiện + cảnh báo chạy nền · tLive tự ghi khi camera báo người / xe, tự xoá bản ghi cũ, báo ổ đầy, bố cục đã lưu, phóng to số, khay hệ thống + khởi động cùng máy (ghi tiếp) · Sự kiện lọc ngày / thiết bị, xuất CSV, mở tRec · tRec khoá đoạn ghi · che mật khẩu trong lỗi ffmpeg, ffmpeg không mồ côi | ✔ |
| 0.9 | Xem nhanh trên trang chủ (ghim kênh / bố cục) · khi mở app (bố cục / kiosk) · chế độ trưng bày · khoá app bằng mật khẩu (Free khoá khi mở; Pro: chỉ xem trực tiếp, tự khoá, khoá khi mở từ khay, thoát kiosk cần mật khẩu) · kênh riêng tư · nhật ký thao tác · dòng lệnh / MCP cần TCC_LOCK_PASS | ✔ |
| 1.0 | tRec Công cụ nâng cao: tìm theo vùng · tua nhanh cả ngày · vùng che riêng tư khi xuất · gói bằng chứng SHA-256 · cố vấn chất lượng luồng · ONVIF chịu giờ camera lệch · PTZ bằng tay cầm · Gateway: MQTT / Home Assistant, xem HLS ít dữ liệu | ✔ |
| 1.0.3 | Kiểm tra hệ thống (chấm điểm cấu hình, chỉ đọc) · Kế hoạch lưu trữ theo dung lượng ghi thật · Gateway tự kiểm tra bản ghi mỗi đêm · web: Tính khoảng cách nhận diện (DORI), Tính nguồn PoE & switch, trang RTSP từng hãng | ✔ |

## Quyết định kỹ thuật

- Lazarus / Free Pascal; giao diện tGKIT dựng bằng code; lõi không LCL dùng chung giao diện, `tCamKit-cli`, (sau) MCP.
- **ffmpeg / ffprobe / ffplay là chương trình riêng** (app tự tải về `tools/` – Windows / macOS; Linux dùng gói hệ thống) – không liên kết thư viện.
  Lưới: ffmpeg giải mã → MJPEG qua stdout (`tcc_stream`), giao diện vẽ ảnh mới nhất; toàn màn hình: ffplay độ trễ thấp.
  Sau này có thể nhúng mpv (`--wid`) cho lưới mượt hơn.
- **Chỉ chuẩn mở / đường dẫn công khai của hãng** (RTSP, ONVIF). **Không** dịch ngược giao thức P2P / cloud của hãng, **không** giải mã
  mật khẩu trong tệp xuất của phần mềm hãng khác (SmartPSS / DSS): nhập tên, địa chỉ, tài khoản – mật khẩu người dùng gõ lại.
- **Mật khẩu camera** lưu `cameras.json`, mã hóa `tc1:` (riêng của tCamKit): khoá = SHA-256(bí mật bản cài `cam.key` + mã máy tKit);
  dòng khoá SHA-256 + kiểm toàn vẹn. Không gửi đi đâu, xuất danh sách không kèm mật khẩu.
- tScan chỉ đọc: không thử mật khẩu, không đổi cấu hình thiết bị.
- Bản quyền: dùng thử 30 ngày, mã lẻ tiền tố **TCC**, mã trọn bộ **TKS** (máy chủ bản quyền cần thêm sản phẩm TCC).
  Pro (đề xuất, `ProFeatureList`): ghi nhiều camera cùng lúc, lưới 16 ô, ghi theo lịch, MCP – **0.1 chưa chặn tính năng nào**, chỉ hiện giới thiệu.

## Bản web (tcamkit.tinsoftware.net)

Trình duyệt không mở được RTSP → bản web là **SEO + công cụ chuẩn bị**, dẫn về bản máy tính: Tạo link RTSP (kèm bảng đường dẫn mọi hãng),
Tính dung lượng ổ cứng camera, Kiểm tra webcam, Chuyển danh sách camera (SmartPSS / DSS .xml, M3U, CSV → RTSP / M3U / .tcc).
`web/public/js/cam-core.js` = bản JS của `tcc_cams.pas` (mẫu hãng, công thức ổ cứng) – sửa cả hai, CI so kết quả.
