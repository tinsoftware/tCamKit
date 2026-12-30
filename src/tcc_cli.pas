{ tCamKit – bản dòng lệnh (tCamKit-cli, và tCamKit.exe khi có tham số dòng lệnh). Không phụ thuộc LCL.
  Hướng dẫn: docs/huong-dan-su-dung.md mục Dòng lệnh. Mã thoát: 0 được · 1 lỗi / không có · 2 sai tham số. }
unit tcc_cli;

{$mode objfpc}{$H+}

interface

{ có tham số dòng lệnh cần chạy kiểu CLI (không mở cửa sổ)? Đường dẫn file trần → không (mở app vào đúng chế độ) }
function IsCliMode: Boolean;
{ chạy lệnh, trả về mã thoát }
function RunCli: Integer;

implementation

uses
  {$IFDEF UNIX}BaseUnix, termio,{$ENDIF}{$IFDEF WINDOWS}Windows,{$ENDIF}   // trước tcc_modes: BaseUnix cũng có kiểu TMode
  Classes, SysUtils, fpjson, Math, StrUtils, DateUtils, tcc_brand, tcc_sys, tcc_i18n, tcc_modes, tcc_cams, tcc_onvif, tcc_stream,
  tcc_tools, tkit_link, tcc_kitlink, tcc_crypto, tcc_timeline, tcc_gateway, tcc_mqtt, tcc_xmenu, tcc_mcp, tcc_mcpclients, tcc_events, tcc_health, tkit_browser, tcc_nativehost, tcc_lock, tcc_forensic, tcc_audit;

const
  CMDS: array[0..17] of string = ('--version', '--help', '-h', '--detect', '--capabilities', '--find-app', '--brands',
    '--rtsp-url', '--list', '--add', '--remove', '--import', '--export', '--scan', '--onvif', '--probe', '--snapshot',
    '--storage');

function IsCliMode: Boolean;
var
  a: string;
  i: Integer;
begin
  Result := False;
  if ArgCount < 1 then
    Exit;
  a := Arg(1);
  for i := 0 to High(CMDS) do
    if a = CMDS[i] then
      Exit(True);
  Result := (a = '--record') or (a = '--channels') or (a = '--playback') or (a = '--backup') or (a = '--restore') or
    (a = '--selftest-crypto') or (a = '--ptz') or (a = '--timeline') or (a = '--clip') or (a = '--gateway') or
    (a = '--explorer-menu') or (a = '--mcp') or (a = '--mcp-config') or (a = '--mcp-clients') or (a = '--mcp-install') or
    (a = '--mcp-uninstall') or (a = '--events') or (a = '--events-log') or (a = '--health') or (a = '--handover') or
    (a = '--mosaic') or (a = '--timelapse') or (a = '--quality') or (a = '--evidence') or (a = '--region-search') or (a = '--mask') or
    (a = '--browser-status') or (a = '--browser-install') or (a = '--browser-uninstall') or (a = '--audit') or (a = '--storage-plan');
end;

{ mật khẩu camera: --pass hoặc biến môi trường TCC_CAM_PASS – tham số dòng lệnh hiện trong danh sách tiến trình (ps / Trình quản lý tác
  vụ) của mọi người dùng trên máy, biến môi trường thì không }
function CamPass: string; forward;

{ giá trị của --tên (tìm từ tham số thứ From) }
function Opt(const Name, Def: string; From: Integer = 2): string;
var
  i: Integer;
begin
  for i := From to ArgCount - 1 do
    if Arg(i) = Name then
      Exit(Arg(i + 1));
  Result := Def;
end;

function Flag(const Name: string): Boolean;
var
  i: Integer;
begin
  for i := 2 to ArgCount do
    if Arg(i) = Name then
      Exit(True);
  Result := False;
end;

{ tham số vị trí thứ N (bỏ qua --tên giá trị) }
function Pos1(N: Integer): string;
var
  i, k: Integer;
begin
  k := 0;
  i := 2;
  while i <= ArgCount do
  begin
    if StartsStr('--', Arg(i)) then
    begin
      if (Arg(i) <> '--sub') and (Arg(i) <> '--json') and (Arg(i) <> '--main') and (Arg(i) <> '--save') and (Arg(i) <> '--print-url') and (Arg(i) <> '--replace') and (Arg(i) <> '--stop') and (Arg(i) <> '--presets') and (Arg(i) <> '--masked') and (Arg(i) <> '--no-stream-test') then
        Inc(i);
    end
    else
    begin
      Inc(k);
      if k = N then
        Exit(Arg(i));
    end;
    Inc(i);
  end;
  Result := '';
end;

procedure Usage;
begin
  WriteLn(AppName, ' ', AppVersion, ' – ', AppTagline);   {noi18n}
  WriteLn;
  WriteLn(_('Cách dùng:'));
  WriteLn('  tCamKit-cli --brands');   {noi18n}
  WriteLn('  tCamKit-cli --rtsp-url <hãng> <IP> [--user U] [--pass P] [--port N] [--ch N] [--sub]');   {noi18n}
  WriteLn('  tCamKit-cli --list [--json]');   {noi18n}
  WriteLn('  tCamKit-cli --add <tên> --brand <hãng> --host <IP> [--user U] [--pass P] [--ch N | --chans 16] [--site <địa điểm>] [--alt <ddns:cổng,ip-vpn>] | --url <rtsp://…>');   {noi18n}
  WriteLn('      (mật khẩu: nên dùng biến môi trường TCC_CAM_PASS thay --pass – tham số dòng lệnh hiện trong danh sách tiến trình)');   {noi18n}
  WriteLn('  tCamKit-cli --remove <tên | mã>');   {noi18n}
  WriteLn('  tCamKit-cli --import <tệp.tcc|m3u|csv|xml>  ·  --export <tệp.tcc|m3u>');   {noi18n}
  WriteLn('  tCamKit-cli --timelapse <camera> <ra.mp4> [--date yyyy-mm-dd] [--minutes 2] [--masked]   (tua nhanh cả ngày)');   {noi18n}
  WriteLn('  tCamKit-cli --quality <camera> [--ch N] [--sub] [--seconds 15] [--json]   (cố vấn chất lượng luồng)');   {noi18n}
  WriteLn('  tCamKit-cli --evidence <đoạn.mp4> [--out thư mục] [--cam tên]   (gói bằng chứng: SHA-256, ảnh tóm tắt, manifest)');   {noi18n}
  WriteLn('  tCamKit-cli --region-search <camera> --from … --to … --rect x,y,w,h [--sens 0.03]   (tìm theo vùng)');   {noi18n}
  WriteLn('  tCamKit-cli --mask <camera> [x,y,w,h;… | off]   (vùng che riêng tư khi xuất · --clip … --masked)');   {noi18n}
  WriteLn('  tCamKit-cli --lock status | set [--level full|live] | off   (khoá app; lệnh khác cần TCC_LOCK_PASS khi đã khoá)');   {noi18n}
  WriteLn('  tCamKit-cli --backup <tệp.tccbak>  ·  --restore <tệp.tccbak> [--replace]   (mật khẩu: TCC_BACKUP_PASS hoặc nhập)');   {noi18n}
  WriteLn('  tCamKit-cli --scan [--prefix 192.168.1] [--json]');   {noi18n}
  WriteLn('  tCamKit-cli --onvif <IP | http://…/onvif/device_service> [--user U] [--pass P]');   {noi18n}
  WriteLn('  tCamKit-cli --channels <tên đầu ghi> [--max 16] [--save]');   {noi18n}
  WriteLn('  tCamKit-cli --playback <tên đầu ghi> [--ch N] --from "2026-01-31 08:30" [--minutes 5] <đoạn.mp4>');   {noi18n}
  WriteLn('  tCamKit-cli --ptz <tên> [--ch N] --move pan,tilt,zoom [--ms 800] | --stop | --presets | --goto <mã> | --set-preset <tên>');   {noi18n}
  WriteLn('  tCamKit-cli --probe <rtsp://… | tên camera> [--ch N]');   {noi18n}
  WriteLn('  tCamKit-cli --snapshot <rtsp://… | tên camera> <ảnh.jpg>');   {noi18n}
  WriteLn('  tCamKit-cli --record <rtsp://… | tên camera> <thư mục> [--minutes N | --seconds N]');   {noi18n}
  WriteLn('  tCamKit-cli --timeline <camera | thư mục> [--date 2026-01-31] [--json]  ·  --clip <camera> --from "…" --to "…" <đoạn.mp4> [--dir <thư mục ghi>]');   {noi18n}
  WriteLn('  tCamKit-cli --gateway status | run | channel <camera> [--ch N] --record always|schedule|motion|off [--hours "1-5 08:00-18:00"] [--motion on] [--sensitivity 0.02] [--source camera|scene] [--remove]');   {noi18n}
  WriteLn('  tCamKit-cli --gateway set [--keep-days 30] [--max-use 90] [--port 8787] [--bind 0.0.0.0] [--dir …] [--pre 10] | web-pass | telegram --chat <id> | telegram-test | cleanup | install');   {noi18n}
  WriteLn('  tCamKit-cli --gateway mqtt --host <broker> [--port 1883] [--user U] [--topic tcamkit] [--no-discovery] | mqtt off | mqtt-test');   {noi18n}
  WriteLn('  tCamKit-cli --gateway rec-check [--date yyyy-mm-dd] [--json]  ·  set --rec-check on|off [--rec-check-at 03:30] [--rec-check-gap 5]');   {noi18n}
  WriteLn('  tCamKit-cli --storage [--res 0..6] [--codec h264|h264+|h265|h265+] [--fps 25] [--cams 4] [--hours 24] [--days 30] [--motion 100] [--hdd TB]');   {noi18n}
  WriteLn('  tCamKit-cli --detect <file…>  ·  --capabilities  ·  --find-app <khoá>  ·  --version');   {noi18n}
  WriteLn('  tCamKit-cli --explorer-menu on|off   (Windows: menu chuột phải t C a m K i t ▸)');   {noi18n}
  WriteLn('  tCamKit-cli --events <tên camera|all> [--seconds 60] [--json] [--log]  ·  --events-log [--limit 50] [--json]');   {noi18n}
  WriteLn('  tCamKit-cli --mosaic <camera 1> <camera 2> … <ra.mp4> --from "2026-01-31 08:30" --to "2026-01-31 08:35" [--dir <thư mục ghi>]');   {noi18n}
  WriteLn('  tCamKit-cli --health <tên camera|all> [--json]  ·  --handover <báo cáo.html> [--site S] [--title T] [--note N] [--no-snapshots]');   {noi18n}
  WriteLn('  tCamKit-cli --audit [--json] [--out báo-cáo.html] [--no-stream-test] [--seconds 6] [--dir <thư mục ghi>]   (kiểm tra cấu hình toàn hệ thống – chỉ đọc)');   {noi18n}
  WriteLn('  tCamKit-cli --storage-plan [--dir <thư mục ghi>] [--json]   (kế hoạch lưu trữ theo dung lượng ghi thật)');   {noi18n}
  WriteLn('  tCamKit-cli --mcp  ·  --mcp-config  ·  --mcp-clients  ·  --mcp-install <tên|all>  ·  --mcp-uninstall <tên|all>');   {noi18n}
  WriteLn(_('      máy chủ MCP chỉ đọc cho trợ lý AI (Claude, Cursor, VS Code…) – không bao giờ trả mật khẩu camera'));
  WriteLn('  tCamKit-cli --browser-status  ·  --browser-install [chrome,edge,chromium,brave,cốc cốc,firefox]  ·  --browser-uninstall [ds]');   {noi18n}
  WriteLn(_('      kết nối extension trình duyệt tKit tinsoftware (chuột phải IP camera › Mở camera trong tCamKit)'));
  WriteLn;
  WriteLn(_('Hãng:'), ' ', 'hikvision ezviz dahua imou tapo vigi uniview reolink xmeye yoosee camhi axis hanwha vivotek phone onvif custom');   {noi18n}
  WriteLn(_('Mật khẩu camera lưu mã hóa trong thư mục dữ liệu, chỉ đọc được trên máy này.'));
