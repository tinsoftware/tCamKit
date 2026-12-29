{ tCamKit – lõi camera (không LCL, dùng chung giao diện / dòng lệnh / máy chủ MCP):
  - BRANDS: mẫu đường dẫn luồng RTSP / HTTP theo hãng (luồng chính / phụ, cổng mặc định, tài khoản mặc định, ghi chú).
    Mẫu là dữ liệu chung với bản web (web/public/js/cam-core.js – sửa một bên thì sửa cả hai, CI so sánh).
  - TCamera + danh sách camera DataDir/cameras.json; mật khẩu không lưu dạng chữ thường:
    mã hóa theo cách riêng của tCamKit ("tc1:" – khoá từ bí mật của bản cài + mã máy), tệp quyền 600 trên Linux / macOS.
  - Nhập danh sách: .tcc, .m3u, .csv và tệp xuất thiết bị của phần mềm Dahua (SmartPSS / DSS / KBiVMS – XML DeviceManager):
    chỉ lấy tên, địa chỉ, tài khoản; mật khẩu trong tệp đó đã bị phần mềm kia mã hóa → để trống, người dùng nhập lại.
  - StreamUrl / MaskUrl, đoán hãng theo cổng mở / tên hãng ONVIF.
  - Tính dung lượng ổ ghi (StorageBytes / StorageDays). }
unit tcc_cams;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TBrand = record
    Key, Name: string;
    Scheme: string;        // rtsp | http
    Port: Integer;         // cổng luồng mặc định
    HttpPort: Integer;     // trang quản trị
    Main, Sub: string;     // đường dẫn sau host:port – {ch} {ch02} {hik} {user} {pass}
    User: string;          // tài khoản mặc định gợi ý
    AuthInPath: Boolean;   // tài khoản nằm trong đường dẫn (XMeye) – không ghép user:pass@
  end;

