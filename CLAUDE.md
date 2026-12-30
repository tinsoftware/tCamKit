# tCamKit – quy ước khi phát triển

> Gọi tắt khi trao đổi với AI: **tCC** (phân biệt **tCK** = tCleanKit). Giao diện, tài liệu, commit luôn ghi tên thật **tCamKit**.
> Tiền tố mã: unit `tcc_*`, dự án `tcc.lpi`, khoá tKit Link `tcc`, mã bản quyền `TCC-…`, biến môi trường `TCC_*`.
> Thương hiệu & quy tắc chung hệ sinh thái tinsoftware: skill **TS-SKILL** (`.claude/skills/ts-skill/SKILL.md`, bản gốc ở repo
> `tinsoftware/tVietCalendar` – sửa bên đó trước rồi chép sang), tóm tắt `docs/BRAND.md`, `docs/DESIGN.md`.
> **Giao diện app PC theo tGKIT** – `docs/tGKIT.md` (bản gốc ở tFolderAudit, sửa ở đó rồi chép y nguyên sang).
> Liên kết giữa các app tKit: skill **tkit-link** (bản gốc ở tFolderAudit). Khuôn mã: **tMediaKit** (`tinsoftware/tMediaKit`) – unit
> `tcc_ui`, `tcc_sys`, `tcc_i18n`, `tcc_assets`, `tcc_field`, `tcc_combo`, `tcc_menu`, `tcc_view`, `tcc_update`, `tcc_license`, `tcc_settings`
> chép từ `tmk_*` tương ứng (chỉ đổi tên); sửa lỗi chung thì sửa cả hai bên.

## Ghi nhớ – vai trò của Claude

- Ý tưởng là của người dùng; Claude **tư vấn** để làm đúng chuẩn, đúng thuật ngữ, đề xuất cách tốt hơn khi thấy chưa ổn.
  Tham chiếu tool cùng loại về quy trình: VLC, iVMS-4200 / SmartPSS (phần mềm hãng), Blue Iris, tinyCam, ONVIF Device Manager, go2rtc –
  không ghi tên sản phẩm tham khảo trong giao diện, không chép giao diện / dữ liệu của họ.
- Mục tiêu **ra thị trường quốc tế**: mọi chữ hiển thị dịch được (Tiếng Việt + English trước), thuật ngữ theo `docs/thuat-ngu.md` (mục Camera).
- Trang giới thiệu: `https://tinsoftware.net/app/tcamkit` (`AppPageUrl`). Bản phát hành: kho `tinsoftware/tCamKit-releases`.
- **Pháp lý & bảo mật (đã chốt):** chỉ chuẩn mở / đường dẫn công khai của hãng (RTSP, ONVIF, HTTP MJPEG). **Không** dịch ngược giao thức
  P2P / cloud của hãng; **không** giải mã mật khẩu trong tệp xuất của phần mềm khác (SmartPSS / DSS `.xml` – chỉ lấy tên, địa chỉ, tài
  khoản; người dùng gõ lại mật khẩu). tScan chỉ đọc – không thử mật khẩu, không đổi cấu hình thiết bị. Nhắc người dùng chỉ xem camera
  mình sở hữu / được phép (`RightsNote`). **Không đưa dữ liệu thật** (tên thiết bị, IP, số sê-ri, tệp xuất của khách) vào repo, kiểm thử,
  ảnh chụp – dùng dữ liệu giả (192.168.1.64, 1A2B3C4PAZ00000…).
- **Thông tin camera là dữ liệu cá nhân (đã chốt):** cả danh sách (tên, địa chỉ, tài khoản, mật khẩu) lưu `DataDir/cameras.json` bản 2
  `{ "version": 2, "enc": "tc1:…" }` – mã hóa toàn bộ (`tcc_cams.Protect`, bên trong mật khẩu còn mã hóa riêng lần nữa) dạng `tc2:` = ChaCha20-Poly1305 (`tcc_crypto`), khoá =
  SHA-256("tCamKit-cam-v1" | `DataDir/cam.key` (32 byte ngẫu nhiên, quyền 600) | `KitRawMachineId`); `tc1:` (0.1.x) vẫn đọc được. Sao lưu sang máy
  khác: `.tccbak` = ChaCha20-Poly1305, khoá PBKDF2-HMAC-SHA256 (200 000 vòng) từ mật khẩu sao lưu (`ExportBackup` / `ImportBackup`). Không có tệp nào lưu chữ thường. Chép sang máy khác / mất `cam.key` → `CamsLocked`: danh sách rỗng + báo, lần lưu sau đổi tên
  tệp cũ thành `.locked-…` (không ghi đè). **Mật khẩu chỉ ghi, không đọc lại được:** hộp thoại Sửa để trống ô mật khẩu (trống = giữ nguyên),
  không có nút hiện mật khẩu, mọi chỗ hiển thị / dòng lệnh / nhật ký dùng `MaskUrl`, xuất danh sách không kèm mật khẩu; app chỉ giải mã trong
  bộ nhớ lúc dựng đường dẫn để ffmpeg kết nối. Giới hạn đã biết: đường dẫn có mật khẩu nằm trong tham số dòng lệnh của tiến trình ffmpeg
  (chỉ tài khoản Windows / người dùng đó và quản trị viên xem được). Giao diện tô dữ liệu cá nhân xanh lá (`ClrMy`): tên camera trên lưới,
  ô tên / địa chỉ / tài khoản trong hộp thoại.
- **Giấy phép:** ffmpeg / ffprobe / ffplay chạy như **chương trình riêng**, app tự tải về `tools/` (Linux: gói hệ thống) – không đóng gói,
  không liên kết vào exe.

## Sản phẩm

Một app, 4 chế độ (`tcc_modes`): **tLive** xem trực tiếp · **tScan** tìm camera · **tRec** ghi hình & xem lại · **tTool** công cụ camera.
Kế hoạch và lộ trình: `docs/prd.md`.

## Kiến trúc (src/)