end;

{ đọc danh sách; không giải mã được (máy khác / mất cam.key) thì báo – lần lưu sau giữ tệp cũ thành .locked-… }
function LoadCamsCli: TCameras;
begin
  Result := LoadCams;
  if CamsLocked then
    WriteLn(StdErr, _('Không mở được danh sách camera đã lưu (mã hóa trên máy khác hoặc mất cam.key). Tệp cũ sẽ được giữ lại khi lưu.'));
end;

{ camera theo tên / mã, hoặc tạo tạm từ URL }
function FindCam(const Key: string; out C: TCamera): Boolean;
var
  a: TCameras;
  i: Integer;
begin
  Result := False;
  C := Default(TCamera);
  if Pos('://', Key) > 0 then
  begin
    C.Name := 'url';
    C.Brand := 'custom';
    C.Url := Key;
    C.Ch := 1;
    Exit(True);
  end;
  a := LoadCamsCli;
  for i := 0 to High(a) do
    if (a[i].Id = Key) or SameText(a[i].Name, Key) then
    begin
      C := a[i];
      Exit(True);
    end;
end;

{ đường dẫn của camera C theo --ch (đầu ghi) – mặc định kênh đầu tiên }
function CamUrl(const C: TCamera; Main: Boolean): string;
var
  ch: Integer;
begin
  ch := StrToIntDef(Opt('--ch', '0'), 0);
  if ch <= 0 then
    ch := ChanNo(C, 0);
  Result := StreamUrlCh(C, ch, Main);
end;

function CmdBrands: Integer;
var
  i: Integer;