const
  BRAND_COUNT = 17;
  BRANDS: array[0..BRAND_COUNT - 1] of TBrand = (
    (Key: 'hikvision'; Name: 'Hikvision / HiLook / HIKMICRO'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/Streaming/Channels/{hik}'; Sub: '/Streaming/Channels/{hiksub}'; User: 'admin'; AuthInPath: False),
    (Key: 'ezviz'; Name: 'Ezviz'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/Streaming/Channels/{hik}'; Sub: '/Streaming/Channels/{hiksub}'; User: 'admin'; AuthInPath: False),
    (Key: 'dahua'; Name: 'Dahua / KBVision / Amcrest'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/cam/realmonitor?channel={ch}&subtype=0'; Sub: '/cam/realmonitor?channel={ch}&subtype=1'; User: 'admin'; AuthInPath: False),
    (Key: 'imou'; Name: 'Imou'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/cam/realmonitor?channel={ch}&subtype=0'; Sub: '/cam/realmonitor?channel={ch}&subtype=1'; User: 'admin'; AuthInPath: False),
    (Key: 'tapo'; Name: 'TP-Link Tapo'; Scheme: 'rtsp'; Port: 554; HttpPort: 443;
     Main: '/stream1'; Sub: '/stream2'; User: ''; AuthInPath: False),
    (Key: 'vigi'; Name: 'TP-Link VIGI'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/stream1'; Sub: '/stream2'; User: 'admin'; AuthInPath: False),
    (Key: 'uniview'; Name: 'Uniview (UNV)'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/unicast/c{ch}/s0/live'; Sub: '/unicast/c{ch}/s1/live'; User: 'admin'; AuthInPath: False),
    (Key: 'reolink'; Name: 'Reolink'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/h264Preview_{ch02}_main'; Sub: '/h264Preview_{ch02}_sub'; User: 'admin'; AuthInPath: False),
    (Key: 'xmeye'; Name: 'XMeye / iCSee'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/user={user}&password={pass}&channel={ch}&stream=0.sdp?real_stream';
     Sub: '/user={user}&password={pass}&channel={ch}&stream=1.sdp?real_stream'; User: 'admin'; AuthInPath: True),
    (Key: 'yoosee'; Name: 'Yoosee'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/onvif1'; Sub: '/onvif2'; User: 'admin'; AuthInPath: False),
    (Key: 'camhi'; Name: 'CamHi'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/11'; Sub: '/12'; User: 'admin'; AuthInPath: False),
    (Key: 'axis'; Name: 'Axis'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/axis-media/media.amp?camera={ch}'; Sub: '/axis-media/media.amp?camera={ch}&resolution=640x360'; User: 'root'; AuthInPath: False),
    (Key: 'hanwha'; Name: 'Hanwha Vision (Wisenet)'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/profile2/media.smp'; Sub: '/profile3/media.smp'; User: 'admin'; AuthInPath: False),
    (Key: 'vivotek'; Name: 'Vivotek'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: '/live1s1.sdp'; Sub: '/live1s2.sdp'; User: 'root'; AuthInPath: False),
    (Key: 'phone'; Name: 'Điện thoại (IP Webcam)'; Scheme: 'http'; Port: 8080; HttpPort: 8080;
     Main: '/video'; Sub: '/video'; User: ''; AuthInPath: False),
    (Key: 'onvif'; Name: 'ONVIF'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: ''; Sub: ''; User: 'admin'; AuthInPath: False),
    (Key: 'custom'; Name: 'Tự nhập đường dẫn'; Scheme: 'rtsp'; Port: 554; HttpPort: 80;
     Main: ''; Sub: ''; User: ''; AuthInPath: False)
  );

type
  TCamera = record
    Id: string;
    Name: string;
    Brand: string;        // khoá BRANDS
    Host: string;
    Port: Integer;        // 0 = mặc định của hãng
    User, Pass: string;   // Pass: chữ thường trong bộ nhớ – chỉ mã hóa khi ghi tệp
    Ch: Integer;          // kênh (đầu ghi), từ 1
    Url, UrlSub: string;  // ONVIF / tự nhập: đường dẫn đầy đủ (có thể chưa có tài khoản)
    Onvif: string;        // địa chỉ dịch vụ ONVIF (XAddr) nếu có
    Group: string;
    Serial: string;       // số sê-ri thiết bị (nhập từ phần mềm của hãng – thiết bị P2P chưa có địa chỉ IP)
    Chans: Integer;       // số kênh của đầu ghi (≤ 1 = một camera, xem kênh Ch); > 1 = đầu ghi, kênh 1..Chans (Ch bỏ qua)
    ChNames: array of string;   // tên từng kênh (chỉ số 0 = kênh 1; '' = "Kênh n")
    ChHide: array of Integer;   // kênh ẩn khỏi lưới (danh sách tùy chọn)
    ChPriv: array of Integer;   // kênh riêng tư (0.9, Pro): chỉ hiện khi app đã mở khoá – camera một kênh dùng số kênh Ch
    Site: string;               // địa điểm (cửa hàng / chi nhánh / nhà) – '' = chưa xếp
    Alt: array of string;       // địa chỉ dự phòng "host" hoặc "host:cổng RTSP" (DDNS, IP VPN Tailscale…) – thử sau địa chỉ chính
  end;
  TStrArr = array of string;
  TCameras = array of TCamera;

const
  MAX_CHANS = 64;

{ số kênh hiển thị được (đầu ghi: Chans; camera / đường dẫn tự nhập: 1) }
function ChanCount(const C: TCamera): Integer;
{ số kênh thật thứ I (0-based) – camera một kênh trả C.Ch }
function ChanNo(const C: TCamera; I: Integer): Integer;
function IsNvr(const C: TCamera): Boolean;
function ChanName(const C: TCamera; Ch: Integer): string;
procedure SetChanName(var C: TCamera; Ch: Integer; const AName: string);
function ChanHidden(const C: TCamera; Ch: Integer): Boolean;
procedure SetChanHidden(var C: TCamera; Ch: Integer; Hide: Boolean);
function ChanPrivate(const C: TCamera; Ch: Integer): Boolean;
procedure SetChanPrivate(var C: TCamera; Ch: Integer; V: Boolean);
{ cấu hình khoá app (tcc_lock) – JSON nằm TRONG danh sách camera đã mã hóa: sửa / xoá tay không được nếu không có khoá máy,
  xoá cameras.json thì mất cả danh sách (quên mật khẩu = thêm lại camera) }
function CamsLockJson: string;
procedure SetCamsLockJson(const J: string);
{ loại đường kết nối theo địa chỉ: 'LAN' (10.x, 172.16–31.x, 192.168.x, .local) · 'VPN' (100.64–127.x của Tailscale, .ts.net) · 'WAN' (DDNS / IP công cộng) }
function PathKind(const Host: string): string;
{ các đường dẫn thử lần lượt: địa chỉ chính rồi từng địa chỉ dự phòng; Labels = loại đường (PathKind) }
function StreamUrlsCh(const C: TCamera; Ch: Integer; Main: Boolean; out Labels: TStrArr): TStrArr;
{ địa điểm đã dùng (sắp xếp, không trùng, bỏ trống) }
function SiteList(const A: TCameras): TStrArr;
{ đường dẫn luồng của kênh Ch }
function StreamUrlCh(const C: TCamera; Ch: Integer; Main: Boolean): string;
{ xem lại trên đầu ghi qua RTSP (Hikvision / Ezviz, Dahua / Imou / KBVision, Uniview); '' nếu hãng không hỗ trợ.
  Giờ tính theo đồng hồ của đầu ghi. }
function PlaybackUrl(const C: TCamera; Ch: Integer; T0, T1: TDateTime): string;
function CanPlayback(const C: TCamera): Boolean;

{ chỉ số trong BRANDS; -1 nếu không có }
function BrandIndex(const Key: string): Integer;
{ tên hãng (đã dịch với mục tự nhập) }
function BrandName(const Key: string): string;
{ ghi chú cho người dùng: tài khoản lấy ở đâu, cần bật gì (đã dịch) }
function BrandNote(const Key: string): string;
{ đường dẫn luồng đầy đủ có tài khoản; Main = luồng chính (độ phân giải cao), không thì luồng phụ }
function StreamUrl(const C: TCamera; Main: Boolean): string;
{ dựng đường dẫn từ các phần (dùng cho tTool / CLI) }
function BuildUrl(const Brand, Host: string; Port: Integer; const User, Pass: string; Ch: Integer; Main: Boolean): string;
{ ẩn mật khẩu trong đường dẫn: rtsp://admin:***@… }
function MaskUrl(const Url: string): string;
{ che MỌI tài khoản / mật khẩu trong một đoạn chữ bất kỳ (đầu ra ffmpeg / ffprobe / curl): mỗi "scheme://user:pass@" và "password=…" }
function ScrubSecrets(const S: string): string;
{ bỏ tài khoản / mật khẩu gõ thẳng trong đường dẫn: trả đường dẫn sạch, User / Pass = phần đã tách ('' nếu không có) }
function StripUrlAuth(const Url: string; out User, Pass: string): string;
{ chuyển tài khoản trong Url / UrlSub sang trường User / Pass (mật khẩu chỉ lưu mã hóa, không nằm trong đường dẫn) }
procedure MoveUrlAuth(var C: TCamera);
{ tách đường dẫn → host, cổng, tài khoản (dùng khi dán URL) }
function SplitUrl(const Url: string; out Scheme, User, Pass, Host: string; out Port: Integer; out Path: string): Boolean;
{ ghép tài khoản vào đường dẫn chưa có (ONVIF trả về URL không kèm tài khoản) }
function WithAuth(const Url, User, Pass: string): string;
function UrlEncodePart(const S: string): string;
{ đoán hãng theo cổng đang mở (8000 Hikvision, 37777 Dahua, 34567 XMeye, 9000 Reolink, 88 Foscam…) }
function GuessBrandByPorts(const Ports: array of Integer): string;
{ đoán hãng theo chuỗi hãng / model ONVIF ("HIKVISION", "Dahua", "TP-LINK"…) }
function GuessBrandByText(const S: string): string;

function NewCamId: string;
function CamsFile: string;
function LoadCams: TCameras;
procedure SaveCams(const A: TCameras);
{ True nếu cameras.json có mà không giải mã được (máy khác / mất cam.key) – LoadCams trả danh sách rỗng; lần SaveCams sau
  giữ lại tệp cũ thành cameras.json.locked-<thời gian> (không ghi đè mất dữ liệu) }
function CamsLocked: Boolean;
{ cameras.json đã bị tiến trình khác (dòng lệnh / MCP / extension) đổi kể từ lần LoadCams / SaveCams của tiến trình này }
function CamsDiskChanged: Boolean;
{ True (một lần) nếu lần SaveCams vừa rồi đã gộp thay đổi từ tiến trình khác – danh sách trong bộ nhớ của người gọi đã cũ, nên LoadCams lại }
function CamsMergedTake: Boolean;
{ đọc danh sách để HIỂN THỊ (Xem nhanh…) – không đổi dấu tệp / khoá đã nhớ của tiến trình (không làm SaveCams bỏ qua bước gộp) }
function LoadCamsPeek: TCameras;
function CamIndexOf(const A: TCameras; const Id: string): Integer;
{ tên không trùng thiết bị khác (thư mục ghi, nhật ký, tRec dựa theo tên): trùng → "Tên (2)", "Tên (3)"… – SelfId = thiết bị đang sửa }
function UniqueCamName(const A: TCameras; const Name, SelfId: string): string;
{ nhập danh sách: .m3u (#EXTINF tên + URL) · .csv (tên,url) · .tcc (JSON như cameras.json) · .xml xuất thiết bị Dahua
  (SmartPSS / DSS / KBiVMS) – trả về số camera thêm được; NoPass = số camera cần nhập lại mật khẩu }
function ImportCamsEx(const FN: string; var A: TCameras; out NoPass: Integer): Integer;
function ImportCams(const FN: string; var A: TCameras): Integer;
{ xuất .tcc (KHÔNG kèm mật khẩu) hoặc .m3u (URL không mật khẩu) }
procedure ExportCams(const A: TCameras; const FN: string);

{ ----- sao lưu bằng mật khẩu (.tccbak) – chuyển danh sách sang máy khác, mật khẩu camera vẫn được mã hóa -----
  Tệp: JSON { app, kind: "backup", v: 1, kdf: "pbkdf2-sha256", iter, salt, nonce, data } – data = ChaCha20-Poly1305 với
  khoá = PBKDF2-HMAC-SHA256(mật khẩu sao lưu, salt, iter). Sai mật khẩu / tệp bị sửa → không mở. }
const
  BACKUP_ITER = 200000;
procedure ExportBackup(const A: TCameras; const FN, Password: string);
function ImportBackup(const FN, Password: string; out A: TCameras; out Err: string): Boolean;

{ ----- dung lượng ổ ghi ----- }
type
  TResPreset = record
    Name: string;
    Kbps: Integer;        // H.264, 25 khung hình / giây, chất lượng trung bình
  end;
const
  RES_PRESETS: array[0..6] of TResPreset = (
    (Name: '720p (1MP)'; Kbps: 1024), (Name: '1080p (2MP)'; Kbps: 2048), (Name: '3MP'; Kbps: 3072),
    (Name: '2K (4MP)'; Kbps: 4096), (Name: '5MP'; Kbps: 5120), (Name: '6MP'; Kbps: 6144), (Name: '4K (8MP)'; Kbps: 8192));
  CODEC_NAMES: array[0..3] of string = ('H.264', 'H.264+', 'H.265', 'H.265+');
  CODEC_FACTOR: array[0..3] of Double = (1.0, 0.6, 0.55, 0.35);
  { phần dung lượng dùng được sau khi đầu ghi định dạng ổ (ước lượng) }
  HDD_USABLE = 0.93;

{ bitrate (kbps) ước lượng cho một camera }
function EstimateKbps(ResIdx, CodecIdx, Fps: Integer): Integer;
{ dung lượng (byte) cần cho Cams camera, ghi HoursPerDay giờ/ngày trong Days ngày, MotionPct % thời gian có ghi }
function StorageBytes(Kbps, Cams: Integer; HoursPerDay, Days: Double; MotionPct: Integer): Double;
{ số ngày lưu được trên ổ HddTB (TB) }
function StorageDays(Kbps, Cams: Integer; HoursPerDay: Double; MotionPct: Integer; HddTB: Double): Double;
{ cỡ ổ thương mại gần nhất ≥ Bytes: "2 TB", "4 TB"… }
function SuggestHdd(Bytes: Double): string;

{ mã hóa / giải mã chuỗi bí mật bằng khoá của bản cài này (dùng cho mật khẩu camera, token Telegram của Gateway) }
function Protect(const S: string): string;
function Unprotect(const S: string): string;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  Math, DateUtils, StrUtils, fpjson, jsonparser, base64, DOM, XMLRead, tcc_i18n, tcc_sys, tkit_sha256, tkit_license, tcc_crypto;

function BrandIndex(const Key: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(BRANDS) do
    if SameText(BRANDS[i].Key, Key) then
      Exit(i);
  Result := -1;
end;

function BrandName(const Key: string): string;
var
  i: Integer;
begin
  i := BrandIndex(Key);
  if i < 0 then
    Exit(Key);
  if (BRANDS[i].Key = 'custom') or (BRANDS[i].Key = 'phone') then
    Result := _(BRANDS[i].Name)
  else
    Result := BRANDS[i].Name;
end;

function BrandNote(const Key: string): string;
begin
  case LowerCase(Key) of
    'hikvision': Result := _('Tài khoản đăng nhập đầu ghi / camera (thường là admin). Kênh 1 = camera 1 của đầu ghi.');
    'ezviz': Result := _('Tài khoản admin, mật khẩu là mã xác minh 6 chữ in trên tem camera. Một số dòng cần bật Dịch vụ cục bộ (RTSP) trong app Ezviz.');
    'dahua': Result := _('Tài khoản đăng nhập đầu ghi / camera (thường là admin). KBVision, Amcrest dùng cùng đường dẫn với Dahua.');
    'imou': Result := _('Tài khoản admin, mật khẩu là mã an toàn (Safety Code) in trên tem camera.');
    'tapo': Result := _('Tạo Tài khoản camera trong app Tapo › Camera › Cài đặt nâng cao › Tài khoản camera, rồi dùng tài khoản đó (không phải tài khoản TP-Link).');
    'vigi': Result := _('Tài khoản đăng nhập camera VIGI (đặt lúc kích hoạt).');
    'uniview': Result := _('Tài khoản đăng nhập đầu ghi / camera (thường là admin).');
    'reolink': Result := _('Bật RTSP trong Cài đặt › Mạng › Dịch vụ của camera. Camera H.265 đời mới dùng thêm đường dẫn Preview_01_main.');
    'xmeye': Result := _('Đầu ghi / camera dùng app XMeye, iCSee (một số dòng Vantech, Questek…). Tài khoản nằm trong đường dẫn.');
    'yoosee': Result := _('Mật khẩu là mật khẩu thiết bị đặt trong app Yoosee. Camera phải cùng mạng với máy tính.');
    'camhi': Result := _('Tài khoản mặc định admin / admin nếu chưa đổi trong app CamHi.');
    'phone': Result := _('Cài app IP Webcam trên điện thoại Android, bấm Start server rồi nhập địa chỉ IP hiện trên màn hình.');
    'onvif': Result := _('Dùng thẻ tScan để dò camera ONVIF và lấy đường dẫn luồng tự động.');
    'custom': Result := _('Dán đường dẫn RTSP / HTTP đầy đủ của camera (hỏi nhà cung cấp hoặc xem tài liệu của camera).');
  else
    Result := '';
  end;
end;

function UrlEncodePart(const S: string): string;
const
  SAFE = ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~'];
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    if S[i] in SAFE then
      Result := Result + S[i]
    else
      Result := Result + '%' + IntToHex(Ord(S[i]), 2);
end;

function FillPath(const Tpl, User, Pass: string; Ch: Integer; Main: Boolean): string;
begin
  if Ch < 1 then
    Ch := 1;
  Result := Tpl;
  Result := StringReplace(Result, '{hiksub}', IntToStr(Ch * 100 + 2), [rfReplaceAll]);
  Result := StringReplace(Result, '{hik}', IntToStr(Ch * 100 + 1), [rfReplaceAll]);
  Result := StringReplace(Result, '{ch02}', Format('%.2d', [Ch]), [rfReplaceAll]);
  Result := StringReplace(Result, '{ch}', IntToStr(Ch), [rfReplaceAll]);
  Result := StringReplace(Result, '{user}', UrlEncodePart(User), [rfReplaceAll]);
  Result := StringReplace(Result, '{pass}', UrlEncodePart(Pass), [rfReplaceAll]);
end;

function BuildUrl(const Brand, Host: string; Port: Integer; const User, Pass: string; Ch: Integer; Main: Boolean): string;
var
  i: Integer;
  b: TBrand;
  auth, tpl: string;
begin
  Result := '';
  i := BrandIndex(Brand);
  if (i < 0) or (Trim(Host) = '') then
    Exit;
  b := BRANDS[i];
  if Main then
    tpl := b.Main
  else
    tpl := b.Sub;
  if tpl = '' then
    Exit;
  if Port <= 0 then
    Port := b.Port;
  auth := '';
  if (User <> '') and not b.AuthInPath then
  begin
    auth := UrlEncodePart(User);
    if Pass <> '' then
      auth := auth + ':' + UrlEncodePart(Pass);
    auth := auth + '@';
  end;
  Result := b.Scheme + '://' + auth + Trim(Host);
  if not ((b.Scheme = 'rtsp') and (Port = 554)) and not ((b.Scheme = 'http') and (Port = 80)) then
    Result := Result + ':' + IntToStr(Port);
  Result := Result + FillPath(tpl, User, Pass, Ch, Main);
end;

function SplitUrl(const Url: string; out Scheme, User, Pass, Host: string; out Port: Integer; out Path: string): Boolean;
var
  p, q, at: Integer;
  rest, auth, hp: string;
begin
  Scheme := '';
  User := '';
  Pass := '';
  Host := '';
  Port := 0;
  Path := '';
  p := Pos('://', Url);
  Result := p > 1;
  if not Result then
    Exit;
  Scheme := LowerCase(Copy(Url, 1, p - 1));
  rest := Copy(Url, p + 3, MaxInt);
  q := Pos('/', rest);
  if q = 0 then
  begin
    hp := rest;
    Path := '/';
  end
  else
  begin
    hp := Copy(rest, 1, q - 1);
    Path := Copy(rest, q, MaxInt);
  end;
  at := RPos('@', hp);
  if at > 0 then
  begin
    auth := Copy(hp, 1, at - 1);
    hp := Copy(hp, at + 1, MaxInt);
    q := Pos(':', auth);
    if q > 0 then
    begin
      User := Copy(auth, 1, q - 1);
      Pass := Copy(auth, q + 1, MaxInt);
    end
    else
      User := auth;
  end;
  q := RPos(':', hp);
  if (q > 0) and (Pos(']', hp) < q) then
  begin
    Port := StrToIntDef(Copy(hp, q + 1, MaxInt), 0);
    Host := Copy(hp, 1, q - 1);
  end
  else
    Host := hp;
  if Port = 0 then
    case Scheme of
      'rtsp', 'rtsps': Port := 554;
      'http': Port := 80;
      'https': Port := 443;
      'rtmp': Port := 1935;
    end;
end;

function WithAuth(const Url, User, Pass: string): string;
var
  p: Integer;
  sch, u, pw, h, path: string;
  port: Integer;
begin
  Result := Url;
  if (User = '') or not SplitUrl(Url, sch, u, pw, h, port, path) or (u <> '') then
    Exit;
  p := Pos('://', Url);
  Result := Copy(Url, 1, p + 2) + UrlEncodePart(User);
  if Pass <> '' then
    Result := Result + ':' + UrlEncodePart(Pass);
  Result := Result + '@' + Copy(Url, p + 3, MaxInt);
end;

function MaskUrlCore(const Url: string): string; forward;

function MaskUrl(const Url: string): string;
begin
  // che cả tài khoản trong đường dẫn lẫn tham số pwd= / passwd= / loginpas= / token= (đường dẫn tự nhập kiểu XMeye)
  Result := ScrubSecrets(MaskUrlCore(Url));
end;

function MaskUrlCore(const Url: string): string;
var
  p, at, c, q: Integer;
  hp: string;
begin
  Result := Url;
  // mật khẩu trong đường dẫn kiểu XMeye
  p := Pos('password=', LowerCase(Result));
  if p > 0 then
  begin
    q := PosEx('&', Result, p);
    if q = 0 then
      q := Length(Result) + 1;
    Result := Copy(Result, 1, p + 8) + '***' + Copy(Result, q, MaxInt);
  end;
  p := Pos('://', Result);
  if p = 0 then
    Exit;
  q := PosEx('/', Result, p + 3);
  if q = 0 then
    q := Length(Result) + 1;
  hp := Copy(Result, p + 3, q - p - 3);
  at := RPos('@', hp);
  if at = 0 then
    Exit;
  c := Pos(':', hp);
  if (c > 0) and (c < at) then
    Result := Copy(Result, 1, p + 2 + c) + '***' + Copy(Result, p + 2 + at, MaxInt);
end;

function PctDecode(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
    if (S[i] = '%') and (i + 2 <= Length(S)) and (StrToIntDef('$' + Copy(S, i + 1, 2), -1) >= 0) then
    begin
      Result := Result + Chr(StrToInt('$' + Copy(S, i + 1, 2)));
      Inc(i, 3);
    end
    else
    begin
      Result := Result + S[i];
      Inc(i);
    end;
end;

function StripUrlAuth(const Url: string; out User, Pass: string): string;
var
  sch, h, path: string;
  port: Integer;
begin
  User := '';
  Pass := '';
  Result := Url;
  if (Pos('@', Url) = 0) or not SplitUrl(Url, sch, User, Pass, h, port, path) or (User = '') then
  begin
    User := '';
    Pass := '';
    Exit;
  end;
  Result := sch + '://' + h + IfThen(port > 0, ':' + IntToStr(port), '') + path;
  // WithAuth mã hoá %xx khi ghép lại → lưu dạng gốc
  User := PctDecode(User);
  Pass := PctDecode(Pass);
end;

procedure MoveUrlAuth(var C: TCamera);
var
  u, p: string;
  i: Integer;
begin
  C.Url := StripUrlAuth(C.Url, u, p);
  if u <> '' then
  begin
    C.User := u;
    if p <> '' then
      C.Pass := p;
  end;
  C.UrlSub := StripUrlAuth(C.UrlSub, u, p);
  if u <> '' then
  begin
    if C.User = '' then
      C.User := u;
    if (p <> '') and (C.Pass = '') then
      C.Pass := p;
  end;
  // địa chỉ ONVIF và địa chỉ dự phòng cũng không được giữ tài khoản (trước: http://admin:mk@… lộ ra lỗi sức khoẻ, báo cáo bàn giao, tệp xuất)
  C.Onvif := StripUrlAuth(C.Onvif, u, p);
  if (u <> '') and (C.User = '') then
    C.User := u;
  if (p <> '') and (C.Pass = '') then
    C.Pass := p;
  for i := 0 to High(C.Alt) do
    C.Alt[i] := StripUrlAuth(C.Alt[i], u, p);
end;

function ScrubSecrets(const S: string): string;
const
  STOPS = [' ', #9, #10, #13, '"', '''', '<', '>', '/', '?', '#'];
  SECRET_KEYS: array[0..5] of string = ('password=', 'passwd=', 'pass=', 'pwd=', 'loginpas=', 'token=');   {noi18n}
var
  i, j, k, at, c: Integer;
  low, key: string;
begin
  Result := S;
  // "scheme://user:pass@host" ở bất kỳ đâu trong chữ
  i := Pos('://', Result);
  while i > 0 do
  begin
    j := i + 3;
    at := 0;
    c := 0;
    k := j;
    while (k <= Length(Result)) and not (Result[k] in STOPS) do
    begin
      if Result[k] = '@' then
        at := k
      else if (Result[k] = ':') and (c = 0) and (at = 0) then
        c := k;
      Inc(k);
    end;
    if (at > 0) and (c > 0) and (c < at) then
    begin
      Result := Copy(Result, 1, c) + '***' + Copy(Result, at, MaxInt);
      j := c + 4;
    end;
    i := PosEx('://', Result, j);
  end;
  // password= / pass= / pwd= / passwd= / loginpas= … (đường dẫn kiểu XMeye, tham số truy vấn người dùng tự dán)
  for key in SECRET_KEYS do
  begin
    low := LowerCase(Result);
    i := Pos(key, low);
    while i > 0 do
    begin
      // chỉ khớp đầu tham số (sau ?, &, ;, khoảng trắng hoặc đầu chuỗi) – tránh "bypass=…"
      if (i = 1) or (Result[i - 1] in ['?', '&', ';', ' ', #9, '"', '''', '/']) then
      begin
        j := i + Length(key);
        c := j;
        while (c <= Length(Result)) and not (Result[c] in ['&', ' ', #9, #10, #13, '"', '''', '<', '>']) do
          Inc(c);
        if Copy(Result, j, c - j) <> '***' then
        begin
          Result := Copy(Result, 1, j - 1) + '***' + Copy(Result, c, MaxInt);
          low := LowerCase(Result);
        end;
      end;
      i := PosEx(key, low, i + Length(key));
    end;
  end;
end;

function StreamUrl(const C: TCamera; Main: Boolean): string;
begin
  if (C.Url <> '') and ((BrandIndex(C.Brand) < 0) or (BRANDS[BrandIndex(C.Brand)].Main = '')) or
     ((C.Url <> '') and (C.Host = '')) then
  begin
    if (not Main) and (C.UrlSub <> '') then
      Result := WithAuth(C.UrlSub, C.User, C.Pass)
    else
      Result := WithAuth(C.Url, C.User, C.Pass);
  end
  else
    Result := BuildUrl(C.Brand, C.Host, C.Port, C.User, C.Pass, C.Ch, Main);
end;

function IsNvr(const C: TCamera): Boolean;
begin
  Result := C.Chans > 1;
end;

function ChanCount(const C: TCamera): Integer;
begin
  if C.Chans > 1 then
    Result := C.Chans
  else
    Result := 1;
end;

function ChanNo(const C: TCamera; I: Integer): Integer;
begin
  if C.Chans > 1 then
    Result := I + 1
  else
    Result := Max(1, C.Ch);
end;

function ChanName(const C: TCamera; Ch: Integer): string;
begin
  Result := '';
  if (Ch >= 1) and (Ch <= Length(C.ChNames)) then
    Result := Trim(C.ChNames[Ch - 1]);
  if Result = '' then
  begin
    if C.Chans > 1 then
      Result := Format(_('Kênh %d'), [Ch])
    else
      Result := C.Name;
  end;
end;

procedure SetChanName(var C: TCamera; Ch: Integer; const AName: string);
begin
  if (Ch < 1) or (Ch > MAX_CHANS) then
    Exit;
  if Length(C.ChNames) < Ch then
    SetLength(C.ChNames, Ch);
  C.ChNames[Ch - 1] := Trim(AName);
end;

function ChanPrivate(const C: TCamera; Ch: Integer): Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to High(C.ChPriv) do
    if C.ChPriv[i] = Ch then
      Exit(True);
end;

procedure SetChanPrivate(var C: TCamera; Ch: Integer; V: Boolean);
var
  i, j: Integer;
begin
  if V = ChanPrivate(C, Ch) then
    Exit;
  if V then
  begin
    SetLength(C.ChPriv, Length(C.ChPriv) + 1);
    C.ChPriv[High(C.ChPriv)] := Ch;
  end
  else
  begin
    j := 0;
    for i := 0 to High(C.ChPriv) do
      if C.ChPriv[i] <> Ch then
      begin
        C.ChPriv[j] := C.ChPriv[i];
        Inc(j);
      end;
    SetLength(C.ChPriv, j);
  end;
end;

var
  GLockJson: string = '';
  GLocked: Boolean = False;     // cameras.json có mà không giải mã được (máy khác / mất cam.key)
  GLockLocal: Boolean = False;   // SetCamsLockJson gọi trong tiến trình này từ lần nạp / lưu trước – khoá của mình thắng khi gộp
  GStamp: string = '';           // dấu tệp (giờ sửa + kích thước) lúc nạp / lưu gần nhất
  GKnownIds: TStringList = nil;  // mã camera có trong tệp lúc đó – phân biệt "mình xoá" với "tiến trình khác thêm"
  GMerged: Boolean = False;

function CamsLockJson: string;
begin
  Result := GLockJson;
end;

procedure SetCamsLockJson(const J: string);
begin
  GLockJson := J;
  GLockLocal := True;
end;

{ dấu nội dung (SHA-256) – giờ sửa tệp chỉ chính xác tới giây (hai lần ghi trong một giây, cùng kích thước là lọt); tệp vài KB, băm rất nhanh }
function CamsFileStamp: string;
begin
  Result := '';
  if FileExists(CamsFile) then
  try
    Result := Sha256File(CamsFile);
  except
    Result := '?';
  end;
end;

procedure RememberDisk(const A: TCameras);
var
  i: Integer;
begin
  if GKnownIds = nil then
  begin
    GKnownIds := TStringList.Create;
    GKnownIds.Sorted := True;
    GKnownIds.Duplicates := dupIgnore;
  end;
  GKnownIds.Clear;
  for i := 0 to High(A) do
    GKnownIds.Add(A[i].Id);
  GStamp := CamsFileStamp;
  GLockLocal := False;
end;

function CamsDiskChanged: Boolean;
begin
  Result := (GStamp <> '') and (CamsFileStamp <> GStamp);
end;

function CamsMergedTake: Boolean;
begin
  Result := GMerged;
  GMerged := False;
end;

function LoadCamsPeek: TCameras;
var
  st, lk: string;
  loc, lockd: Boolean;
  ids: TStringList;
begin
  st := GStamp;
  lk := GLockJson;
  loc := GLockLocal;
  lockd := GLocked;
  ids := TStringList.Create;
  try
    if GKnownIds <> nil then
      ids.Assign(GKnownIds);
    Result := LoadCams;
    GStamp := st;
    GLockJson := lk;
    GLockLocal := loc;
    GLocked := lockd;
    if GKnownIds <> nil then
    begin
      GKnownIds.Sorted := False;
      GKnownIds.Assign(ids);
      GKnownIds.Sorted := True;
    end;
  finally
    ids.Free;
  end;
end;

function ChanHidden(const C: TCamera; Ch: Integer): Boolean;
var
  i: Integer;
begin
  for i := 0 to High(C.ChHide) do
    if C.ChHide[i] = Ch then
      Exit(True);
  Result := False;
end;

procedure SetChanHidden(var C: TCamera; Ch: Integer; Hide: Boolean);
var
  i, j: Integer;
begin
  if Hide = ChanHidden(C, Ch) then
    Exit;
  if Hide then
  begin
    SetLength(C.ChHide, Length(C.ChHide) + 1);
    C.ChHide[High(C.ChHide)] := Ch;
  end
  else
  begin
    j := 0;
    for i := 0 to High(C.ChHide) do
      if C.ChHide[i] <> Ch then
      begin
        C.ChHide[j] := C.ChHide[i];
        Inc(j);
      end;
    SetLength(C.ChHide, j);
  end;
end;

function StreamUrlCh(const C: TCamera; Ch: Integer; Main: Boolean): string;
var
  x: TCamera;
begin
  x := C;
  x.Ch := Ch;
  Result := StreamUrl(x, Main);
end;

function PathKind(const Host: string): string;
var
  h: string;
  a, b: Integer;
begin
  h := LowerCase(Trim(Host));
  a := StrToIntDef(ExtractWord(1, h, ['.']), -1);
  b := StrToIntDef(ExtractWord(2, h, ['.']), -1);
  if (a = 10) or ((a = 172) and (b >= 16) and (b <= 31)) or ((a = 192) and (b = 168)) or (a = 127) or EndsText('.local', h) then
    Result := 'LAN'
  else if ((a = 100) and (b >= 64) and (b <= 127)) or EndsText('.ts.net', h) then
    Result := 'VPN'
  else
    Result := 'WAN';
end;

function StreamUrlsCh(const C: TCamera; Ch: Integer; Main: Boolean; out Labels: TStrArr): TStrArr;
var
  i, p: Integer;
  x: TCamera;
  u, h: string;
begin
  Result := nil;
  Labels := nil;
  u := StreamUrlCh(C, Ch, Main);
  if u <> '' then
  begin
    Result := [u];
    if (C.Host = '') and SplitUrl(u, x.Brand, x.User, x.Pass, h, p, x.Url) then
      Labels := [PathKind(h)]
    else
      Labels := [PathKind(C.Host)];
  end;
  if (C.Host = '') or (BrandIndex(C.Brand) < 0) or (BRANDS[BrandIndex(C.Brand)].Main = '') then
    Exit;   // đường dẫn tự nhập: không ghép địa chỉ dự phòng
  for i := 0 to High(C.Alt) do
  begin
    h := Trim(C.Alt[i]);
    if h = '' then
      Continue;
    x := C;
    p := RPos(':', h);
    if (p > 0) and (Pos(']', h) < p) then
    begin
      x.Port := StrToIntDef(Copy(h, p + 1, 10), 0);
      h := Copy(h, 1, p - 1);
    end;
    x.Host := h;
    u := StreamUrlCh(x, Ch, Main);
    if u <> '' then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := u;
      SetLength(Labels, Length(Labels) + 1);
      Labels[High(Labels)] := PathKind(h);
    end;
  end;
end;

function SiteList(const A: TCameras): TStrArr;
var
  sl: TStringList;
  i: Integer;
begin
  sl := TStringList.Create;
  try
    sl.Sorted := True;
    sl.Duplicates := dupIgnore;
    sl.CaseSensitive := False;
    for i := 0 to High(A) do
      if Trim(A[i].Site) <> '' then
        sl.Add(Trim(A[i].Site));
    SetLength(Result, sl.Count);
    for i := 0 to sl.Count - 1 do
      Result[i] := sl[i];
  finally
    sl.Free;
  end;
end;

function CanPlayback(const C: TCamera): Boolean;
begin
  Result := (C.Host <> '') and ((C.Url = '') or (C.Brand <> 'custom')) and
    ((C.Brand = 'hikvision') or (C.Brand = 'ezviz') or (C.Brand = 'dahua') or (C.Brand = 'imou') or (C.Brand = 'uniview'));
end;

function PlaybackUrl(const C: TCamera; Ch: Integer; T0, T1: TDateTime): string;
var
  b, auth, hp: string;
  port: Integer;
begin
  Result := '';
  if not CanPlayback(C) then
    Exit;
  if Ch < 1 then
    Ch := 1;
  auth := '';
  if C.User <> '' then
  begin
    auth := UrlEncodePart(C.User);
    if C.Pass <> '' then
      auth := auth + ':' + UrlEncodePart(C.Pass);
    auth := auth + '@';
  end;
  port := C.Port;
  if port <= 0 then
    port := 554;
  hp := C.Host;
  if port <> 554 then
    hp := hp + ':' + IntToStr(port);
  b := C.Brand;
  if (b = 'hikvision') or (b = 'ezviz') then
    // ISAPI / RTSP: /Streaming/tracks/<kênh>01?starttime=yyyymmddThhmmssZ (đầu ghi hiểu là giờ của nó)
    Result := 'rtsp://' + auth + hp + '/Streaming/tracks/' + IntToStr(Ch * 100 + 1) +
      '?starttime=' + FormatDateTime('yyyymmdd"T"hhnnss"Z"', T0) + '&endtime=' + FormatDateTime('yyyymmdd"T"hhnnss"Z"', T1)
  else if (b = 'dahua') or (b = 'imou') then
    Result := 'rtsp://' + auth + hp + '/cam/playback?channel=' + IntToStr(Ch) + '&subtype=0' +
      '&starttime=' + FormatDateTime('yyyy"_"mm"_"dd"_"hh"_"nn"_"ss', T0) + '&endtime=' + FormatDateTime('yyyy"_"mm"_"dd"_"hh"_"nn"_"ss', T1)
  else if b = 'uniview' then
    Result := 'rtsp://' + auth + hp + '/c' + IntToStr(Ch) + '/b' + IntToStr(DateTimeToUnix(T0, False)) +
      '/e' + IntToStr(DateTimeToUnix(T1, False)) + '/replay/';
end;

function GuessBrandByPorts(const Ports: array of Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(Ports) do
    case Ports[i] of
      8000: Exit('hikvision');
      37777: Exit('dahua');
      34567: Exit('xmeye');
      9000: Exit('reolink');
      88: Result := 'foscam';
    end;
  if Result = 'foscam' then
    Result := 'custom';
end;

function GuessBrandByText(const S: string): string;
var
  t: string;
begin
  t := LowerCase(S);
  if (Pos('hikvision', t) > 0) or (Pos('hilook', t) > 0) or (Pos('hikmicro', t) > 0) then Exit('hikvision');
  if Pos('ezviz', t) > 0 then Exit('ezviz');
  if Pos('imou', t) > 0 then Exit('imou');
  if (Pos('dahua', t) > 0) or (Pos('kbvision', t) > 0) or (Pos('amcrest', t) > 0) or (Pos('lechange', t) > 0) then Exit('dahua');
  if Pos('tapo', t) > 0 then Exit('tapo');
  if (Pos('vigi', t) > 0) or (Pos('tp-link', t) > 0) then Exit('vigi');
  if (Pos('uniview', t) > 0) or (Pos('unv', t) > 0) then Exit('uniview');
  if Pos('reolink', t) > 0 then Exit('reolink');
  if (Pos('xiongmai', t) > 0) or (Pos('xmeye', t) > 0) or (Pos('icsee', t) > 0) then Exit('xmeye');
  if Pos('axis', t) > 0 then Exit('axis');
  if (Pos('hanwha', t) > 0) or (Pos('samsung', t) > 0) or (Pos('wisenet', t) > 0) then Exit('hanwha');
  if Pos('vivotek', t) > 0 then Exit('vivotek');
  if Pos('yoosee', t) > 0 then Exit('yoosee');
  Result := '';
end;

{ ───────── mật khẩu: cách mã hóa riêng của tCamKit ("tc1:") ─────────
  Khoá = SHA-256("tCamKit-cam-v1" | bí mật riêng của bản cài (DataDir/cam.key, 32 byte ngẫu nhiên) | mã máy).
  Mã hóa: dòng khoá SHA-256(khoá | nonce | số khối) XOR mật khẩu; kiểm toàn vẹn: 16 byte đầu SHA-256(khoá | "mac" | nonce | bản mã).
  Chép cameras.json sang máy khác (hoặc mất cam.key) thì không giải được – người dùng nhập lại mật khẩu. }

var
  GCamKey: string = '';

function HexToBytes(const H: string): string;
var
  i: Integer;
begin
  SetLength(Result, Length(H) div 2);
  for i := 1 to Length(Result) do
    Result[i] := Chr(StrToInt('$' + Copy(H, i * 2 - 1, 2)));
end;

function CamKey: string;
var
  fn, sec: string;
  sl: TStringList;
begin
  if GCamKey <> '' then
    Exit(GCamKey);
  fn := DataDir + 'cam.key';
  sec := '';
  sl := TStringList.Create;
  try
    if FileExists(fn) then
    begin
      sl.LoadFromFile(fn);
      if sl.Count > 0 then
        sec := Trim(sl[0]);
    end;
    if (Length(sec) <> 64) and FileExists(fn) then
      // cam.key hỏng: KHÔNG ghi đè (mất vĩnh viễn danh sách đã mã hóa) – cất bản cũ rồi tạo khoá mới (danh sách cũ báo CamsLocked)
      RenameFile(fn, fn + '.bad-' + FormatDateTime('yyyymmdd-hhnnss', Now));
    if Length(sec) <> 64 then
    begin
      sec := BinToHexStr(RandomBytes(32));
      // quyền 600 ngay khi tạo (trước đây ghi xong mới chmod), ghi tạm rồi đổi tên
      SaveTextFileSafe(fn, sec + LineEnding, True);
    end;
  finally
    sl.Free;
  end;
  GCamKey := HexToBytes(Sha256String('tCamKit-cam-v1|' + sec + '|' + LowerCase(KitRawMachineId)));
  Result := GCamKey;
end;

function KeyStream(const Key, Nonce: string; N: Integer): string;
var
  i: Integer;
begin
  Result := '';
  i := 0;
  while Length(Result) < N do
  begin
    Result := Result + HexToBytes(Sha256String(Key + Nonce + IntToStr(i)));
    Inc(i);
  end;
  SetLength(Result, N);
end;

function XorStr(const A, B: string): string;
var
  i: Integer;
begin
  SetLength(Result, Length(A));
  for i := 1 to Length(A) do
    Result[i] := Chr(Ord(A[i]) xor Ord(B[i]));
end;

{ "tc2:" = ChaCha20-Poly1305 (RFC 8439, tcc_crypto): base64(nonce 12 byte | bản mã | thẻ 16 byte); khoá 32 byte = CamKey.
  "tc1:" (bản 0.1.0 – dòng khoá SHA-256 + thẻ SHA-256) vẫn đọc được; lần lưu sau tự đổi sang tc2. }
function Protect(const S: string): string;
var
  nonce: string;
begin
  if S = '' then
    Exit('');
  nonce := RandomBytes(12);
  Result := 'tc2:' + EncodeStringBase64(nonce + AeadSeal(CamKey, nonce, S, 'tCamKit'));
end;

function UnprotectV1(const S: string): string;
var
  k, raw, nonce, ct, tag: string;
begin
  Result := '';
  raw := DecodeStringBase64(Copy(S, 5, MaxInt));
  if Length(raw) < 33 then
    Exit;
  k := CamKey;
  nonce := Copy(raw, 1, 16);
  tag := Copy(raw, Length(raw) - 15, 16);
  ct := Copy(raw, 17, Length(raw) - 32);
  if Copy(HexToBytes(Sha256String(k + 'mac' + nonce + ct)), 1, 16) <> tag then
    Exit;
  Result := XorStr(ct, KeyStream(k, nonce, Length(ct)));
end;

function Unprotect(const S: string): string;
var
  raw: string;
begin
  Result := '';
  if StartsText('tc1:', S) then
    Exit(UnprotectV1(S));
  if not StartsText('tc2:', S) then
    Exit;   // dạng lạ / bản xuất không mật khẩu → để trống, người dùng nhập lại
  raw := DecodeStringBase64(Copy(S, 5, MaxInt));
  if (Length(raw) < 28) or not AeadOpen(CamKey, Copy(raw, 1, 12), Copy(raw, 13, MaxInt), 'tCamKit', Result) then
    Result := '';   // máy khác / mất cam.key / tệp bị sửa
end;

{ ───────── danh sách camera ───────── }

function NewCamId: string;
var
  g: TGUID;
begin
  CreateGUID(g);
  Result := LowerCase(Copy(GUIDToString(g), 2, 8));
end;

function CamsFile: string;
begin
  Result := DataDir + 'cameras.json';
end;

function UniqueCamName(const A: TCameras; const Name, SelfId: string): string;
var
  n, i: Integer;
  clash: Boolean;
begin
  Result := Name;
  n := 1;
  repeat
    clash := False;
    for i := 0 to High(A) do
      // so theo tên thư mục ghi (SafeFileName, 60 ký tự) – "Cổng/1" và "Cổng_1" cùng một thư mục
      if (A[i].Id <> SelfId) and SameText(SafeFileName(Trim(A[i].Name), 60), SafeFileName(Trim(Result), 60)) then
      begin
        clash := True;
        Break;
      end;
    if clash then
    begin
      Inc(n);
      Result := Name + ' (' + IntToStr(n) + ')';
    end;
  until not clash;
end;

function CamIndexOf(const A: TCameras; const Id: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(A) do
    if A[i].Id = Id then
      Exit(i);
  Result := -1;
end;

function CamFromJson(o: TJSONObject): TCamera;
var
  i: Integer;
begin
  Result := Default(TCamera);
  Result.Id := o.Get('id', '');
  if Result.Id = '' then
    Result.Id := NewCamId;
  Result.Name := o.Get('name', '');
  Result.Brand := o.Get('brand', 'custom');
  Result.Host := o.Get('host', '');
  Result.Port := o.Get('port', 0);
  Result.User := o.Get('user', '');
  Result.Pass := Unprotect(o.Get('pass', ''));
  Result.Ch := o.Get('ch', 1);
  Result.Url := o.Get('url', '');
  Result.UrlSub := o.Get('urlSub', '');
  Result.Onvif := o.Get('onvif', '');
  Result.Group := o.Get('group', '');
  Result.Serial := o.Get('serial', '');
  Result.Site := o.Get('site', '');
  if o.Find('alt') is TJSONArray then
    with TJSONArray(o.Find('alt')) do
    begin
      SetLength(Result.Alt, Count);
      for i := 0 to Count - 1 do
        Result.Alt[i] := Strings[i];
    end;
  Result.Chans := o.Get('chans', 0);
  if Result.Chans > MAX_CHANS then
    Result.Chans := MAX_CHANS;
  if o.Find('chNames') is TJSONArray then
    with TJSONArray(o.Find('chNames')) do
    begin
      SetLength(Result.ChNames, Count);
      for i := 0 to Count - 1 do
        Result.ChNames[i] := Strings[i];
    end;
  if o.Find('chHide') is TJSONArray then
    with TJSONArray(o.Find('chHide')) do
    begin
      SetLength(Result.ChHide, Count);
      for i := 0 to Count - 1 do
        Result.ChHide[i] := Integers[i];
    end;
  if o.Find('chPriv') is TJSONArray then
    with TJSONArray(o.Find('chPriv')) do
    begin
      SetLength(Result.ChPriv, Count);
      for i := 0 to Count - 1 do
        Result.ChPriv[i] := Integers[i];
    end;
  if Result.Name = '' then
    Result.Name := IfThen(Result.Host <> '', Result.Host, 'Camera');
  MoveUrlAuth(Result);
end;

function CamToJson(const C: TCamera; WithPass: Boolean): TJSONObject;
var
  a: TJSONArray;
  i: Integer;
begin
  Result := TJSONObject.Create;
  Result.Add('id', C.Id);
  Result.Add('name', C.Name);
  Result.Add('brand', C.Brand);
  if C.Host <> '' then Result.Add('host', C.Host);
  if C.Port > 0 then Result.Add('port', C.Port);
  if C.User <> '' then Result.Add('user', C.User);
  if WithPass and (C.Pass <> '') then Result.Add('pass', Protect(C.Pass));
  Result.Add('ch', C.Ch);
  // tệp xuất (không mật khẩu): che cả mật khẩu nằm trong tham số đường dẫn (?pwd= / password= / token=… – camera kiểu Foscam)
  if C.Url <> '' then Result.Add('url', IfThen(WithPass, C.Url, ScrubSecrets(C.Url)));
  if C.UrlSub <> '' then Result.Add('urlSub', IfThen(WithPass, C.UrlSub, ScrubSecrets(C.UrlSub)));
  if C.Onvif <> '' then Result.Add('onvif', IfThen(WithPass, C.Onvif, ScrubSecrets(C.Onvif)));
  if C.Group <> '' then Result.Add('group', C.Group);
  if C.Serial <> '' then Result.Add('serial', C.Serial);
  if C.Chans > 1 then Result.Add('chans', C.Chans);
  if C.Site <> '' then Result.Add('site', C.Site);
  if Length(C.Alt) > 0 then
  begin
    a := TJSONArray.Create;
    for i := 0 to High(C.Alt) do
      a.Add(IfThen(WithPass, C.Alt[i], ScrubSecrets(C.Alt[i])));
    Result.Add('alt', a);
  end;
  if Length(C.ChNames) > 0 then
  begin
    a := TJSONArray.Create;
    for i := 0 to High(C.ChNames) do
      a.Add(C.ChNames[i]);
    Result.Add('chNames', a);
  end;
  if Length(C.ChHide) > 0 then
  begin
    a := TJSONArray.Create;
    for i := 0 to High(C.ChHide) do
      a.Add(C.ChHide[i]);
    Result.Add('chHide', a);
  end;
  if Length(C.ChPriv) > 0 then
  begin
    a := TJSONArray.Create;
    for i := 0 to High(C.ChPriv) do
      a.Add(C.ChPriv[i]);
    Result.Add('chPriv', a);
  end;
end;

function CodeToUtf8(C: Cardinal): string;
begin
  if C < $80 then
    Result := Chr(C)
  else if C < $800 then
    Result := Chr($C0 or (C shr 6)) + Chr($80 or (C and $3F))
  else if C < $10000 then
    Result := Chr($E0 or (C shr 12)) + Chr($80 or ((C shr 6) and $3F)) + Chr($80 or (C and $3F))
  else
    Result := Chr($F0 or (C shr 18)) + Chr($80 or ((C shr 12) and $3F)) + Chr($80 or ((C shr 6) and $3F)) + Chr($80 or (C and $3F));
end;

{ fpjson (FPC 3.2.2) giải sai một số \uXXXX (VD "\u1edb" = ớ mất byte cuối) – tệp .tcc do công cụ khác ghi hay thoát ký tự
  có dấu như vậy → tự đổi \uXXXX (≥ U+0080, cả cặp surrogate) sang UTF-8 trước khi đọc; giữ nguyên \" \\ và ký tự điều khiển }
function DecodeJsonU(const S: string): string;
var
  i, n: Integer;
  c, lo: Cardinal;
begin
  Result := '';
  i := 1;
  n := Length(S);
  while i <= n do
  begin
    if (S[i] = '\') and (i < n) then
    begin
      if (S[i + 1] = 'u') and (i + 5 <= n) and TryStrToDWord('$' + Copy(S, i + 2, 4), c) and (c >= $80) then
      begin
        if (c >= $D800) and (c <= $DBFF) and (i + 11 <= n) and (S[i + 6] = '\') and (S[i + 7] = 'u') and
          TryStrToDWord('$' + Copy(S, i + 8, 4), lo) and (lo >= $DC00) and (lo <= $DFFF) then
        begin
          Result := Result + CodeToUtf8($10000 + ((c - $D800) shl 10) + (lo - $DC00));
          Inc(i, 12);
        end
        else
        begin
          Result := Result + CodeToUtf8(c);
          Inc(i, 6);
        end;
        Continue;
      end;
      Result := Result + S[i] + S[i + 1];
      Inc(i, 2);
      Continue;
    end;
    Result := Result + S[i];
    Inc(i);
  end;
end;

function ParseCamsJson(const Txt: string): TCameras;
var
  d: TJSONData;
  arr: TJSONArray;
  i: Integer;
  c: TCamera;
begin
  Result := nil;
  try
    d := GetJSON(DecodeJsonU(Txt));
  except
    Exit;
  end;
  try
    if d is TJSONObject then
      arr := TJSONObject(d).Get('cameras', TJSONArray(nil))
    else if d is TJSONArray then
      arr := TJSONArray(d)
    else
      arr := nil;
    if arr = nil then
      Exit;
    for i := 0 to arr.Count - 1 do
      if arr[i] is TJSONObject then
      try
        // một mục sai kiểu (VD "alt":[null]) bỏ qua mục đó – không làm hỏng cả lần nhập / mở danh sách
        c := CamFromJson(TJSONObject(arr[i]));
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := c;
      except
      end;
  finally
    d.Free;
  end;
end;

function ReadText(const FN: string): string;
var
  sl: TStringList;
begin
  Result := '';
  if not FileExists(FN) then
    Exit;
  sl := TStringList.Create;
  try
    sl.LoadFromFile(FN);
    Result := sl.Text;
  finally
    sl.Free;
  end;
end;

procedure WriteText(const FN, Txt: string);
var
  sl: TStringList;
begin
  if ExtractFileDir(FN) <> '' then   // "--export out.tcc": thư mục rỗng → ForceDirectories('') báo lỗi
    ForceDirectories(ExtractFileDir(FN));
  sl := TStringList.Create;
  try
    sl.Text := Txt;
    sl.WriteBOM := False;
    sl.SaveToFile(FN);
  finally
    sl.Free;
  end;
  {$IFDEF UNIX}
  FpChmod(FN, &600);
  {$ENDIF}
end;


function CamsLocked: Boolean;
begin
  Result := GLocked;
end;

{ cameras.json bản 2: ("app", "version": 2, "enc": "tc1:…") – cả danh sách (tên, địa chỉ, tài khoản, mật khẩu) là dữ liệu cá nhân,
  mã hóa toàn bộ; bên trong mật khẩu còn được mã hóa riêng lần nữa. Bản 1 (chỉ mã hóa mật khẩu) vẫn đọc được, lần lưu sau đổi sang bản 2. }
function LoadCams: TCameras;
var
  txt, inner: string;
  d: TJSONData;
  enc: string;
begin
  GLocked := False;
  // lần lưu trước dừng giữa chừng (mất điện): còn .bak (Windows) / .tmp → dùng lại, không coi như danh sách trống
  if not FileExists(CamsFile) then
  begin
    if FileExists(CamsFile + '.bak') then
      SysUtils.RenameFile(CamsFile + '.bak', CamsFile)
    else if FileExists(CamsFile + '.tmp') then
      SysUtils.RenameFile(CamsFile + '.tmp', CamsFile);
  end;
  txt := ReadText(CamsFile);
  enc := '';
  if Pos('"enc"', txt) > 0 then
  begin
    try
      d := GetJSON(txt);
      try
        if d is TJSONObject then
          enc := TJSONObject(d).Get('enc', '');
      finally
        d.Free;
      end;
    except
      enc := '';
    end;
  end;
  if enc <> '' then
  begin
    inner := Unprotect(enc);
    if inner = '' then
    begin
      GLocked := True;
      Exit(nil);
    end;
    txt := inner;
  end;
  Result := ParseCamsJson(txt);
  // cấu hình khoá app nằm trong danh sách (chỉ đọc ở đây – nhập .tcc không đổi khoá)
  GLockJson := '';
  try
    d := GetJSON(DecodeJsonU(txt));
    try
      if (d is TJSONObject) and (TJSONObject(d).Find('lock') is TJSONObject) then
        GLockJson := TJSONObject(d).Find('lock').AsJSON;
    finally
      d.Free;
    end;
  except
  end;
  RememberDisk(Result);
end;

function CamsJson(const A: TCameras; WithPass: Boolean): string;
var
  root: TJSONObject;
  arr: TJSONArray;
  i: Integer;
begin
  root := TJSONObject.Create;
  try
    root.Add('app', 'tCamKit');
    root.Add('version', 1);
    arr := TJSONArray.Create;
    for i := 0 to High(A) do
      arr.Add(CamToJson(A[i], WithPass));
    root.Add('cameras', arr);
    // chỉ bản lưu nội bộ (đã mã hóa) mang cấu hình khoá – tệp xuất .tcc thì không
    if WithPass and (GLockJson <> '') then
      try
        root.Add('lock', GetJSON(GLockJson));
      except
      end;
    Result := root.FormatJSON;
  finally
    root.Free;
  end;
end;

procedure SaveCams(const A: TCameras);
var
  root: TJSONObject;
  disk, outA: TCameras;
  known: TStringList;
  myLock: string;
  myLocal: Boolean;
  i: Integer;
begin
  outA := A;
  // tệp đã bị tiến trình khác đổi (VD "tCamKit-cli --add / --remove / --lock set" lúc app đang mở) → đọc lại và gộp theo mã camera,
  // không ghi đè mất: camera nó thêm được giữ, camera nó xoá không bị ghi lại; khoá app lấy theo tệp trừ khi chính mình vừa đổi khoá
  if not GLocked and CamsDiskChanged and (GKnownIds <> nil) then
  begin
    known := TStringList.Create;
    try
      known.Assign(GKnownIds);
      known.Sorted := True;
      myLock := GLockJson;
      myLocal := GLockLocal;
      disk := LoadCams;   // đặt lại GLockJson theo tệp
      if not GLocked then
      begin
        outA := nil;
        for i := 0 to High(A) do
          if (CamIndexOf(disk, A[i].Id) >= 0) or (known.IndexOf(A[i].Id) < 0) then
          begin
            SetLength(outA, Length(outA) + 1);
            outA[High(outA)] := A[i];
          end
          else
            GMerged := True;   // tiến trình khác đã xoá camera này
        for i := 0 to High(disk) do
          if (CamIndexOf(A, disk[i].Id) < 0) and (known.IndexOf(disk[i].Id) < 0) then
          begin
            SetLength(outA, Length(outA) + 1);
            outA[High(outA)] := disk[i];
            GMerged := True;   // tiến trình khác đã thêm
          end;
        if myLocal then
          GLockJson := myLock
        else if GLockJson <> myLock then
          GMerged := True;
      end
      else
      begin
        GLocked := False;   // không giải mã được tệp mới – ghi bản của mình (tệp kia được giữ lại như cũ)
        outA := A;
      end;
    finally
      known.Free;
    end;
  end;
  // không giải mã được tệp cũ → giữ nguyên tệp đó (đổi tên), không ghi đè
  if GLocked and FileExists(CamsFile) then
    SysUtils.RenameFile(CamsFile, CamsFile + '.locked-' + FormatDateTime('yyyymmdd-hhnnss', Now));
  GLocked := False;
  root := TJSONObject.Create;
  try
    root.Add('app', 'tCamKit');
    root.Add('version', 2);
    root.Add('enc', Protect(CamsJson(outA, True)));
    // ghi .tmp rồi đổi tên đè một bước (trước đây xoá tệp cũ rồi mới đổi tên – mất điện đúng lúc đó là mất cả danh sách)
    SaveTextFileSafe(CamsFile, root.FormatJSON, True);
  finally
    root.Free;
  end;
  RememberDisk(outA);
end;

function CamFromUrl(const Name, Url: string): TCamera;
var
  sch, u, p, h, path: string;
  port: Integer;
begin
  Result := Default(TCamera);
  Result.Id := NewCamId;
  Result.Brand := 'custom';   // giữ đường dẫn đầy đủ (kênh / đường dẫn có thể khác mẫu của hãng)
  Result.Ch := 1;
  h := '';
  if SplitUrl(Url, sch, u, p, h, port, path) then
  begin
    // %40 / %23… trong đường dẫn → ký tự gốc (WithAuth / BuildUrl mã hoá lại khi ghép – không giải thì thành %2540)
    Result.User := PctDecode(u);
    Result.Pass := PctDecode(p);
    // bỏ tài khoản khỏi URL – mật khẩu chỉ lưu (mã hóa) ở trường Pass
    if u <> '' then
      Result.Url := sch + '://' + h + IfThen(port > 0, ':' + IntToStr(port), '') + path
    else
      Result.Url := Url;
  end
  else
    Result.Url := Url;
  Result.Name := Trim(Name);
  if Result.Name = '' then
    Result.Name := IfThen(h <> '', h, 'Camera');
end;

function ParseDahuaXml(const FN: string): TCameras; forward;

function ImportCams(const FN: string; var A: TCameras): Integer;
var
  n: Integer;
begin
  Result := ImportCamsEx(FN, A, n);
end;

function ImportCamsEx(const FN: string; var A: TCameras; out NoPass: Integer): Integer;
var
  sl, parts: TStringList;
  i, k: Integer;
  ln, nm, ext: string;
  add: TCameras;
begin
  Result := 0;
  NoPass := 0;
  ext := LowerCase(ExtractFileExt(FN));
  add := nil;
  if (ext = '.tcc') or (ext = '.json') then
    add := ParseCamsJson(ReadText(FN))
  else if ext = '.xml' then
    add := ParseDahuaXml(FN)
  else
  begin
    sl := TStringList.Create;
    parts := TStringList.Create;
    try
      sl.LoadFromFile(FN);
      nm := '';
      for i := 0 to sl.Count - 1 do
      begin
        ln := Trim(sl[i]);
        if ln = '' then
          Continue;
        if (ext = '.m3u') or (ext = '.m3u8') then
        begin
          if StartsText('#EXTINF', ln) then
          begin
            if Pos(',', ln) > 0 then
              nm := Trim(Copy(ln, RPos(',', ln) + 1, MaxInt));
          end
          else if (ln[1] <> '#') and (Pos('://', ln) > 0) then
          begin
            SetLength(add, Length(add) + 1);
            add[High(add)] := CamFromUrl(nm, ln);
            nm := '';
          end;
        end
        else
        begin
          // CSV: tên,url  (hoặc chỉ url); bỏ dòng tiêu đề
          parts.StrictDelimiter := True;
          // dấu ngăn cột: chỉ xét phần trước "://" – đường dẫn RTSP có thể chứa ';' (…/cam;realmonitor) làm mất dòng
          k := Pos('://', ln);
          if k = 0 then
            k := Length(ln) + 1;
          parts.Delimiter := IfThen(Pos(';', Copy(ln, 1, k - 1)) > 0, ';', ',')[1];
          parts.DelimitedText := ln;
          if parts.Count = 0 then
            Continue;
          if Pos('://', parts[parts.Count - 1]) = 0 then
            Continue;
          SetLength(add, Length(add) + 1);
          if parts.Count >= 2 then
            add[High(add)] := CamFromUrl(parts[0], parts[parts.Count - 1])
          else
            add[High(add)] := CamFromUrl('', parts[0]);
        end;
      end;
    finally
      parts.Free;
      sl.Free;
    end;
  end;
  for i := 0 to High(add) do
  begin
    if CamIndexOf(A, add[i].Id) >= 0 then
      add[i].Id := NewCamId;
    add[i].Name := UniqueCamName(A, add[i].Name, add[i].Id);
    SetLength(A, Length(A) + 1);
    A[High(A)] := add[i];
    if (add[i].User <> '') and (add[i].Pass = '') then
      Inc(NoPass);
    Inc(Result);
  end;
end;

{ tệp xuất thiết bị của phần mềm Dahua: <DeviceManager><Device name domain port username password connect …/>
  domain = IP / tên miền (connect 0) hoặc số sê-ri P2P (connect 19 – không xem trực tiếp bằng RTSP được, cần nhập IP);
  port = cổng TCP của phần mềm (37777) – không phải cổng RTSP (554). Mật khẩu đã mã hóa → bỏ. }
function ParseDahuaXml(const FN: string): TCameras;
var
  doc: TXMLDocument;
  nodes: TDOMNodeList;
  i, port: Integer;
  e: TDOMElement;
  c: TCamera;
  dom, conn: string;
begin
  Result := nil;
  // tệp xuất thật không có DTD: chặn "bom entity" (647 byte lồng 6 tầng → tên camera 30 MB, 9 tầng hết bộ nhớ) và tệp quá lớn
  if FileSizeOf(FN) > 8 * 1024 * 1024 then
    Exit;
  with TStringList.Create do
  try
    try
      LoadFromFile(FN);
    except
      Exit;
    end;
    if ContainsText(Text, '<!DOCTYPE') or ContainsText(Text, '<!ENTITY') then
      Exit;
  finally
    Free;
  end;
  try
    ReadXMLFile(doc, FN);
  except
    Exit;
  end;
  try
    nodes := doc.GetElementsByTagName('Device');
    for i := 0 to nodes.Count - 1 do
      if nodes[i] is TDOMElement then
      begin
        e := TDOMElement(nodes[i]);
        c := Default(TCamera);
        c.Id := NewCamId;
        c.Brand := 'dahua';
        c.Ch := 1;
        c.Name := Copy(Trim(UTF8Encode(e.GetAttribute('name'))), 1, 128);
        c.User := Copy(UTF8Encode(e.GetAttribute('username')), 1, 128);
        dom := Trim(UTF8Encode(e.GetAttribute('domain')));
        conn := UTF8Encode(e.GetAttribute('connect'));
        port := StrToIntDef(UTF8Encode(e.GetAttribute('port')), 0);
        if ((conn = '') or (conn = '0')) and (Pos('.', dom) > 0) then
        begin
          c.Host := dom;
          c.Group := 'IP';
          // cổng phần mềm 37777 → RTSP mặc định 554; cổng khác (đã mở cổng qua router) – RTSP chưa rõ, để mặc định
          if port = 37777 then
            c.Port := 0;
        end
        else
        begin
          c.Serial := dom;
          c.Group := 'P2P';
        end;
        if c.Name = '' then
          c.Name := IfThen(c.Host <> '', c.Host, c.Serial);
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := c;
      end;
  finally
    doc.Free;
  end;
end;

procedure ExportCams(const A: TCameras; const FN: string);
var
  sl: TStringList;
  i: Integer;
  c: TCamera;
begin
  if SameText(ExtractFileExt(FN), '.m3u') or SameText(ExtractFileExt(FN), '.m3u8') then
  begin
    sl := TStringList.Create;
    try
      sl.Add('#EXTM3U');
      for i := 0 to High(A) do
      begin
        c := A[i];
        c.Pass := '';
        sl.Add('#EXTINF:-1,' + c.Name);
        sl.Add(ScrubSecrets(StreamUrl(c, True)));
      end;
      sl.WriteBOM := False;
      sl.SaveToFile(FN);
    finally
      sl.Free;
    end;
  end
  else
    WriteText(FN, CamsJson(A, False));
end;

{ ───────── sao lưu bằng mật khẩu ───────── }

procedure ExportBackup(const A: TCameras; const FN, Password: string);
var
  o, c: TJSONObject;
  arr: TJSONArray;
  salt, nonce, key, plain: string;
  i: Integer;
  B: TCameras;
begin
  if Length(Password) < 8 then
    raise Exception.Create(_('Mật khẩu sao lưu cần ít nhất 8 ký tự.'));
  // bên trong bản sao lưu: mật khẩu camera ở dạng gốc (chỉ mở được bằng mật khẩu sao lưu), không gắn với máy này
  B := Copy(A);
  plain := '';
  o := TJSONObject.Create;
  try
    o.Add('app', 'tCamKit');
    o.Add('version', 1);
    arr := TJSONArray.Create;
    for i := 0 to High(B) do
    begin
      c := CamToJson(B[i], False);
      if B[i].Pass <> '' then
        c.Add('passPlain', B[i].Pass);
      arr.Add(c);
    end;
    o.Add('cameras', arr);
    plain := o.AsJSON;
  finally
    o.Free;
  end;
  salt := RandomBytes(16);
  nonce := RandomBytes(12);
  key := Pbkdf2Sha256(Password, salt, BACKUP_ITER, 32);
  o := TJSONObject.Create;
  try
    o.Add('app', 'tCamKit');
    o.Add('kind', 'backup');
    o.Add('v', 1);
    o.Add('kdf', 'pbkdf2-sha256');
    o.Add('iter', BACKUP_ITER);
    o.Add('aead', 'chacha20-poly1305');
    o.Add('salt', EncodeStringBase64(salt));
    o.Add('nonce', EncodeStringBase64(nonce));
    o.Add('data', EncodeStringBase64(AeadSeal(key, nonce, plain, 'tCamKit-backup')));
    WriteText(FN, o.FormatJSON);
  finally
    o.Free;
  end;
end;

function ImportBackup(const FN, Password: string; out A: TCameras; out Err: string): Boolean;
var
  d: TJSONData;
  o, c: TJSONObject;
  arr: TJSONArray;
  key, plain: string;
  i: Integer;
begin
  Result := False;
  A := nil;
  Err := '';
  try
    d := GetJSON(ReadText(FN));
  except
    Err := _('Không phải tệp sao lưu tCamKit.');
    Exit;
  end;
  try
    if not (d is TJSONObject) or (TJSONObject(d).Get('kind', '') <> 'backup') then
    begin
      Err := _('Không phải tệp sao lưu tCamKit.');
      Exit;
    end;
    o := TJSONObject(d);
    // số vòng lấy từ tệp: giới hạn 10 000 – 5 000 000 (tệp sửa tay iter = 2 tỷ làm treo app)
    key := Pbkdf2Sha256(Password, DecodeStringBase64(o.Get('salt', '')), EnsureRange(o.Get('iter', BACKUP_ITER), 10000, 5000000), 32);
    if not AeadOpen(key, DecodeStringBase64(o.Get('nonce', '')), DecodeStringBase64(o.Get('data', '')), 'tCamKit-backup', plain) then
    begin
      Err := _('Sai mật khẩu sao lưu (hoặc tệp đã bị sửa).');
      Exit;
    end;
  finally
    d.Free;
  end;
  d := GetJSON(plain);
  try
    arr := TJSONObject(d).Get('cameras', TJSONArray(nil));
    if arr <> nil then
      for i := 0 to arr.Count - 1 do
        if arr[i] is TJSONObject then
        begin
          c := TJSONObject(arr[i]);
          SetLength(A, Length(A) + 1);
          A[High(A)] := CamFromJson(c);
          A[High(A)].Pass := c.Get('passPlain', '');
        end;
  finally
    d.Free;
  end;
  Result := True;
end;

{ ───────── dung lượng ổ ghi ───────── }

function EstimateKbps(ResIdx, CodecIdx, Fps: Integer): Integer;
var
  f: Double;
begin
  if (ResIdx < 0) or (ResIdx > High(RES_PRESETS)) then
    ResIdx := 1;
  if (CodecIdx < 0) or (CodecIdx > High(CODEC_FACTOR)) then
    CodecIdx := 0;
  if Fps <= 0 then
    Fps := 25;
  // bitrate không tỉ lệ thẳng với FPS (khung P nhỏ hơn khung I): 0,3 + 0,7 × fps / 25
  f := 0.3 + 0.7 * Fps / 25;
  Result := Round(RES_PRESETS[ResIdx].Kbps * CODEC_FACTOR[CodecIdx] * f);
end;

function StorageBytes(Kbps, Cams: Integer; HoursPerDay, Days: Double; MotionPct: Integer): Double;
begin
  if MotionPct <= 0 then
    MotionPct := 100;
  Result := Kbps * 1000.0 / 8 * 3600 * HoursPerDay * Days * Cams * MotionPct / 100;
end;

function StorageDays(Kbps, Cams: Integer; HoursPerDay: Double; MotionPct: Integer; HddTB: Double): Double;
var
  perDay: Double;
begin
  perDay := StorageBytes(Kbps, Cams, HoursPerDay, 1, MotionPct);
  if perDay <= 0 then
    Exit(0);
  Result := HddTB * 1e12 * HDD_USABLE / perDay;
end;

function SuggestHdd(Bytes: Double): string;
const
  SIZES: array[0..10] of Integer = (1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 20);
var
  i: Integer;
  tb: Double;
begin
  tb := Bytes / 1e12 / HDD_USABLE;
  for i := 0 to High(SIZES) do
    if SIZES[i] >= tb then
      Exit(IntToStr(SIZES[i]) + ' TB');
  Result := Format('%d × 20 TB', [Trunc(tb / 20) + 1]);
end;

end.