| Unit | Vai trò | LCL? |
|---|---|---|
| `tcc_brand` | tên, phiên bản, màu, link, `PrivacyNote`, `RightsNote` | không |
| `tcc_modes` | 4 chế độ: tên, mô tả, biểu tượng (`cctv radar history wrench`), `ModeOfFile` (danh sách camera → tLive, video / ảnh → tRec, `rtsp://` → tTool) | không |
| `tcc_cams` | **lõi camera**: `BRANDS` (mẫu đường dẫn theo hãng `{ch} {ch02} {hik} {hiksub} {user} {pass}` – dữ liệu chung với web `cam-core.js`), `TCamera`, `BuildUrl` / `StreamUrl` / `MaskUrl` / `SplitUrl` / `WithAuth`, `BrandNote`, `GuessBrandByPorts` / `ByText`, `LoadCams` / `SaveCams` (`cameras.json`, mật khẩu `tc1:`), `ImportCamsEx` (.tcc / .m3u / .csv / **.xml DeviceManager của SmartPSS-DSS**: `connect=0` + có dấu chấm → IP, còn lại → `Serial` P2P; cổng 37777 là cổng SDK, không phải RTSP), `ExportCams`, **địa điểm** `Site`, **địa chỉ dự phòng** `Alt` (`StreamUrlsCh` + `PathKind` LAN / VPN / WAN – `TCamStream.CreateMulti` thử lần lượt, kiểm tra TCP nhanh trước với RTSP), **đầu ghi nhiều kênh** (`Chans`, `ChNames`, `ChHide`, `ChanCount` / `ChanNo` / `ChanName`, `StreamUrlCh`), **xem lại qua RTSP** `PlaybackUrl` (Hikvision / Ezviz `/Streaming/tracks/<kênh>01?starttime=…Z`, Dahua / Imou `/cam/playback?…starttime=yyyy_mm_dd_hh_nn_ss`, Uniview `/c<kênh>/b<unix>/e<unix>/replay/` – giờ của đầu ghi), `EstimateKbps` / `StorageBytes` / `StorageDays` / `SuggestHdd` | không |
| `tcc_onvif` | `ApiChannels` (số kênh + tên kênh: Hikvision ISAPI `InputProxy/channels`, Dahua CGI `ChannelTitle`, ONVIF đếm `SourceToken`; tài khoản qua tệp cấu hình curl tạm 600 – không lộ trong danh sách tiến trình), `LocalIPv4` (UDP connect, không gửi gói), `LocalIPv4List` (mọi card mạng: `ipconfig` / `ip` / `ifconfig`), `WsDiscover` (Probe 239.255.255.250:3702), **`SadpDiscover`** (Hikvision, Probe XML → 239.255.255.250:37020: MAC, sê-ri, `Activated`), **`DhipDiscover`** (Dahua, đầu 32 byte `DHIP` + JSON `DHDiscover.search` → 255.255.255.255 / 239.255.255.251:37810), `UdpAsk` (gửi qua từng card, nghe cổng chuẩn – bận thì cổng bất kỳ), `PortScan` (48 luồng, `CAM_PORTS`, bỏ qua máy không mở 554 / 80), `DiscoverAll` (ONVIF → SADP → DHIP → quét cổng mỗi dải /24, `AddFound` gộp theo IP, `Via`), **PTZ** `PtzResolve` (GetCapabilities → XAddr PTZ / Media, GetProfiles → profile của kênh theo SourceToken) / `PtzMove` / `PtzStop` / `PtzPresets` / `PtzGoto` / `PtzSetPreset`, ONVIF SOAP qua curl: `OnvifDeviceInfo`, `OnvifStreams` (GetCapabilities → GetProfiles → GetStreamUri; WS-Security UsernameToken digest SHA-1) – phân tích XML theo tên cục bộ (`TagValues`, tiền tố mỗi hãng khác) | không |
| `tcc_crypto` | ChaCha20-Poly1305 (RFC 8439), HMAC / PBKDF2-SHA256, `RandomBytes` (/dev/urandom; Windows GUID v4 trộn SHA-256), `SelfTest` theo vector RFC (CLI `--selftest-crypto`, CI) | không |
| `tcc_stream` | `DetectChannels` (thử luồng phụ kênh 1..N song song 8 luồng), `TCamStream` (ffmpeg → MJPEG qua stdout, `-hwaccel auto` khi `StreamHwAccel` – không ra ảnh thì `FNoHw` và thử lại ngay bằng CPU, tách FFD8…FFD9, giữ ảnh mới nhất; tự nối lại 2 → 30 s, sai mật khẩu 60 s; treo 20 s → nối lại), `TCamRecorder` (MP4 cắt 15 phút, `-c:v copy`, tiếng → AAC, dừng bằng phím `q`), `Snapshot`, `OpenFullView` (ffplay độ trễ thấp), `ProbeStream` (ffprobe JSON), `FriendlyErr` | không |
| `tcc_gateway` | **tCam Gateway** (`--gateway`, không giao diện, máy luôn bật / ARM64): `gateway.json` (kênh: `record` always / schedule / motion / off, `hours` "1-5 08:00-18:00; 6 …" – `InSchedule`, `motion`, `sensitivity`; `keepDays`, `maxUsePercent`, cổng web; token Telegram **mã hóa bằng `Protect`**, mật khẩu web chỉ lưu **PBKDF2**), ghi `TCamRecorder` cùng thư mục / tên tệp với tLive (`ChanRecDir`), chuyển động `TMotionWatch` (ffmpeg `select=gt(scene,…)` + `metadata=print` trên luồng phụ 2 hình / giây) → sự kiện `gateway-events.jsonl` + ảnh `snap_…` + `TelegramSend` (curl `-K` tệp tạm 600, token không lộ trong tham số / nhật ký), `CleanupOld` (quá N ngày / ổ quá X%, bỏ qua tệp đang ghi), web `TFPHttpServer` (Basic Auth bắt buộc, trang điện thoại, `/snap`, MJPEG `/mjpeg`, `/file` có Range, chặn `..`), `SystemdUnit`; kênh `source: "camera"` (`--source camera`) = ghi / cảnh báo theo cảnh báo của chính camera (`StartCamListeners` / `PumpCamEvents`, không chạy `TMotionWatch`); **tự kiểm tra sức khoẻ** `HealthTick` (luồng `TGwHealthThread`, 2 phút rồi mỗi 6 giờ – `TCC_GW_HEALTH_DELAY` giây để thử; chỉ báo khi khác lần trước); **tự kiểm tra bản ghi mỗi đêm** (1.0.3 – `recCheck` / `recCheckAt` 03:30 / `recCheckGapMin` 5, luồng nền rà ngày hôm trước: mất đoạn trong giờ phải ghi, kênh không ghi gì (kênh chuyển động: chỉ khi có sự kiện), tệp hỏng – cỡ tệp + ffprobe tệp đầu / cuối mỗi đoạn liền và tệp nghi ngờ, ≤ 200 tệp; số ngày lưu thật; `rec-check.json` + nhật ký + Telegram khi có vấn đề / khác đêm trước + MQTT `<chủ đề>/rec_check` + cảm biến HA; trang web; CLI `--gateway rec-check [--date] [--json]` mã 3, `--gateway set --rec-check …`; thử: `TCC_GW_RECCHECK_NOW=1`) | không |
| `tcc_events` | **cảnh báo do chính camera / đầu ghi phát hiện** (chỉ đọc, API chính thức): Hikvision / Ezviz ISAPI `alertStream` (`ParseHikAlerts`, bỏ nhịp `videoloss inactive`, `targetType` human / vehicle), Dahua / KBVision / Imou `eventManager.cgi?action=attach` (`ParseDahuaEvents`, `index` từ 0), ONVIF PullPoint (`CreatePullPointSubscription` → `PullMessages` có WS-Addressing qua `SoapEx`, `Renew`, `Unsubscribe`; `ParseOnvifMessages` bỏ `PropertyOperation="Initialized"`); `TEventListener` mỗi thiết bị một luồng (curl `-N --anyauth -K` tệp tạm 600 xoá sau 1,5 giây; cổng web lấy từ `Onvif` XAddr cùng máy – `--onvif-url`), gộp sự kiện lặp 10 giây, sai mật khẩu chờ 5 phút; `TEvKind` motion / line / intrusion / human / vehicle / tamper / videoloss / alarm; nhật ký `DataDir/camera-events.jsonl` (xoay vòng 5 MB, `Folder` = thư mục ghi của kênh – tRec khớp hàng). Kiểm thử `tests/events_fake.py` (3 kiểu, CI) | không |
| `tcc_health` | **sức khoẻ thiết bị (chỉ đọc)**: Hikvision ISAPI `deviceInfo` (ngày firmware `build yymmdd` → `20yy-mm-dd`) / `ContentMgmt/Storage` (MB) / `System/time` (có múi giờ) / `InputProxy/channels/status`; Dahua CGI `magicBox` (`getSystemInfo`, `getDeviceType`, `getSoftwareVersion` "…, Build Date: …") / `storageDevice getDeviceAllInfo` / `global getCurrentTime`; ONVIF `GetDeviceInformation` / `GetSystemDateAndTime` (API riêng lỗi mà không phải sai mật khẩu → thử ONVIF). Đánh giá `THealthLevel`: ổ lỗi / đầu ghi không ổ = nguy hiểm, giờ lệch > 120 giây / kênh mất kết nối = cần chú ý, firmware > 3 năm = gợi ý. `HandoverHtml` báo cáo bàn giao (ảnh base64, số ngày lưu theo ổ còn tốt, KHÔNG tài khoản / mật khẩu – CI kiểm tra) | không |
| `tcc_healthdlg` | hộp thoại Sức khoẻ & bàn giao (tLive: nút Sức khoẻ, chuột phải thiết bị `DA_HEALTH`): tối đa 4 thiết bị song song, báo cáo bàn giao chụp ảnh luồng phụ ở nền | có |
| `tcc_mapdlg` | **sơ đồ mặt bằng** (tLive nút Sơ đồ): ảnh mỗi địa điểm chép vào `DataDir/maps/` (tên `map_<thời gian>` – không giữ tên gốc), điểm `{cam, ch, x, y}` (0..1) trong `maps.json`; xem: bấm điểm → `FocusChannel`, điểm nháy cam khi `IsAlerting`; sửa: Đặt camera (bấm ảnh, kéo dời, chuột phải bỏ) | có |
| `tcc_evdlg` | hộp thoại Sự kiện (tLive): danh sách mới nhất, lọc loại, tình trạng nghe từng thiết bị, Xem kênh (`FocusChannel`) | có |
| `tcc_audit` | **Kiểm tra hệ thống** (chỉ đọc): `AuditSystem` (`DeviceHealth` + `CheckQuality` luồng phụ 4 luồng song song, kiểm tra cấu hình đã lưu: admin, không mật khẩu, **mật khẩu dùng chung** – chỉ so trong bộ nhớ, địa chỉ WAN, kênh ẩn vẫn ghi, ổ sắp đầy…; mã kết luận ổn định, điểm 100 − trọng số (nguy hiểm 15 / chú ý 6 / gợi ý 2, mỗi mã tối đa 20), xếp loại A–D), `AuditHtml` / `AuditJson` / `AuditSummary` (qua `ScrubSecrets`, không tài khoản / URL); **Kế hoạch lưu trữ** `StoragePlan` (byte / ngày thật – trung bình ≤ 7 ngày gần nhất, bỏ hôm nay và ngày cũ nhất dở dang; ổ trống, đầy sau N ngày, dành cả ổ; ngày gần nhất > 1,5× → tăng vọt). CLI `--audit` (mã 3 = có mục nguy hiểm) / `--storage-plan`, MCP `system_audit`, tLive nút **Kiểm tra hệ thống** (cần `RequireAdmin`; `TCC_DLG=audit`), tRec › Công cụ nâng cao › **Kế hoạch lưu trữ** (`TL_PLAN`) | không |
| `tcc_mcp` | **máy chủ MCP** (`--mcp`, JSON-RPC stdio – khuôn `tfa_mcp`): công cụ CHỈ ĐỌC `list_devices` (không User / Pass, chỉ `has_password`, đường dẫn qua `MaskUrl`), `device_status` (chỉ TCP, không đăng nhập), `recordings` (`CamFolders` / `SegDays` / `ListSegs`), `gateway_events`, `snapshot` (trả ảnh `image/jpeg` base64 + lưu `DataDir/mcp-snapshots`), `find_cameras` (`DiscoverAll`), `camera_events` (nhật ký tcc_events), `device_health`, `system_audit` (tcc_audit), `storage_estimate`, `rtsp_url` (mật khẩu luôn là `PASSWORD`), `brands`; nhật ký `mcp-log.csv` (giờ · công cụ · kết quả). Kiểm thử `tests/test_mcp.py` (CI: không lộ mật khẩu) | không |
| `tcc_mcpclients` | thêm / gỡ `mcpServers.tcamkit` vào mọi trợ lý AI trên máy (skill tkit-link mục 7a – chép `tfa_mcpclients`): Claude Desktop (cả bản Store), Claude Code, Cursor, Windsurf, Antigravity, Gemini CLI, VS Code, Cline, Codex, LM Studio; sao lưu `.bak-tcc-…`, gộp tệp hai khối `{ }`; **khác bản gốc:** `mcpServers` đặt nhầm trong `preferences` được **dời ra gốc** (bản gốc xoá – mất mục của app khác) | không |
| `tcc_single` | **một cửa sổ**: lần mở sau (khoá `running.lock` đang giữ) ghi tham số vào `DataDir/inbox/*.args` (ghi `~….part` rồi đổi tên), cửa sổ chính hỏi 0,4 giây (`SingleTake` → `HandleArgs` – `--mode`, tệp / thư mục) và đưa cửa sổ lên trước; không nhận trong 4 giây → báo "đang chạy" như cũ. Windows `AllowSetForegroundWindow(ASFW_ANY)` | không |
| `tcc_xmenu` | **menu chuột phải Explorer** (Windows, HKCU – skill tkit-link mục 7c): `t C a m K i t ▸` (`KitMenuTitle`) trên thư mục / nền thư mục (Xem lại bản ghi · Mở tCamKit), video `.mp4 .mkv .mov .ts .avi`, danh sách `.tcc .m3u .m3u8 .tccbak`; `MENU_REV`, `XMenuRefresh` khi mở app; Cài đặt › Chung, CLI `--explorer-menu on\|off` (CI Windows kiểm tra registry) | không |
| `tcc_cli` | bản dòng lệnh (`--brands --rtsp-url --list --add [--chans] --remove --import --export --scan --onvif --channels --playback --probe --snapshot --record [--ch] --storage --backup --restore --selftest-crypto --ptz --timeline --clip --gateway --detect --capabilities --find-app --mcp --mcp-config --mcp-clients --mcp-install --mcp-uninstall --explorer-menu --events --events-log --health --handover --mosaic --timelapse --region-search --mask --evidence --quality --audit --storage-plan --lock --browser-status --browser-install --browser-uninstall`, `--add … --onvif-url`) – mã thoát 0 / 1 / 2 | không |
| `tcc_nativehost` | **chương trình nhận của extension trình duyệt tKit tinsoftware** (Native Messaging `net.tinsoftware.tcc`, skill tkit-link mục 7d, hợp đồng `PROTOCOL.md` repo `tinsoftware/tKit-extension`): `tCamKit-cli` (và `tCamKit` khi máy chỉ có exe giao diện) gặp tham số `chrome-extension://…` / `tkit@tinsoftware.net` → `NativeHostRun` trước mọi xử lý khác. Lệnh: `tcc.open` (`value` = IP / tên máy / URL trang web hoặc rtsp của camera → `HostOfValue` chỉ lấy host, bỏ tài khoản; `CamIndexByHost` – địa chỉ chính, đường dẫn tự nhập, địa chỉ dự phòng; mở `tCamKit --camera <host>`) · nút popup `tcc.live` / `tcc.find` / `tcc.rec` / `tcc.health` (`--page live\|scan\|rec\|health`) · `tkit.open` (`TCC_PAGES`) · `tkit.status` / `tcc.status` ("N thiết bị · M kênh đã thêm" – app chưa ghi tệp trạng thái trực tuyến nên không báo online / offline; không dò mạng). Chỉ mở bản giao diện bằng `KitNativeLaunch` – không đăng nhập camera, **không bao giờ trả mật khẩu / URL có mật khẩu / token**. **Khoá app bật** (`tcc_lock`): `tcc.open` / `tkit.status` không trả tên / hãng / địa điểm / số thiết bị – chỉ mở app (app tự hỏi mật khẩu); `--page health` và thêm camera (`AddPrepared` – cả `--add-camera`, tScan) cần mật khẩu ở mức "chỉ xem". Kiểm thử `tests/test_nativehost.py` (CI) | không |
| `tcc_sys`, `tcc_i18n`, `tcc_assets`, `tcc_tools` (tải ffmpeg), `tcc_media` (`Probe`, `TFFTask`, `PlayFile`), `tcc_recent`, `tcc_update`, `tcc_license`, `tkit_*` | khung chung (chép từ tMediaKit) | không |
| `tkit_link`, `tkit_license`, `tkit_ed25519`, `tkit_sha256`, `tkit_browser` | lõi chung tKit – **chép y nguyên** từ tFolderAudit (bản gốc), không sửa ở đây – phải giống hệt từng byte mọi app | không |
| `tcc_kitlink` | tKit Link: `KitRegisterSelf('tcc', …, TCC_CAPS)` (gồm `add-camera`: `tCamKit --add-camera <IP> [--brand hãng]` mở hộp thoại Thêm camera điền sẵn – cho tNetKit; `page`: `tCamKit --page live\|scan\|rec\|tool\|health\|overview\|events`; `camera`: `tCamKit --camera <IP>` chọn thiết bị trong tLive (`TLiveView.FocusHost`), chưa có thì hộp Thêm camera điền sẵn – không tự lưu tài khoản; `tcc_main.HandleArgs`); tRec › Dung lượng mở tFolderAudit với thư mục ghi; **`tcc` chưa có trong `KIT_APPS`** (bản gốc tFolderAudit) → ghi danh / tìm app chưa chạy cho tới khi thêm dòng tCamKit ở bản gốc rồi chép `tkit_link.pas` + skill sang mọi app | không |
| `tcc_view` | `TModeView` – khung chung mỗi chế độ: thanh nút (`FitButtonBar`), dòng trạng thái, một việc nền (`RunFF` / `RunWork`), `NeedFF` | có |
| `tcc_live` | tLive kiểu phần mềm CCTV – trái: `TTreeView` thiết bị › kênh (nút Thêm / Sửa / Xóa / Nhập / Xuất, **kéo thả sắp xếp** `MoveDevice`, chấm trạng thái `TreeDraw`, menu chuột phải `DA_*`: xem tất cả kênh, chọn kênh hiển thị `PickChannels`, dò kênh `StartDetect`, đổi tên / ẩn kênh, ghi cả đầu ghi, lên / xuống); giữa: `TLiveGrid` theo `FSlots` (kênh của thiết bị đang xem hoặc mọi thiết bị, bỏ kênh ẩn), lưới tự động / 1, 4, 6, 8, 9, 13, 16, 25, 36 ô (`LayoutCells` – ô lớn + ô nhỏ; phím 1–9), tự xoay trang (`FTour`), nút Tổng quan, phóng to trong lưới (`FSolo`), menu ô `TA_*` (toàn màn hình, luồng chính riêng ô `FMainOn`, chụp, ghi `FRecs` theo `camId#kênh`, xem lại / tải đoạn ghi trên đầu ghi, thông tin luồng, kết nối lại, sao chép đường dẫn đã ẩn mật khẩu); `Rebuild` giữ luồng trùng đường dẫn; luồng phụ + số hình / giây theo số ô (≤4: 5 · ≤9: 4 · ≤16: 3 · hơn: 2), ô lớn 6, luồng chính 10; **tạm dừng** (`FPaused`, `StopViewStreams` trong `Tick`) khi tLive ẩn / cửa sổ thu nhỏ nếu `LivePauseHidden` – ghi hình `FRecs` không ảnh hưởng; **cảnh báo từ camera** (`LiveCamEvents`): `SyncListeners` theo dấu danh sách thiết bị mỗi 3 giây, `PumpEvents` ghi nhật ký + `FAlertKeys` (ô nháy viền cam 8 giây + nhãn loại), nút Sự kiện (chuông, cam khi có mới) | có |
| `tcc_ptz` | bảng PTZ không chặn (`ShowPtz`): 8 hướng + dừng, zoom, tốc độ, preset; `TPtzWorker` hàng đợi lệnh ONVIF tuần tự (Dừng không bao giờ tới trước Quay) | có |
| `tcc_overview` | Tổng quan (`ShowOverview`): địa điểm / thiết bị / kênh, trực tuyến (`UrlReachable` nền, mỗi thiết bị một luồng, chính rồi dự phòng – không đăng nhập), đang ghi, ổ trống, lỗi gần đây | có |
| `tcc_camdlg` | hộp thoại Thêm / Sửa camera (Kiểm tra luồng, Lấy từ ONVIF – luồng nền + đồng hồ); ô mật khẩu chỉ ghi (`FOldPass`) | có |
| `tcc_scan` | tScan – dò, bảng kết quả (MAC, sê-ri, tìm thấy qua), `OnAddCamera` → tLive `AddPrepared`; Windows: hướng dẫn tường lửa trước lần dò đầu (`ShowFwHint`, `CfgFwHintDone`; nút Tường lửa…; `TCC_FW_HINT=1` để thử trên Linux), `WinPublicNetwork` → nhắc đổi mạng Công cộng sang Riêng | có |
| `tcc_timeline` | lõi thanh thời gian: `ParseSegName` (`YYYY-MM-DD_HH-MM-SS.mp4`, `snap_…jpg`), `ListSegs` / `SegDays` / `CamFolders` (giờ kết thúc = mtime, giới hạn 1 giờ và đoạn kế tiếp), `SegAt`, `WriteConcat` (ffconcat, đường dẫn tuyệt đối, inpoint / outpoint), `ClipArgs`, `SpeedArgs` (setpts / atempo), **lưới ghép đồng bộ** `MosaicCells` (2×1 / 2×2 / 3×3), `MosaicPlayGraph` (ffplay `-f lavfi` `movie=filename=<tên tương đối>:format_name=concat:format_opts=safe=0` – ffplay chạy trong thư mục danh sách, khỏi thoát `C:\`), `MosaicExportArgs` (nhiều đầu vào concat + `xstack`, H.264) – CLI `--timeline` / `--clip` / `--mosaic` | không |
| `tcc_rec` | tRec – **thanh thời gian** `TTimeline` (mỗi camera một hàng, 24 giờ, lăn chuột phóng to tới 1 giờ, bấm = chọn giờ, bấm đúp = phát nối tiếp qua ffconcat bằng `PlayArgs`, tốc độ ×1–×16, Shift + kéo = chọn đoạn → Xuất `clip_…mp4`; vạch đỏ = cảnh báo từ camera; **Ctrl + bấm tên camera** chọn 2–9 hàng `FMulti` → Xem đồng bộ / Xuất đoạn ghép `ghep_…mp4` (kênh không có đoạn ghi lúc đầu = ô đen); nút Dung lượng → `KitOpenApp('tfa', [thư mục ghi])`), danh sách tệp đã ghi / chụp, xem (ffplay), cắt đoạn (`-c copy`), xoá | có |
| `tcc_tool` | tTool – tạo đường dẫn RTSP + kiểm tra luồng; tính dung lượng ổ ghi | có |
| `tcc_main` | cửa sổ chính (khuôn tMediaKit): thanh đầu + `TModeSwitch` (Ctrl+1…4), 4 thẻ, Mở gần đây, kéo thả, `AddCamera`; **Chuẩn tKit 12/2026** (tGKIT mục 5, skill tkit-link mục 6c): tiêu đề cửa sổ không ghi phiên bản (`<Tên app> – <câu giới thiệu / chế độ>`); ô giới thiệu app tinsoftware ở thanh trạng thái (`TTccPromo`, `Click` → `KitLaunchIfInstalled` – đã có thì mở app, chưa có thì trang giới thiệu – mục 6b); bấm logo = Giới thiệu (`TTccHeader.OnLogoClick`, `LogoWidth`), **nút phiên bản** `BtnVer` đầu dãy nút phải (`RefreshVerBtn` / `UpdClick`; `UpdState` trong `tcc_update` từ `latest` / `pub` của update.ini – `RememberLatest` sau mỗi lần hỏi: xanh `bkOk` · cam `bkWarn` có bản mới / đang tải / chờ cài `UpdReady` · đỏ `bkErr` bản mới ra ≥ 30 ngày hoặc cách ≥ 2 bản · tối chưa kiểm tra; thiếu chỗ chỉ còn số phiên bản – `LayoutHeader` → `LayoutHeaderOnce`; thử: `TCC_UPD_LATEST=0.6.0 TCC_UPD_PUB=yyyy-mm-dd`), `MovedCheck` (`--moved-from` → `KitHandleMoved('tcc')` + `TccAfterMove` sửa dịch vụ Gateway systemd) | có |
| `tcc_kitlink` (giao diện) | `KitPickDir` (cài thẳng vào thư mục chọn, thư mục có tệp khác → thư mục con tên app), `KitInstallDialog` → `KitInstallTo`, `KitMoveDialog` (Di chuyển… app tKit khác); Cài đặt › Ứng dụng liên kết nút Di chuyển… chỉ hiện khi app đã có; cuối trang Ứng dụng liên kết khối **Trình duyệt – extension tKit tinsoftware** (`KitBrowserSummary`, KẾT NỐI TRÌNH DUYỆT `KitBrowserInstallAll('tcc', TccCliExe)` · Gỡ kết nối – skill tkit-link mục 7d; Di chuyển… chính tCamKit → `TccAfterMoveAll` gọi `KitBrowserRefresh`); Cài đặt › Bản quyền & cập nhật › **Thư mục cài** (Mở · Di chuyển… chính tCamKit – `KitMoveSelfPrepare`, chỉ bật khi `tcc` có trong `KIT_APPS`) | có |
| `tcc_uistate` | đổi ngôn ngữ / cỡ chữ ngay: `TUiSnap` (chụp / khôi phục thứ người dùng chọn / gõ theo **đường dẫn component** `<lớp>#<thứ tự trong anh em cùng lớp>`: `TTccCombo` (cùng số mục), `TTccSpin`, `TEdit`, `TCheckBox` của tcc_field – không đụng chữ đã dịch), `UiCollect` (component + mục menu + control con, bỏ thứ giữ lại), `UiBlockClear` / `UiBlockCheck` (khối trường giao diện) | có |
| `tcc_ui`, `tcc_field`, `tcc_combo`, `tcc_menu`, `tcc_settings` (trang Chung có **Xem trực tiếp**: `CfgHwDecode` / `CfgPauseHidden` → `ApplyLiveCfg`; trang **Trợ lý AI (MCP)** `SP_AI` theo mục 7a), `tcc_guide`, `tcc_guideform`, `tcc_proform`, `tcc_upddlg` | bộ giao diện tGKIT, Cài đặt, Hướng dẫn (F1) | có |

- **Đổi ngôn ngữ / cỡ chữ áp dụng ngay, không mở lại app** (Chuẩn tKit 12/2026 – mẫu tNetKit PR #61, "cách A"): `LangPick` / `ZoomPick` →
  `QueueRelive` (QueueAsyncCall – không huỷ menu đang xử lý click) → `ReliveAsync`: `I18nInit` + `TranslateLclStrings` + `UiZoom` → `RebuildUI`
  **trong cùng cửa sổ chính** (giữ vị trí / kích thước / toàn màn hình, `Application.MainForm`, khay). Cửa sổ chính: `DestroyUi` huỷ mọi component
  **trừ** các chế độ `Views[]`, Xem nhanh `Quick` (gỡ Parent rồi gắn sang Body mới – luồng phụ không ngắt, không `Reload`), `UpdTimer`, `FInbox`
  (hộp thư một cửa sổ), `FTray` + menu khay (chỉ đổi chữ – `SetTrayCaptions`), cửa sổ con không modal thuộc form (bảng PTZ – không đổi Owner);
  xoá con trỏ cũ **chỉ trong khối `FUiFirst` … `FUiLast`** → `BuildUI` (`FBuilt`: không đặt lại vị trí / kích thước, không thêm lại
  `AddOnUserInputHandler`) → khôi phục màn hình đang xem, kiosk (`FKiosk` ẩn thanh đầu / trạng thái), nút khoá, nút phiên bản / tiêu đề khi đang
  tải bản mới → `XMenuRefresh`. **Mỗi chế độ tự dựng lại trong CÙNG đối tượng** (`TModeView.Relive`): huỷ component của chế độ trừ
  `KeepOnRelive` (đồng hồ), `ClearUiRefs` trên khối của từng lớp (`FVwUiFirst…` tcc_view, `FLvUiFirst…` tLive, `FScUiFirst…` tScan,
  `FRcUiFirst…` tRec, `FTlUiFirst…` tTool), `BuildBase` + `BuildUi` (phần giao diện tách khỏi constructor – constructor khởi tạo trạng thái
  rồi gọi `BuildUi`), `TUiSnap.Restore`, `AfterRelive`. Nhờ vậy **ghi hình (`FRecs` – TCamRecorder / ffmpeg) không bị ngắt**, luồng xem +
  ảnh mới nhất (`FTiles`) giữ nguyên (ô không chớp, không nối lại), nghe sự kiện, dọn bản ghi, việc nền `FJob` (dò camera tScan, cắt / xuất /
  tìm theo vùng tRec, kiểm tra luồng tTool, dò kênh / kiểm tra hệ thống tLive) chạy tiếp; đồng hồ bỏ lượt khi `FReliving`. tLive giữ nút cây
  đang chọn, bề rộng cây (quy đổi theo `GReliveZoomFrom`), nút Sự kiện đang báo; tRec chép trạng thái thanh thời gian (`FKeepTl`: hàng, ngày,
  giờ chọn, đoạn chọn, phóng to, hàng đồng bộ, cuộn) + dòng chọn, không đọc lại đĩa; tScan điền lại bảng + dòng chọn; tTool khôi phục ô nhập
  (ô Đường dẫn khôi phục sau cùng nên đường dẫn dán tay giữ nguyên). Khoá app: trạng thái mở khoá (tcc_lock, toàn cục) không đổi – không hỏi lại
  mật khẩu. tCam Gateway (MQTT / HLS) và MCP là tiến trình riêng (`--gateway` / `--mcp`) – không liên quan. Việc thoát app (`FormCloseQuery`,
  `TLiveView.Destroy`: lưu bố cục, `recording.txt`) không chạy. Cài đặt (hộp modal) đổi ngôn ngữ / cỡ chữ: hộp tự đóng (`SettingsRelive`),
  dựng lại rồi mở lại Cài đặt › Chung. **Đang có hộp thoại modal khác → hoãn** (`FRelivePending`, thanh trạng thái báo, `InboxTick` áp dụng khi
  hộp đóng) – không hỏi mở lại (ghi hình không bị ngắt); lỗi giữa chừng → báo rồi mở lại app. `I18nInit` dựng bảng mới rồi mới thay, giữ bảng cũ
  một lượt (`GOldTbl`). `ReliveRepaint` → `SyncFieldFrames` (tcc_field – GTK2 để khung bo tròn của ô tạo khi cửa sổ đang hiện ở cỡ mặc định).
  **Quy tắc trường giao diện:** trường trỏ tới component do `BuildUI` / `BuildUi` tạo khai báo **trong khối của lớp** (giữa hai trường
  `Pointer`), trong khối CHỈ kiểu lớp TComponent hoặc mảng tĩnh của chúng – string / mảng động / số / record / `TStringList` / luồng / đối tượng
  giữ lại (Views, Quick, đồng hồ) để ngoài khối. Thêm control mới vào chế độ: tạo trong `BuildUi`, trạng thái cần giữ để ngoài khối.
- **Mọi chữ lỗi từ ffmpeg / ffprobe / curl đi qua `ScrubSecrets`** (tcc_cams – che `scheme://user:pass@` và `password=` ở bất kỳ đâu): `FriendlyErr`, `ErrLines`,
  `TCamStream.SetState`, lỗi MCP. ffmpeg in "Error opening input file rtsp://user:pass@…" khi gặp lỗi lạ (VD cổng RTSP trỏ nhầm cổng web) – CI kiểm tra.
  Mật khẩu gõ kèm đường dẫn tự tách sang User / Pass (`MoveUrlAuth` – hộp thoại Sửa và `CamFromJson`), không nằm trong `Url` đã lưu / tệp xuất.
- **Tệp cấu hình curl chứa mật khẩu / token ghi bằng `WritePrivateFile`** (Unix `O_EXCL` quyền 600 ngay khi tạo).
- **`TCamRecorder.Poll`** (tLive `PollRecorders` mỗi 2 giây): ffmpeg thoát vì rớt mạng → tự chạy lại 5 → 60 giây, ô hiện REC cam; `Running` đọc bỏ đầu ra
  của ffmpeg để ống không nghẽn khi ghi dài. Luồng nghe sự kiện bị thay → `FEvGrave`, giải phóng khi `Finished` (không `WaitFor` trên giao diện).
- **0.8:** ffmpeg ghi hình gắn với tiến trình app (Linux `PR_SET_PDEATHSIG` qua `TProcess.OnForkEvent`, Windows Job Object
  `KILL_ON_JOB_CLOSE` – không dùng unit `Windows` trong tcc_stream vì `TCriticalSection` của nó che SyncObjs) – chỉ cho `TCamRecorder` (tạo ở
  luồng chính: PDEATHSIG bắn khi *luồng* tạo nó kết thúc). `UniqueCamName` (thêm / sửa / nhập / CLI) – tên trùng ghi chung thư mục.
  `CleanupOld` / `SegLocked` / `SetSegLocked` ở **tcc_timeline** (khoá = tệp `<đoạn>.lock`). tLive: `EventRecord` (`LiveEventRec` 0/1/2,
  `LiveEventRecMin`, `FEvRec` khoá → hạn, ghi tay không bị tự dừng), `HousekeepRec` (hết hạn, `TCleanThread` mỗi 30 phút theo `LiveKeepDays`,
  ổ < 5 %), bố cục `views.json` (`last` + `views`, `ApplyView`, menu Lưới tag 1000 / 2000+i / 3000+i), phóng to số `FZoom` ("z;cx;cy" theo
  `camId#ch`, lăn chuột / kéo trên `TLiveGrid`), `recording.txt` (kênh ghi tay lúc đóng → `ResumeRecordings` khi `--minimized`). Cửa sổ
  chính: `ToTray` (đóng khi đang ghi + `CfgTray`; Windows ẩn, Linux thu nhỏ – GNOME có thể không có khay; `--minimized` gọi qua `QueueAsyncCall`), `FQuitting` (Thoát hẳn bị từ chối → hiện lại cửa sổ), `GOpenRecAt` (tcc_view) → `TRecView.GotoTime`. Gateway: `TGwAlertThread`
  (chụp + nhật ký + Telegram nền), `PreSec` (`--pre`, bộ đệm `<kênh>/.pre` đoạn 10 giây – `TickPre` dời sang thư mục kênh khi đang ghi, khi đó
  không chạy `C.Rec` riêng), `FStopping` / `FBusy` (chờ yêu cầu web thoát trước khi giải phóng kênh). Sức khoẻ: luồng không giữ con trỏ hộp thoại,
  đóng = `Bury` vào `GGrave`. Tải đoạn ghi tLive = `RunFF` (bấm dòng trạng thái để dừng – `TModeView.StatusClick`).
- **0.9 – khoá app, Xem nhanh, kiosk, kênh riêng tư:** `tcc_lock` (không LCL): cấu hình khoá là JSON **trong** danh sách camera đã mã hóa
  (`CamsLockJson` / `SetCamsLockJson` – `LoadCams` đọc khoá `lock`, `CamsJson(…, True)` ghi lại; tệp xuất .tcc không có) → không có tệp riêng để
  xoá cho mất khoá, quên = đặt lại danh sách. Băm PBKDF2-SHA256 200 000 vòng. `LockLevel` (full / live – live cần Pro), `LockIdleMin`, `LockOnTray`,
  `LockKiosk` (Pro), `LockUnlocked` / `LockSetUnlocked` (phiên), `PrivateHidden`, `LockCliOk` (dòng lệnh / MCP: `TCC_LOCK_PASS`; miễn trừ lệnh
  không đụng camera và `--gateway`), `LogActivity` (`activity.csv`, qua `ScrubSecrets`, không mật khẩu). `tcc_lockdlg`: `AskUnlock` (chờ tăng dần khi sai,
  Quên mật khẩu = đổi tên cameras.json → `.reset-…` + mở lại app), `RequireAdmin` (gọi trước việc quản trị: chế độ khác tLive, Cài đặt, thoát,
  thêm / sửa / xoá / nhập / xuất camera, thư mục ghi, `DA_*` sửa, `TA_PLAY/CUT/DIR/RENAME/HIDE/COPY/EDIT/WEB/PRIV`, dừng ghi). `TCamera.ChPriv`
  (`chPriv`): lưới / cây / sơ đồ / Xem nhanh lọc bằng `PrivateHidden`; MCP luôn bỏ kênh riêng tư (cả `snapshot`). `tcc_quick`: `TQuickStrip`
  (ghim `home.json`, tối đa 6, luồng phụ 1 hình / giây chỉ khi `Active`), `SavedViewNames`. Cửa sổ chính: `UnlockFull` (mở app / khay / hộp thư một
  cửa sổ), `DoLock` (Khoá ngay / tự khoá theo `Application.AddOnUserInputHandler`), `ApplyStartup` (`CfgStartup` home / live / view:<tên> / kiosk:[tên];
  thử: `TCC_STARTUP`), `EnterKiosk` / `ExitKiosk` (`wsFullScreen`, ẩn thanh đầu / trạng thái, `TLiveView.SetKiosk` → `SetChromeVisible`). Cài đặt trang
  **Bảo mật** `SP_SEC = 4` (Bản quyền thành `SP_PRO = 5`). CLI `--lock status|set|off` (`TCC_NEW_LOCK_PASS`).
- **Rà soát toàn app (0.9):** Gateway web nhớ dấu SHA-256 của tiêu đề Authorization đã đúng (`AuthOk` – PBKDF2 ~1 giây/lần, trang có nhiều
  ảnh làm mới + video Range), sai > 10 lần / 5 phút / địa chỉ → từ chối không tốn PBKDF2; `/file` gửi bằng `TRangeStream` (không nạp bộ nhớ, không
  cắt 512 MB; hỗ trợ `bytes=-N`). Sắp xếp đoạn ghi / tệp tRec: sắp xếp nhanh `SortSegs` / `SortItemsDesc` (46 000 đoạn: 9,4 s → 0,2 s), `CleanupOld`
  dừng sớm khi đủ; `CamFolders` sắp tự nhiên (Kênh 2 trước Kênh 10), bỏ thư mục ẩn. tRec: thanh thời gian trong `FTlBox` cuộn được (Shift + lăn),
  `OpenFolder` (menu Explorer / kéo thả thư mục ghi, USB – `FRoot`). `CamFromUrl` giải `%xx`; `MaskUrl` = `ScrubSecrets(MaskUrlCore)` (che cả
  pwd= / passwd= / loginpas= / token=). Ghi tệp cấu hình nguyên tử: **một cơ chế** `SaveTextFileSafe` (tcc_sys – `.tmp` + đẩy xuống đĩa + đổi tên đè một bước, Windows `MoveFileEx`; quyền 600 cho `cameras.json` / `cam.key` / `gateway.json`; cả `maps.json`, `views.json`), `LoadCams` dùng lại `.bak` (bản 0.9.0 Windows) / `.tmp`; `cam.key` hỏng không bị
  ghi đè (`.bad-…`). `.tccbak` giới hạn số vòng 10k–5M. WS-Discovery qua `UdpAsk` từng card; tự quét cổng chỉ dải riêng (`IsPrivateIPv4`). Gateway:
  `TMotionWatch.TakeErr` → nhật ký, chờ nối lại đặt lại sau 60 giây chạy ổn. `TCamRecorder.SignalStop` (dừng nhiều bản ghi song song). PTZ
  `ContinuousMove` có `Timeout PT5S` + dừng khi mất tiêu điểm. Hộp thư một cửa sổ nhận ngay (bên gửi không báo nhầm "đang chạy"), xếp hàng `FInboxWait` và chờ khi `Application.ModalLevel > 0`, khoá cả app thì `UnlockFull` trước khi hiện cửa sổ; `%V` gốc ổ đĩa (`E:"`) sửa
  trong `HandleArgs`. Web: `/en/<lạ>` → 404 (không soft-404).
- **1.0 – công cụ nâng cao, MQTT / HLS, ONVIF lệch giờ, tay cầm:** `tcc_forensic` (không LCL): `RegionSearchArgs` (fps 2 → scale → crop vùng →
  `select=gt(scene,…)` + `metadata=print`) / `ParseRegionHits` / `ConcatToWall` (giây trên danh sách ffconcat → giờ thật, bỏ khoảng trống),
  `TimelapseArgs` (`-skip_frame nokey` + setpts), vùng che `masks.json` (khoá = tên thư mục ghi của kênh) → `MaskFilter` (drawbox) / `MaskedClipArgs`,
  `CheckQuality` (ffprobe + chạy thử chép nguyên ra tệp tạm, `-progress` lấy total_size / out_time_us; chép nguyên thì không có `frame=` → đếm gói
  bằng ffprobe `-count_packets`, MPEG-TS in số hai lần – lấy dòng đầu), `MakeEvidence` (chép nguyên từng byte, SHA-256, `tom-tat.jpg` tile 4×3,
  `manifest.json` + `index.html`, không tài khoản / mật khẩu). Kiểu vùng là `TZone` (`TRegion` trùng `Graphics.TRegion`). `tcc_regiondlg`
  `PickRegions` (kéo vẽ khung, chuột phải bỏ vùng cuối). tRec nút **Công cụ nâng cao** (`FToolMenu`, `TL_*`), `TTlRow.Hits` vạch tím + F3;
  `GrabFrame` lấy lại khung đầu đoạn khi điểm chọn quá cuối tệp (giờ kết thúc ước theo mtime). tLive `TA_INFO` = **Thông tin & chất lượng luồng**.
  **Bẫy FPC `-O2`:** biến cục bộ gán trong `try … finally` rồi đọc sau khối có thể mất giá trị (nằm ở thanh ghi) – gán vào trường bản ghi / đối tượng.
  `tcc_onvif`: NotAuthorized → `GetSystemDateAndTime` không xác thực, nhớ độ lệch theo host (`OnvifClockSkew`), thử lại **một lần** với Created đã
  bù (`SoapOnce` / `PostSoap`); `tests/onvif_fake.py --skew N --pass P`. `tcc_joy` (winmm `joyGetPosEx` / Linux `/dev/input/js*`, vùng chết 0,15) –
  `tcc_ptz` hỏi 100 ms khi bảng PTZ đang được chọn, chỉ gửi khi vận tốc đổi, Dừng chỉ khi tay cầm đã gây quay; `tests/joy_parse.pas`.
  `tcc_mqtt` (MQTT 3.1.1 tối giản, QoS 0, LWT `<chủ đề>/status`) – kết nối do `TGwAlertThread` giữ; Home Assistant discovery
  `homeassistant/binary_sensor|image/tcamkit_<camId>_<kênh>/config`; `mqttPass` mã hóa `Protect`; CLI `--gateway mqtt|mqtt-test`; `tests/mqtt_fake.py`.
  Gateway HLS `/hls/<i>/index.m3u8` + `seg_NNNNN.ts` (chỉ hai mẫu tên), ffmpeg luồng phụ chép nguyên chạy từ vòng chính (`TickHls` –
  `ExecuteGuarded` gắn PDEATHSIG / Job Object, luồng yêu cầu web sống ngắn), thư mục `DataDir/hls/<i>` quyền 700, dừng sau 60 giây không ai xem.
  CLI `--timelapse --region-search --mask --evidence --quality`, `--clip … --masked`.
- **Rà soát 1.0.x (3 agent độc lập):** tiến trình con đóng mọi fd ≥ 3 sau fork (`TOrphanGuard.ChildForked`, `RunCapture` – FPC không đặt CLOEXEC:
  ffmpeg mồ côi giữ socket nghe 8787 → Gateway chạy lại "Binding of socket failed"); ffmpeg chuyển động / luồng xem / curl nghe sự kiện qua
  `ExecuteGuarded`. Bỏ qua **SIGPIPE** (tcc_sys initialization – broker MQTT ngắt làm chết cả Gateway). `DefaultFormatSettings.TimeSeparator := ':'`.
  Khoá app: chỉ `--gateway run` được miễn (status / channel / set / web-pass / cleanup… cần `TCC_LOCK_PASS`); `TLiveView.ImportFile` cần
  `RequireAdmin` (mở / kéo thả tệp danh sách). Tệp xuất .tcc / .m3u: `ScrubSecrets` cả đường dẫn (`?pwd=` / `password=` / `token=`). MCP: `PrivateNames`
  lọc kênh riêng tư ở `recordings` / `camera_events` / `gateway_events`; nhớ lần kiểm mật khẩu khoá đúng (`GLockOkFor` theo `CamsLockJson`); `mcp-snapshots`
  quyền 700, giữ 50 ảnh. Gateway web: `TGwHttpConnection` (thân > 64 KB → 413 trước khi đọc, `IOTimeout` 20 giây), tối đa 64 kết nối (`DoConnect`),
  `C.Live` dừng ngoài `FLock`. `SaveTextFileSafe` tên tạm riêng từng tiến trình / luồng. Cập nhật: thiếu SHA-256 thì không cài, curl `--proto =https`.
  PBKDF2 tính sẵn trạng thái ipad / opad (`TSha256Ctx` chép theo giá trị) + giải hex bằng bảng – mở khoá 2,6 → 0,9 giây. `HasStatus` (401 / 404 / 461 đứng
  riêng – số trong địa chỉ `0x…401…` / bitrate làm báo nhầm "Sai mật khẩu"). tLive: bề rộng ảnh theo ô (`TileStreamW` + `TTile.WCap`, Tick tạo lại luồng lệch
  > 25 %), `-threads 1` cho ô ≤ 640. Tìm theo vùng: `WriteConcat(…, WithDuration)` (giờ đúng khi thời lượng tệp lệch mtime), dừng được (`RunWork(…, Cancel)`,
  `TModeView.FJobCancel`), báo lỗi ffmpeg / đoạn hỏng (`RegionHadDamage`), gắn kết quả theo thư mục + ngày. `CheckQuality` tệp tạm MKV (MJPEG). Gói bằng chứng
  nhận giờ đầu đoạn chọn. PTZ: gửi lại `ContinuousMove` mỗi 3 giây khi giữ cần / nút / phím (Timeout PT5S). ONVIF lệch giờ: thêm FailedAuthentication /
  MessageExpired / InvalidSecurity. tRec: danh sách chỉ ngày đang chọn (≤ 3000 dòng – 46 000 dòng làm GTK đơ 4,5 giây), thanh thời gian ≤ 45 % vùng làm việc.
  Xem nhanh / hộp Thêm camera không chờ luồng (FGrave / FreeOnTerminate). Hộp Sự kiện: 7 / 30 ngày nạp lại ≤ 15 giây / lần, giữ dòng chọn theo sự kiện.
  CLI: `TCC_CAM_PASS`, gõ mật khẩu không hiện chữ. **Chưa làm:** chữ ký Ed25519 cho tệp cập nhật.
- **Rà soát lần 4:** nhiều tiến trình cùng ghi `cameras.json` – `CamsFileStamp` (SHA-256 nội dung) + `GKnownIds` lúc nạp / lưu; `SaveCams` thấy tệp
  đã bị tiến trình khác đổi → nạp lại và **gộp theo mã** (camera nó thêm giữ, camera nó xoá không ghi lại; khoá app theo tệp trừ khi `SetCamsLockJson`
  trong tiến trình này – `GLockLocal`), `CamsMergedTake` → tLive `LoadList`; tLive `Tick` nạp lại khi `CamsDiskChanged` (không hộp thoại). Chỉ hiển thị thì
  dùng `LoadCamsPeek` (không đổi dấu – Xem nhanh). `MoveUrlAuth` bỏ tài khoản cả ở `Onvif` / `Alt` (CLI `--add` cũng gọi); lỗi `SoapOnce` qua `MaskUrl`; xuất
  .tcc che `onvif`; biên bản bàn giao `ScrubSecrets` từng kết luận, bỏ ảnh kênh riêng tư / ẩn. Nhập: XML có `<!DOCTYPE` / `<!ENTITY` hoặc > 8 MB bị bỏ (bom
  entity), tên / tài khoản ≤ 128; `.tcc` mục sai kiểu bỏ qua mục đó; CSV chọn dấu ngăn theo phần trước `://`. Dò mạng: `NormalizePrefix` (192.168.1 /
  .0 / /24), MCP `find_cameras` chỉ dải riêng; SADP / DHIP lấy địa chỉ **nguồn** gói trả lời, WS-Discovery chỉ nhận XAddr trùng máy trả lời
  (`tests/discovery_fake.py` trả lời từ 127.0.0.2 / .3). Thư mục dữ liệu quyền 700 (Unix); tải app tKit `--proto =https`; Exec autostart Linux thoát ký tự.
  Web: `fitTitle` / `fitDesc` (<title> ≤ 70, mô tả ≤ 160 – JSON-LD giữ bản đủ), WebApplication chỉ trang chủ + công cụ, FAQPage chỉ trang có hỏi đáp riêng,
  bài có `ol` ≥ 3 bước → HowTo; `llms.txt`, 404 HTML (`renderNotFound`), `/x/` → 301, HSTS, `/en/privacy|terms`, `public/_headers`.
- **Tệp tạm trong luồng nền dùng `UniqueTempFile`** (tcc_sys – mã tiến trình + luồng + bộ đếm). `GetTempFileName` của FPC chỉ trả tên chưa có, hai luồng nhận cùng tên rồi xoá tệp cấu hình curl của nhau (đã gặp ở kiểm tra sức khoẻ song song).
- Luồng nền (`TCamStream`, quét, kiểm tra luồng) **không gọi ngược** vào giao diện: giao diện hỏi trạng thái theo bộ đếm giờ (120 – 300 ms).
- Không giữ khóa trong lúc chờ mạng / tiến trình con. Lõi không phụ thuộc LCL để `tCamKit-cli` build bằng `fpc` thường.

## Bản web (`web/`)

- Cloudflare Worker **`tcamkit`** (JS thuần, không bước build) – `tcamkit.tinsoftware.net`; Workers Builds nối repo, thư mục gốc `web/`,
  lệnh `npx wrangler deploy` (đẩy lên main là tự lên). Tên Worker trong `wrangler.jsonc` phải trùng Worker trên Cloudflare.
- Trình duyệt không mở được RTSP → web = **SEO + công cụ chuẩn bị**, dẫn về bản máy tính. `src/page.js`: `TOOLS` (slug, nội dung vi / en,
  các bước, hỏi đáp – JSON-LD WebApplication, FAQPage, HowTo, BreadcrumbList; canonical + hreflang), chữ giao diện `UI` (gửi cho JS qua
  `<script id="tcc-ui">`), `brandTable` (bảng đường dẫn RTSP mọi hãng – nội dung tĩnh cho SEO). `src/worker.js`: định tuyến, sitemap,
  robots, ads.txt, `/privacy` `/terms` → tinsoftware.net, `Permissions-Policy: camera=(self)` (Kiểm tra webcam). `src/basic.js`: quản trị
  từ tVietCalendar › Quản trị › tCamKit (`/api/site?id=tcc`).
- Trang nội dung `PAGES` (nội dung ở `src/guides.js`): **Mẹo & hỏi đáp xem camera** (`/meo-xem-camera` – `CAM_FAQ`, `CAM_TIPS`, FAQPage) ·
  **Gợi ý chọn camera** (`/goi-y-camera` – `CAM_LINES` theo loại, id cố định). Liên kết tiếp thị **không ghi trong mã**: lấy từ Quản trị
  (tVietCalendar › Quản trị › tCamKit › Thiết lập → `basic.aff` = `{ "<id>": "https://…" }` hoặc `[{ id, url }]`, chỉ nhận https://) →
  nút *Xem giá* `rel="sponsored nofollow"` + dòng công bố liên kết tiếp thị; chưa có link thì nút trỏ trang chính thức của hãng, không nhãn
  tiếp thị. Nội dung trang là nội dung công khai – không đưa thông tin nội bộ (kế hoạch kinh doanh, dữ liệu khách) vào `guides.js`.
- **Blog** (`src/articles.js`) – **đường dẫn blog chung mọi site tinsoftware (TS-SKILL mục 5, mẫu tFolderAudit)**: `/blog` · `/blog/<slug>` ·
  `/blog/cat/<chuyên mục>` (vi) – `/en/blog` · `/en/blog/<slug>` · `/en/blog/cat/<category>` (en) (`artPath`, `topicPath`); slug ngôn ngữ kia → 301
  (`articleBySlug`, `topicBySlug`); `/chuyen-muc/`, `/category/` → `/cat/`; đường dẫn cũ `/bai-viet[/…]`, `/en/guides[/…]`, `/en/bai-viet` và bài ở gốc
  (`LEGACY_ROOT`) → 301. **Chuyên mục** `TOPICS` (id cố định, slug vi / en, icon, [tên, mô tả]): Xem camera mọi hãng · RTSP, ONVIF & mạng · Ghi hình &
  xem lại · Xem từ xa & bảo mật – trang Blog chia theo chuyên mục + dải chuyên mục, trang chuyên mục (CollectionPage). Mỗi bài: `id` (khoá nội bộ,
  `related` = id), `topic`, icon, `date`, `tools` (slug công cụ); vi / en: **slug riêng từng ngôn ngữ**, name, title, desc ≤ 230 ký tự, h1, lead, `secs`
  [{ h, p, ul, ol, code }], `app` – làm nhanh bằng tCamKit, `faq`. JSON-LD Article (`articleSection`) + FAQPage + BreadcrumbList 4 cấp (tCamKit › Blog ›
  chuyên mục › bài), canonical + hreflang ghép cặp vi ↔ en; nút Blog (book-open) ở đầu trang + chân trang; trang chủ / công cụ hiện thẻ bài viết;
  sitemap có chuyên mục + `lastmod` bài. Thêm bài: một mục `ARTICLES` (id, topic, slug vi / en chưa dùng) – kiểm thử bắt thiếu trường, slug trùng, id /
  chuyên mục sai. Nội dung chỉ mô tả tính năng đã có, dữ liệu mẫu (192.168.1.64, `matkhau`) – không ID / QR / tên thiết bị thật.
- Công cụ: `public/js/rtsp.js` (`/tao-link-rtsp`), `storage.js` (`/tinh-o-cung-camera`), `webcam.js` (`/kiem-tra-webcam`), `list.js`
  (`/chuyen-danh-sach-camera`), `dori.js` + `dori-core.js` (`/tinh-khoang-cach-camera` – DORI IEC 62676-4, góc nhìn ước theo cảm biến 1/2,8"),
  `poe.js` + `poe-core.js` (`/tinh-nguon-poe` – af / at / bt, dự phòng, cỡ switch, uplink); phần tính toán thuần ở `*-core.js` để kiểm thử bằng node.
  **Trang RTSP từng hãng** `/rtsp/<hãng>` · `/en/rtsp/<hãng>` (`BRAND_PAGES` = BRANDS có scheme rtsp, `brandContent` / `brandBody` – đường dẫn dựng bằng
  `buildUrl` như công cụ, HowTo + FAQPage + Breadcrumb; `/rtsp` → 301 công cụ; sitemap + llms.txt; bảng hãng ở Tạo link RTSP liên kết tới). **`cam-core.js` là bản JS của `tcc_cams.pas`** (mẫu hãng, `buildUrl`, `maskUrl`, công thức ổ cứng,
  đọc tệp xuất SmartPSS / DSS – không đọc mật khẩu) – **sửa một bên thì sửa cả hai**; kiểm thử `web/test` dùng đúng giá trị của
  `tCamKit-cli` và CI job linux so trực tiếp.
- Thêm công cụ: một mục `TOOLS` + `toolBox()` + chữ trong `UI` + `public/js/<tên>.js` + slug vào `run_worker_first` trong `wrangler.jsonc`
  + kiểm thử. Ảnh `og.png`, `icon-192.png`, `favicon.svg` do job CI `assets` sinh từ logo (`scripts/gen_web_assets.py`).
- Chạy thử: `node web/scripts/serve.mjs` (cổng 8787). Kiểm thử: `cd web && node --test test/*.test.js` (CI job `web`).

## Quy ước mã

- Giao diện dựng bằng code (không .lfm); DPI: `S()`, cỡ chữ `FS()` – không viết số pixel trần.
- Màu / phông / biểu tượng: `src/tcc_ui.pas`; hằng thương hiệu `src/tcc_brand.pas`. Không dùng màu logo cho chữ / nút.
- Biểu tượng Lucide + logo (`assets/brand/tcc-logo.svg`, từ `tcamkit-light-ok.svg` đã bỏ lớp ẩn) + phông đóng gói trong
  `assets/tcc_assets.res` – **dùng biểu tượng mới phải thêm tên vào `ICONS` trong `scripts/gen_assets.py`** (W / D / B). Job CI `assets`
  chạy `scripts/build-assets.sh` và commit lại `.res` + `tcc.ico` vào main khi đổi.
- **Phát hành:** Actions › Run workflow › tích *Phát hành bản mới* (số tự tăng `VERSION` + `.n`) hoặc đẩy thẻ `v<VERSION>.N` → Release ở kho này
  + `tinsoftware/tCamKit-releases` (secret `RELEASES_TOKEN`), kèm `tCamKit-update.json`, README và hướng dẫn. Sửa tính năng thì sửa cả hai
  file hướng dẫn (`docs/huong-dan-su-dung.md`, `docs/user-guide.md`, cùng số mục) rồi `bash scripts/build-guide.sh`.
- **i18n:** chuỗi hiển thị viết tiếng Việt trong `_('…')` (≤ 255 byte); sửa xong chạy `python3 scripts/i18n.py` rồi **dịch mục mới trong
  `lang/en.po`** theo `docs/thuat-ngu.md`. Chuỗi kỹ thuật: `{noi18n}` cuối dòng. CI chạy `scripts/i18n.py --check`.
- **Tên trùng:** Pascal không phân biệt hoa thường – biến cục bộ không trùng thuộc tính / trường (`Top`, `Name`, `Text`, `SCh`… – đã gặp).
- Việc mạng / ffmpeg luôn chạy nền; thủ tục nền chỉ ghi vào trường, kết quả xử lý ở hàm `…Done` trên luồng giao diện.

## Kiểm tra

- Linux: `lazbuild --ws=gtk2 tcc.lpi`; dòng lệnh `fpc -O2 -dTCC_CONSOLE -Fusrc -FUlib/cli -FEbin tcccli.lpr` (đổi tên `bin/tcccli` → `tCamKit-cli`).
- Extension trình duyệt: `python3 tests/test_nativehost.py ./bin/tCamKit-cli <thư mục tạm>` (HOME / TCC_DATA tạm, bản giao diện giả qua `TKIT_APPS_INI` ManualPath – không mở cửa sổ thật; xoá sạch thư mục tạm mỗi lần chạy).
- Camera giả nhiều kết nối (Gateway): `python3 tests/stream_fake.py 8301 <tệp.ts> <giây video> <giây chạy>` rồi `--add X --url http://127.0.0.1:8301/live.ts`.
- Sự kiện giả: `python3 tests/events_fake.py 8655` (ISAPI / Dahua Basic `admin:matkhau`, ONVIF PullPoint) rồi `--add X --brand hikvision|dahua|uniview --host 127.0.0.1 --user admin --pass matkhau --onvif-url http://127.0.0.1:8655/onvif/device_service` · `--events all --seconds 5`.
- Thiết bị giả: `python3 tests/onvif_fake.py 8612 log` (ONVIF + PTZ, 2 kênh, ghi log lệnh SOAP), `python3 tests/discovery_fake.py 30`
  (trả lời SADP / DHIP).
- Luồng giả để thử (không cần camera): `ffmpeg -re -f lavfi -i testsrc2=s=960x540:r=15 -c:v libx264 -preset ultrafast -f mpegts -listen 1 http://127.0.0.1:8201/live.ts`
  (một kết nối mỗi lần chạy) rồi `tCamKit-cli --add Thu --url http://127.0.0.1:8201/live.ts`.
- Ảnh giao diện: `TCC_DATA=<thư mục tạm> TCC_LANG=vi TCC_OPEN=tlive|tscan|trec|ttool xvfb-run ./bin/tCamKit` (`TCC_DLG=cam`: hộp thoại Sửa camera đầu tiên; `TCC_DLG=overview`: Tổng quan; `TCC_DLG=events`: hộp thoại Sự kiện; `TCC_DLG=health`: Sức khoẻ & bàn giao; `TCC_DLG=map`: Sơ đồ mặt bằng; `TCC_DLG=about`: Giới thiệu; `TCC_DLG=settings:N`: Cài đặt trang N – 0 Chung · 1 Công cụ · 2 Ứng dụng liên kết · 3 Trợ lý AI · 4 Bảo mật · 5 Bản quyền) (mỗi lần một thư mục dữ liệu –
  khoá một phiên). `TCC_DATA` cũng tắt tự kiểm tra cập nhật.
- **Thử đổi ngôn ngữ / cỡ chữ ngay** (`ReliveTestTick`, gọi từ `InboxTick`, chỉ khi đặt biến): `TCC_RELANG=en,vi,en` · `TCC_REZOOM=135,110,150`
  (lượt thứ i dùng mục thứ i; cỡ phải thuộc `UI_ZOOMS` 90/100/110/120/135/150/175) · `TCC_RELIVE_EVERY=<ms>` (mặc định 2000, lượt đầu sau ~5 giây) ·
  `TCC_RELIVE_LOG=<tệp>` (mỗi lượt: ms dựng, RSS, số kênh đang ghi, chế độ có việc nền, `pending` = đang hoãn vì hộp thoại, `uifields=ok` =
  mọi khối trường giao diện ổn – cửa sổ chính + các chế độ đã mở) · `TCC_RELIVE_QUIT=<ms>` (đóng app sau lượt cuối; đang ghi thì `CanLeave` hỏi).
  Ghi hình khi đổi: `recording.txt` (`<mã thiết bị>#1`) + `--minimized`, xem PID ffmpeg ghi không đổi; luồng xem: `TCC_OPEN=tlive`, PID
  `ffmpeg … mjpeg` không đổi. Mở bằng `TCC_LANG=vi` (ngôn ngữ "auto" theo biến này) rồi đổi sang `en`.
- Giao diện: thử ở **1400×1000** và **1280×620**, cỡ 90–175% (tGKIT mục 1).
- CI: `.github/workflows/build.yml` – assets, web, Linux (build + chạy thử CLI: URL theo hãng, so với web, nhập .xml giả, mã hóa mật khẩu,
  dung lượng, chụp ảnh / ghi hình / kiểm tra luồng từ luồng ffmpeg giả), Windows (build, ảnh 4 chế độ, zip, Release).

- **Ghi chú phát hành ("Có gì mới" trong app, Release, trang tinsoftware.net/app/…) chỉ ghi tính năng / sửa lỗi** (tGKIT mục 11): `scripts/release-notes.sh` chỉ lấy commit chạm `src/`, `lang/`, tệp dự án rồi qua `scripts/tkit-notes-filter.sh` (chép y nguyên từ tFolderAudit) – bỏ CI, bản dịch, tài nguyên, CLAUDE.md, tên unit / tệp, thông tin cá nhân. **Tiêu đề commit chạm mã app viết như một dòng Có gì mới** (lời người dùng); việc hạ tầng commit riêng.