begin
  for i := 0 to High(BRANDS) do
    WriteLn(BRANDS[i].Key, #9, BrandName(BRANDS[i].Key), #9, BRANDS[i].Scheme, ':', BRANDS[i].Port, #9,
      BRANDS[i].Main, #9, BRANDS[i].Sub);
  Result := 0;
end;

function CmdRtspUrl: Integer;
var
  u: string;
begin
  if (Pos1(1) = '') or (Pos1(2) = '') then
  begin
    WriteLn(StdErr, _('Thiếu hãng hoặc địa chỉ IP.'));
    Exit(2);
  end;
  if BrandIndex(Pos1(1)) < 0 then
  begin
    WriteLn(StdErr, _('Hãng không có trong danh sách – xem --brands.'));
    Exit(2);
  end;
  u := BuildUrl(Pos1(1), Pos1(2), StrToIntDef(Opt('--port', '0'), 0), Opt('--user', BRANDS[BrandIndex(Pos1(1))].User),
    CamPass, StrToIntDef(Opt('--ch', '1'), 1), not Flag('--sub'));
  if u = '' then
  begin
    WriteLn(StdErr, _('Hãng này không có mẫu đường dẫn – dùng --onvif để lấy từ camera.'));
    Exit(1);
  end;
  WriteLn(u);
  Result := 0;
end;

function CmdList: Integer;
var
  a: TCameras;
  i: Integer;
begin
  a := LoadCamsCli;
  if Flag('--json') then
  begin
    Write('[');
    for i := 0 to High(a) do
      Write(IfThen(i > 0, ',', ''), Format('{"id":"%s","name":"%s","brand":"%s","host":"%s","url":"%s"}',
        [a[i].Id, StringReplace(a[i].Name, '"', '\"', [rfReplaceAll]), a[i].Brand, a[i].Host,
         StringReplace(MaskUrl(StreamUrl(a[i], True)), '"', '\"', [rfReplaceAll])]));
    WriteLn(']');
  end
  else
    for i := 0 to High(a) do
      WriteLn(a[i].Id, #9, a[i].Name, #9, BrandName(a[i].Brand), #9, MaskUrl(StreamUrlCh(a[i], ChanNo(a[i], 0), True)),
        IfThen(IsNvr(a[i]), #9 + Format(_('%d kênh'), [a[i].Chans]), ''));
  Result := 0;
end;

function CmdAdd: Integer;
var
  a: TCameras;
  c: TCamera;
  i: Integer;
begin
  c := Default(TCamera);
  c.Id := NewCamId;
  c.Name := Pos1(1);
  c.Url := Opt('--url', '');
  c.Brand := LowerCase(Opt('--brand', IfThen(c.Url <> '', 'custom', '')));
  c.Host := Opt('--host', '');
  c.Port := StrToIntDef(Opt('--port', '0'), 0);
  c.Pass := CamPass;
  c.Ch := StrToIntDef(Opt('--ch', '1'), 1);
  c.Chans := Min(MAX_CHANS, StrToIntDef(Opt('--chans', '0'), 0));
  c.Site := Opt('--site', '');
  c.Onvif := Opt('--onvif-url', '');   // địa chỉ dịch vụ ONVIF (cổng web khác 80)
  for i := 1 to WordCount(Opt('--alt', ''), [',', ';', ' ']) do
  begin
    SetLength(c.Alt, Length(c.Alt) + 1);
    c.Alt[High(c.Alt)] := ExtractWord(i, Opt('--alt', ''), [',', ';', ' ']);
  end;
  if (c.Name = '') or (BrandIndex(c.Brand) < 0) or ((c.Url = '') and (c.Host = '')) then
  begin
    WriteLn(StdErr, _('Cần tên, --brand và --host (hoặc --url).'));
    Exit(2);
  end;
  // không ghi --user: dùng tài khoản mặc định của hãng (như --rtsp-url) – có mật khẩu mà thiếu tài khoản thì đường dẫn mất mật khẩu
  c.User := Opt('--user', BRANDS[BrandIndex(c.Brand)].User);
  MoveUrlAuth(c);   // --url / --onvif-url / --alt có user:pass@ → sang User / Pass (mật khẩu không nằm trong đường dẫn đã lưu)
  a := LoadCamsCli;
  c.Name := UniqueCamName(a, c.Name, c.Id);
  SetLength(a, Length(a) + 1);
  a[High(a)] := c;
  SaveCams(a);
  WriteLn(c.Id, #9, c.Name, #9, MaskUrl(StreamUrl(c, True)));
  Result := 0;
end;

function CmdRemove: Integer;
var
  a: TCameras;
  i, j: Integer;
begin
  a := LoadCamsCli;
  for i := 0 to High(a) do
    if (a[i].Id = Pos1(1)) or SameText(a[i].Name, Pos1(1)) then
    begin
      for j := i to High(a) - 1 do
        a[j] := a[j + 1];
      SetLength(a, Length(a) - 1);
      SaveCams(a);
      WriteLn(_('Đã xoá.'));
      Exit(0);
    end;
  WriteLn(StdErr, _('Không có camera này.'));
  Result := 1;
end;

function CmdImport: Integer;
var
  a: TCameras;
  n, np: Integer;
begin
  if not FileExists(Pos1(1)) then
  begin
    WriteLn(StdErr, _('Không có tệp: ') + Pos1(1));
    Exit(2);
  end;
  a := LoadCamsCli;
  n := ImportCamsEx(Pos1(1), a, np);
  if n = 0 then
  begin
    WriteLn(StdErr, _('Không đọc được camera nào trong tệp.'));
    Exit(1);
  end;
  SaveCams(a);
  WriteLn(Format(_('Đã thêm %d camera.'), [n]));
  if np > 0 then
    WriteLn(Format(_('%d camera cần nhập lại mật khẩu (tệp gốc không mang mật khẩu đọc được).'), [np]));
  Result := 0;
end;

function CmdExport: Integer;
begin
  if Pos1(1) = '' then
    Exit(2);
  ExportCams(LoadCamsCli, Pos1(1));
  WriteLn(Pos1(1));
  Result := 0;
end;

function CmdScan: Integer;
var
  d: TFoundDevices;
  cancel: Boolean;
  prog, i: Integer;
begin
  cancel := False;
  prog := 0;
  if (Opt('--prefix', '') <> '') and (NormalizePrefix(Opt('--prefix', '')) = '') then
  begin
    WriteLn(StdErr, _('Dải mạng không hợp lệ – nhập dạng 192.168.1 (hoặc 192.168.1.0/24).'));
    Exit(2);
  end;
  d := DiscoverAll(Opt('--prefix', ''), cancel, prog);
  if Flag('--json') then
  begin
    Write('[');
    for i := 0 to High(d) do
      Write(IfThen(i > 0, ',', ''), Format('{"ip":"%s","brand":"%s","maker":"%s","model":"%s","onvif":"%s","mac":"%s","serial":"%s",' +
        '"via":"%s","activated":%s,"ports":[%s]}',   {noi18n}
        [StringToJSONString(d[i].Ip), StringToJSONString(d[i].Brand), StringToJSONString(d[i].Maker), StringToJSONString(d[i].Model),
         StringToJSONString(d[i].Onvif), StringToJSONString(d[i].Mac), StringToJSONString(d[i].Serial), StringToJSONString(d[i].Via),
         IfThen(d[i].NotActivated, 'false', 'true'), PortsText(d[i])]));
    WriteLn(']');
  end
  else
  begin
    for i := 0 to High(d) do
      WriteLn(d[i].Ip, #9, IfThen(d[i].Brand <> '', BrandName(d[i].Brand), '?'), #9, Trim(d[i].Maker + ' ' + d[i].Model), #9,
        PortsText(d[i]), #9, d[i].Mac, #9, d[i].Serial, #9, d[i].Via, IfThen(d[i].NotActivated, #9 + _('chưa kích hoạt'), ''), #9, d[i].Onvif);
    WriteLn(StdErr, Format(_('%d thiết bị.'), [Length(d)]));
  end;
  if Length(d) > 0 then
    Result := 0
  else
    Result := 1;
end;

function CmdOnvif: Integer;
var
  x, mk, md, err: string;
  st: TOnvifStreams;
  i: Integer;
begin
  x := Pos1(1);
  if x = '' then
    Exit(2);
  if Pos('://', x) = 0 then
    x := OnvifDefaultXAddr(x);
  if OnvifDeviceInfo(x, Opt('--user', ''), CamPass, mk, md, err) then
    WriteLn(mk, ' ', md);
  if not OnvifStreams(x, Opt('--user', ''), CamPass, st, err) then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  for i := 0 to High(st) do
    WriteLn(st[i].Token, #9, st[i].Width, 'x', st[i].Height, #9, st[i].Uri);
  Result := 0;
end;

function CmdProbe: Integer;
var
  c: TCamera;
  inf: TStreamInfo;
begin
  if not FindCam(Pos1(1), c) then
  begin
    WriteLn(StdErr, _('Không có camera này.'));
    Exit(2);
  end;
  inf := ProbeStream(CamUrl(c, not Flag('--sub')));
  if not inf.Ok then
  begin
    WriteLn(StdErr, inf.Err);
    Exit(1);
  end;
  WriteLn(Format('%s %dx%d %s fps%s', [inf.Codec, inf.Width, inf.Height, FormatFloat('0.##', inf.Fps, DotFmt),
    IfThen(inf.Audio <> '', ' · ' + inf.Audio, '')]));   {noi18n}
  Result := 0;
end;

function CmdSnapshot: Integer;
var
  c: TCamera;
  err: string;
begin
  if (Pos1(2) = '') or not FindCam(Pos1(1), c) then
    Exit(2);
  if not Snapshot(CamUrl(c, True), Pos1(2), err) then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  WriteLn(Pos1(2));
  Result := 0;
end;

function CmdRecord: Integer;
var
  c: TCamera;
  r: TCamRecorder;
  err: string;
  mins: Integer;
  t: QWord;
begin
  if (Pos1(2) = '') or not FindCam(Pos1(1), c) then
    Exit(2);
  mins := StrToIntDef(Opt('--minutes', '1'), 1) * 60;
  if Opt('--seconds', '') <> '' then
    mins := StrToIntDef(Opt('--seconds', '60'), 60);
  r := TCamRecorder.Create;
  try
    if not r.Start(CamUrl(c, True), Pos1(2), err) then
    begin
      WriteLn(StdErr, err);
      Exit(1);
    end;
    t := GetTickCount64;
    while r.Running and (GetTickCount64 - t < QWord(mins) * 1000) do
      Sleep(200);
    r.Stop;
  finally
    r.Free;
  end;
  WriteLn(Pos1(2));
  Result := 0;
end;

{ --channels <tên> [--max 16] [--save]: dò kênh có hình của đầu ghi }
type
  TCliUrl = class
    C: TCamera;
    function UrlOf(Ch: Integer): string;
  end;

function TCliUrl.UrlOf(Ch: Integer): string;
begin
  Result := StreamUrlCh(C, Ch, False);
end;

function CmdChannels: Integer;
var
  a: TCameras;
  names: TStrArr;
  src, err: string;
  i, k, mx, prog, last: Integer;
  cancel: Boolean;
  f: TChanFound;
  u: TCliUrl;
begin
  a := LoadCamsCli;
  k := -1;
  for i := 0 to High(a) do
    if (a[i].Id = Pos1(1)) or SameText(a[i].Name, Pos1(1)) then
      k := i;
  if k < 0 then
  begin
    WriteLn(StdErr, _('Không có camera này.'));
    Exit(2);
  end;
  // 1. API của đầu ghi (ISAPI / CGI / ONVIF): nhanh, có tên kênh
  if ApiChannels(a[k], names, src, err) then
  begin
    for i := 0 to High(names) do
      WriteLn(Format(_('Kênh %d'), [i + 1]), #9, names[i]);
    WriteLn(StdErr, Format(_('%d kênh (theo %s).'), [Length(names), src]));
    if Flag('--save') then
    begin
      if Length(names) > 1 then
        a[k].Chans := Length(names)
      else
        a[k].Chans := 0;
      for i := 0 to High(names) do
        if (names[i] <> '') and (ChanName(a[k], i + 1) = Format(_('Kênh %d'), [i + 1])) then
          SetChanName(a[k], i + 1, names[i]);
      SaveCams(a);
      WriteLn(Format(_('Đã lưu: %d kênh.'), [Length(names)]));
    end;
    Exit(0);
  end;
  if err <> '' then
    WriteLn(StdErr, err);
  // 2. thử luồng từng kênh
  mx := Max(1, Min(MAX_CHANS, StrToIntDef(Opt('--max', '16'), 16)));
  u := TCliUrl.Create;
  try
    u.C := a[k];
    u.C.Chans := mx;
    cancel := False;
    prog := 0;
    f := DetectChannels(@u.UrlOf, mx, prog, cancel);
  finally
    u.Free;
  end;
  last := 0;
  for i := 0 to High(f) do
    if f[i] then
    begin
      WriteLn(Format(_('Kênh %d'), [i + 1]), #9, 'OK');   {noi18n}
      last := i + 1;
    end;
  if last = 0 then
  begin
    WriteLn(StdErr, _('Không kênh nào trả về hình (kiểm tra tài khoản, mật khẩu, RTSP).'));
    Exit(1);
  end;
  if Flag('--save') then
  begin
    if last > 1 then
      a[k].Chans := last
    else
      a[k].Chans := 0;
    SaveCams(a);
    WriteLn(Format(_('Đã lưu: %d kênh.'), [last]));
  end;
  Result := 0;
end;

{ --playback <tên> [--ch N] --from "yyyy-mm-dd hh:nn[:ss]" [--minutes 5] <tệp.mp4>: tải đoạn ghi trên đầu ghi qua RTSP }
function CmdPlayback: Integer;
var
  c: TCamera;
  t0: TDateTime;
  ch, mins: Integer;
  url, o, sf: string;
  fs: TFormatSettings;
begin
  if (Pos1(2) = '') or not FindCam(Pos1(1), c) then
    Exit(2);
  if not CanPlayback(c) then
  begin
    WriteLn(StdErr, _('Hãng / thiết bị này chưa hỗ trợ xem lại qua RTSP (Hikvision, Ezviz, Dahua, Imou, KBVision, Uniview).'));
    Exit(1);
  end;
  fs := DotFmt;
  fs.DateSeparator := '-';
  fs.ShortDateFormat := 'yyyy-mm-dd';
  fs.TimeSeparator := ':';
  fs.LongTimeFormat := 'hh:nn:ss';
  sf := Trim(StringReplace(Opt('--from', ''), 'T', ' ', []));
  if not TryStrToDateTime(sf, t0, fs) then
  begin
    WriteLn(StdErr, _('Thiếu hoặc sai --from (VD: "2026-01-31 08:30").'));
    Exit(2);
  end;
  mins := Max(1, StrToIntDef(Opt('--minutes', '5'), 5));
  ch := StrToIntDef(Opt('--ch', '0'), 0);
  if ch <= 0 then
    ch := ChanNo(c, 0);
  url := PlaybackUrl(c, ch, t0, IncMinute(t0, mins));
  if Flag('--print-url') then
  begin
    WriteLn(MaskUrl(url));
    Exit(0);
  end;
  if FFmpegExe = '' then
  begin
    WriteLn(StdErr, _('Chưa có ffmpeg.'));
    Exit(1);
  end;
  if RunCapture(FFmpegExe, ['-hide_banner', '-loglevel', 'error', '-y', '-rtsp_transport', 'tcp', '-i', url, '-t', IntToStr(mins * 60),
    '-map', '0:v:0', '-map', '0:a:0?', '-c:v', 'copy', '-c:a', 'aac', '-movflags', '+faststart', Pos1(2)], o, (mins * 60 + 60) * 1000) <> 0 then
  begin
    WriteLn(StdErr, FriendlyErr(o));
    Exit(1);
  end;
  WriteLn(Pos1(2));
  Result := 0;
end;

function ParseWhen(const V: string; out T: TDateTime): Boolean;
var
  fs: TFormatSettings;
begin
  fs := DotFmt;
  fs.DateSeparator := '-';
  fs.ShortDateFormat := 'yyyy-mm-dd';
  fs.TimeSeparator := ':';
  fs.LongTimeFormat := 'hh:nn:ss';
  Result := TryStrToDateTime(Trim(StringReplace(V, 'T', ' ', [])), T, fs);
end;

{ thư mục ghi của camera: đường dẫn thư mục, hoặc tên camera / tên thư mục trong thư mục ghi (--dir đổi thư mục gốc) }
function RecDirOf(const Key: string): string;
begin
  if DirectoryExists(Key) then
    Exit(Key);
  Result := IncludeTrailingPathDelimiter(Opt('--dir', DefaultOutputDir)) + Key;
  if not DirectoryExists(Result) then
    Result := IncludeTrailingPathDelimiter(Opt('--dir', DefaultOutputDir)) + SafeFileName(Key, 60);
end;

{ --timeline <camera | thư mục> [--date yyyy-mm-dd] [--json]: đoạn đã ghi trong ngày (không --date: các ngày có đoạn ghi) }
function CmdTimeline: Integer;
var
  dir: string;
  segs: TSegs;
  days: TStrArr;
  day: TDateTime;
  i: Integer;
  tot: Double;
begin
  if Pos1(1) = '' then
    Exit(2);
  dir := RecDirOf(Pos1(1));
  if not DirectoryExists(dir) then
  begin
    WriteLn(StdErr, _('Không thấy thư mục ghi của camera này.'));
    Exit(1);
  end;
  if Opt('--date', '') = '' then
  begin
    days := SegDays(dir);
    for i := 0 to High(days) do
      WriteLn(days[i]);
    if Length(days) > 0 then Result := 0 else Result := 1;
    Exit;
  end;
  if not ParseWhen(Opt('--date', ''), day) then
    Exit(2);
  segs := ListSegs(dir, day);
  tot := 0;
  if Flag('--json') then
    Write('[');
  for i := 0 to High(segs) do
  begin
    if not segs[i].IsImage then
      tot := tot + (segs[i].T1 - segs[i].T0) * SecsPerDay;
    if Flag('--json') then
      Write(IfThen(i > 0, ',', ''), Format('{"start":"%s","end":"%s","type":"%s","file":"%s"}',
        [FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', segs[i].T0), FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', segs[i].T1),
         IfThen(segs[i].IsImage, 'image', 'video'), StringToJSONString(ExtractFileName(segs[i].Path))]))   {noi18n}
    else
      WriteLn(FormatDateTime('hh:nn:ss', segs[i].T0), #9, IfThen(segs[i].IsImage, '·', FormatDateTime('hh:nn:ss', segs[i].T1)), #9,
        ExtractFileName(segs[i].Path));
  end;
  if Flag('--json') then
    WriteLn(']')
  else
    WriteLn(StdErr, Format(_('%d tệp · %d phút video'), [Length(segs), Round(tot / 60)]));
  if Length(segs) > 0 then Result := 0 else Result := 1;
end;

{ --clip <camera | thư mục> --from "2026-01-31 08:30" --to "2026-01-31 08:45" <đoạn.mp4>: ghép các đoạn đã ghi, chép nguyên hình }
{ --mosaic <camera 1> <camera 2> … <ra.mp4> --from "…" --to "…" [--dir <thư mục ghi>]: xuất đoạn ghép lưới nhiều kênh cùng giờ (2–9 kênh) }
function CmdMosaic: Integer;
var
  t0, t1: TDateTime;
  pos: TStrArr;
  lists: array of string;
  segs: TSegs;
  i, n: Integer;
  dst, o: string;
  off: Double;
begin
  pos := nil;
  i := 1;
  while Pos1(i) <> '' do
  begin
    SetLength(pos, Length(pos) + 1);
    pos[High(pos)] := Pos1(i);
    Inc(i);
  end;
  if (Length(pos) < 3) or not ParseWhen(Opt('--from', ''), t0) or not ParseWhen(Opt('--to', ''), t1) or (t1 <= t0) then
  begin
    WriteLn(StdErr, _('Cần ít nhất 2 camera, tệp ra .mp4, --from và --to (VD: "2026-01-31 08:30").'));
    Exit(2);
  end;
  dst := pos[High(pos)];
  SetLength(lists, Min(9, Length(pos) - 1));
  n := 0;
  try
    for i := 0 to High(lists) do
    begin
      lists[i] := '';
      segs := ListSegs(RecDirOf(pos[i]), 0);
      // kênh không có đoạn ghi ngay lúc bắt đầu → ô đen (giữ đồng bộ giờ giữa các ô)
      if SegAt(segs, t0, off) < 0 then
        Continue;
      lists[i] := UniqueTempFile('tccm', '.ffconcat');
      if WriteConcat(segs, t0, t1, lists[i]) = 0 then
      begin
        SysUtils.DeleteFile(lists[i]);
        lists[i] := '';
      end
      else
        Inc(n);
    end;
    if n = 0 then
    begin
      WriteLn(StdErr, _('Không có đoạn ghi nào trong khoảng thời gian này.'));
      Exit(1);
    end;
    if FFmpegExe = '' then
    begin
      WriteLn(StdErr, _('Chưa có ffmpeg.'));
      Exit(1);
    end;
    if RunCapture(FFmpegExe, MosaicExportArgs(lists, dst, (t1 - t0) * SecsPerDay, 640, 360), o, 1800000) <> 0 then
    begin
      WriteLn(StdErr, RightStr(Trim(o), 600));
      Exit(1);
    end;
  finally
    for i := 0 to High(lists) do
      if lists[i] <> '' then
        SysUtils.DeleteFile(lists[i]);
  end;
  WriteLn(dst);
  Result := 0;
end;

function CmdClip: Integer;
var
  dir, lst, o: string;
  t0, t1: TDateTime;
  segs: TSegs;
  ca, args: TStrArr;
  i: Integer;
begin
  if (Pos1(2) = '') or not ParseWhen(Opt('--from', ''), t0) or not ParseWhen(Opt('--to', ''), t1) or (t1 <= t0) then
  begin
    WriteLn(StdErr, _('Cần --from và --to (VD: "2026-01-31 08:30"), --to sau --from.'));
    Exit(2);
  end;
  dir := RecDirOf(Pos1(1));
  segs := ListSegs(dir, 0);
  lst := GetTempFileName(GetTempDir(False), 'tcc') + '.ffconcat';
  try
    if WriteConcat(segs, t0, t1, lst) = 0 then
    begin
      WriteLn(StdErr, _('Không có đoạn ghi nào trong khoảng thời gian này.'));
      Exit(1);
    end;
    if FFmpegExe = '' then
    begin
      WriteLn(StdErr, _('Chưa có ffmpeg.'));
      Exit(1);
    end;
    if Flag('--masked') and (Length(LoadMasks(ExtractFileName(ExcludeTrailingPathDelimiter(dir)))) > 0) then
      ca := MaskedClipArgs(lst, Pos1(2), LoadMasks(ExtractFileName(ExcludeTrailingPathDelimiter(dir))))
    else
      ca := ClipArgs(lst, Pos1(2));
    SetLength(args, Length(ca) + 3);
    args[0] := '-hide_banner';
    args[1] := '-loglevel';
    args[2] := 'error';
    for i := 0 to High(ca) do
      args[i + 3] := ca[i];
    if RunCapture(FFmpegExe, args, o, 600000) <> 0 then
    begin
      WriteLn(StdErr, Trim(o));
      Exit(1);
    end;
  finally
    DeleteFile(lst);
  end;
  WriteLn(Pos1(2));
  Result := 0;
end;

{ ───────── tCam Gateway ───────── }

var
  GwStop: Boolean = False;

{$IFDEF UNIX}
procedure GwSignal(Sig: cint); cdecl;
begin
  GwStop := True;
end;
{$ENDIF}
{$IFDEF WINDOWS}
function GwCtrl(CtrlType: DWORD): BOOL; stdcall;
begin
  GwStop := True;
  Result := True;
end;
{$ENDIF}

function CamPass: string;
begin
  Result := Opt('--pass', EnvUtf8('TCC_CAM_PASS'));
end;

function SecretIn(const EnvName, Prompt: string): string;
{$IFDEF UNIX}
var
  t0, t1: Termios;
  tty: Boolean;
{$ENDIF}
begin
  Result := GetEnvironmentVariable(EnvName);
  if Result = '' then
  begin
    Write(StdErr, Prompt);
    {$IFDEF UNIX}
    // gõ mật khẩu không hiện chữ trên màn hình (tắt ECHO của terminal, bật lại sau)
    tty := IsATTY(StdInputHandle) = 1;
    if tty and (TCGetAttr(StdInputHandle, t0) = 0) then
    begin
      t1 := t0;
      t1.c_lflag := t1.c_lflag and not ECHO;
      TCSetAttr(StdInputHandle, TCSANOW, t1);
    end
    else
      tty := False;
    try
      ReadLn(Result);
    finally
      if tty then
      begin
        TCSetAttr(StdInputHandle, TCSANOW, t0);
        WriteLn(StdErr);
      end;
    end;
    {$ELSE}
    ReadLn(Result);
    {$ENDIF}
  end;
  Result := Trim(Result);
end;

function GwStatus(const G: TGwConfig): Integer;
var
  cams: TCameras;
  i, k: Integer;
  nm: string;
begin
  cams := LoadCamsCli;
  WriteLn(_('Cấu hình:'), ' ', GwConfigFile);
  WriteLn(Format(_('Giữ bản ghi %d ngày · ổ dùng tối đa %d%% · thư mục %s'), [G.KeepDays, G.MaxUse, IfThen(G.OutDir <> '', G.OutDir, DefaultOutputDir)]));
  if G.PreSec > 0 then
    WriteLn(Format(_('Ghi trước sự kiện: %d giây (kênh ghi theo chuyển động)'), [G.PreSec]));
  if G.WebHash <> '' then
    WriteLn(Format(_('Web: cổng %d, địa chỉ nghe %s, tài khoản %s'), [G.Port, G.Bind, G.WebUser]))
  else
    WriteLn(_('Web: tắt (chưa đặt mật khẩu – tCamKit-cli --gateway web-pass)'));
  if (G.TgToken <> '') and (G.TgChat <> '') then
    WriteLn(_('Telegram: đã cài đặt'))
  else
    WriteLn(_('Telegram: chưa cài đặt'));
  // không bao giờ in mật khẩu broker
  if G.MqttHost <> '' then
    WriteLn(Format(_('MQTT: %s:%d, chủ đề %s, tài khoản %s, Home Assistant tự nhận: %s'), [G.MqttHost, G.MqttPort, G.MqttTopic,
      IfThen(G.MqttUser <> '', G.MqttUser, '-'), IfThen(G.MqttDiscovery, _('bật'), _('tắt'))]))
  else
    WriteLn(_('MQTT: tắt'));
  if G.RecCheck then
    WriteLn(Format(_('Tự kiểm tra bản ghi: mỗi ngày lúc %s (báo mất đoạn dài hơn %d phút)'), [G.RecCheckAt, G.RecCheckGap]))
  else
    WriteLn(_('Tự kiểm tra bản ghi: tắt'));
  for i := 0 to High(G.Channels) do
  begin
    k := CamIndexOf(cams, G.Channels[i].CamId);
    if k >= 0 then
      nm := cams[k].Name
    else
      nm := '? ' + G.Channels[i].CamId;
    WriteLn(nm, #9, _('kênh'), ' ', G.Channels[i].Ch, #9, ModeKey(G.Channels[i].Mode), #9,
      IfThen(G.Channels[i].Hours <> '', G.Channels[i].Hours, '24/7'), #9,
      IfThen(G.Channels[i].Motion, _('chuyển động') + ' ' + FmtSecs(G.Channels[i].Sensitivity), '-'));
  end;
  Result := 0;
end;

{ --gateway run | status | channel <camera> … | set … | web-pass | telegram --chat <id> | telegram-test | install }
function CmdGateway: Integer;
var
  g: TGwConfig;
  sub, v, err, fn: string;
  c: TCamera;
  i, k, ch: Integer;
  m: TGwRecMode;
  sl: TStringList;
  fz: Int64;
  day: TDateTime;
  rc: TRecCheck;
begin
  sub := LowerCase(Pos1(1));
  g := LoadGwConfig;
  Result := 0;
  if (sub = '') or (sub = 'status') then
    Exit(GwStatus(g));
  if sub = 'run' then
  begin
    {$IFDEF UNIX}
    FpSignal(SIGINT, @GwSignal);
    FpSignal(SIGTERM, @GwSignal);
    {$ENDIF}
    {$IFDEF WINDOWS}
    SetConsoleCtrlHandler(@GwCtrl, True);
    {$ENDIF}
    if Length(g.Channels) = 0 then
    begin
      WriteLn(StdErr, _('Chưa có kênh nào – thêm bằng: tCamKit-cli --gateway channel <camera> --record always'));
      Exit(1);
    end;
    RunGateway(GwStop);
    Exit(0);
  end;
  if sub = 'channel' then
  begin
    if not FindCam(Pos1(2), c) or (c.Id = '') then
    begin
      WriteLn(StdErr, _('Không thấy camera trong danh sách.'));
      Exit(1);
    end;
    ch := StrToIntDef(Opt('--ch', '0'), 0);
    if ch <= 0 then
      ch := ChanNo(c, 0);
    k := -1;
    for i := 0 to High(g.Channels) do
      if (g.Channels[i].CamId = c.Id) and (g.Channels[i].Ch = ch) then
        k := i;
    if Flag('--remove') then
    begin
      if k >= 0 then
      begin
        for i := k to High(g.Channels) - 1 do
          g.Channels[i] := g.Channels[i + 1];
        SetLength(g.Channels, Length(g.Channels) - 1);
      end;
      SaveGwConfig(g);
      WriteLn(_('Đã xoá.'));
      Exit(0);
    end;
    if k < 0 then
    begin
      SetLength(g.Channels, Length(g.Channels) + 1);
      k := High(g.Channels);
      g.Channels[k] := Default(TGwChannel);
      g.Channels[k].CamId := c.Id;
      g.Channels[k].Ch := ch;
      g.Channels[k].Mode := grAlways;
      g.Channels[k].Sensitivity := 0.02;
    end;
    v := Opt('--record', '');
    if v <> '' then
      if ParseMode(v, m) then
        g.Channels[k].Mode := m
      else
      begin
        WriteLn(StdErr, _('--record: always | schedule | motion | off'));
        Exit(2);
      end;
    v := Opt('--hours', #0);
    if v <> #0 then
    begin
      if not ValidSchedule(v) then
      begin
        WriteLn(StdErr, _('Sai --hours (VD: "1-5 08:00-18:00; 6 08:00-12:00", 1 = thứ Hai … 7 = Chủ nhật).'));
        Exit(2);
      end;
      g.Channels[k].Hours := v;
    end;
    v := LowerCase(Opt('--motion', ''));
    if v <> '' then
      g.Channels[k].Motion := (v = 'on') or (v = '1') or (v = 'true');
    v := Opt('--sensitivity', '');
    if v <> '' then
      g.Channels[k].Sensitivity := EnsureRange(StrToFloatDef(v, 0.02, DotFmt), 0.002, 0.5);
    // --source camera: dùng cảnh báo của chính camera (chuyển động / hàng rào / người / xe) thay vì Gateway tự phân tích hình
    v := LowerCase(Opt('--source', ''));
    if (v = 'camera') or (v = 'scene') then
      g.Channels[k].Source := IfThen(v = 'camera', 'camera', '');
    if g.Channels[k].Mode = grMotion then
      g.Channels[k].Motion := True;
    SaveGwConfig(g);
    Exit(GwStatus(g));
  end;
  if sub = 'set' then
  begin
    g.KeepDays := Max(0, StrToIntDef(Opt('--keep-days', IntToStr(g.KeepDays)), g.KeepDays));
    g.MaxUse := EnsureRange(StrToIntDef(Opt('--max-use', IntToStr(g.MaxUse)), g.MaxUse), 0, 99);
    g.Port := EnsureRange(StrToIntDef(Opt('--port', IntToStr(g.Port)), g.Port), 1, 65535);
    g.Bind := Opt('--bind', g.Bind);
    g.OutDir := Opt('--dir', g.OutDir);
    g.WebUser := Opt('--user', g.WebUser);
    g.Cooldown := Max(10, StrToIntDef(Opt('--cooldown', IntToStr(g.Cooldown)), g.Cooldown));
    g.PreSec := EnsureRange(StrToIntDef(Opt('--pre', IntToStr(g.PreSec)), g.PreSec), 0, 120);
    v := LowerCase(Opt('--rec-check', ''));
    if v <> '' then
    begin
      if (v <> 'on') and (v <> 'off') then
      begin
        WriteLn(StdErr, _('--rec-check: on | off'));
        Exit(2);
      end;
      g.RecCheck := v = 'on';
    end;
    v := Opt('--rec-check-at', g.RecCheckAt);
    if not RecCheckAtOk(v) then
    begin
      WriteLn(StdErr, _('Sai --rec-check-at (giờ dạng HH:MM, VD 03:30).'));
      Exit(2);
    end;
    g.RecCheckAt := v;
    g.RecCheckGap := EnsureRange(StrToIntDef(Opt('--rec-check-gap', IntToStr(g.RecCheckGap)), g.RecCheckGap), 1, 720);
    SaveGwConfig(g);
    Exit(GwStatus(g));
  end;
  if sub = 'web-pass' then
  begin
    v := SecretIn('TCC_WEB_PASS', _('Mật khẩu web của Gateway (ít nhất 8 ký tự): '));
    if Length(v) < 8 then
    begin
      WriteLn(StdErr, _('Mật khẩu quá ngắn.'));
      Exit(2);
    end;
    g.WebHash := HashWebPass(v);
    SaveGwConfig(g);
    WriteLn(_('Đã đặt mật khẩu web (chỉ lưu bản băm).'));
    Exit(0);
  end;
  if sub = 'telegram' then
  begin
    g.TgChat := Opt('--chat', g.TgChat);
    if Flag('--off') then
    begin
      g.TgToken := '';
      g.TgChat := '';
    end
    else
    begin
      v := SecretIn('TCC_TELEGRAM_TOKEN', _('Token bot Telegram (từ @BotFather): '));
      if v = '' then
        Exit(2);
      g.TgToken := Protect(v);
    end;
    SaveGwConfig(g);
    WriteLn(_('Đã lưu cài đặt Telegram (token mã hóa).'));
    Exit(0);
  end;
  if sub = 'mqtt' then
  begin
    if LowerCase(Pos1(2)) = 'off' then
    begin
      g.MqttHost := '';
      g.MqttUser := '';
      g.MqttPass := '';
      SaveGwConfig(g);
      WriteLn(_('Đã tắt MQTT.'));
      Exit(0);
    end;
    g.MqttHost := Trim(Opt('--host', g.MqttHost));
    if g.MqttHost = '' then
    begin
      WriteLn(StdErr, _('Thiếu --host (địa chỉ broker MQTT, VD 192.168.1.10).'));
      Exit(2);
    end;
    g.MqttPort := EnsureRange(StrToIntDef(Opt('--port', IntToStr(g.MqttPort)), g.MqttPort), 1, 65535);
    v := Opt('--topic', g.MqttTopic);
    while (Length(v) > 1) and (v[Length(v)] = '/') do
      Delete(v, Length(v), 1);
    if not MqttTopicOk(v) then
    begin
      WriteLn(StdErr, _('Sai --topic (không trống, không có ký tự + #).'));
      Exit(2);
    end;
    g.MqttTopic := v;
    g.MqttDiscovery := not Flag('--no-discovery');
    v := Opt('--user', #0);
    if v <> #0 then
    begin
      if v <> g.MqttUser then
        g.MqttPass := '';
      g.MqttUser := v;
    end;
    // mật khẩu broker: biến môi trường TCC_MQTT_PASS hoặc gõ (không nhận qua tham số – lộ trong danh sách tiến trình); trống = giữ nguyên
    if g.MqttUser <> '' then
    begin
      v := SecretIn('TCC_MQTT_PASS', _('Mật khẩu broker MQTT (Enter = giữ nguyên / không có): '));
      if v <> '' then
        g.MqttPass := Protect(v);
    end
    else
      g.MqttPass := '';
    SaveGwConfig(g);
    WriteLn(_('Đã lưu cài đặt MQTT (mật khẩu mã hóa).'));
    Exit(GwStatus(g));
  end;
  if sub = 'mqtt-test' then
  begin
    if MqttTest(g, err) then
    begin
      WriteLn(Format(_('Đã gửi tin thử tới %s/test.'), [g.MqttTopic]));
      Exit(0);
    end;
    WriteLn(StdErr, err);
    Exit(1);
  end;
  if sub = 'telegram-test' then
  begin
    if TelegramSend(Unprotect(g.TgToken), g.TgChat, _('tCamKit Gateway: thử cảnh báo'), '', err) then
    begin
      WriteLn(_('Đã gửi.'));
      Exit(0);
    end;
    WriteLn(StdErr, err);
    Exit(1);
  end;
  if sub = 'rec-check' then
  begin
    // kiểm tra ngay (đồng bộ) bản ghi một ngày – mặc định hôm qua; mã thoát 3 = có vấn đề (như --health)
    day := Date - 1;
    v := Opt('--date', '');
    if (v <> '') and not ((Length(v) = 10) and TryEncodeDate(StrToIntDef(Copy(v, 1, 4), 0), StrToIntDef(Copy(v, 6, 2), 0),
      StrToIntDef(Copy(v, 9, 2), 0), day)) then
    begin
      WriteLn(StdErr, _('Sai --date (dạng yyyy-mm-dd).'));
      Exit(2);
    end;
    fn := IfThen(g.OutDir <> '', g.OutDir, DefaultOutputDir);
    rc := RecCheckRun(RecCheckInputs(g, LoadCamsCli, fn), day, fn, g, False, nil);
    if Length(rc.Chans) = 0 then
      WriteLn(StdErr, _('Chưa có kênh nào đặt ghi (tCamKit-cli --gateway channel <camera> --record always).'));
    if Flag('--json') then
      WriteLn(RecCheckJson(rc))
    else
      WriteLn(RecCheckText(rc));
    if rc.Problems > 0 then
      Exit(3);
    Exit(0);
  end;
  if sub = 'cleanup' then
  begin
    k := CleanupOld(IfThen(g.OutDir <> '', g.OutDir, Opt('--dir', DefaultOutputDir)), g.KeepDays, g.MaxUse, fz);
    WriteLn(Format(_('Đã xoá %d đoạn ghi cũ (%s)'), [k, HumanBytes(fz)]));
    Exit(0);
  end;
  if sub = 'install' then
  begin
    {$IFDEF WINDOWS}
    WriteLn(_('Chạy lệnh sau trong cửa sổ quản trị (Gateway tự chạy khi đăng nhập Windows):'));
    WriteLn('schtasks /Create /TN "tCamKit Gateway" /SC ONLOGON /RL LIMITED /TR ""' + ParamStr(0) + '" --gateway run"');   {noi18n}
    {$ELSE}
    fn := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.config/systemd/user/tcamkit-gateway.service';
    ForceDirectories(ExtractFileDir(fn));
    sl := TStringList.Create;
    try
      sl.Text := SystemdUnit(ExpandFileName(ParamStr(0)), DataDir);
      sl.WriteBOM := False;
      sl.SaveToFile(fn);
    finally
      sl.Free;
    end;
    WriteLn(_('Đã ghi:'), ' ', fn);
    WriteLn(_('Bật dịch vụ (tự chạy khi khởi động máy):'));
    WriteLn('  systemctl --user daemon-reload && systemctl --user enable --now tcamkit-gateway');   {noi18n}
    WriteLn('  sudo loginctl enable-linger $USER');   {noi18n}
    WriteLn('  journalctl --user -u tcamkit-gateway -f');   {noi18n}
    {$ENDIF}
    Exit(0);
  end;
  Result := 2;
end;

{ mật khẩu sao lưu: --password, biến môi trường TCC_BACKUP_PASS, không thì đọc một dòng từ đầu vào chuẩn
  (nên dùng biến môi trường / nhập – tham số dòng lệnh hiện trong danh sách tiến trình) }
function BackupPassword: string;
begin
  Result := Opt('--password', GetEnvironmentVariable('TCC_BACKUP_PASS'));
  if Result = '' then
  begin
    Write(StdErr, _('Mật khẩu sao lưu: '));
    ReadLn(Result);
  end;
end;

function CmdBackup: Integer;
begin
  if Pos1(1) = '' then
    Exit(2);
  try
    ExportBackup(LoadCamsCli, Pos1(1), BackupPassword);
  except
    on E: Exception do
    begin
      WriteLn(StdErr, E.Message);
      Exit(1);
    end;
  end;
  WriteLn(Pos1(1));
  Result := 0;
end;

function CmdRestore: Integer;
var
  a, b: TCameras;
  err: string;
  i: Integer;
begin
  if not FileExists(Pos1(1)) then
    Exit(2);
  if not ImportBackup(Pos1(1), BackupPassword, b, err) then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  if Flag('--replace') then
    a := nil
  else
    a := LoadCamsCli;
  for i := 0 to High(b) do
  begin
    if CamIndexOf(a, b[i].Id) >= 0 then
      Continue;   // đã có (cùng mã) – giữ bản trên máy
    SetLength(a, Length(a) + 1);
    a[High(a)] := b[i];
  end;
  SaveCams(a);
  WriteLn(Format(_('Đã khôi phục %d camera.'), [Length(b)]));
  Result := 0;
end;

{ --ptz <tên> [--ch N] --move pan,tilt,zoom [--ms 800] | --stop | --presets | --goto <token> | --set-preset <tên> }
function CmdPtz: Integer;
var
  c: TCamera;
  t: TPtzTarget;
  err, v: string;
  p: TPtzPresets;
  i, ch: Integer;
  ok: Boolean;
begin
  if not FindCam(Pos1(1), c) then
    Exit(2);
  ch := StrToIntDef(Opt('--ch', '0'), 0);
  if ch <= 0 then
    ch := ChanNo(c, 0);
  if not PtzResolve(c, ch, t, err) then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  ok := True;
  v := Opt('--move', '');
  if v <> '' then
  begin
    ok := PtzMove(t, StrToFloatDef(ExtractWord(1, v, [',']), 0, DotFmt), StrToFloatDef(ExtractWord(2, v, [',']), 0, DotFmt),
      StrToFloatDef(ExtractWord(3, v, [',']), 0, DotFmt), err);
    if ok then
    begin
      Sleep(StrToIntDef(Opt('--ms', '800'), 800));
      ok := PtzStop(t, err);
    end;
  end
  else if Flag('--stop') then
    ok := PtzStop(t, err)
  else if Opt('--goto', '') <> '' then
    ok := PtzGoto(t, Opt('--goto', ''), err)
  else if Opt('--set-preset', '') <> '' then
    ok := PtzSetPreset(t, Opt('--set-preset', ''), err)
  else
  begin
    ok := PtzPresets(t, p, err);
    if ok then
      for i := 0 to High(p) do
        WriteLn(p[i].Token, #9, p[i].Name);
  end;
  if not ok then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  Result := 0;
end;

function CodecIdx(const S: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(CODEC_NAMES) do
    if SameText(StringReplace(CODEC_NAMES[i], '.', '', []), StringReplace(S, '.', '', [])) then
      Exit(i);
  Result := 2;
end;

function ResIdx(const S: string): Integer;
var
  i: Integer;
begin
  Result := StrToIntDef(S, -1);
  if (Result >= 0) and (Result <= High(RES_PRESETS)) then
    Exit;
  for i := 0 to High(RES_PRESETS) do
    if Pos(LowerCase(S), LowerCase(RES_PRESETS[i].Name)) > 0 then
      Exit(i);
  Result := 1;
end;

function CmdStorage: Integer;
var
  kbps, cams, mot: Integer;
  hrs, days, hdd, b: Double;
begin
  kbps := StrToIntDef(Opt('--kbps', '0'), 0);
  if kbps <= 0 then
    kbps := EstimateKbps(ResIdx(Opt('--res', '1')), CodecIdx(Opt('--codec', 'h265')), StrToIntDef(Opt('--fps', '25'), 25));
  cams := StrToIntDef(Opt('--cams', '4'), 4);
  hrs := StrToFloatDef(Opt('--hours', '24'), 24, DotFmt);
  days := StrToFloatDef(Opt('--days', '30'), 30, DotFmt);
  mot := StrToIntDef(Opt('--motion', '100'), 100);
  hdd := StrToFloatDef(Opt('--hdd', '0'), 0, DotFmt);
  WriteLn(Format(_('Bitrate mỗi camera: %d kbps'), [kbps]));
  if hdd > 0 then
    WriteLn(Format(_('Ổ %s TB lưu được khoảng %s ngày.'), [FormatFloat('0.#', hdd, DotFmt),
      FormatFloat('0.#', StorageDays(kbps, cams, hrs, mot, hdd), DotFmt)]))
  else
  begin
    b := StorageBytes(kbps, cams, hrs, days, mot);
    WriteLn(Format(_('Cần khoảng %s cho %d camera trong %s ngày → nên dùng ổ %s.'),
      [HumanBytes(Round(b)), cams, FormatFloat('0.#', days, DotFmt), SuggestHdd(b)]));
  end;
  Result := 0;
end;

{ --events <thiết bị | all> [--seconds 60] [--json] [--log]: nghe cảnh báo do camera / đầu ghi phát hiện (ISAPI / Dahua CGI / ONVIF) }
function CmdEvents: Integer;
var
  a: TCameras;
  L: array of TEventListener;
  i, k, secs, n: Integer;
  t0: QWord;
  ev: TCamEvents;
  json, toLog, all: Boolean;
  key: string;
begin
  key := Pos1(1);
  if key = '' then
    Exit(2);
  a := LoadCamsCli;
  all := SameText(key, 'all');
  secs := StrToIntDef(Opt('--seconds', '60'), 60);
  json := Flag('--json');
  toLog := Flag('--log');
  L := nil;
  for i := 0 to High(a) do
    if all or (a[i].Id = key) or SameText(a[i].Name, key) then
    begin
      SetLength(L, Length(L) + 1);
      L[High(L)] := TEventListener.Create(a[i]);
      if not json then
        WriteLn(StdErr, Format(_('Nghe sự kiện: %s (%s)'), [a[i].Name, L[High(L)].Method]));
    end;
  if Length(L) = 0 then
  begin
    WriteLn(StdErr, _('Không thấy thiết bị.'));
    Exit(1);
  end;
  n := 0;
  t0 := GetTickCount64;
  while (secs <= 0) or (GetTickCount64 - t0 < QWord(secs) * 1000) do
  begin
    for i := 0 to High(L) do
    begin
      ev := L[i].Take;
      for k := 0 to High(ev) do
      begin
        Inc(n);
        if toLog then
          AppendEventLog(ev[k]);
        if json then
          WriteLn(EventJson(ev[k]))
        else
          WriteLn(Format('%s  %-20s %-14s %-24s %s', [FormatDateTime('hh:nn:ss', ev[k].T), ev[k].CamName, ev[k].ChName,
            EvKindName(ev[k].Kind), IfThen(ev[k].Active, _('bắt đầu'), _('kết thúc'))]));
        Flush(Output);
      end;
    end;
    Sleep(200);
  end;
  for i := 0 to High(L) do
  begin
    if (not json) and (L[i].State in [esAuth, esUnsupported, esError]) then
      WriteLn(StdErr, L[i].ErrText);
    L[i].Free;
  end;
  Result := IfThen(n > 0, 0, 1);
end;

{ --health <thiết bị | all> [--json]: sức khoẻ camera / đầu ghi (ổ cứng, giờ, kênh, firmware) – chỉ đọc; mã thoát 3 = có vấn đề }
function CmdHealth: Integer;
var
  a: TCameras;
  i, k: Integer;
  hh: TDevHealth;
  key: string;
  any, bad: Boolean;
begin
  key := Pos1(1);
  if key = '' then
    Exit(2);
  a := LoadCamsCli;
  any := False;
  bad := False;
  for i := 0 to High(a) do
    if SameText(key, 'all') or (a[i].Id = key) or SameText(a[i].Name, key) then
    begin
      any := True;
      hh := DeviceHealth(a[i]);
      if hh.Level in [hlWarn, hlDanger] then
        bad := True;
      if Flag('--json') then
        WriteLn(HealthJson(hh))
      else
      begin
        WriteLn(a[i].Name + ': ' + HealthSummary(hh));
        if hh.Serial <> '' then
          WriteLn('  ' + Format(_('Model %s · sê-ri %s · firmware %s %s'), [hh.Model, hh.Serial, hh.Firmware, hh.FwDate]));
        for k := 0 to High(hh.Findings) do
          WriteLn('  - ' + hh.Findings[k]);
      end;
    end;
  if not any then
  begin
    WriteLn(StdErr, _('Không thấy thiết bị.'));
    Exit(1);
  end;
  Result := IfThen(bad, 3, 0);
end;

{ --handover <báo cáo.html> [--site <địa điểm>] [--title "…"] [--note "…"] [--no-snapshots]: báo cáo bàn giao lắp đặt }
function CmdHandover: Integer;
var
  a, sel: TCameras;
  hs: TDevHealths;
  snaps: array of TStringArray;
  i, k, ch: Integer;
  dst, tmp, err, site, f: string;
  L: TStringList;
begin
  dst := Pos1(1);
  if dst = '' then
    Exit(2);
  a := LoadCamsCli;
  site := Opt('--site', '');
  sel := nil;
  for i := 0 to High(a) do
    if (site = '') or SameText(a[i].Site, site) then
    begin
      SetLength(sel, Length(sel) + 1);
      sel[High(sel)] := a[i];
    end;
  if Length(sel) = 0 then
  begin
    WriteLn(StdErr, _('Không thấy thiết bị.'));
    Exit(1);
  end;
  SetLength(hs, Length(sel));
  SetLength(snaps, Length(sel));
  tmp := IncludeTrailingPathDelimiter(GetTempDir) + 'tcc-handover-' + IntToStr(GetProcessID) + PathDelim;   {noi18n}
  ForceDirectories(tmp);
  try
    for i := 0 to High(sel) do
    begin
      WriteLn(StdErr, Format(_('Kiểm tra %s…'), [sel[i].Name]));
      hs[i] := DeviceHealth(sel[i]);
      SetLength(snaps[i], ChanCount(sel[i]));
      if Flag('--no-snapshots') or (FFmpegExe = '') then
        Continue;
      for k := 0 to ChanCount(sel[i]) - 1 do
      begin
        ch := ChanNo(sel[i], k);
        if ChanPrivate(sel[i], ch) or ChanHidden(sel[i], ch) then
          Continue;   // biên bản đưa cho người khác – không kèm ảnh kênh riêng tư / đã ẩn
        f := tmp + Format('%d_%d.jpg', [i, ch]);   {noi18n}
        if Snapshot(StreamUrlCh(sel[i], ch, False), f, err) then
          snaps[i][k] := f;
      end;
    end;
    L := TStringList.Create;
    try
      L.Text := HandoverHtml(sel, hs, snaps, Opt('--title', Format(_('Biên bản bàn giao hệ thống camera%s'),
        [IfThen(site <> '', ' – ' + site, '')])), Opt('--note', ''));
      L.WriteBOM := False;
      L.SaveToFile(dst);
    finally
      L.Free;
    end;
  finally
    for i := 0 to High(snaps) do
      for k := 0 to High(snaps[i]) do
        if snaps[i][k] <> '' then
          SysUtils.DeleteFile(snaps[i][k]);
    RemoveDir(tmp);
  end;
  WriteLn(dst);
  Result := 0;
end;

{ --audit [--json] [--out báo-cáo.html] [--no-stream-test] [--seconds 6] [--dir <thư mục ghi>]: kiểm tra cấu hình toàn hệ thống (chỉ đọc)
  – mã thoát 0 = không có mục nguy hiểm, 3 = có mục nguy hiểm, 1 = chưa có thiết bị }
function CmdAudit: Integer;
var
  a: TCameras;
  ao: TAuditOptions;
  st: TAuditState;
  rep: TAuditReport;
  dst: string;
  L: TStringList;
  i: Integer;
begin
  a := LoadCamsCli;
  if Length(a) = 0 then
  begin
    WriteLn(StdErr, _('Không thấy thiết bị.'));
    Exit(1);
  end;
  ao := DefaultAuditOptions;
  ao.StreamTest := not Flag('--no-stream-test') and (FFmpegExe <> '');
  ao.StreamSecs := StrToIntDef(Opt('--seconds', '6'), 6);
  ao.RecRoot := Opt('--dir', DefaultOutputDir);
  st := Default(TAuditState);
  if not Flag('--json') then
    WriteLn(StdErr, Format(_('Kiểm tra %d thiết bị…'), [Length(a)]));
  rep := AuditSystem(a, ao, st);
  dst := Opt('--out', '');
  if dst <> '' then
  begin
    L := TStringList.Create;
    try
      L.Text := AuditHtml(rep);
      L.WriteBOM := False;
      L.SaveToFile(dst);
    finally
      L.Free;
    end;
  end;
  if Flag('--json') then
    WriteLn(AuditJson(rep))
  else
  begin
    WriteLn(AuditSummary(rep, MaxInt));
    if dst <> '' then
      WriteLn(dst);
  end;
  Result := 0;
  for i := 0 to High(rep.Findings) do
    if rep.Findings[i].Sev = asDanger then
      Result := 3;
end;

{ --storage-plan [--dir <thư mục ghi>] [--json]: dung lượng ghi thật / ngày, số ngày tới khi đầy ổ }
function CmdStoragePlan: Integer;
var
  p: TStoragePlan;
begin
  p := StoragePlan(Opt('--dir', DefaultOutputDir));
  if Flag('--json') then
    WriteLn(StoragePlanJson(p))
  else
    WriteLn(StoragePlanText(p));
  Result := IfThen(p.Ok, 0, 1);
end;

{ --events-log [--limit 50] [--json]: cảnh báo đã ghi nhật ký (mới nhất trước) }
function CmdEventsLog: Integer;
var
  ev: TCamEvents;
  i: Integer;
begin
  ev := ReadEventLog(0, StrToIntDef(Opt('--limit', '50'), 50));
  for i := 0 to High(ev) do
    if Flag('--json') then
      WriteLn(EventJson(ev[i]))
    else
      WriteLn(Format('%s  %-20s %-14s %-24s %s', [FormatDateTime('yyyy-mm-dd hh:nn:ss', ev[i].T), ev[i].CamName, ev[i].ChName,
        EvKindName(ev[i].Kind), IfThen(ev[i].Active, _('bắt đầu'), _('kết thúc'))]));
  Result := 0;
end;

{ đường dẫn bản dòng lệnh để trợ lý AI chạy "--mcp" (bản giao diện gọi được thì vẫn ưu tiên tCamKit-cli cạnh đó) }
function McpExePath: string;
var
  g: string;
begin
  Result := ExpandFileName(ParamStr(0));
  if Pos('-cli', LowerCase(ExtractFileName(Result))) = 0 then
  begin
    g := ExtractFilePath(Result) + ExeName('tCamKit-cli');   {noi18n}
    if FileExists(g) then
      Result := g;
  end;
end;

{ --mcp-clients · --mcp-install <tên|all> · --mcp-uninstall <tên|all> (skill tkit-link mục 7a) }
function CmdMcpClients: Integer;
var
  v, msg, f: string;
  i: Integer;
  st: TMcpClientState;
  remove, ok, any: Boolean;
begin
  Result := 0;
  if Arg(1) = '--mcp-clients' then
  begin
    for i := 0 to High(MCP_CLIENTS) do
    begin
      st := McpClientState(i);
      WriteLn(Format('%-16s %-20s %s', [MCP_CLIENTS[i].Key, MCP_CLIENTS[i].Name,
        IfThen(st.Broken, _('cấu hình lỗi / đặt sai chỗ – chạy --mcp-install để sửa'), IfThen(st.Configured, _('đã thêm'),
        IfThen(st.Installed, _('có trên máy – chưa thêm'), _('không thấy trên máy'))))]));
      if st.Installed or st.Configured then
        for f in st.Files do
          WriteLn('                 ' + f);
    end;
    Exit(0);
  end;
  remove := Arg(1) = '--mcp-uninstall';
  v := Arg(2);
  any := False;
  for i := 0 to High(MCP_CLIENTS) do
  begin
    if SameText(v, 'all') then
    begin
      st := McpClientState(i);
      if not (st.Installed or (remove and st.Configured)) then
        Continue;
    end
    else if not SameText(v, MCP_CLIENTS[i].Key) then
      Continue;
    any := True;
    if remove then
      ok := McpClientUninstall(i, msg)
    else
      ok := McpClientInstall(i, McpExePath, [], msg);
    WriteLn(MCP_CLIENTS[i].Name + ': ' + IfThen(ok, IfThen(remove, _('đã gỡ'), _('đã thêm')), _('lỗi')));
    if msg <> '' then
      WriteLn('  ' + StringReplace(msg, LineEnding, LineEnding + '  ', [rfReplaceAll]));
    if not ok then
      Result := 1;
  end;
  if not any then
  begin
    WriteLn(StdErr, _('Lỗi: cần tên trợ lý AI hoặc all – xem --mcp-clients'));
    Exit(2);
  end;
  if not remove then
    WriteLn(_('Thoát hẳn trợ lý AI (Claude Desktop: chuột phải biểu tượng ở khay hệ thống › Quit) rồi mở lại để nhận máy chủ MCP.'));
end;

{ extension trình duyệt tKit tinsoftware (skill tkit-link mục 7d): --browser-status · --browser-install [ds] · --browser-uninstall [ds]
  – không ghi danh sách: mọi trình duyệt có trên máy; có danh sách (chrome,edge,…): đúng các trình duyệt đó. Mã thoát 1 nếu không đăng ký được. }
function CmdBrowser: Integer;
var
  b: TKitBrowser;
  st: TKitBrowserState;
  lst, m: string;
  ok, any: Boolean;
begin
  Result := 0;
  lst := '';
  if (ArgCount >= 2) and (Copy(Arg(2), 1, 1) <> '-') then
    lst := LowerCase(Arg(2));
  any := False;
  for b := Low(TKitBrowser) to High(TKitBrowser) do
  begin
    st := KitBrowserState('tcc', b);   {noi18n}
    if Arg(1) = '--browser-status' then
    begin
      WriteLn(Format('%-15s %s', [KIT_BROWSER_NAMES[b], IfThen(not st.Present, _('không có'),
        IfThen(st.Registered, _('đã kết nối'), _('chưa kết nối')))]));   {noi18n}
      if st.Registered then
        WriteLn('                ' + st.Detail);   {noi18n}
      Continue;
    end;
    if lst = '' then
    begin
      if not st.Present then
        Continue;
    end
    else if Pos(LowerCase(StringReplace(StringReplace(KIT_BROWSER_NAMES[b], 'Google ', '', []), 'Microsoft ', '', [])), lst) = 0 then   {noi18n}
      Continue;
    any := True;
    if Arg(1) = '--browser-install' then
      ok := KitBrowserInstall('tcc', TccCliExe, b, m)   {noi18n}
    else
      ok := KitBrowserUninstall('tcc', b, m);   {noi18n}
    WriteLn(m);
    if not ok then
      Result := 1;
  end;
  if (Arg(1) = '--browser-install') and not any then
  begin
    WriteLn(StdErr, _('Không thấy trình duyệt nào (Chrome, Edge, Chromium, Brave, Cốc Cốc, Firefox) trên máy này.'));
    Result := 1;
  end;
end;

{ --lock status | set [--level full|live] | off – mật khẩu: TCC_NEW_LOCK_PASS (đặt), TCC_LOCK_PASS (mật khẩu hiện tại) hoặc nhập }
function CmdLock: Integer;
var
  sub, cur, np: string;
  lv: TLockLevel;
begin
  Result := 0;
  sub := '';
  if ArgCount >= 2 then
    sub := Arg(2);
  LoadCams;
  if CamsLocked then
  begin
    WriteLn(StdErr, _('Không mở được danh sách camera đã lưu (mã hóa trên máy khác hoặc mất cam.key). Tệp cũ sẽ được giữ lại khi lưu.'));
    Exit(1);
  end;
  if (sub = '') or (sub = 'status') then
  begin
    if not LockEnabled then
      WriteLn(_('Khoá app: tắt'))
    else if LockLevelSet = llLive then
      WriteLn(_('Khoá app: bật – vẫn xem trực tiếp, việc khác cần mật khẩu'))
    else
      WriteLn(_('Khoá app: bật – khoá cả app khi mở'));
    Exit(0);
  end;
  if (sub <> 'set') and (sub <> 'off') then
  begin
    WriteLn(StdErr, 'tCamKit-cli --lock status | set [--level full|live] | off');   {noi18n}
    Exit(2);
  end;
  // đổi / gỡ khoá đang bật: phải đúng mật khẩu hiện tại
  if LockEnabled then
  begin
    cur := SecretIn('TCC_LOCK_PASS', _('Mật khẩu khoá app hiện tại: '));
    if not LockVerify(cur) then
    begin
      LogActivity('cli-wrong-pass', '--lock');   {noi18n}
      WriteLn(StdErr, _('Sai mật khẩu khoá app (TCC_LOCK_PASS).'));
      Exit(2);
    end;
  end;
  if sub = 'off' then
  begin
    LockApply('', llFull, 0, False, False);
    WriteLn(_('Đã gỡ khoá app.'));
    Exit(0);
  end;
  np := SecretIn('TCC_NEW_LOCK_PASS', _('Mật khẩu khoá app mới (ít nhất 4 ký tự): '));
  if Length(np) < 4 then
  begin
    WriteLn(StdErr, _('Mật khẩu quá ngắn.'));
    Exit(2);
  end;
  lv := llFull;
  if Opt('--level', 'full') = 'live' then
    lv := llLive;
  LockApply(np, lv, LockIdleMin, LockOnTray, LockKiosk);
  WriteLn(_('Đã đặt khoá app (chỉ lưu bản băm, trong danh sách camera đã mã hóa).'));
end;

{ ───── 1.0: tua nhanh, chất lượng luồng, gói bằng chứng, tìm theo vùng, vùng che ───── }

function RunFFOut(const Args: TStrArr; TimeoutMs: Integer; out O: string): Boolean;
begin
  Result := RunCapture(FFmpegExe, Args, O, TimeoutMs) = 0;
  O := ScrubSecrets(O);
end;

{ --timelapse <camera | thư mục> <ra.mp4> [--date yyyy-mm-dd] [--minutes 2] [--masked] }
function CmdTimelapse: Integer;
var
  dir, lst, o: string;
  segs: TSegs;
  days: TStrArr;
  day: TDateTime;
  src: Double;
  i: Integer;
  m: TZones;
begin
  if (Pos1(1) = '') or (Pos1(2) = '') then
  begin
    WriteLn(StdErr, 'tCamKit-cli --timelapse <camera> <out.mp4> [--date yyyy-mm-dd] [--minutes 2] [--masked]');   {noi18n}
    Exit(2);
  end;
  if FFmpegExe = '' then
  begin
    WriteLn(StdErr, _('Chưa có ffmpeg.'));
    Exit(1);
  end;
  dir := RecDirOf(Pos1(1));
  if not TryStrToDate(Opt('--date', ''), day, 'yyyy-mm-dd', '-') then
  begin
    days := SegDays(dir);
    if Length(days) = 0 then
    begin
      WriteLn(StdErr, _('Không có đoạn ghi nào trong khoảng thời gian này.'));
      Exit(1);
    end;
    TryStrToDate(days[High(days)], day, 'yyyy-mm-dd', '-');
  end;
  segs := ListSegs(dir, day);
  src := 0;
  for i := 0 to High(segs) do
    if not segs[i].IsImage then
      src := src + (Min(segs[i].T1, day + 1) - Max(segs[i].T0, day)) * SecsPerDay;
  lst := UniqueTempFile('tcctl', '.ffconcat');
  try
    if WriteConcat(segs, day, day + 1, lst) = 0 then
    begin
      WriteLn(StdErr, _('Không có đoạn ghi nào trong khoảng thời gian này.'));
      Exit(1);
    end;
    m := nil;
    if Flag('--masked') then
      m := LoadMasks(ExtractFileName(ExcludeTrailingPathDelimiter(dir)));
    if not RunFFOut(TimelapseArgs(lst, Pos1(2), src, StrToIntDef(Opt('--minutes', '2'), 2) * 60, m), 3600000, o) then
    begin
      WriteLn(StdErr, Trim(o));
      Exit(1);
    end;
    WriteLn(Pos1(2));
    Result := 0;
  finally
    DeleteFile(lst);
  end;
end;

{ --quality <camera | rtsp://…> [--ch N] [--sub] [--seconds 15] [--json] }
function CmdQuality: Integer;
var
  c: TCamera;
  url: string;
  q: TQualityReport;
  i: Integer;
  o: TJSONObject;
  a: TJSONArray;
begin
  if (Pos1(1) = '') or not FindCam(Pos1(1), c) then
  begin
    WriteLn(StdErr, _('Không tìm thấy camera.'));
    Exit(2);
  end;
  url := StreamUrlCh(c, StrToIntDef(Opt('--ch', IntToStr(ChanNo(c, 0))), ChanNo(c, 0)), not Flag('--sub'));
  q := CheckQuality(url, StrToIntDef(Opt('--seconds', '15'), 15));
  if Flag('--json') then
  begin
    o := TJSONObject.Create(['ok', q.Ok, 'codec', q.Codec, 'width', q.Width, 'height', q.Height, 'fps', RoundTo(q.NominalFps, -2),
      'measuredFps', RoundTo(q.MeasuredFps, -2), 'kbps', RoundTo(q.Kbps, -1), 'errors', q.Errors, 'error', q.Err]);
    a := TJSONArray.Create;
    for i := 0 to High(q.Findings) do
      a.Add(q.Findings[i]);
    o.Add('findings', a);
    WriteLn(o.AsJSON);
    o.Free;
  end
  else if q.Ok then
  begin
    WriteLn(Format('%s · %dx%d · %.1f/%.1f fps · %.0f kbps · %d', [q.Codec, q.Width, q.Height, q.MeasuredFps, q.NominalFps, q.Kbps, q.Errors], DotFmt));
    for i := 0 to High(q.Findings) do
      WriteLn('- ', q.Findings[i]);
  end
  else
    WriteLn(StdErr, q.Err);
  Result := IfThen(q.Ok, 0, 1);
end;

{ --evidence <đoạn.mp4> [--out thư mục] [--cam "tên camera"] }
function CmdEvidence: Integer;
var
  d, err: string;
begin
  if Pos1(1) = '' then
  begin
    WriteLn(StdErr, 'tCamKit-cli --evidence <clip.mp4> [--out dir] [--cam name]');   {noi18n}
    Exit(2);
  end;
  d := MakeEvidence(Pos1(1), Opt('--cam', ExtractFileName(ExtractFileDir(ExpandFileName(Pos1(1))))),
    Opt('--out', ExtractFileDir(ExpandFileName(Pos1(1)))), err);
  if d = '' then
  begin
    WriteLn(StdErr, err);
    Exit(1);
  end;
  WriteLn(d);
  Result := 0;
end;

{ --region-search <camera> --from "…" --to "…" --rect x,y,w,h [--sens 0.03] [--json] – thời điểm vùng đó thay đổi }
function CmdRegion: Integer;
var
  dir, lst, o: string;
  t0, t1: TDateTime;
  rr: TZones;
  segs: TSegs;
  hits: TDoubleArr;
  i: Integer;
begin
  rr := ParseRegions(Opt('--rect', ''));
  if (Pos1(1) = '') or (Length(rr) = 0) or not ParseWhen(Opt('--from', ''), t0) or not ParseWhen(Opt('--to', ''), t1) or (t1 <= t0) then
  begin
    WriteLn(StdErr, 'tCamKit-cli --region-search <camera> --from "yyyy-mm-dd hh:nn" --to "…" --rect x,y,w,h [--sens 0.03] [--json]');   {noi18n}
    Exit(2);
  end;
  if FFmpegExe = '' then
  begin
    WriteLn(StdErr, _('Chưa có ffmpeg.'));
    Exit(1);
  end;
  dir := RecDirOf(Pos1(1));
  segs := ListSegs(dir, 0);
  lst := UniqueTempFile('tccrs', '.ffconcat');
  try
    if WriteConcat(segs, t0, t1, lst, True) = 0 then
    begin
      WriteLn(StdErr, _('Không có đoạn ghi nào trong khoảng thời gian này.'));
      Exit(1);
    end;
    // ffmpeg lỗi (đoạn hỏng / bị xoá) ≠ "không có thay đổi" – báo lỗi, mã thoát 1
    if not RunFFOut(RegionSearchArgs(lst, rr[0], StrToFloatDef(Opt('--sens', '0.03'), 0.03, DotFmt)), 3600000, o) then
    begin
      WriteLn(StdErr, FriendlyErr(o));
      Exit(1);
    end;
    hits := ParseRegionHits(o, 10);
    if RegionHadDamage(o) then
      WriteLn(StdErr, _('Cảnh báo: có đoạn ghi hỏng / đọc dở trong khoảng này – kết quả có thể thiếu.'));
    if Flag('--json') then
    begin
      Write('[');
      for i := 0 to High(hits) do
        Write(IfThen(i > 0, ',', ''), '"', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', ConcatToWall(segs, t0, t1, hits[i])), '"');
      WriteLn(']');
    end
    else
      for i := 0 to High(hits) do
        WriteLn(FormatDateTime('yyyy-mm-dd hh:nn:ss', ConcatToWall(segs, t0, t1, hits[i])));
    Result := 0;
  finally
    DeleteFile(lst);
  end;
end;

{ --mask <thư mục camera> [x,y,w,h;… | off] – vùng che riêng tư dùng khi xuất (tRec, --clip --masked, --timelapse --masked) }
function CmdMask: Integer;
var
  folder, v: string;
begin
  folder := ExtractFileName(ExcludeTrailingPathDelimiter(RecDirOf(Pos1(1))));
  if folder = '' then
  begin
    WriteLn(StdErr, 'tCamKit-cli --mask <camera> [x,y,w,h;… | off]');   {noi18n}
    Exit(2);
  end;
  v := Pos1(2);
  if v = 'off' then
    SaveMasks(folder, nil)
  else if v <> '' then
  begin
    if Length(ParseRegions(v)) = 0 then
    begin
      WriteLn(StdErr, 'x,y,w,h (0..1)');   {noi18n}
      Exit(2);
    end;
    SaveMasks(folder, ParseRegions(v));
  end;
  WriteLn(folder, #9, RegionsToStr(LoadMasks(folder)));
  Result := 0;
end;

function RunCli: Integer;
var
  i: Integer;
  m: TMode;
  a, lockErr: string;
begin
  I18nInit('auto');
  // máy chủ MCP: stdout chỉ có JSON-RPC – không ghi danh / in gì trước
  if (ArgCount >= 1) and (Arg(1) = '--mcp') then
  begin
    RunMcpStdio;
    Exit(0);
  end;
  KitLinkInit;   // ghi danh tCamKit (bản dòng lệnh cũng ghi – skill tkit-link mục 3)
  Result := 0;
  a := '';
  if ArgCount >= 1 then
    a := Arg(1);
  // khoá app (0.9): lệnh đụng tới danh sách camera / bản ghi cần TCC_LOCK_PASS. Không cần: trợ giúp, phiên bản, mẫu đường dẫn,
  // tính ổ cứng, tự kiểm tra mã hóa, tKit Link, menu Explorer, cài MCP, kết nối trình duyệt, và CHỈ `--gateway run` (dịch vụ chạy nền, khởi động
  // không người gõ mật khẩu – web có mật khẩu riêng). Các lệnh --gateway khác (status / channel / set / web-pass / cleanup / telegram / mqtt /
  // install) đọc tên camera, đổi cấu hình, mở web, xoá bản ghi → cần mật khẩu khoá app như mọi lệnh khác.
  if not ((a = '') or (a = '--help') or (a = '-h') or (a = '--version') or (a = '--brands') or (a = '--rtsp-url') or
    (a = '--storage') or (a = '--selftest-crypto') or (a = '--capabilities') or (a = '--find-app') or (a = '--detect') or
    (a = '--explorer-menu') or (a = '--mcp-config') or (a = '--mcp-clients') or (a = '--mcp-install') or (a = '--mcp-uninstall') or
    ((a = '--gateway') and (ArgCount >= 2) and (Arg(2) = 'run')) or (a = '--moved-from') or (a = '--lock') or
    (a = '--browser-status') or (a = '--browser-install') or (a = '--browser-uninstall')) then
  begin
    LoadCams;
    if not LockCliOk(lockErr) then
    begin
      WriteLn(StdErr, lockErr);
      Exit(2);
    end;
  end;
  if a = '--version' then
    WriteLn(AppName, ' ', AppVersion)
  else if a = '--capabilities' then
    WriteLn(KitCapabilitiesJson('tcc', AppVersion, TCC_CAPS))   {noi18n}
  else if a = '--find-app' then
  begin
    if ArgCount < 2 then
    begin
      WriteLn(StdErr, _('Thiếu khoá app sau --find-app.'));
      Exit(2);
    end;
    WriteLn(KitFindAppText(Arg(2), Result));
  end
  else if a = '--events' then
    Result := CmdEvents
  else if a = '--events-log' then
    Result := CmdEventsLog
  else if a = '--mosaic' then
    Result := CmdMosaic
  else if a = '--health' then
    Result := CmdHealth
  else if a = '--handover' then
    Result := CmdHandover
  else if a = '--audit' then
    Result := CmdAudit
  else if a = '--storage-plan' then
    Result := CmdStoragePlan
  else if a = '--mcp-config' then
    WriteLn(McpConfigSnippet(McpExePath))
  else if (a = '--mcp-clients') or (a = '--mcp-install') or (a = '--mcp-uninstall') then
    Result := CmdMcpClients
  else if (a = '--browser-status') or (a = '--browser-install') or (a = '--browser-uninstall') then
    Result := CmdBrowser
  else if a = '--explorer-menu' then
  begin
    // IT triển khai hàng loạt: bật / tắt menu chuột phải Explorer (skill tkit-link mục 7c)
    if not XMenuSupported then
    begin
      WriteLn(StdErr, _('Menu chuột phải Explorer chỉ có trên Windows.'));
      Exit(1);
    end;
    if (ArgCount >= 2) and (LowerCase(Arg(2)) = 'off') then
    begin
      if XMenuRemove then
        WriteLn(_('Đã gỡ menu chuột phải Explorer.'))
      else
        Result := 1;
    end
    else if XMenuInstall then
      WriteLn(Format(_('Đã thêm menu chuột phải Explorer: %s'), [XMenuTitle]))
    else
      Result := 1;
  end
  else if (a = '--help') or (a = '-h') or (a = '') then
    Usage
  else if a = '--detect' then
  begin
    if ArgCount < 2 then
    begin
      WriteLn(StdErr, _('Thiếu đường dẫn file sau --detect.'));
      Exit(2);
    end;
    for i := 2 to ArgCount do
      if ModeOfFile(Arg(i), m) then
        WriteLn(MODE_KEYS[m], #9, Arg(i))
      else
      begin
        WriteLn('unknown', #9, Arg(i));   {noi18n}
        Result := 1;
      end;
  end
  else if a = '--lock' then Result := CmdLock
  else if a = '--brands' then Result := CmdBrands
  else if a = '--rtsp-url' then Result := CmdRtspUrl
  else if a = '--list' then Result := CmdList
  else if a = '--add' then Result := CmdAdd
  else if a = '--remove' then Result := CmdRemove
  else if a = '--import' then Result := CmdImport
  else if a = '--export' then Result := CmdExport
  else if a = '--scan' then Result := CmdScan
  else if a = '--onvif' then Result := CmdOnvif
  else if a = '--probe' then Result := CmdProbe
  else if a = '--snapshot' then Result := CmdSnapshot
  else if a = '--record' then Result := CmdRecord
  else if a = '--storage' then Result := CmdStorage
  else if a = '--channels' then Result := CmdChannels
  else if a = '--ptz' then Result := CmdPtz
  else if a = '--timeline' then Result := CmdTimeline
  else if a = '--clip' then Result := CmdClip
  else if a = '--timelapse' then Result := CmdTimelapse
  else if a = '--quality' then Result := CmdQuality
  else if a = '--evidence' then Result := CmdEvidence
  else if a = '--region-search' then Result := CmdRegion
  else if a = '--mask' then Result := CmdMask
  else if a = '--gateway' then Result := CmdGateway
  else if a = '--backup' then Result := CmdBackup
  else if a = '--restore' then Result := CmdRestore
  else if a = '--selftest-crypto' then
  begin
    if SelfTest = '' then
      WriteLn('crypto OK')   {noi18n}
    else
    begin
      WriteLn(StdErr, 'crypto FAIL: ', SelfTest);   {noi18n}
      Result := 1;
    end;
  end
  else if a = '--playback' then Result := CmdPlayback
  else
  begin
    WriteLn(StdErr, _('Tham số không hợp lệ – xem --help.'));
    Result := 2;
  end;
end;

end.
