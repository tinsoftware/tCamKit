# tCamKit

**Xem camera mọi hãng trên một màn hình** – app máy tính của [tinsoftware](https://tinsoftware.net), thuộc bộ tKit.

Hikvision, HiLook, Ezviz, Dahua, KBVision, Imou, Tapo, VIGI, Uniview, Reolink, XMeye / iCSee, Yoosee, Axis, Hanwha, Vivotek và mọi
camera ONVIF / RTSP – không phải mở từng app của hãng.

| Chế độ | Làm gì |
|---|---|
| **tLive** – Xem trực tiếp | lưới 1 / 4 / 9 / 16 ô, toàn màn hình, chụp ảnh, ghi hình MP4 một chạm |
| **tScan** – Tìm camera | dò camera / đầu ghi trong mạng (ONVIF, cổng RTSP), đoán hãng, lấy đường dẫn luồng |
| **tRec** – Ghi hình & xem lại | video, ảnh theo camera / ngày giờ, cắt đoạn, mở video xuất từ đầu ghi |
| **tTool** – Công cụ camera | tạo đường dẫn RTSP theo hãng, kiểm tra luồng, tính dung lượng ổ ghi |

- Nhập danh sách camera: `.tcc`, `.m3u`, `.csv`, tệp xuất thiết bị của SmartPSS / DSS (`.xml`) – mật khẩu người dùng nhập lại, app mã hóa
  và chỉ lưu trên máy.
- Kết nối thẳng tới camera; hình ảnh, video, danh sách camera, mật khẩu không gửi về tinsoftware.
- Bản dòng lệnh `tCamKit-cli` (dò camera, đường dẫn RTSP, chụp ảnh, ghi hình, tính ổ cứng).
- Bản web: **https://tcamkit.tinsoftware.net** – tạo link RTSP, tính ổ cứng camera, kiểm tra webcam, chuyển danh sách camera.

**Tải:** [tCamKit-releases](https://github.com/tinsoftware/tCamKit-releases/releases/latest) (Windows 10/11 64-bit portable, Linux x86_64).
**Hướng dẫn:** [Tiếng Việt](docs/huong-dan-su-dung.md) · [English](docs/user-guide.md).

Phát triển: Lazarus / Free Pascal (Windows, Linux), ffmpeg chạy như chương trình riêng; bản web là Cloudflare Worker (`web/`).
Quy ước: [`CLAUDE.md`](CLAUDE.md) · kế hoạch: [`docs/prd.md`](docs/prd.md).
