# Hướng dẫn sử dụng tCamKit

tCamKit xem camera **mọi hãng trên một màn hình**: Hikvision, HiLook, Ezviz, Dahua, KBVision, Imou, Tapo, VIGI, Uniview,
Reolink, XMeye / iCSee, Yoosee, Axis, Hanwha, Vivotek và mọi camera ONVIF / RTSP. Một cửa sổ, 4 chế độ: **tLive** xem trực tiếp,
**tScan** tìm camera, **tRec** ghi hình & xem lại, **tTool** công cụ camera.
tCamKit kết nối thẳng từ máy bạn tới camera – hình ảnh, video ghi, danh sách camera và mật khẩu không được gửi đi đâu.

> Bản thử nghiệm. Gặp lỗi hoặc cần thêm hãng camera: tinsoftware89@gmail.com

## 1. Cài đặt

- **Windows 10 / 11 (64-bit):** tải `tCamKit-win64.zip` ở trang
  [Releases](https://github.com/tinsoftware/tCamKit-releases/releases/latest), giải nén, chạy `tCamKit.exe`. Không cần cài.
  SmartScreen có thể hỏi vì file chưa ký số: *More info* → *Run anyway*.
- **Linux (x86_64):** tải `tCamKit-linux-x86_64.tar.gz`, giải nén, cài `libgtk2.0-0` và `ffmpeg`
  (`sudo apt install libgtk2.0-0 ffmpeg`), chạy `./tCamKit`.
- **Lần đầu xem camera** app hỏi tải **ffmpeg** (khoảng 130 MB, một lần) – công cụ mã nguồn mở đọc luồng camera, chụp ảnh, ghi hình.
- **Mang theo USB:** tạo file trống `portable.txt` cạnh `tCamKit.exe` → dữ liệu lưu ở thư mục `data\` bên cạnh.
- Máy tính phải **cùng mạng nội bộ** với camera / đầu ghi (cùng router, cùng VPN). tCamKit xem bằng **RTSP** – chuẩn mà gần như
  mọi camera IP và đầu ghi đều có; camera chỉ xem qua cloud của hãng (P2P) cần địa chỉ IP trong mạng nội bộ.

## 2. Màn hình chính

Bấm một trong 4 thẻ, hoặc **kéo thả** vào cửa sổ – app tự mở đúng chế độ:
- danh sách camera (`.tcc`, `.m3u`, `.csv`, tệp xuất thiết bị của SmartPSS / DSS / KBiVMS `.xml`) → tLive (nhập vào lưới);
- video đã ghi, video xuất từ đầu ghi (`.mp4`, `.dav`, `.264`…), ảnh → tRec;
- đường dẫn `rtsp://…` truyền vào app → tTool (kiểm tra luồng).

**Một cửa sổ:** tCamKit đang mở mà bạn mở lần nữa (lối tắt, mở tệp từ Explorer) thì tệp / lệnh được chuyển sang cửa sổ đang chạy
(cửa sổ đang thu nhỏ tự mở lại) – không mở hai lần cùng một danh sách camera.
**Menu chuột phải Explorer** (Windows, bật ở Cài đặt › Chung): **t C a m K i t ▸** trên thư mục (*Xem lại bản ghi trong thư mục*,
*Mở tCamKit – xem trực tiếp*), trên video `.mp4 .mkv .mov .ts .avi` (*Xem lại bằng tCamKit*) và danh sách `.tcc .m3u .tccbak`.

Nút **Trang chính** (hoặc Esc) để quay lại; mỗi chế độ giữ nguyên việc đang làm (camera vẫn ghi hình) khi chuyển qua lại.
Khi đang ở một chế độ, **thanh đầu** có nút chuyển thẳng sang tLive, tScan, tRec, tTool – hoặc **Ctrl+1 … Ctrl+4**.

**Thanh đầu:** bấm **logo / tên tCamKit** (góc trái) để mở Giới thiệu. Bên phải: **nút phiên bản** (luôn hiện, chữ = bản đang dùng, màu = tình trạng
cập nhật) · **Ngôn ngữ** (VI / EN) · **Cỡ chữ** (90 – 175 %) · **Hướng dẫn** (F1) · **Giới thiệu** · **Cài đặt** (Ctrl+,).
Đổi ngôn ngữ / cỡ chữ (ở thanh đầu hoặc Cài đặt › Chung) **áp dụng ngay**, không cần mở lại app – đang ghi hình, xem trực tiếp, dò camera, xuất
đoạn ghi… vẫn chạy tiếp; app đang mở khoá thì không hỏi lại mật khẩu.

| Nút phiên bản | Nghĩa | Bấm vào |
|---|---|---|
| xanh lá ✓ **0.5.2** | đang dùng bản mới nhất | mở Giới thiệu |
| cam **Có bản 0.5.3** / **Khởi động lại để cập nhật** | có bản mới / đã tải xong, chờ cài | xem có gì mới & cập nhật / cài và mở lại |
| đỏ **0.5.0 · đã cũ** | bản mới đã ra từ 30 ngày, hoặc đang cách từ 2 bản | cập nhật |
| tối **0.5.2** | chưa kiểm tra / không có mạng | kiểm tra ngay |

**Cài đặt** gồm: **Chung** (ngôn ngữ, cỡ chữ, menu chuột phải Explorer, **Xem trực tiếp**: giải mã bằng card đồ hoạ (GPU),
tạm dừng xem khi thu nhỏ / chuyển chế độ – đang ghi vẫn ghi tiếp; thư mục dữ liệu) · **Công cụ** (tình trạng ffmpeg, ffprobe, ffplay) ·
**Ứng dụng liên kết** (mở / cài app tinsoftware khác: tFolderAudit, tNetKit, tVideoAuto, tCleanKit, tMediaKit, tDesKit) ·
**Trợ lý AI (MCP)** (nút **Thêm vào mọi trợ lý AI có trên máy** – Claude Desktop, Claude Code, Cursor, Windsurf, VS Code, Codex… – để hỏi
bằng lời *"Camera nào đang offline?"*, *"Hôm qua cổng trước ghi những giờ nào?"*, *"Chụp kênh 2 đầu ghi kho"*; chỉ đọc, không bao giờ trả
mật khẩu camera) · **Bản quyền & cập nhật** (mã TCC-… hoặc mã trọn bộ tKit TKS-…, kiểm tra bản mới, **Thư mục cài**: Mở thư mục · **Di chuyển…**).
Cài app tinsoftware khác từ Ứng dụng liên kết: chọn **đúng thư mục muốn cài** (không lồng thêm thư mục con; gợi ý cạnh app tKit đã có);
app đã có thì thêm nút **Di chuyển…** – chép đủ tệp rồi mới xoá chỗ cũ, giữ cấu hình, tự sửa lối tắt.

**Extension trình duyệt tKit tinsoftware** (Chrome, Edge, Brave, Cốc Cốc, Firefox): Cài đặt › Ứng dụng liên kết › **Trình duyệt –
extension tKit tinsoftware** › **KẾT NỐI TRÌNH DUYỆT** (chỉ cho tài khoản Windows / người dùng đang dùng, không cần quyền quản trị; **Gỡ kết nối**
để bỏ). Sau đó trong trình duyệt:
- bôi đen IP / tên máy của camera hoặc đầu ghi (VD `192.168.1.64`), hoặc đang mở trang web của camera (`http://192.168.1.64/`) › chuột phải ›
  **Mở camera trong tCamKit**: thiết bị đã có trong danh sách → tCamKit mở tLive và chọn thiết bị đó; chưa có → mở hộp **Thêm camera** điền
  sẵn địa chỉ – bạn chọn hãng, nhập tài khoản / mật khẩu rồi **Lưu** (extension không gửi và không lưu thông tin đăng nhập);
- nút tCamKit trong khung extension: **Xem trực tiếp**, **Tìm camera**, **Ghi hình & xem lại**, **Sức khoẻ & bàn giao**; dòng tình trạng
  cho biết số camera / kênh đã thêm.
Extension không mở cổng mạng, không dò mạng và không bao giờ nhận mật khẩu camera, đường dẫn RTSP có mật khẩu hay token. Di chuyển…
thư mục cài tCamKit thì đường dẫn đăng ký với trình duyệt tự sửa theo.

**Xem nhanh & khi mở app (từ 0.9):** ghim tối đa 6 kênh hoặc bố cục lên trang chủ – chuột phải ô trong tLive › **Ghim lên trang chủ**,
bố cục: nút **Lưới › Ghim lên trang chủ**. Ô kênh có hình trực tiếp nhẹ (1 hình / giây, chỉ chạy khi trang chủ đang hiện); bấm là sang tLive đúng
kênh / bố cục. **Cài đặt › Chung › Khi mở app**: Trang chủ · tLive bố cục lần trước · tLive một bố cục đã lưu · **Trưng bày (kiosk)** – toàn màn
hình chỉ có lưới camera, tự xoay trang theo bố cục, menu chuột phải tắt (hợp TV ở quầy / phòng bảo vệ); **Esc** để thoát.

**Khoá app bằng mật khẩu (từ 0.9):** **Cài đặt › Bảo mật › Đặt mật khẩu…** (ít nhất 4 ký tự, mã PIN cũng được – chỉ lưu bản băm, nằm trong danh
sách camera đã mã hóa).
- **Bản miễn phí:** mở app phải nhập mật khẩu (khởi động cùng máy thì hỏi khi mở lại cửa sổ). Nút **Khoá ngay** (ổ khoá) ở thanh đầu.
- **Pro:** *Vẫn xem trực tiếp – việc khác cần mật khẩu* (nhân viên xem lưới; xem lại / tải đoạn ghi, sửa / xoá camera, dừng ghi, chế độ khác,
  Cài đặt, thoát app thì hỏi mật khẩu) · **Tự khoá sau** 5 – 60 phút không thao tác · **Khoá khi mở lại từ khay** · **Thoát kiosk cần mật khẩu** ·
  **Kênh riêng tư** (chuột phải ô › Kênh riêng tư – chỉ hiện trên lưới, cây, sơ đồ, Xem nhanh khi đã mở khoá; trợ lý AI không bao giờ thấy).
- Ghi hình vẫn chạy khi khoá. Sai mật khẩu: chờ tăng dần trước lần thử sau. **Quên mật khẩu:** không có cửa sau – *Quên mật khẩu?* sẽ cất danh
  sách camera (vẫn mã hóa) và mở app với danh sách trống; bản ghi, cài đặt giữ nguyên.
- Khi đã khoá, **dòng lệnh và trợ lý AI (MCP) cần biến môi trường `TCC_LOCK_PASS`**; tCam Gateway chạy như cũ (có mật khẩu web riêng).
  `tCamKit-cli --lock status | set [--level full|live] | off`.
- **Nhật ký thao tác** (Cài đặt › Bảo mật › Mở nhật ký – `activity.csv`): mở khoá, sai mật khẩu, khoá / gỡ khoá, xoá / khoá đoạn ghi, dừng ghi,
  kênh riêng tư, kiosk – không bao giờ ghi mật khẩu.

## 3. tLive – Xem trực tiếp

Màn hình chia 2 phần như phần mềm CCTV: **cây thiết bị** bên trái, **lưới kênh** ở giữa.

**Cảnh báo từ camera (từ 0.7):** tCamKit nghe cảnh báo do **chính camera / đầu ghi phát hiện** – chuyển động, vượt hàng rào ảo, xâm nhập vùng,
phát hiện người / xe (camera có AI), che / phá camera, mất tín hiệu, ngõ vào báo động – qua API chính thức: Hikvision / Ezviz (ISAPI),
Dahua / KBVision / Imou (CGI), camera ONVIF khác (PullPoint). Không tốn CPU máy tính vì thiết bị đã tự phân tích; **bật và vẽ vùng phát hiện
trên thiết bị** (trang quản trị / app của hãng) – tCamKit chỉ nghe, không đổi cấu hình. Có cảnh báo: ô kênh **nháy viền cam** kèm nhãn loại,
nút **Sự kiện** (chuông) chuyển màu cam, dòng trạng thái ghi sự kiện mới nhất. Bấm **Sự kiện** để xem danh sách (lọc theo loại, tình trạng
nghe từng thiết bị – sai mật khẩu / không hỗ trợ), bấm đúp để xem kênh. Cảnh báo được ghi nhật ký (`camera-events.jsonl` trong thư mục dữ liệu)
và hiện thành **vạch đỏ** trên thanh thời gian tRec. Tắt ở Cài đặt › Chung › Xem trực tiếp.
Từ 0.8, hộp thoại Sự kiện **lọc theo khoảng ngày** (hôm nay, hôm qua, 7 / 30 ngày) **và thiết bị**, **Xem lại bản ghi** mở tRec đúng kênh và
đúng giờ của sự kiện, **Xuất CSV** (mở bằng Excel) các dòng đang hiện.

**Tự ghi khi camera báo (từ 0.8):** Cài đặt › Chung › **Ghi hình** › *Tự ghi khi camera báo*: **Phát hiện người / xe** hoặc **Mọi phát hiện** –
kênh có cảnh báo tự ghi luồng chính 1 – 10 phút (báo tiếp thì gia hạn), tự dừng khi hết; kênh đang ghi tay giữ nguyên. Cùng chỗ:
**Tự xoá bản ghi cũ hơn** 7 – 90 ngày (chạy nền mỗi 30 phút; đoạn đã khoá trong tRec không bị xoá), ổ ghi còn dưới 5% thì app báo.
**Đóng cửa sổ khi đang ghi** → thu xuống **khay hệ thống**, vẫn ghi (menu biểu tượng khay: Mở tCamKit · Thoát hẳn).
**Khởi động cùng máy tính**: app mở ẩn, tự **ghi tiếp các kênh đang ghi lúc đóng lần trước**.

**Bố cục đã lưu & phóng to số (từ 0.8):** nút **Lưới** › *Lưu bố cục hiện tại…* lưu thiết bị / địa điểm đang xem + số ô + tự xoay trang thành
một mục để mở lại bằng một cú bấm (*Xoá bố cục* để bỏ); app **nhớ bố cục lần trước** khi mở lại. **Lăn chuột trên một ô** để phóng to số
(tới ×8, quanh con trỏ), **kéo** để dời, lăn ngược về ×1 – nhìn rõ biển số, khuôn mặt trên luồng chính.

**Sức khoẻ thiết bị & báo cáo bàn giao (từ 0.7):** nút **Sức khoẻ** (hoặc chuột phải thiết bị › *Kiểm tra sức khoẻ…*) đọc qua API của hãng
(Hikvision ISAPI, Dahua CGI) hoặc ONVIF: **ổ cứng** của đầu ghi (dung lượng, còn trống, lỗi / chưa định dạng), **giờ thiết bị** lệch bao nhiêu
so với máy tính, **kênh đầu ghi mất kết nối**, model, số sê-ri, firmware và ngày phát hành – kết luận *Tốt / Cần chú ý / Nguy hiểm*. Chỉ đọc:
không đổi cấu hình, không đặt lại giờ, không nâng cấp firmware. **Báo cáo bàn giao…** tạo trang HTML (in / lưu PDF từ trình duyệt) cho chủ nhà
/ khách hàng: địa điểm, từng thiết bị, ảnh chụp từng kênh, ổ cứng và số ngày lưu ước tính, kết luận – **không có tài khoản / mật khẩu**.

**Kiểm tra hệ thống (từ 1.0.3):** nút **Kiểm tra hệ thống** (cạnh Sức khoẻ) rà soát cấu hình toàn bộ camera / đầu ghi và chấm điểm 0 – 100:
sức khoẻ thiết bị (ổ cứng, giờ lệch, kênh mất kết nối, firmware cũ), thử ngắn luồng phụ từng kênh (H.265 ở luồng phụ, bitrate quá cao, FPS
thấp / lỗi luồng), tài khoản (đang dùng admin, thiết bị không mật khẩu, **nhiều thiết bị dùng chung một mật khẩu** – chỉ so trong máy, không
ghi mật khẩu ra), xem từ xa qua địa chỉ Internet thay vì VPN, kênh ẩn mà vẫn ghi, ổ ghi sắp đầy. Mỗi kết luận có gợi ý sửa; báo cáo HTML
`kiem-tra-he-thong_<ngày>.html` (in / lưu PDF được, không chứa tài khoản / mật khẩu). Chỉ đọc – không đổi cấu hình, không thử mật khẩu; khoá app
bật thì cần mật khẩu.

**Sơ đồ mặt bằng (từ 0.7):** nút **Sơ đồ** – mỗi địa điểm một ảnh bản vẽ (ảnh chụp bản vẽ, ảnh màn hình bản đồ, sơ đồ vẽ tay…). Bật
**Đặt camera**, chọn kênh rồi bấm vào ảnh để đặt; kéo để dời, chuột phải để bỏ. Khi xem: bấm điểm camera để xem kênh đó trên lưới; điểm
**nháy cam** khi kênh đang có cảnh báo từ camera. Ảnh và vị trí chỉ lưu trên máy (`maps/`, `maps.json` trong thư mục dữ liệu).

**Nhẹ máy khi xem nhiều camera:** lưới nhiều ô tự dùng **luồng phụ** và giảm số hình / giây theo số ô (4 ô: 5 hình / giây · 9 ô: 4 ·
16 ô: 3 · 25 – 36 ô: 2); phóng to một ô dùng **luồng chính**. Chỉ trang lưới đang xem mới mở luồng; thu nhỏ cửa sổ hoặc chuyển sang chế độ
khác thì tạm ngắt luồng xem (camera đang ghi vẫn ghi). Máy có card đồ hoạ thì giải mã bằng GPU; GPU lỗi thì kênh đó tự chuyển sang CPU.

**Cây thiết bị (trái)** – *Tất cả thiết bị* › đầu ghi / camera › từng kênh; chấm xanh = đang có hình, cam = đang kết nối, đỏ = lỗi.
- Nút trên cây: **Thêm** · **Sửa** · **Xóa** · **Nhập danh sách** (.tcc, .m3u, .csv, .xml của SmartPSS / DSS) · **Xuất danh sách** (không kèm mật khẩu).
- Bấm *Tất cả thiết bị* = xem mọi kênh của mọi thiết bị; bấm một đầu ghi = xem các kênh của đầu ghi đó; bấm một kênh = chọn ô của kênh;
  bấm đúp kênh = phóng to kênh đó.
- **Kéo thả** thiết bị để sắp xếp (hoặc chuột phải › Lên trên / Xuống dưới).
- **Chuột phải thiết bị:** Xem tất cả kênh · **Chọn kênh hiển thị…** (tích kênh muốn hiện) · **Dò kênh…** · Ghi hình / Dừng ghi tất cả kênh ·
  Kết nối lại · Sửa · Mở trang quản trị · Lên / Xuống · Xóa. **Chuột phải kênh:** Xem kênh này · Đổi tên kênh · Ẩn / Hiện kênh.

**Thêm đầu ghi:** **Thêm** → chọn hãng, nhập IP, tài khoản, mật khẩu, **Số kênh** (4, 8, 16, 32…) – hoặc bấm **Dò kênh** để app thử từng kênh
(tối đa 32) và tự ẩn kênh chưa gắn camera → **Lưu**. Camera lẻ để Số kênh = 1. Camera ONVIF / hãng khác: chọn **ONVIF** → **Lấy từ ONVIF**;
có sẵn đường dẫn: **Tự nhập đường dẫn**.

**Lưới kênh (giữa)**

| Việc | Cách làm |
|---|---|
| Đổi số ô | **Lưới** → Tự động (vừa số kênh, tối đa 16 ô / trang), 1, 4, **6, 8** (1 ô lớn + ô nhỏ), 9, **13** (1 ô lớn giữa), 16, 25, 36 – hoặc phím **1–9**; nhiều kênh hơn thì **Trang trước / sau** (Page Up / Page Down) |
| Tự xoay trang | **Lưới** › *Tự xoay trang* mỗi 10 / 20 / 30 / 60 giây – lần lượt qua các trang rồi quay lại trang đầu (màn hình giám sát) |
| Điều khiển PTZ | Chuột phải ô › **Điều khiển PTZ…** – giữ nút hướng / Zoom để quay, thả để dừng (hoặc phím mũi tên, + / −); chọn **Vị trí đặt trước** › Đi tới, hoặc **Lưu vị trí hiện tại** (camera / đầu ghi có PTZ qua ONVIF). **Tay cầm chơi game / joystick USB (từ 1.0):** khi bảng PTZ đang mở – cần trái quay / nghiêng (đẩy nhẹ = chậm), cần phải lên / xuống = zoom, nút 1–4 = vị trí đặt trước 1–4, nút 5 / 6 = zoom ra / vào |
| Phóng to một ô | Bấm đúp ô (hoặc Enter); bấm đúp / Esc để thu về lưới |
| Di chuyển ô chọn | Phím mũi tên |
| Toàn màn hình | Ctrl+Enter / F11 / **Toàn màn hình** – cửa sổ ffplay độ trễ thấp, luồng chính |
| Chụp ảnh | **Chụp ảnh** – JPG độ phân giải gốc ở `Video\tCamKit\<thiết bị> - <kênh>\` |
| Ghi hình | **Ghi hình** / **Dừng ghi** – mỗi 15 phút một tệp MP4, hình chép nguyên không nén lại |
| Xem lại trên đầu ghi | **Xem lại** – nhập thời điểm (giờ của đầu ghi) và số phút; Hikvision, Ezviz, Dahua, Imou, KBVision, Uniview |

**Chuột phải một ô:** Toàn màn hình · Phóng to / Thu về lưới · **Luồng chính (nét)** cho riêng ô đó · Chụp ảnh · Ghi hình / Dừng ghi ·
**Xem lại trên đầu ghi…** · **Tải đoạn ghi về máy…** (MP4) · Mở thư mục ghi · **Thông tin & chất lượng luồng** (từ 1.0: đo thử 10 giây – FPS thật, bitrate, lỗi luồng, kèm nhận xét và gợi ý cài đặt; chỉ đọc, không đổi cấu hình camera) · Kết nối lại ·
Đổi tên kênh · Ẩn kênh khỏi lưới · Sao chép đường dẫn (không mật khẩu) · Sửa thiết bị · Mở trang quản trị.

**Nhiều địa điểm, nhiều đường kết nối (từ 0.2):**
- **Địa điểm** (cửa hàng, chi nhánh, nhà…): đặt trong hộp thoại thiết bị; cây hiện *Địa điểm › Đầu ghi › Kênh*. Bấm một địa điểm để xem mọi kênh
  của nơi đó; kéo thả thiết bị lên địa điểm khác để chuyển; chuột phải địa điểm › Đổi tên.
- **Địa chỉ dự phòng**: thêm tên miền DDNS (kèm cổng RTSP đã mở, VD `cuahang.ddns.net:5541`) và / hoặc IP VPN (Tailscale `100.x.x.x`).
  App thử địa chỉ chính trước, không kết nối được thì **tự chuyển** sang địa chỉ kế. Góc dưới mỗi ô ghi đường đang dùng và thông tin luồng gốc:
  `LAN / WAN / VPN · Chính / Phụ · H.265 · 2560×1440 · 25 fps`.
- **Dò kênh** đọc thẳng số kênh và **tên kênh** từ đầu ghi (Hikvision ISAPI, Dahua / KBVision CGI, ONVIF); thiết bị không trả lời thì thử luồng từng kênh.
- **Sao lưu có mật khẩu** (Xuất danh sách › *.tccbak*): mang danh sách (kèm mật khẩu camera) sang máy khác – tệp mã hóa ChaCha20-Poly1305 bằng
  mật khẩu bạn đặt; máy mới: Nhập danh sách › chọn tệp › nhập mật khẩu. Quên mật khẩu sao lưu thì không mở được.
- **Ghi hình chống mất điện**: tệp MP4 phân mảnh – mất điện / tắt máy đột ngột chỉ mất vài giây cuối, tệp vẫn xem được.
- **Ghi hình tự nối lại**: rớt mạng / camera khởi động lại → ô hiện **REC** màu cam (chấm rỗng), app tự ghi tiếp sau 5 – 60 giây sang tệp mới và báo ở dòng trạng thái.

**Tổng quan (từ 0.3):** nút **Tổng quan** – số địa điểm, thiết bị, kênh; **thiết bị trực tuyến** (app thử mở kết nối tới từng thiết bị,
lần lượt địa chỉ chính rồi dự phòng – không đăng nhập); số kênh đang ghi; dung lượng trống của ổ ghi; lỗi gần đây của các ô đang xem.

- Lưới nhiều ô dùng **luồng phụ** (nhẹ); 1 ô / phóng to / bật *Luồng chính* dùng **luồng chính** (nét). Đổi lưới hay trang không ngắt các kênh đang xem.
- Mất kết nối: ô báo lý do (sai mật khẩu, sai đường dẫn, camera tắt…) và **tự nối lại**. Sai mật khẩu thì 60 giây mới thử lại –
  tránh camera khoá tài khoản.
- **Thông tin camera là dữ liệu cá nhân:** cả danh sách (tên, địa chỉ, tài khoản, mật khẩu) được **mã hóa theo cách riêng của tCamKit**
  (khoá gắn với bản cài và máy này) – không tệp nào lưu chữ thường; chép sang máy khác thì không đọc được, app giữ lại tệp cũ và nhắc thêm lại.
- **Mật khẩu đã lưu không hiện lại ở bất cứ đâu**, kể cả trong app: hộp thoại Sửa để trống ô mật khẩu (để trống = giữ nguyên, gõ mới = thay),
  đường dẫn luôn hiện dạng `admin:***@…`, xuất danh sách và dòng lệnh không bao giờ kèm mật khẩu. Quên mật khẩu thì đặt lại trên camera.
  Tên camera, địa chỉ, tài khoản (dữ liệu cá nhân) hiện màu xanh lá.
- **Nhập từ SmartPSS / DSS / KBiVMS (Dahua, KBVision):** trong phần mềm đó chọn *Thiết bị › Xuất* ra tệp `.xml`, rồi kéo thả vào tCamKit.
  App lấy tên, địa chỉ, tài khoản; **mật khẩu trong tệp đã bị phần mềm kia mã hóa nên để trống** – chọn từng ô, bấm **Sửa** và nhập
  lại mật khẩu (app mã hóa lại bằng cách riêng). Thiết bị thêm bằng **số sê-ri (P2P)** cần nhập địa chỉ IP trong mạng nội bộ.

## 4. tScan – Tìm camera

1. **Dải mạng**: để trống = dò **mọi card mạng** của máy (Wi-Fi, dây, VPN – tối đa 4 dải); hoặc nhập 3 số đầu địa chỉ IP, VD `192.168.1`.
2. Bấm **Dò camera**: app hỏi camera ONVIF (WS-Discovery), **Hikvision / HiLook (SADP)** và **Dahua / KBVision / Imou (DHIP)** trong mạng,
   rồi quét các cổng camera (554 RTSP, 80, 8000 Hikvision, 37777 Dahua, 34567 XMeye, 9000 Reolink…) trên 254 địa chỉ – khoảng 10 – 30 giây.
3. Bảng hiện IP, **hãng đoán**, tên / model, cổng đang mở, **địa chỉ MAC**, **số sê-ri**, **tìm thấy qua** (ONVIF / SADP / DHIP / Cổng).
   Thiết bị **chưa kích hoạt** (mới mua, chưa đặt mật khẩu) được đánh dấu – đặt mật khẩu lần đầu bằng trang quản trị hoặc công cụ của hãng. Chọn một dòng → **Thêm vào lưới xem** (hoặc bấm đúp):
   hộp thoại camera điền sẵn hãng, IP – nhập tài khoản, mật khẩu, bấm **Lấy từ ONVIF** hoặc **Kiểm tra luồng**, rồi **Lưu**.
4. **Mở trang quản trị** mở trang web của thiết bị trong trình duyệt.

**Tường lửa Windows:** lần dò đầu, app hiện hướng dẫn trước (xem lại: nút **Tường lửa…**). Khi Windows hỏi *"Windows Defender Firewall has
blocked some features of this app"*: tích **Private networks** (mạng riêng) → **Allow access**, rồi bấm **Dò camera** lần nữa (trong lúc chờ bạn
chọn, Windows chặn trả lời của camera). Nếu Windows chỉ tích sẵn ô *Public*, mạng đang được đặt là **Công cộng** – nên đổi sang **Riêng**
(Cài đặt › Mạng & Internet › Thuộc tính). Không thấy camera và mạng đang là Công cộng, app sẽ nhắc ở dòng trạng thái.

tScan **chỉ đọc**: không thử mật khẩu, không đổi cấu hình thiết bị.

## 5. tRec – Ghi hình & xem lại

**Thanh thời gian (từ 0.4)** – ở trên cùng: mỗi camera một hàng, 24 giờ của ngày đã chọn; **thanh xanh** = có hình đã ghi, **vạch cam** = ảnh chụp.
- Chọn ngày ở ô ngày (chỉ liệt kê ngày có ghi) hoặc nút **‹ ›**. **Lăn chuột** trên thanh để phóng to tới 1 giờ / thu về 24 giờ.
- **Bấm** một điểm = chọn thời điểm (vạch đỏ); **bấm đúp** hoặc **Phát từ thời điểm chọn** = phát **nối tiếp** các đoạn 15 phút từ đúng
  giây đó (chỗ trống thì nhảy tới đoạn ghi kế tiếp). **Tốc độ** ×2 / ×4 / ×8 / ×16 để tua nhanh (từ ×4 tắt tiếng).
- Trong cửa sổ phát: **Space** tạm dừng · **S** xem **từng khung hình** · **← / →** tua 10 giây · **↑ / ↓** tua 1 phút · **Esc** đóng.
- **Xuất đoạn:** giữ **Shift** rồi kéo trên hàng của camera để chọn khoảng → **Xuất đoạn đã chọn** → tệp `clip_<ngày>_<giờ đầu>_<giờ cuối>.mp4`
  trong thư mục camera (ghép nhiều đoạn, chép nguyên hình không nén lại – rất nhanh; điểm đầu lùi về khung hình khoá gần nhất).
- **Vạch đỏ** ở mép trên hàng = cảnh báo do camera phát hiện (từ 0.7) – bấm vào đó để xem lại đúng lúc có chuyển động / người / xe.
- **Xem đồng bộ nhiều kênh (từ 0.7):** **Ctrl + bấm tên** 2–9 camera bên trái (vạch xanh đánh dấu), bấm thời điểm, bấm **Xem đồng bộ** →
  một cửa sổ lưới ghép 2×1 / 2×2 / 3×3 phát các camera **cùng một giờ** – lần theo một người đi qua nhiều camera. Camera không có đoạn ghi
  lúc đó là ô đen. **Xuất đoạn ghép:** chọn thêm khoảng (Shift + kéo) → video `ghep_<ngày>_<giờ>.mp4` trong thư mục ghi (mã hoá lại H.264).
- **Dung lượng (tFolderAudit):** mở thư mục ghi bằng tFolderAudit (tKit) – cây dung lượng theo camera / ngày, file lớn nhất, tăng trưởng;
  chưa có tFolderAudit thì tự cài từ bản phát hành chính thức.

- Danh sách **video đã ghi** và **ảnh đã chụp** của mọi camera, mới nhất trước (thư mục `Video\tCamKit\<tên camera>\`).
- **Xem** (Enter / bấm đúp) mở video bằng ffplay; ảnh mở bằng trình xem ảnh của máy.
- **Cắt đoạn**: nhập thời điểm bắt đầu và độ dài (phút:giây) → tệp MP4 mới bên cạnh (chép nguyên hình, không nén lại – rất nhanh).
- **Mở video khác…** / kéo thả: mở video xuất từ đầu ghi (`.mp4`, `.dav`, `.264`, `.h265`…).
- **Mở thư mục**, **Xóa** (hỏi lại), **Làm mới** (F5).
- **Khoá / mở khoá** (từ 0.8): giữ một đoạn làm bằng chứng – không bị tự xoá khi dọn bản ghi cũ (app và Gateway), xoá tay phải xác nhận thêm;
  danh sách ghi *[đã khoá]* (tệp đánh dấu `<tên>.lock` cạnh tệp).
- Tải đoạn ghi từ đầu ghi (tLive) dài: dòng trạng thái hiện % – **bấm dòng trạng thái để dừng**.

**Công cụ nâng cao (từ 1.0)** – nút ✨ cuối thanh nút, làm trên camera đang chọn ở thanh thời gian:
- **Tua nhanh cả ngày:** cả ngày ghi còn khoảng 2 phút (`tuanhanh_<ngày>.mp4`) – xem nhanh mọi chuyện trong ngày. Rất nhanh vì chỉ giải mã khung hình khoá.
- **Tìm theo vùng…:** khoanh một vùng trên khung hình (cửa kho, két tiền, chỗ để xe) → tCamKit tìm **mọi lúc vùng đó thay đổi** trong đoạn đã
  chọn (Shift + kéo) hoặc cả ngày, đánh dấu **vạch tím** ở mép dưới hàng; **F3** nhảy tới lần kế tiếp, bấm đúp để phát.
- **Vùng che riêng tư…:** khoanh các vùng cần che (khuôn mặt, cửa sổ nhà bên…) – tô đen khi **Xuất đoạn đã chọn – có che vùng** và khi tua
  nhanh; bản ghi gốc không đổi. Đổi vùng che cần mật khẩu khoá app (nếu đặt).
- **Gói bằng chứng:** video đang chọn trong danh sách (hoặc đoạn Shift + kéo) → thư mục `Video\tCamKit\bang-chung\bang-chung_<camera>_<giờ>\` gồm
  video **chép nguyên từng byte**, mã **SHA-256**, ảnh tóm tắt 12 khung hình, `manifest.json` và `index.html` (in ra giấy được) – không có tài
  khoản / mật khẩu. Người nhận kiểm tra tệp còn nguyên bằng cách tính SHA-256 và so với mã trong gói.
- **Kế hoạch lưu trữ (từ 1.0.3):** dung lượng ghi **thật** mỗi ngày của từng camera (trung bình 7 ngày gần nhất), đang lưu được bao nhiêu ngày,
  ổ ghi còn trống bao nhiêu, **đầy sau bao nhiêu ngày** với mức ghi hiện tại, và nếu dành cả ổ thì lưu được bao lâu; camera có dung lượng ngày gần
  nhất tăng vọt (đổi bitrate, nhiễu ban đêm, cây lay) được đánh dấu.

## 6. tTool – Công cụ camera

**Tạo đường dẫn RTSP** – chọn hãng, nhập IP, cổng (0 = mặc định), kênh, tài khoản, mật khẩu, luồng chính / phụ → đường dẫn đầy đủ.
**Sao chép đường dẫn** (dán vào VLC, đầu ghi khác…) · **Kiểm tra luồng** (mã hóa H.264 / H.265, độ phân giải, khung hình / giây, tiếng) ·
**Xem** · **Thêm vào lưới xem**.

| Hãng | Luồng chính (kênh 1) | Ghi chú |
|---|---|---|
| Hikvision / HiLook / Ezviz | `/Streaming/Channels/101` (phụ `102`) | Ezviz: mật khẩu là mã xác minh trên tem |
| Dahua / KBVision / Imou | `/cam/realmonitor?channel=1&subtype=0` (phụ `subtype=1`) | Imou: mật khẩu là Safety Code |
| Tapo / VIGI | `/stream1` (phụ `/stream2`) | Tapo: tạo *Tài khoản camera* trong app Tapo |
| Uniview | `/unicast/c1/s0/live` (phụ `s1`) | |
| Reolink | `/h264Preview_01_main` (phụ `_sub`) | bật RTSP trong cài đặt camera |
| XMeye / iCSee | `/user=…&password=…&channel=1&stream=0.sdp` | tài khoản nằm trong đường dẫn |
| Yoosee · CamHi | `/onvif1` · `/11` | |

**Tính dung lượng ổ ghi** – độ phân giải, chuẩn nén (H.264, H.264+, H.265, H.265+), khung hình / giây, số camera, giờ ghi mỗi ngày,
% thời gian có ghi (ghi theo chuyển động), số ngày lưu → dung lượng cần và cỡ ổ gợi ý; nhập **Ổ cứng có sẵn** để biết lưu được bao nhiêu ngày.
Ước lượng theo bitrate trung bình – cảnh nhiều chuyển động, ban đêm nhiễu cần nhiều hơn.

## 7. Dòng lệnh

`tCamKit-cli` (cùng thư mục với `tCamKit.exe`) – dùng cho script, máy chủ, triển khai hàng loạt:

| Lệnh | Việc |
|---|---|
| `--brands` | danh sách hãng và mẫu đường dẫn |
| `--rtsp-url <hãng> <IP> [--user U] [--pass P] [--port N] [--ch N] [--sub]` | in đường dẫn RTSP |
| `--list [--json]` · `--add <tên> --brand <hãng> --host <IP> [--chans 16] [--site <địa điểm>] [--alt <ddns:cổng,ip-vpn>] …` · `--remove <tên>` | quản lý danh sách camera |
| `--backup <tệp.tccbak>` · `--restore <tệp.tccbak> [--replace]` | sao lưu / khôi phục có mật khẩu (biến `TCC_BACKUP_PASS` hoặc nhập) |
| `--import <tệp>` · `--export <tệp.tcc\|m3u>` | nhập (.tcc, .m3u, .csv, .xml SmartPSS / DSS) / xuất (không mật khẩu) |
| `--scan [--prefix 192.168.1] [--json]` | dò camera trong mạng (ONVIF, SADP, DHIP, quét cổng; không `--prefix` = mọi card mạng) |
| `--ptz <tên camera> [--ch N] --move x,y,z [--ms 800] \| --stop \| --presets \| --goto <mã> \| --set-preset <tên>` | điều khiển PTZ qua ONVIF (x, y, z từ -1 đến 1) |
| `--onvif <IP> [--user U] [--pass P]` | hỏi camera ONVIF: hãng, model, đường dẫn luồng |
| `--channels <tên đầu ghi> [--max 16] [--save]` | dò kênh có hình |
| `--playback <tên đầu ghi> [--ch N] --from "2026-01-31 08:30" [--minutes 5] <đoạn.mp4>` | tải đoạn ghi trên đầu ghi |
| `--probe <rtsp://… \| tên camera> [--ch N]` | kiểm tra luồng (kênh N của đầu ghi) |
| `--snapshot <rtsp://… \| tên camera> <ảnh.jpg>` | chụp ảnh |
| `--record <rtsp://… \| tên camera> <thư mục> [--minutes N]` | ghi hình N phút |
| `--timeline <camera \| thư mục> [--date 2026-01-31] [--json]` | các ngày có ghi / các đoạn ghi trong ngày |
| `--clip <camera \| thư mục> --from "2026-01-31 08:30" --to "2026-01-31 08:45" <đoạn.mp4> [--dir <thư mục ghi>]` | xuất đoạn từ các tệp đã ghi |
| `--storage [--res 1080p] [--codec h265] [--fps 15] [--cams 8] [--days 30] [--hdd 4]` | tính dung lượng ổ ghi |
| `--capabilities` · `--find-app <khoá>` · `--detect <file…>` · `--version` | tKit Link, chẩn đoán |
| `--mcp` · `--mcp-config` · `--mcp-clients` · `--mcp-install <tên\|all>` · `--mcp-uninstall <tên\|all>` | máy chủ MCP cho trợ lý AI (chỉ đọc: `list_devices`, `device_status`, `recordings`, `gateway_events`, `camera_events`, `device_health`, `snapshot`, `find_cameras`, `storage_estimate`, `rtsp_url`, `brands`) – tự thêm vào cấu hình trợ lý AI, sao lưu tệp cũ |
| `--explorer-menu on\|off` | Windows: bật / tắt menu chuột phải Explorer (triển khai hàng loạt) |
| `--browser-status` · `--browser-install [chrome,edge,chromium,brave,cốc cốc,firefox]` · `--browser-uninstall [ds]` | kết nối / gỡ extension trình duyệt tKit tinsoftware (không ghi danh sách = mọi trình duyệt có trên máy) |
| `--events <tên camera\|all> [--seconds 60] [--json] [--log]` · `--events-log [--limit 50] [--json]` | nghe cảnh báo do camera phát hiện (ISAPI / Dahua CGI / ONVIF) · xem nhật ký cảnh báo |
| `--mosaic <camera 1> <camera 2> … <ra.mp4> --from "…" --to "…" [--dir <thư mục ghi>]` | xuất đoạn ghép lưới 2–9 camera cùng giờ |
| `--health <tên camera\|all> [--json]` | sức khoẻ thiết bị (ổ cứng, giờ, kênh, firmware) – mã thoát 3 = có vấn đề |
| `--handover <báo cáo.html> [--site <địa điểm>] [--title "…"] [--note "…"] [--no-snapshots]` | báo cáo bàn giao lắp đặt (không tài khoản / mật khẩu) |
| `--add … --onvif-url http://<IP>:<cổng>/onvif/device_service` | địa chỉ ONVIF – cổng web khác 80 thì cảnh báo / dò kênh dùng cổng này |
| `--timelapse <camera> <ra.mp4> [--date yyyy-mm-dd] [--minutes 2] [--masked]` | tua nhanh cả ngày (1.0) |
| `--region-search <camera> --from "…" --to "…" --rect x,y,w,h [--sens 0.03] [--json]` | thời điểm vùng (tỉ lệ 0..1 của khung hình) thay đổi |
| `--mask <camera> [x,y,w,h;… \| off]` · `--clip … --masked` | vùng che riêng tư · xuất đoạn có che vùng |
| `--evidence <đoạn.mp4> [--out thư mục] [--cam tên]` | gói bằng chứng (SHA-256, ảnh tóm tắt, manifest) |
| `--quality <camera> [--ch N] [--sub] [--seconds 15] [--json]` | cố vấn chất lượng luồng (chỉ đọc) |
| `--audit [--json] [--out báo-cáo.html] [--no-stream-test] [--seconds 6]` | kiểm tra cấu hình toàn hệ thống, chấm điểm (mã thoát 3 = có mục nguy hiểm) |
| `--storage-plan [--dir <thư mục ghi>] [--json]` | kế hoạch lưu trữ theo dung lượng ghi thật |

Mã thoát: 0 được · 1 lỗi / không có · 2 sai tham số.

Bản giao diện nhận thêm (tKit Link, extension trình duyệt): `tCamKit --page live|scan|rec|tool|health|overview|events` (mở thẳng trang) ·
`tCamKit --camera <IP | tên máy>` (chọn thiết bị trong tLive; chưa có thì mở hộp Thêm camera điền sẵn địa chỉ) ·
`tCamKit --add-camera <IP> [--brand hãng]` · `tCamKit --mode tlive|tscan|trec|ttool`.

### tCam Gateway (từ 0.5) – máy ghi luôn bật thay đầu ghi

`tCamKit-cli --gateway` chạy nền không giao diện trên một máy luôn bật (mini PC, PC cũ, Raspberry Pi 4/5 – bản `tCamKit-cli-linux-arm64`,
NAS chạy Linux): **ghi hình 24/7 hoặc theo lịch**, **phát hiện chuyển động** (gửi ảnh qua **Telegram**), **tự xoá bản ghi cũ**, và một
**trang web cho điện thoại** (xem trực tiếp, xem lại, tải đoạn ghi). Dùng chung danh sách camera đã mã hóa và thư mục ghi với app –
tRec (thanh thời gian) đọc được bản ghi của Gateway.

1. Thêm camera (app tLive, hoặc `--add`), rồi chọn kênh cần ghi:
   `tCamKit-cli --gateway channel "Cổng trước" --record always --motion on` ·
   `--record schedule --hours "1-5 08:00-18:00; 6 08:00-12:00"` (1 = thứ Hai … 7 = Chủ nhật) · `--record motion` (chỉ ghi khi có chuyển động, ghi tiếp 60 giây) ·
   `--sensitivity 0.02` (nhỏ = nhạy hơn) · **`--source camera`** – dùng **cảnh báo của chính camera** (chuyển động, vượt hàng rào, người / xe…)
   thay vì Gateway tự phân tích hình: nhẹ máy hơn hẳn (Raspberry Pi gánh được nhiều kênh), không báo nhầm vì lá cây / đổi sáng nếu camera
   có lọc người / xe · `--source scene` quay lại tự phân tích · `--remove`.
   Gateway tự **kiểm tra sức khoẻ** các thiết bị 2 phút sau khi chạy rồi mỗi 6 giờ – có vấn đề mới (ổ cứng lỗi, giờ lệch, kênh mất kết nối)
   thì ghi nhật ký và báo Telegram.
2. Giữ bao lâu: `tCamKit-cli --gateway set --keep-days 30 --max-use 90` (quá 30 ngày, hoặc ổ dùng quá 90% thì xoá đoạn cũ nhất trước).
   **Ghi trước sự kiện (từ 0.8):** `--gateway set --pre 10` – kênh `--record motion` luôn giữ 10 giây gần nhất trong bộ đệm (`.pre`), có chuyển
   động thì bản ghi **bắt đầu từ trước lúc sự kiện** (thấy người đi tới, không chỉ lúc đã ở giữa khung hình). Bản ghi chia đoạn 10 giây;
   chụp ảnh và gửi Telegram chạy nền – ghi hình bắt đầu ngay, không chờ mạng.
3. Web cho điện thoại: `tCamKit-cli --gateway web-pass` (mật khẩu ≥ 8 ký tự, chỉ lưu bản băm) → mở `http://<IP máy Gateway>:8787`.
   Xem từ xa: cài **Tailscale** (hoặc WireGuard) trên máy Gateway và điện thoại – **không mở cổng ra Internet**.
4. Cảnh báo Telegram: tạo bot bằng @BotFather, lấy mã cuộc trò chuyện, rồi `tCamKit-cli --gateway telegram --chat <mã>` (nhập token –
   token được mã hóa như mật khẩu camera) · `--gateway telegram-test`.
5. Chạy: `tCamKit-cli --gateway run` (Ctrl+C để dừng) · tự chạy khi bật máy: `tCamKit-cli --gateway install` (Linux: dịch vụ systemd;
   Windows: in lệnh tạo tác vụ khi đăng nhập) · `--gateway status` · `--gateway cleanup`.

6. **Home Assistant / MQTT (từ 1.0):** `tCamKit-cli --gateway mqtt --host 192.168.1.10 [--user U] [--topic tcamkit]` (mật khẩu broker hỏi riêng, mã
   hóa như token Telegram) · `--gateway mqtt-test` · `--gateway mqtt off`. Mỗi kênh có cảm biến chuyển động (`<chủ đề>/<kênh>/motion` ON / OFF) và
   ảnh chụp sự kiện (`…/snapshot`) – Home Assistant **tự nhận** (MQTT discovery), không cần sửa cấu hình.
7. **Xem mượt trên điện thoại (HLS, từ 1.0):** trang kênh của web Gateway có **Xem mượt (HLS, ít dữ liệu)** – phát luồng phụ có tiếng, tốn ít 4G hơn
   nhiều so với ảnh trực tiếp. Gateway chỉ chạy khi có người xem, tự dừng sau 60 giây không ai xem. Luồng phụ H.265 có thể không phát trong
   trình duyệt – khi đó dùng ảnh trực tiếp.
8. **Tự kiểm tra bản ghi mỗi đêm (từ 1.0.3):** mỗi ngày lúc 03:30 Gateway rà bản ghi **ngày hôm trước** của các kênh đặt ghi: **mất đoạn** dài hơn
   5 phút trong giờ phải ghi, kênh **không ghi gì cả ngày**, **tệp hỏng** (0 byte, quá nhỏ, không đọc được), và số ngày lưu thực tế so với cài đặt.
   Có vấn đề (hoặc khác đêm trước) thì báo Telegram; kết quả có ở trang web của Gateway, MQTT `<chủ đề>/rec_check` và cảm biến Home Assistant
   "Kiểm tra bản ghi". `--gateway set --rec-check on|off --rec-check-at 03:30 --rec-check-gap 5` · kiểm tra ngay: `--gateway rec-check [--date …]`
   (mã thoát 3 = có vấn đề). Nhẹ cho Raspberry Pi: chỉ đọc thử tệp đầu / cuối mỗi đoạn liền và tệp nghi ngờ.

Windows: lần đầu chạy web, tường lửa sẽ hỏi – cho phép **Private networks** để điện thoại trong mạng (hoặc qua Tailscale) mở được trang. Cần: ffmpeg, curl. Mỗi kênh ghi chép nguyên hình (không nén lại) nên CPU rất nhẹ; phát hiện chuyển động dùng luồng phụ thu nhỏ 2 hình / giây.

## 8. Câu hỏi thường gặp

**Camera hiện "Sai tài khoản hoặc mật khẩu"?** Kiểm tra lại trong app của hãng. Ezviz dùng mã xác minh trên tem, Imou dùng Safety Code,
Tapo cần *Tài khoản camera* tạo trong app Tapo (không phải tài khoản TP-Link).

**"Không kết nối được"?** Máy tính và camera phải cùng mạng; kiểm tra IP (tScan), cổng RTSP (thường 554) và đã bật RTSP (Reolink, Ezviz).

**Camera P2P (chỉ thêm bằng số sê-ri) có xem được không?** Được nếu camera có RTSP và bạn biết IP trong mạng nội bộ – dùng tScan để tìm.
tCamKit không dùng máy chủ cloud của hãng.

**Xem từ xa (ngoài nhà / công ty)?** Dùng VPN về mạng có camera. Không nên mở cổng RTSP ra Internet – dễ bị dò mật khẩu.

**Ghi hình tốn bao nhiêu?** Dùng tTool › Tính dung lượng ổ ghi. Camera 1080p H.265 khoảng 8 – 10 GB / ngày.

**Pháp lý:** chỉ xem và ghi hình camera bạn sở hữu hoặc được phép truy cập; ghi hình nơi có người khác cần tuân thủ quy định về
bảo vệ dữ liệu cá nhân.
