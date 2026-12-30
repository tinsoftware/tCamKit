{ tCamKit – tCam Gateway (0.5): chạy nền không giao diện trên máy luôn bật (mini PC, Raspberry Pi / ARM64, NAS, PC cũ).
  - Ghi hình theo lịch 7 × 24 (luôn ghi / theo giờ / khi có chuyển động), MP4 phân mảnh 15 phút – cùng thư mục, cùng tên tệp với tLive
    nên tRec (thanh thời gian) đọc được ngay.
  - Phát hiện chuyển động bằng bộ lọc "scene" của ffmpeg trên luồng phụ (ảnh nhỏ 2 hình / giây – nhẹ CPU); có chuyển động: ghi sự kiện,
    chụp ảnh, gửi Telegram (ảnh + tên kênh), ghi tiếp ít nhất 60 giây nếu kênh đặt "khi có chuyển động".
  - Xoá bản ghi cũ: quá N ngày hoặc ổ dùng quá X% thì xoá đoạn cũ nhất trước.
  - Web cho điện thoại: trạng thái, ảnh mới nhất, xem trực tiếp (MJPEG – mọi trình duyệt), xem lại / tải đoạn ghi (hỗ trợ Range để tua),
    sự kiện. Bắt buộc mật khẩu (Basic Auth, lưu PBKDF2) – xem từ xa nên đi qua VPN (Tailscale / WireGuard), không mở cổng ra Internet.
  - 1.0: MQTT 3.1.1 (tcc_mqtt) → Home Assistant / Node-RED: <chủ đề>/<kênh>/event · motion ON/OFF · snapshot (JPEG, giữ lại), cấu hình
    tự nhận homeassistant/binary_sensor|image/…/config, <chủ đề>/status online/offline (Last Will) – gửi từ luồng cảnh báo, vòng chính không chờ.
  - 1.0: xem HLS ít dữ liệu cho điện thoại: /hls/<kênh>/index.m3u8 – ffmpeg chép luồng phụ (không nén lại) vào DataDir/hls/<kênh>, bật khi
    có người xem, tắt sau 60 giây không ai hỏi (vòng chính bật / tắt – ffmpeg gắn với tiến trình Gateway).
  Cấu hình: DataDir/gateway.json (không chứa bí mật dạng chữ thường: token Telegram, mật khẩu MQTT mã hóa bằng Protect, mật khẩu web chỉ lưu băm). }
unit tcc_gateway;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, DateUtils, StrUtils, SyncObjs, Process, fpjson, jsonparser,
  fphttpserver, httpdefs, ssockets, base64,
  tcc_cams, tcc_stream, tcc_timeline, tcc_mqtt;

type
  TGwRecMode = (grOff, grAlways, grSchedule, grMotion);

  TGwChannel = record
    CamId: string;
    Ch: Integer;
    Mode: TGwRecMode;
    Hours: string;          // "1-5 08:00-18:00; 6 08:00-12:00" (1 = thứ Hai … 7 = Chủ nhật); trống = cả ngày
    Motion: Boolean;        // phát hiện chuyển động + cảnh báo
    Sensitivity: Double;    // ngưỡng scene 0.005 – 0.2 (nhỏ = nhạy)
    Source: string;         // phát hiện: '' / 'scene' = Gateway tự phân tích hình (ffmpeg) · 'camera' = cảnh báo của chính camera (tcc_events – nhẹ máy)
  end;
  TGwChannels = array of TGwChannel;

  TGwConfig = record
    Channels: TGwChannels;
    KeepDays: Integer;      // 0 = không giới hạn ngày
    MaxUse: Integer;        // % dung lượng ổ tối đa (0 = không giới hạn)
    OutDir: string;         // trống = thư mục Video mặc định
    Port: Integer;
    Bind: string;
    WebUser, WebHash: string;   // hash = "pbkdf2-sha256$<vòng>$<muối hex>$<băm hex>"
    TgChat, TgToken: string;    // TgToken đã mã hóa (Protect)
    Cooldown: Integer;          // giây giữa 2 cảnh báo cùng kênh
    PreSec: Integer;            // ghi trước sự kiện (giây, chế độ motion) – 0 = tắt; bật thì luôn kéo luồng chính vào bộ đệm .pre
    MqttHost: string;           // trống = tắt MQTT
    MqttPort: Integer;
    MqttUser, MqttPass: string; // MqttPass đã mã hóa (Protect)
    MqttTopic: string;          // tiền tố chủ đề (mặc định "tcamkit")
    MqttDiscovery: Boolean;     // gửi cấu hình tự nhận của Home Assistant (homeassistant/…/config)
    RecCheck: Boolean;          // tự kiểm tra bản ghi hôm trước mỗi đêm
    RecCheckAt: string;         // "HH:MM" (mặc định 03:30)
    RecCheckGap: Integer;       // báo mất đoạn dài hơn N phút (mặc định 5)
  end;

  { ── tự kiểm tra bản ghi mỗi đêm: mất đoạn, kênh không ghi cả ngày, tệp hỏng, số ngày lưu thực tế ── }
  TRecFinding = record
    Kind: string;               // gap | none | damaged | retention
    Text: string;               // mô tả (đã dịch)
    T0, T1: TDateTime;          // khoảng mất (gap)
    FileName, Reason: string;   // tệp hỏng: tên tệp (không thư mục), lý do size0 | small | probe | short
  end;
  TRecFindings = array of TRecFinding;

  TRecChanRes = record
    Title, Mode: string;
    Segs: Integer;              // số đoạn video bắt đầu trong ngày
    Expected, Recorded: Integer;   // phút phải ghi / phút có hình (trong giờ phải ghi)
    Events: Integer;            // sự kiện chuyển động trong ngày (chế độ motion)
    IsNew: Boolean;             // kênh bắt đầu ghi sau ngày kiểm tra – bỏ qua
    Problems: Integer;
    More: Integer;              // vấn đề không liệt kê (quá 20 mục mỗi kênh)
    Findings: TRecFindings;
  end;
  TRecChanResArr = array of TRecChanRes;

  TRecCheckIn = record
    Title, Dir: string;
    Cfg: TGwChannel;
  end;
  TRecCheckIns = array of TRecCheckIn;

  TRecCheck = record
    Day, At: TDateTime;
    Chans: TRecChanResArr;
    Retention: TRecFindings;    // vấn đề về số ngày lưu (cả ổ)
    Problems, Probed: Integer;
    ProbeSkipped: Boolean;      // không có ffprobe
    KeepDays, DaysKept, DiskUse: Integer;   // DaysKept / DiskUse = -1: không rõ
    Oldest: TDateTime;          // ngày cũ nhất còn bản ghi (0 = không có)
  end;

function GwConfigFile: string;
function LoadGwConfig: TGwConfig;
procedure SaveGwConfig(const G: TGwConfig);
function ModeKey(M: TGwRecMode): string;
function ParseMode(const S: string; out M: TGwRecMode): Boolean;
{ lịch dạng "1-5 08:00-18:00; 6-7 09:00-11:30" – trống = luôn đúng }
function InSchedule(const Spec: string; T: TDateTime): Boolean;
function ValidSchedule(const Spec: string): Boolean;
{ băm / kiểm tra mật khẩu web }
function HashWebPass(const Pass: string): string;
function CheckWebPass(const Pass, Hash: string): Boolean;
{ thư mục ghi của một kênh – giống tLive (đầu ghi: "<tên> - <tên kênh>") }
function ChanRecDir(const Root: string; const C: TCamera; Ch: Integer): string;
{ xoá đoạn cũ: quá KeepDays ngày, hoặc ổ dùng quá MaxUse % → xoá đoạn cũ nhất tới khi đạt; trả số tệp đã xoá }
{ gửi tin / ảnh Telegram qua curl (token trong tệp cấu hình tạm quyền 600, không lộ trong danh sách tiến trình) }
function TelegramSend(const Token, Chat, Text, PhotoFile: string; out Err: string): Boolean;
{ chạy Gateway tới khi Stop (Ctrl+C / dịch vụ dừng); Log ghi ra stdout }
procedure RunGateway(var StopFlag: Boolean);
{ MQTT: kết nối broker theo cấu hình và gửi một tin thử tới <chủ đề>/test (không giữ lại) }
function MqttTest(const G: TGwConfig; out Err: string): Boolean;
{ khoá kênh trong chủ đề MQTT: "<mã thiết bị>_<kênh>" – không đổi khi đổi tên camera }
function GwChanSlug(const CamId: string; Ch: Integer): string;
{ tự kiểm tra bản ghi: "HH:MM" hợp lệ }
function RecCheckAtOk(const S: string): Boolean;
{ danh sách kênh cần kiểm tra (kênh đặt ghi always / schedule / motion có trong danh sách camera) }
function RecCheckInputs(const G: TGwConfig; const Cams: TCameras; const Root: string): TRecCheckIns;
{ kiểm tra bản ghi của ngày Day (chạy đồng bộ – Gateway gọi trong luồng nền). Light: nghỉ giữa các lần ffprobe (nhẹ máy Raspberry Pi);
  Cancel <> nil: dừng sớm khi Cancel^ = True }
function RecCheckRun(const Ins: TRecCheckIns; Day: TDateTime; const Root: string; const G: TGwConfig; Light: Boolean;
  Cancel: PBoolean): TRecCheck;
function RecCheckJson(const R: TRecCheck): string;
function RecCheckText(const R: TRecCheck): string;
{ dấu kết quả (so với đêm trước – chỉ báo khi khác hoặc có vấn đề) }
function RecCheckSig(const R: TRecCheck): string;
function RecCheckFile: string;
{ nội dung tệp dịch vụ systemd (Linux) cho đường dẫn tCamKit-cli }
function SystemdUnit(const CliPath, DataDirPath: string): string;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF} tcc_sys, tcc_tools, tcc_crypto, tcc_i18n, tcc_brand, tcc_events, tcc_health;

const
  GW_TICK_MS = 1000;
  MOTION_POST_S = 60;

{ ───────── cấu hình ───────── }

function GwConfigFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'gateway.json';
end;

function ModeKey(M: TGwRecMode): string;
begin
  case M of
    grAlways: Result := 'always';
    grSchedule: Result := 'schedule';
    grMotion: Result := 'motion';
  else
    Result := 'off';
  end;
end;

function ParseMode(const S: string; out M: TGwRecMode): Boolean;
begin
  Result := True;
  case LowerCase(S) of
    'always': M := grAlways;
    'schedule': M := grSchedule;
    'motion': M := grMotion;
    'off': M := grOff;
  else
    Result := False;
  end;
end;

function DefaultGw: TGwConfig;
begin
  Result := Default(TGwConfig);
  Result.KeepDays := 30;
  Result.MaxUse := 90;
  Result.Port := 8787;
  Result.Bind := '0.0.0.0';
  Result.WebUser := 'admin';
  Result.Cooldown := 120;
  Result.MqttPort := 1883;
  Result.MqttTopic := 'tcamkit';   {noi18n}
  Result.MqttDiscovery := True;
  Result.RecCheck := True;
  Result.RecCheckAt := '03:30';
  Result.RecCheckGap := 5;
end;

function LoadGwConfig: TGwConfig;
var
  d: TJSONData;
  o, c: TJSONObject;
  a: TJSONArray;
  i: Integer;
  ch: TGwChannel;
  sl: TStringList;
begin
  Result := DefaultGw;
  if not FileExists(GwConfigFile) then
    Exit;
  sl := TStringList.Create;
  try
    sl.LoadFromFile(GwConfigFile);
    try
      d := GetJSON(sl.Text);
    except
      Exit;
    end;
  finally
    sl.Free;
  end;
  try
    if not (d is TJSONObject) then
      Exit;
    o := TJSONObject(d);
    Result.KeepDays := o.Get('keepDays', Result.KeepDays);
    Result.MaxUse := o.Get('maxUsePercent', Result.MaxUse);
    Result.OutDir := o.Get('dir', '');
    Result.Port := o.Get('port', Result.Port);
    Result.Bind := o.Get('bind', Result.Bind);
    Result.WebUser := o.Get('webUser', Result.WebUser);
    Result.WebHash := o.Get('webHash', '');
    Result.TgChat := o.Get('telegramChat', '');
    Result.TgToken := o.Get('telegramToken', '');
    Result.Cooldown := o.Get('alertCooldown', Result.Cooldown);
    Result.PreSec := EnsureRange(o.Get('preSeconds', 0), 0, 120);
    Result.MqttHost := o.Get('mqttHost', '');
    Result.MqttPort := EnsureRange(o.Get('mqttPort', Result.MqttPort), 1, 65535);
    Result.MqttUser := o.Get('mqttUser', '');
    Result.MqttPass := o.Get('mqttPass', '');
    Result.MqttTopic := o.Get('mqttTopic', Result.MqttTopic);
    if not MqttTopicOk(Result.MqttTopic) then
      Result.MqttTopic := 'tcamkit';   {noi18n}
    Result.MqttDiscovery := o.Get('mqttDiscovery', True);
    Result.RecCheck := o.Get('recCheck', True);
    Result.RecCheckAt := o.Get('recCheckAt', Result.RecCheckAt);
    if not RecCheckAtOk(Result.RecCheckAt) then
      Result.RecCheckAt := '03:30';
    Result.RecCheckGap := EnsureRange(o.Get('recCheckGapMin', Result.RecCheckGap), 1, 720);
    if o.Find('channels', a) then
      for i := 0 to a.Count - 1 do
        if a.Items[i] is TJSONObject then
        begin
          c := TJSONObject(a.Items[i]);
          ch := Default(TGwChannel);
          ch.CamId := c.Get('cam', '');
          ch.Ch := c.Get('ch', 1);
          if not ParseMode(c.Get('record', 'off'), ch.Mode) then
            ch.Mode := grOff;
          ch.Hours := c.Get('hours', '');
          ch.Motion := c.Get('motion', False);
          ch.Sensitivity := c.Get('sensitivity', 0.02);
          ch.Source := c.Get('source', '');
          if ch.CamId <> '' then
          begin
            SetLength(Result.Channels, Length(Result.Channels) + 1);
            Result.Channels[High(Result.Channels)] := ch;
          end;
        end;
  finally
    d.Free;
  end;
end;

procedure SaveGwConfig(const G: TGwConfig);
var
  o, c: TJSONObject;
  a: TJSONArray;
  i: Integer;
begin
  o := TJSONObject.Create;
  try
    o.Add('app', 'tCamKit Gateway');
    o.Add('keepDays', G.KeepDays);
    o.Add('maxUsePercent', G.MaxUse);
    o.Add('dir', G.OutDir);
    o.Add('port', G.Port);
    o.Add('bind', G.Bind);
    o.Add('webUser', G.WebUser);
    o.Add('webHash', G.WebHash);
    o.Add('telegramChat', G.TgChat);
    o.Add('telegramToken', G.TgToken);
    o.Add('alertCooldown', G.Cooldown);
    o.Add('preSeconds', G.PreSec);
    o.Add('mqttHost', G.MqttHost);
    o.Add('mqttPort', G.MqttPort);
    o.Add('mqttUser', G.MqttUser);
    o.Add('mqttPass', G.MqttPass);
    o.Add('mqttTopic', G.MqttTopic);
    o.Add('mqttDiscovery', G.MqttDiscovery);
    o.Add('recCheck', G.RecCheck);
    o.Add('recCheckAt', G.RecCheckAt);
    o.Add('recCheckGapMin', G.RecCheckGap);
    a := TJSONArray.Create;
    for i := 0 to High(G.Channels) do
    begin
      c := TJSONObject.Create;
      c.Add('cam', G.Channels[i].CamId);
      c.Add('ch', G.Channels[i].Ch);
      c.Add('record', ModeKey(G.Channels[i].Mode));
      c.Add('hours', G.Channels[i].Hours);
      c.Add('motion', G.Channels[i].Motion);
      c.Add('sensitivity', G.Channels[i].Sensitivity);
      if G.Channels[i].Source <> '' then
        c.Add('source', G.Channels[i].Source);
      a.Add(c);
    end;
    o.Add('channels', a);
    // có mã băm mật khẩu web + token Telegram (đã mã hóa): quyền 600, ghi tạm rồi đổi tên (mất điện không mất cấu hình)
    SaveTextFileSafe(GwConfigFile, o.FormatJSON, True);
  finally
    o.Free;
  end;
end;

{ ───────── lịch ───────── }

function ParseHM(const S: string; out M: Integer): Boolean;
var
  h, mi: Integer;
begin
  Result := (Length(S) = 5) and (S[3] = ':') and TryStrToInt(Copy(S, 1, 2), h) and TryStrToInt(Copy(S, 4, 2), mi) and
    (h >= 0) and (h <= 24) and (mi >= 0) and (mi < 60) and (h * 60 + mi <= 1440);
  M := 0;
  if Result then
    M := h * 60 + mi;
end;

{ một mục "1-5 08:00-18:00" → ngày (1..7) và phút trong ngày }
function ParseItem(const Item: string; out D0, D1, M0, M1: Integer): Boolean;
var
  days, times: string;
  p: Integer;
begin
  Result := False;
  p := Pos(' ', Trim(Item));
  if p = 0 then
    Exit;
  days := Copy(Trim(Item), 1, p - 1);
  times := Trim(Copy(Trim(Item), p + 1, MaxInt));
  p := Pos('-', days);
  if p > 0 then
  begin
    if not (TryStrToInt(Copy(days, 1, p - 1), D0) and TryStrToInt(Copy(days, p + 1, 9), D1)) then
      Exit;
  end
  else
  begin
    if not TryStrToInt(days, D0) then
      Exit;
    D1 := D0;
  end;
  if (D0 < 1) or (D1 > 7) or (D0 > D1) then
    Exit;
  p := Pos('-', times);
  Result := (p > 0) and ParseHM(Copy(times, 1, p - 1), M0) and ParseHM(Copy(times, p + 1, 9), M1) and (M0 < M1);
end;

function ValidSchedule(const Spec: string): Boolean;
var
  i, d0, d1, m0, m1: Integer;
  it: string;
begin
  Result := True;
  for i := 1 to WordCount(Spec, [';']) do
  begin
    it := Trim(ExtractWord(i, Spec, [';']));
    if (it <> '') and not ParseItem(it, d0, d1, m0, m1) then
      Exit(False);
  end;
end;

function InSchedule(const Spec: string; T: TDateTime): Boolean;
var
  i, d0, d1, m0, m1, dow, mins: Integer;
  it: string;
begin
  if Trim(Spec) = '' then
    Exit(True);
  Result := False;
  dow := DayOfTheWeek(T);   // 1 = thứ Hai … 7 = Chủ nhật (ISO)
  mins := HourOf(T) * 60 + MinuteOf(T);
  for i := 1 to WordCount(Spec, [';']) do
  begin
    it := Trim(ExtractWord(i, Spec, [';']));
    if (it <> '') and ParseItem(it, d0, d1, m0, m1) and (dow >= d0) and (dow <= d1) and (mins >= m0) and (mins < m1) then
      Exit(True);
  end;
end;

{ ───────── mật khẩu web ───────── }

function HashWebPass(const Pass: string): string;
var
  salt: string;
begin
  salt := RandomBytes(16);
  Result := 'pbkdf2-sha256$100000$' + BinToHexStr(salt) + '$' + BinToHexStr(Pbkdf2Sha256(Pass, salt, 100000, 32));
end;

function CheckWebPass(const Pass, Hash: string): Boolean;
var
  it: Integer;
  salt, want: string;
begin
  Result := False;
  if (WordCount(Hash, ['$']) <> 4) or (ExtractWord(1, Hash, ['$']) <> 'pbkdf2-sha256') then
    Exit;
  it := StrToIntDef(ExtractWord(2, Hash, ['$']), 0);
  if (it < 1000) or (it > 5000000) then
    Exit;
  salt := HexToBin(ExtractWord(3, Hash, ['$']));
  want := HexToBin(ExtractWord(4, Hash, ['$']));
  Result := (Length(want) = 32) and SameBytes(Pbkdf2Sha256(Pass, salt, it, 32), want);
end;

{ ───────── thư mục, xoá cũ ───────── }

function ChanRecDir(const Root: string; const C: TCamera; Ch: Integer): string;
begin
  if IsNvr(C) then
    Result := CamDir(Root, C.Name + ' - ' + ChanName(C, Ch))
  else
    Result := CamDir(Root, C.Name);
end;


{ ───────── Telegram ───────── }

function CurlExe: string;
begin
  {$IFDEF WINDOWS}
  Result := 'curl.exe';
  {$ELSE}
  Result := 'curl';
  {$ENDIF}
end;

function TelegramSend(const Token, Chat, Text, PhotoFile: string; out Err: string): Boolean;
var
  cfg, o: string;
  sl: TStringList;
  args: array of string;
  rc: Integer;
begin
  Err := '';
  Result := False;
  if (Token = '') or (Chat = '') then
  begin
    Err := _('Chưa cài đặt Telegram (token bot và mã cuộc trò chuyện).');
    Exit;
  end;
  // token nằm trong URL → đưa vào tệp cấu hình curl tạm (quyền 600), không nằm trong tham số dòng lệnh
  cfg := UniqueTempFile('tcc', '.curl');
  sl := TStringList.Create;
  try
    if PhotoFile <> '' then
      sl.Add('url = "https://api.telegram.org/bot' + Token + '/sendPhoto"')
    else
      sl.Add('url = "https://api.telegram.org/bot' + Token + '/sendMessage"');
    // quyền 600 ngay khi tạo; không tạo được (tên đã có – có thể do người khác tạo sẵn ở /tmp) thì KHÔNG cho curl đọc tệp đó
    if not WritePrivateFile(cfg, sl.Text) then
    begin
      Err := 'temp file';   {noi18n}
      Exit(False);
    end;
  finally
    sl.Free;
  end;
  try
    if PhotoFile <> '' then
      args := ['-sS', '--max-time', '30', '-K', cfg, '--form-string', 'chat_id=' + Chat, '--form-string', 'caption=' + Text,
        '-F', 'photo=@' + PhotoFile]
    else
      args := ['-sS', '--max-time', '30', '-K', cfg, '--form-string', 'chat_id=' + Chat, '--form-string', 'text=' + Text];
    rc := RunCapture(CurlExe, args, o, 40000);
    Result := (rc = 0) and (Pos('"ok":true', o) > 0);
    if not Result then
    begin
      Err := Trim(o);
      // không bao giờ đưa token ra nhật ký
      Err := StringReplace(Err, Token, '***', [rfReplaceAll]);
      if Err = '' then
        Err := 'curl ' + IntToStr(rc);
    end;
  finally
    SysUtils.DeleteFile(cfg);
  end;
end;

{ ───────── phát hiện chuyển động ───────── }

type
  TMotionWatch = class(TThread)
  private
    FUrls: TStrArr;
    FThresh: Double;
    FLock: TCriticalSection;
    FProc: TProcess;
    FCount: Integer;
    FLast: TDateTime;
    FStopFlag: Boolean;
    FErr: string;
  protected
    procedure Execute; override;
  public
    constructor Create(const AUrls: TStrArr; AThresh: Double);
    destructor Destroy; override;
    procedure Stop;
    function Events(out LastAt: TDateTime): Integer;
    { lỗi mới nhất (đã che mật khẩu) rồi xoá – Gateway ghi nhật ký một lần mỗi lỗi }
    function TakeErr: string;
  end;

constructor TMotionWatch.Create(const AUrls: TStrArr; AThresh: Double);
begin
  FUrls := Copy(AUrls);
  FThresh := EnsureRange(AThresh, 0.002, 0.5);
  FLock := TCriticalSection.Create;
  inherited Create(False);
end;

destructor TMotionWatch.Destroy;
begin
  Stop;
  WaitFor;
  FLock.Free;
  inherited Destroy;
end;

procedure TMotionWatch.Stop;
begin
  FStopFlag := True;
  FLock.Enter;
  try
    if (FProc <> nil) and FProc.Running then
      FProc.Terminate(0);
  finally
    FLock.Leave;
  end;
end;

function TMotionWatch.TakeErr: string;
begin
  FLock.Enter;
  try
    Result := FErr;
    FErr := '';
  finally
    FLock.Leave;
  end;
end;

function TMotionWatch.Events(out LastAt: TDateTime): Integer;
begin
  FLock.Enter;
  try
    Result := FCount;
    LastAt := FLast;
  finally
    FLock.Leave;
  end;
end;

procedure TMotionWatch.Execute;
var
  idx, n, p, wait, k: Integer;
  buf: array[0..4095] of Char;
  line, acc: string;
  sc: Double;
  p0: TProcess;
  t0: QWord;
begin
  idx := 0;
  wait := 2;
  while not FStopFlag do
  begin
    p0 := TProcess.Create(nil);
    p0.Executable := FFmpegExe;
    // luồng phụ, 2 hình / giây, thu nhỏ 320 – chỉ in khung có điểm "scene" vượt ngưỡng
    p0.Parameters.AddStrings(['-hide_banner', '-nostats', '-loglevel', 'info']);
    if StartsText('rtsp://', FUrls[idx]) then
      p0.Parameters.AddStrings(['-rtsp_transport', 'tcp']);
    p0.Parameters.AddStrings(['-i', FUrls[idx], '-an', '-vf',
      'fps=2,scale=320:-2,select=gt(scene\,' + FmtSecs(FThresh) + '),metadata=print', '-f', 'null', '-']);
    p0.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
    FLock.Enter;
    FProc := p0;
    FLock.Leave;
    t0 := GetTickCount64;
    try
      ExecuteGuarded(p0);   // không để ffmpeg mồ côi khi Gateway bị tắt ngang
      acc := '';
      while (not FStopFlag) and (p0.Running or (p0.Output.NumBytesAvailable > 0)) do
      begin
        n := p0.Output.NumBytesAvailable;
        if n = 0 then
        begin
          Sleep(100);
          Continue;
        end;
        n := p0.Output.Read(buf, Min(n, SizeOf(buf)));
        if n <= 0 then
          Continue;
        acc := acc + Copy(buf, 0, n);
        repeat
          p := Pos(#10, acc);
          if p = 0 then
            Break;
          line := Copy(acc, 1, p - 1);
          Delete(acc, 1, p);
          k := Pos('lavfi.scene_score=', line);
          if k > 0 then
          begin
            sc := StrToFloatDef(Trim(Copy(line, k + 18, 20)), 0, DotFmt);
            if sc >= FThresh then
            begin
              FLock.Enter;
              Inc(FCount);
              FLast := Now;
              FLock.Leave;
            end;
          end
          else if (Pos('Error', line) > 0) or (Pos('error', line) > 0) or HasStatus(line, '401') then
          begin
            FLock.Enter;
            FErr := FriendlyErr(line);   // che mật khẩu + câu dễ hiểu
            FLock.Leave;
          end;
        until False;
        if Length(acc) > 65536 then
          acc := '';
      end;
    except
      on E: Exception do
      begin
        FLock.Enter;
        FErr := ScrubSecrets(E.Message);
        FLock.Leave;
      end;
    end;
    FLock.Enter;
    try
      if p0.Running then
        p0.Terminate(0);
      FProc := nil;
    finally
      FLock.Leave;
    end;
    p0.Free;
    if FStopFlag then
      Break;
    // chạy ổn hơn 60 giây rồi mới rớt → lần chờ tính lại từ đầu (không giữ mức 60 giây mãi sau một lần mất mạng)
    if GetTickCount64 - t0 > 60000 then
      wait := 2;
    // đường hỏng → đường kế (LAN → DDNS → VPN), hết vòng thì chờ tăng dần
    idx := (idx + 1) mod Max(1, Length(FUrls));
    if idx = 0 then
    begin
      for k := 1 to wait * 10 do
        if FStopFlag then
          Break
        else
          Sleep(100);
      wait := Min(wait * 2, 60);
    end;
  end;
end;

{ ───────── Gateway ───────── }

type
  TGwChan = class
    Cfg: TGwChannel;
    Cam: TCamera;
    Dir, Title: string;
    Rec: TCamRecorder;
    RecErr: string;
    RecNext: TDateTime;     // lần thử ghi lại tiếp theo (sau lỗi)
    Watch: TMotionWatch;
    SeenEvents: Integer;
    LastMotion, LastAlert: TDateTime;
    Live: TCamStream;       // ảnh / MJPEG cho web – bật khi có người xem
    LiveUsed: QWord;
    MotionToday: Integer;
    CamEvents: Integer;     // số cảnh báo từ camera đã nhận (nguồn 'camera')
    CamLast: TDateTime;
    CamKind: TEvKind;
    WatchErr: string;       // lỗi theo dõi chuyển động đã ghi nhật ký (không lặp)
    Pre: TCamRecorder;      // ghi trước sự kiện: luôn ghi đoạn 10 giây vào <Dir>/.pre, giữ PreSec giây gần nhất
    PreUntil: TDateTime;    // đoạn bắt đầu trước mốc này thuộc bản ghi (đang ghi + đoạn cuối còn đang ghi dở khi hết ghi)
    Idx: Integer;           // số thứ tự kênh trên web (/ch/<Idx>, /hls/<Idx>/…)
    Slug: string;           // khoá kênh trong chủ đề MQTT
    MqttOn: Boolean;        // đã gửi motion = ON, chờ 30 giây yên để gửi OFF
    MqttLast: TDateTime;    // lần chuyển động gần nhất (MQTT)
    // xem HLS (ít dữ liệu cho điện thoại): ffmpeg chép luồng phụ → <DataDir>/hls/<Idx>; vòng chính bật / tắt, yêu cầu web chỉ đặt cờ
    Hls: TProcess;
    HlsWant: Boolean;       // có người xem (dưới FLock)
    HlsUsed: QWord;         // lần yêu cầu gần nhất (dưới FLock)
    HlsNext: QWord;         // thử chạy lại sau lỗi
    HlsUrl: Integer;        // đường đang dùng (LAN / VPN …) – lỗi thì đường kế
    HlsOut: string;         // đầu ra ffmpeg gần nhất (để báo lỗi – qua ScrubSecrets)
    destructor Destroy; override;
  end;

  TGwAlertOp = (gaAlert, gaMotionOn, gaMotionOff, gaRecCheck);   // gaRecCheck: Url = JSON cho MQTT, Title = tin Telegram ('' = không gửi)

  { việc cảnh báo (chụp ảnh, ghi sự kiện, Telegram) chạy nền theo hàng đợi – vòng chính không chờ mạng nên ghi hình bắt đầu ngay }
  TGwAlertJob = record
    Op: TGwAlertOp;
    Ch: TObject;
    Url, Snap, KindKey, KindName, Title: string;
    At: TDateTime;
  end;

  TGwAlertThread = class(TThread)
  private
    FOwner: TObject;
    FLock: TCriticalSection;
    FJobs: array of TGwAlertJob;
    // MQTT – kết nối thuộc riêng luồng này
    FMqtt: TMqttClient;
    FMqttId, FMqttErr: string;
    FMqttNext: QWord;
    FMqttWait: Integer;
    FMqttFirst: Boolean;
    function MqttOn: Boolean;
    function MqttEnsure: Boolean;
    function MqttPub(const Topic: string; const Payload: RawByteString; Retain: Boolean): Boolean;
    procedure MqttAnnounce;
    procedure MqttLogErr(const E: string);
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TObject);
    destructor Destroy; override;
    procedure Push(const J: TGwAlertJob);
  end;

  { kiểm tra sức khoẻ các thiết bị của Gateway ở nền (tcc_health – chỉ đọc) }
  TGwHealthThread = class(TThread)
  private
    FCams: TCameras;
  protected
    procedure Execute; override;
  public
    Res: TDevHealths;
    constructor Create(const Cams: TCameras);
  end;

  { tự kiểm tra bản ghi hôm trước ở nền: đọc thư mục, ffprobe vài tệp, ghi rec-check.json – không đụng khoá web }
  TGwRecCheckThread = class(TThread)
  private
    FIns: TRecCheckIns;
    FDay: TDateTime;
    FRoot: string;
    FCfg: TGwConfig;
  protected
    procedure Execute; override;
  public
    Cancel, Ok, Notify: Boolean;
    Res: TRecCheck;
    Json, Html, Err: string;
    constructor Create(const Ins: TRecCheckIns; Day: TDateTime; const Root: string; const G: TGwConfig);
  end;

  TGateway = class
  private
    FListeners: array of TEventListener;   // một luồng nghe cảnh báo cho mỗi thiết bị có kênh nguồn 'camera'
    FHealth: TGwHealthThread;
    FHealthLast: TStringList;              // camId = kết luận lần trước (chỉ báo khi khác)
    FHealthAt: TDateTime;
    FRecThread: TGwRecCheckThread;
    FRecNext: TDateTime;                   // lần tự kiểm tra bản ghi tiếp theo (0 = tắt)
    FRecHtml: string;                      // kết quả lần trước cho trang chủ web (dưới FLock)
    procedure HealthTick;
    procedure RecCheckTick;
    procedure StartCamListeners;
    procedure PumpCamEvents;
  private
    FCfg: TGwConfig;
    FRoot: string;
    FChans: array of TGwChan;
    FLock: TCriticalSection;   // FChans[i].Live, sự kiện
    FEvents: TStringList;      // dòng JSON, mới nhất cuối
    FServer: TFPHttpServer;
    FServerThread: TThread;
    FStarted: TDateTime;
    FToken: string;
    FMqttPass: string;         // mật khẩu broker đã giải mã (chỉ trong bộ nhớ)
    FAlerts: TGwAlertThread;
    FAuthOk, FAuthFail: TStringList;   // dấu tiêu đề Authorization đã đúng · địa chỉ = lần sai;tick (dưới FLock)
    FStopping: Boolean;        // đang tắt: luồng MJPEG thoát vòng lặp
    FBusy: Integer;            // số yêu cầu web đang xử lý (chờ về 0 trước khi giải phóng kênh)
    procedure TickPre(C: TGwChan; Recording: Boolean);
    function AuthOk(const Auth, U, Pw, Ip: string): Boolean;
    procedure Log(const S: string);
    procedure AddEvent(Ch: TGwChan; const Kind, Snap: string);
    procedure TickChan(C: TGwChan);
    procedure PushJob(const J: TGwAlertJob);
    procedure PushMqtt(C: TGwChan; Op: TGwAlertOp);
    function HlsDir(I: Integer): string;
    procedure TickHls(C: TGwChan);
    procedure StartHls(C: TGwChan);
    procedure StopHls(C: TGwChan);
    procedure ServeHls(const Rest: string; AResponse: TFPHTTPConnectionResponse);
    procedure HandleRequest(Sender: TObject; var ARequest: TFPHTTPConnectionRequest; var AResponse: TFPHTTPConnectionResponse);
    procedure HandleRequestInner(var ARequest: TFPHTTPConnectionRequest; var AResponse: TFPHTTPConnectionResponse);
    function LiveFrame(I: Integer; WaitMs: Integer): TBytes;
    procedure ServeFile(const Path: string; ARequest: TFPHTTPConnectionRequest; AResponse: TFPHTTPConnectionResponse);
    procedure ServeMjpeg(I: Integer; ARequest: TFPHTTPConnectionRequest);
    function PageHome: string;
    function PageChannel(I: Integer; const Day: string; AutoHls: Boolean): string;
    function StatusJson: string;
  public
    constructor Create(const Cfg: TGwConfig);
    destructor Destroy; override;
    procedure Run(var StopFlag: Boolean);
  end;

  { kết nối web của Gateway: FPC đọc HẾT thân yêu cầu (SetLength theo Content-Length) TRƯỚC khi tới bước kiểm tra mật khẩu, không có
    thời gian chờ → một yêu cầu "Content-Length: 1500000000" làm phình bộ nhớ (Raspberry Pi hết RAM), kết nối bỏ dở giữ luồng mãi mãi.
    Gateway chỉ có trang GET / HEAD → thân > 64 KB bị từ chối; đọc / ghi chờ tối đa 20 giây }
  TGwHttpConnection = class(TFPHTTPConnection)
  protected
    procedure ReadRequestContent(ARequest: TFPHTTPConnectionRequest); override;
    procedure SetupSocket; override;
  end;

  { TFPHttpServer 3.2.2 để Address ở phần protected }
  TGwHttpServer = class(TFPHttpServer)
  protected
    function CreateConnection(Data: TSocketStream): TFPHTTPConnection; override;
    procedure DoConnect(Sender: TObject; Data: TSocketStream); override;
  public
    property Address;
  end;

  TServerThread = class(TThread)
  private
    FServer: TFPHttpServer;
  protected
    procedure Execute; override;
  public
    Err: string;
    constructor Create(AServer: TFPHttpServer);
  end;

procedure WipeDir(const D: string);
var
  sr: TSearchRec;
begin
  if not DirectoryExists(D) then
    Exit;
  if FindFirst(IncludeTrailingPathDelimiter(D) + '*', faAnyFile, sr) = 0 then
  begin
    repeat
      if (sr.Name <> '.') and (sr.Name <> '..') and ((sr.Attr and faDirectory) = 0) then
        SysUtils.DeleteFile(IncludeTrailingPathDelimiter(D) + sr.Name);
    until FindNext(sr) <> 0;
    SysUtils.FindClose(sr);
  end;
  RemoveDir(D);
end;

function GwChanSlug(const CamId: string; Ch: Integer): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(CamId) do
    if CamId[i] in ['a'..'z', 'A'..'Z', '0'..'9', '_', '-'] then
      Result := Result + LowerCase(CamId[i]);
  if Result = '' then
    Result := 'cam';   {noi18n}
  Result := Result + '_' + IntToStr(Ch);
end;

destructor TGwChan.Destroy;
begin
  if Hls <> nil then
  begin
    if Hls.Running then
      Hls.Terminate(0);
    Hls.Free;
  end;
  if Pre <> nil then
    Pre.Free;
  if Rec <> nil then
    Rec.Free;
  if Watch <> nil then
    Watch.Free;
  if Live <> nil then
  begin
    Live.Stop;
    Live.Free;
  end;
  inherited Destroy;
end;

constructor TGwAlertThread.Create(AOwner: TObject);
begin
  FOwner := AOwner;
  FLock := TCriticalSection.Create;
  FMqtt := TMqttClient.Create;
  FMqttId := 'tcamkit-' + LowerCase(BinToHexStr(RandomBytes(6)));   {noi18n}
  FMqttWait := 5;
  FMqttFirst := True;
  inherited Create(False);
end;

destructor TGwAlertThread.Destroy;
begin
  Terminate;
  WaitFor;
  FMqtt.Free;
  FLock.Free;
  inherited Destroy;
end;

procedure TGwAlertThread.Push(const J: TGwAlertJob);
begin
  FLock.Enter;
  try
    // hàng đợi tối đa 50 việc (mạng hỏng lâu) – bỏ việc cũ nhất
    if Length(FJobs) >= 50 then
      Delete(FJobs, 0, 1);
    SetLength(FJobs, Length(FJobs) + 1);
    FJobs[High(FJobs)] := J;
  finally
    FLock.Leave;
  end;
end;

function TGwAlertThread.MqttOn: Boolean;
begin
  Result := TGateway(FOwner).FCfg.MqttHost <> '';
end;

procedure TGwAlertThread.MqttLogErr(const E: string);
var
  g: TGateway;
begin
  g := TGateway(FOwner);
  // mỗi lỗi ghi một lần (broker tắt lâu không làm đầy nhật ký); chữ lỗi không bao giờ chứa mật khẩu – vẫn che cho chắc
  if (E <> '') and (E <> FMqttErr) then
    g.Log(StringReplace(ScrubSecrets(E), IfThen(g.FMqttPass <> '', g.FMqttPass, #1), '***', [rfReplaceAll]));
  FMqttErr := E;
end;

function TGwAlertThread.MqttEnsure: Boolean;
var
  g: TGateway;
  t: string;
begin
  Result := False;
  if not MqttOn then
    Exit;
  if FMqtt.Connected then
    Exit(True);
  if GetTickCount64 < FMqttNext then
    Exit;
  g := TGateway(FOwner);
  t := g.FCfg.MqttTopic;
  // Last Will: broker tự đặt <chủ đề>/status = offline (giữ lại) khi Gateway mất kết nối đột ngột
  if FMqtt.Connect(g.FCfg.MqttHost, g.FCfg.MqttPort, FMqttId, g.FCfg.MqttUser, g.FMqttPass, t + '/status', 'offline', True, 60, 4000) then
  begin
    if FMqttFirst or (FMqttErr <> '') then
      g.Log(Format(_('MQTT: đã kết nối %s:%d (chủ đề %s)'), [g.FCfg.MqttHost, g.FCfg.MqttPort, t]));
    FMqttFirst := False;
    FMqttErr := '';
    FMqttWait := 5;
    MqttAnnounce;
    Result := FMqtt.Connected;
  end
  else
  begin
    MqttLogErr(FMqtt.Err);
    FMqttNext := GetTickCount64 + QWord(FMqttWait) * 1000;
    FMqttWait := Min(FMqttWait * 2, 300);
  end;
end;

{ sau mỗi lần kết nối: online (giữ lại) + cấu hình tự nhận Home Assistant cho mọi kênh + trạng thái chuyển động ban đầu }
procedure TGwAlertThread.MqttAnnounce;
var
  g: TGateway;
  i: Integer;
  c: TGwChan;
  t, dev, avail: string;
begin
  g := TGateway(FOwner);
  t := g.FCfg.MqttTopic;
  if not FMqtt.Publish(t + '/status', 'online', True) then
    Exit;
  avail := '"availability_topic":"' + StringToJSONString(t + '/status') + '","payload_available":"online","payload_not_available":"offline"';   {noi18n}
  dev := '"device":{"name":"tCamKit Gateway","identifiers":["tcamkit_gw_' + StringToJSONString(GwChanSlug(t, 0)) +   {noi18n}
    '"],"manufacturer":"tinsoftware","model":"tCam Gateway","sw_version":"' + StringToJSONString(AppVersion) + '"}';   {noi18n}
  for i := 0 to High(g.FChans) do
  begin
    c := g.FChans[i];
    if g.FCfg.MqttDiscovery then
    begin
      FMqtt.Publish('homeassistant/binary_sensor/tcamkit_' + c.Slug + '/config',
        '{"name":"' + StringToJSONString(c.Title) + '","unique_id":"tcamkit_' + c.Slug + '_motion","device_class":"motion",' +   {noi18n}
        '"state_topic":"' + StringToJSONString(t + '/' + c.Slug + '/motion') + '","payload_on":"ON","payload_off":"OFF",' +   {noi18n}
        avail + ',' + dev + '}', True);
      FMqtt.Publish('homeassistant/image/tcamkit_' + c.Slug + '/config',
        '{"name":"' + StringToJSONString(c.Title) + '","unique_id":"tcamkit_' + c.Slug + '_snapshot",' +   {noi18n}
        '"image_topic":"' + StringToJSONString(t + '/' + c.Slug + '/snapshot') + '","content_type":"image/jpeg",' +   {noi18n}
        avail + ',' + dev + '}', True);
    end;
    FMqtt.Publish(t + '/' + c.Slug + '/motion', IfThen(c.MqttOn, 'ON', 'OFF'), True);
  end;
  // cảm biến "Kiểm tra bản ghi": trạng thái = số vấn đề của lần tự kiểm tra gần nhất (<chủ đề>/rec_check, giữ lại)
  if g.FCfg.MqttDiscovery and g.FCfg.RecCheck then
    FMqtt.Publish('homeassistant/sensor/tcamkit_rec_check/config',   {noi18n}
      '{"name":"' + StringToJSONString(_('Kiểm tra bản ghi')) + '","unique_id":"tcamkit_rec_check",' +   {noi18n}
      '"state_topic":"' + StringToJSONString(t + '/rec_check') + '","value_template":"{{ value_json.problems }}",' +   {noi18n}
      '"json_attributes_topic":"' + StringToJSONString(t + '/rec_check') + '","icon":"mdi:filmstrip-box",' +   {noi18n}
      avail + ',' + dev + '}', True);
end;

function TGwAlertThread.MqttPub(const Topic: string; const Payload: RawByteString; Retain: Boolean): Boolean;
begin
  Result := False;
  if not MqttEnsure then
    Exit;
  Result := FMqtt.Publish(Topic, Payload, Retain);
  if not Result then
  begin
    // kết nối cũ đã chết (broker khởi động lại…) → nối lại ngay một lần rồi gửi lại
    MqttLogErr(FMqtt.Err);
    FMqttNext := 0;
    if MqttEnsure then
      Result := FMqtt.Publish(Topic, Payload, Retain);
  end;
end;

function ReadFileBytes(const FN: string): RawByteString;
var
  fs: TFileStream;
begin
  Result := '';
  if (FN = '') or not FileExists(FN) then
    Exit;
  try
    fs := TFileStream.Create(FN, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Result, fs.Size);
      if Length(Result) > 0 then
        fs.ReadBuffer(Result[1], Length(Result));
    finally
      fs.Free;
    end;
  except
    Result := '';
  end;
end;

procedure TGwAlertThread.Execute;
var
  j: TGwAlertJob;
  have: Boolean;
  g: TGateway;
  err, msg, base: string;
  c: TGwChan;
begin
  g := TGateway(FOwner);
  while not Terminated do
  begin
    have := False;
    FLock.Enter;
    try
      if Length(FJobs) > 0 then
      begin
        j := FJobs[0];
        Delete(FJobs, 0, 1);
        have := True;
      end;
    finally
      FLock.Leave;
    end;
    if not have then
    begin
      // giữ kết nối MQTT (PINGREQ khi im lặng quá 30 giây), nối lại khi rớt
      if MqttOn then
        try
          if MqttEnsure and not FMqtt.KeepAlive then
            MqttLogErr(FMqtt.Err);
        except
          on E: Exception do
            MqttLogErr('MQTT: ' + ScrubSecrets(E.Message));   {noi18n}
        end;
      Sleep(200);
      Continue;
    end;
    if j.Op = gaRecCheck then
    begin
      // tự kiểm tra bản ghi: trạng thái MQTT (giữ lại – cảm biến Home Assistant) + MỘT tin Telegram
      try
        if MqttOn and (j.Url <> '') then
          MqttPub(g.FCfg.MqttTopic + '/rec_check', j.Url, True);
        if (j.Title <> '') and (g.FToken <> '') and (g.FCfg.TgChat <> '') and not Terminated then
          if not TelegramSend(g.FToken, g.FCfg.TgChat, j.Title, '', err) then
            g.Log('Telegram: ' + err);
      except
        on E: Exception do
          g.Log('rec-check: ' + ScrubSecrets(E.Message));   {noi18n}
      end;
      Continue;
    end;
    c := TGwChan(j.Ch);
    base := g.FCfg.MqttTopic + '/' + c.Slug;
    try
      case j.Op of
        gaMotionOn:
          MqttPub(base + '/motion', 'ON', True);
        gaMotionOff:
          MqttPub(base + '/motion', 'OFF', True);
      else
        begin
          if (j.Url = '') or not Snapshot(j.Url, j.Snap, err) then
            j.Snap := '';
          g.AddEvent(c, j.KindKey, j.Snap);
          g.Log(Format(_('%s: %s'), [j.KindName, j.Title]));
          if MqttOn and not Terminated then
          begin
            MqttPub(base + '/event', Format('{"time":"%s","kind":"%s","channel":"%s"}',   {noi18n}
              [FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', j.At), StringToJSONString(j.KindKey), StringToJSONString(j.Title)]), False);
            if j.Snap <> '' then
              MqttPub(base + '/snapshot', ReadFileBytes(j.Snap), True);
          end;
          if (g.FToken <> '') and (g.FCfg.TgChat <> '') and not Terminated then
          begin
            msg := Format(_('%s: %s – %s'), [j.KindName, j.Title, FormatDateTime('hh:nn:ss dd/mm', j.At)]);
            if not TelegramSend(g.FToken, g.FCfg.TgChat, msg, j.Snap, err) then
              g.Log('Telegram: ' + err);
          end;
        end;
      end;
    except
      on E: Exception do
        g.Log(j.Title + ': ' + ScrubSecrets(E.Message));
    end;
  end;
  // tắt tử tế: offline (giữ lại) rồi DISCONNECT (broker không phát Last Will)
  if FMqtt.Connected then
  begin
    FMqtt.Publish(g.FCfg.MqttTopic + '/status', 'offline', True);
    FMqtt.Disconnect;
  end;
end;

const
  GW_MAX_BODY = 64 * 1024;
  GW_MAX_CONN = 64;          // kể cả người xem MJPEG / HLS đang mở
  GW_IO_TIMEOUT = 20000;

procedure TGwHttpConnection.ReadRequestContent(ARequest: TFPHTTPConnectionRequest);
begin
  if ARequest.ContentLength > GW_MAX_BODY then
    raise EHTTPServer.CreateHelp('Request body too large', 413);   {noi18n}
  inherited ReadRequestContent(ARequest);
end;

procedure TGwHttpConnection.SetupSocket;
begin
  inherited SetupSocket;
  Socket.IOTimeout := GW_IO_TIMEOUT;
end;

function TGwHttpServer.CreateConnection(Data: TSocketStream): TFPHTTPConnection;
begin
  Result := TGwHttpConnection.Create(Self, Data);
end;

procedure TGwHttpServer.DoConnect(Sender: TObject; Data: TSocketStream);
begin
  if ConnectionCount >= GW_MAX_CONN then
  begin
    Data.Free;   // quá nhiều kết nối (dò / tấn công) – đóng ngay, không tạo luồng
    Exit;
  end;
  inherited DoConnect(Sender, Data);
end;

constructor TServerThread.Create(AServer: TFPHttpServer);
begin
  FServer := AServer;
  inherited Create(False);
end;

procedure TServerThread.Execute;
begin
  try
    FServer.Active := True;   // chặn tới khi Active := False
  except
    on E: Exception do
      Err := E.Message;
  end;
end;

function HtmlEsc(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function UrlEnc(const S: string): string;
const
  OK = ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~'];
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    if S[i] in OK then
      Result := Result + S[i]
    else
      Result := Result + '%' + IntToHex(Ord(S[i]), 2);
end;

{ ───────── tự kiểm tra bản ghi mỗi đêm ───────── }

const
  RC_MAX_PROBE = 200;        // ffprobe tối đa mỗi lần kiểm tra (nhẹ máy Raspberry Pi)
  RC_MAX_LIST = 20;          // vấn đề liệt kê tối đa mỗi kênh
  RC_SMALL = 32 * 1024;      // đoạn > 1 phút mà nhỏ hơn mức này = hỏng

function RecCheckFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'rec-check.json';
end;

function RecCheckAtOk(const S: string): Boolean;
var
  m: Integer;
begin
  Result := ParseHM(S, m) and (m < 1440);
end;

function RecCheckInputs(const G: TGwConfig; const Cams: TCameras; const Root: string): TRecCheckIns;
var
  i, k: Integer;
  it: TRecCheckIn;
begin
  Result := nil;
  for i := 0 to High(G.Channels) do
  begin
    if G.Channels[i].Mode = grOff then
      Continue;
    k := CamIndexOf(Cams, G.Channels[i].CamId);
    if k < 0 then
      Continue;
    it := Default(TRecCheckIn);
    it.Cfg := G.Channels[i];
    it.Dir := ChanRecDir(Root, Cams[k], G.Channels[i].Ch);
    if IsNvr(Cams[k]) then
      it.Title := Cams[k].Name + ' - ' + ChanName(Cams[k], G.Channels[i].Ch)
    else
      it.Title := Cams[k].Name;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := it;
  end;
end;

procedure RcAdd(var C: TRecChanRes; const F: TRecFinding);
begin
  Inc(C.Problems);
  if Length(C.Findings) >= RC_MAX_LIST then
  begin
    Inc(C.More);
    Exit;
  end;
  SetLength(C.Findings, Length(C.Findings) + 1);
  C.Findings[High(C.Findings)] := F;
end;

{ số sự kiện chuyển động của từng kênh trong ngày (gateway-events.jsonl – mỗi dòng một JSON có "t" và "channel") }
procedure RcCountEvents(const Ins: TRecCheckIns; const DayStr: string; var Counts: array of Integer);
var
  f: TextFile;
  ln, fn: string;
  i: Integer;
  keys: array of string;
begin
  fn := IncludeTrailingPathDelimiter(DataDir) + 'gateway-events.jsonl';
  if not FileExists(fn) then
    Exit;
  SetLength(keys, Length(Ins));
  for i := 0 to High(Ins) do
    keys[i] := '"channel":"' + StringToJSONString(Ins[i].Title) + '"';
  AssignFile(f, fn);
  try
    Reset(f);
    try
      while not EOF(f) do
      begin
        ReadLn(f, ln);
        if Pos('"t":"' + DayStr, ln) = 0 then
          Continue;
        for i := 0 to High(Ins) do
          if (i <= High(Counts)) and (Pos(keys[i], ln) > 0) then
            Inc(Counts[i]);
      end;
    finally
      CloseFile(f);
    end;
  except
    // tệp đang được ghi / hỏng: bỏ qua phần đếm
  end;
end;

{ ffprobe đọc được tệp không; Dur = thời lượng (giây) }
function RcProbe(const Path: string; out Dur: Double): Boolean;
var
  o, ln: string;
begin
  Dur := 0;
  Result := False;
  if RunCapture(FFprobeExe, ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', Path], o, 15000) <> 0 then   {noi18n}
    Exit;
  ln := Trim(o);
  if Pos(#10, ln) > 0 then
    ln := Trim(Copy(ln, RPos(#10, ln) + 1, MaxInt));
  Result := TryStrToFloat(ln, Dur, DotFmt) and (Dur > 0);
end;

function RecCheckRun(const Ins: TRecCheckIns; Day: TDateTime; const Root: string; const G: TGwConfig; Light: Boolean;
  Cancel: PBoolean): TRecCheck;
var
  i, k, m, m0, m1, runStart, budget, nAll: Integer;
  all, vids: TSegs;
  d0, d1, firstEver, oldest, a, b: TDateTime;
  expected, covered: array[0..1439] of Boolean;
  cr: TRecChanRes;
  f: TRecFinding;
  counts: array of Integer;
  dur, med, bps: Double;
  rates: array of Double;
  isFirst, isLast, sus: Boolean;
  fre, total: Int64;
  dayStr: string;
  limitMin: Integer;

  function Stopped: Boolean;
  begin
    Result := (Cancel <> nil) and Cancel^;
  end;

begin
  Result := Default(TRecCheck);
  Result.Day := DateOf(Day);
  Result.At := Now;
  Result.KeepDays := G.KeepDays;
  Result.DaysKept := -1;
  Result.DiskUse := -1;
  Result.ProbeSkipped := FFprobeExe = '';
  d0 := Result.Day;
  d1 := d0 + 1;
  dayStr := FormatDateTime('yyyy-mm-dd', d0);
  budget := RC_MAX_PROBE;
  oldest := 0;
  SetLength(counts, Length(Ins));
  for i := 0 to High(counts) do
    counts[i] := 0;
  RcCountEvents(Ins, dayStr, counts);
  // hôm nay (kiểm tra tay): chỉ tính tới 2 phút trước
  limitMin := 1440;
  if d0 = Date then
    limitMin := Max(0, Trunc((Now - d0) * MinsPerDay) - 2)
  else if d0 > Date then
    limitMin := 0;
  for i := 0 to High(Ins) do
  begin
    if Stopped then
      Break;
    cr := Default(TRecChanRes);
    cr.Title := Ins[i].Title;
    cr.Mode := ModeKey(Ins[i].Cfg.Mode);
    cr.Events := counts[i];
    all := ListSegs(Ins[i].Dir, 0);
    // video của ngày (đoạn giao với ngày) + đoạn cũ nhất còn giữ (không tính đoạn đã khoá)
    vids := nil;
    nAll := 0;
    firstEver := 0;
    for k := 0 to High(all) do
    begin
      if all[k].IsImage then
        Continue;
      if (firstEver = 0) or (all[k].T0 < firstEver) then
        firstEver := all[k].T0;
      if ((oldest = 0) or (all[k].T0 < oldest)) and not SegLocked(all[k].Path) then
        oldest := all[k].T0;
      if (all[k].T1 >= d0) and (all[k].T0 < d1) then
      begin
        if nAll >= Length(vids) then
          SetLength(vids, Max(64, nAll * 2));
        vids[nAll] := all[k];
        Inc(nAll);
      end;
    end;
    SetLength(vids, nAll);
    // kênh mới: đoạn đầu tiên sau ngày kiểm tra → chưa có gì để kiểm tra
    if (firstEver >= d1) then
    begin
      cr.IsNew := True;
      SetLength(Result.Chans, Length(Result.Chans) + 1);
      Result.Chans[High(Result.Chans)] := cr;
      Continue;
    end;
    // phút phải ghi
    for m := 0 to 1439 do
    begin
      covered[m] := False;
      case Ins[i].Cfg.Mode of
        grAlways: expected[m] := True;
        grSchedule: expected[m] := InSchedule(Ins[i].Cfg.Hours, d0 + (m + 0.5) / MinsPerDay);
      else
        expected[m] := False;   // motion: không kiểm tra mất đoạn
      end;
      if m >= limitMin then
        expected[m] := False;
      // bắt đầu ghi giữa ngày (kênh mới thêm hôm đó): trước đoạn đầu tiên không tính
      if (firstEver > d0) and (d0 + (m + 1) / MinsPerDay <= firstEver) then
        expected[m] := False;
    end;
    for k := 0 to High(vids) do
    begin
      a := Max(vids[k].T0, d0);
      b := Min(vids[k].T1, d1);
      if b <= a then
        Continue;
      m0 := EnsureRange(Trunc((a - d0) * MinsPerDay + 1e-6), 0, 1439);   // sai số dấu phẩy động: 10:00 không thành 09:59
      m1 := EnsureRange(Ceil((b - d0) * MinsPerDay - 1e-6) - 1, 0, 1439);
      for m := m0 to m1 do
        covered[m] := True;
      if vids[k].T0 >= d0 then
        Inc(cr.Segs);
    end;
    for m := 0 to 1439 do
      if expected[m] then
      begin
        Inc(cr.Expected);
        if covered[m] then
          Inc(cr.Recorded);
      end;
    // 2. không ghi cả ngày · 1. mất đoạn
    if (Length(vids) = 0) and ((cr.Expected > 0) or ((Ins[i].Cfg.Mode = grMotion) and (cr.Events > 0))) then
    begin
      f := Default(TRecFinding);
      f.Kind := 'none';   {noi18n}
      if Ins[i].Cfg.Mode = grMotion then
        f.Text := Format(_('Không có bản ghi nào cả ngày dù có %d sự kiện chuyển động'), [cr.Events])
      else
        f.Text := _('Không có bản ghi nào cả ngày dù kênh đặt ghi');
      RcAdd(cr, f);
    end
    else if cr.Expected > 0 then
    begin
      runStart := -1;
      for m := 0 to 1440 do
        if (m < 1440) and expected[m] and not covered[m] then
        begin
          if runStart < 0 then
            runStart := m;
        end
        else if runStart >= 0 then
        begin
          if m - runStart > G.RecCheckGap then
          begin
            f := Default(TRecFinding);
            f.Kind := 'gap';   {noi18n}
            f.T0 := d0 + runStart / MinsPerDay;
            f.T1 := d0 + m / MinsPerDay;
            f.Text := Format(_('Mất đoạn %s – %s (%d phút)'), [FormatDateTime('hh:nn', f.T0),
              IfThen(m >= 1440, '24:00', FormatDateTime('hh:nn', f.T1)), m - runStart]);
            RcAdd(cr, f);
          end;
          runStart := -1;
        end;
    end;
    // 3. tệp hỏng: 0 byte / quá nhỏ (không tốn ffprobe); ffprobe đoạn đầu + cuối mỗi quãng ghi liền và đoạn nhỏ bất thường
    rates := nil;
    for k := 0 to High(vids) do
    begin
      dur := (vids[k].T1 - vids[k].T0) * SecsPerDay;
      if (dur > 60) and (vids[k].Size > 0) then
      begin
        SetLength(rates, Length(rates) + 1);
        rates[High(rates)] := vids[k].Size / dur;
      end;
    end;
    med := 0;
    if Length(rates) >= 3 then
    begin
      // trung vị (sắp xếp chèn – vài trăm đoạn mỗi ngày)
      for k := 1 to High(rates) do
      begin
        bps := rates[k];
        m := k - 1;
        while (m >= 0) and (rates[m] > bps) do
        begin
          rates[m + 1] := rates[m];
          Dec(m);
        end;
        rates[m + 1] := bps;
      end;
      med := rates[Length(rates) div 2];
    end;
    for k := 0 to High(vids) do
    begin
      if Stopped then
        Break;
      if vids[k].T0 < d0 then
        Continue;   // đoạn bắt đầu hôm trước – đã thuộc lần kiểm tra trước
      if (Now - vids[k].T1) * MinsPerDay < 2 then
        Continue;   // đang ghi
      dur := (vids[k].T1 - vids[k].T0) * SecsPerDay;
      f := Default(TRecFinding);
      f.Kind := 'damaged';   {noi18n}
      f.FileName := ExtractFileName(vids[k].Path);
      if vids[k].Size = 0 then
      begin
        f.Reason := 'size0';   {noi18n}
        f.Text := Format(_('Tệp hỏng: %s (0 byte)'), [f.FileName]);
        RcAdd(cr, f);
        Continue;
      end;
      if (dur > 60) and (vids[k].Size < RC_SMALL) then
      begin
        f.Reason := 'small';   {noi18n}
        f.Text := Format(_('Tệp hỏng: %s (quá nhỏ – %s cho %d phút)'), [f.FileName, HumanBytes(vids[k].Size), Round(dur / 60)]);
        RcAdd(cr, f);
        Continue;
      end;
      isFirst := (k = 0) or (vids[k].T0 - vids[k - 1].T1 > 2 / MinsPerDay);
      isLast := (k = High(vids)) or (vids[k + 1].T0 - vids[k].T1 > 2 / MinsPerDay);
      sus := (med > 0) and (dur > 60) and (vids[k].Size / dur < med * 0.2);
      if not (isFirst or isLast or sus) or Result.ProbeSkipped or (budget <= 0) then
        Continue;
      Dec(budget);
      Inc(Result.Probed);
      if not RcProbe(vids[k].Path, bps) then
      begin
        f.Reason := 'probe';   {noi18n}
        f.Text := Format(_('Tệp hỏng: %s (không đọc được)'), [f.FileName]);
        RcAdd(cr, f);
      end
      else if (dur > 120) and (bps < dur * 0.4) then
      begin
        f.Reason := 'short';   {noi18n}
        f.Text := Format(_('Tệp hỏng: %s (chỉ phát được %d / %d giây)'), [f.FileName, Round(bps), Round(dur)]);
        RcAdd(cr, f);
      end;
      if Light then
        Sleep(250);   // rải ffprobe – không chiếm CPU / ổ của việc ghi hình
    end;
    Inc(Result.Problems, cr.Problems);
    SetLength(Result.Chans, Length(Result.Chans) + 1);
    Result.Chans[High(Result.Chans)] := cr;
  end;
  // 4. số ngày lưu thực tế so với cài đặt
  Result.Oldest := oldest;
  if oldest > 0 then
    Result.DaysKept := Trunc(Date - DateOf(oldest));
  fre := DiskFreeOf(Root, total);
  if (total > 0) and (fre >= 0) then
    Result.DiskUse := Integer((total - fre) * 100 div total);
  if (oldest > 0) and (G.KeepDays > 0) then
  begin
    f := Default(TRecFinding);
    f.Kind := 'retention';   {noi18n}
    if (G.MaxUse > 0) and (Result.DiskUse >= G.MaxUse - 2) and (Result.DaysKept < G.KeepDays - 1) then
    begin
      f.Reason := 'disk';   {noi18n}
      f.Text := Format(_('Ổ đầy trước khi đủ %d ngày: chỉ còn bản ghi %d ngày (từ %s, ổ dùng %d%%)'),
        [G.KeepDays, Result.DaysKept, FormatDateTime('yyyy-mm-dd', oldest), Result.DiskUse]);
    end
    else if Result.DaysKept > G.KeepDays + 2 then
    begin
      f.Reason := 'cleanup';   {noi18n}
      f.Text := Format(_('Bản ghi cũ hơn %d ngày chưa được xoá (cũ nhất %s)'), [G.KeepDays, FormatDateTime('yyyy-mm-dd', oldest)]);
    end;
    if f.Text <> '' then
    begin
      SetLength(Result.Retention, Length(Result.Retention) + 1);
      Result.Retention[High(Result.Retention)] := f;
      Inc(Result.Problems);
    end;
  end;
end;

function RcIso(T: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', T);
end;

function RcFindingJson(const F: TRecFinding): TJSONObject;
begin
  Result := TJSONObject.Create;
  Result.Add('kind', F.Kind);
  if F.Kind = 'gap' then   {noi18n}
  begin
    Result.Add('from', RcIso(F.T0));
    Result.Add('to', RcIso(F.T1));
    Result.Add('minutes', Round((F.T1 - F.T0) * MinsPerDay));
  end;
  if F.FileName <> '' then
    Result.Add('file', F.FileName);
  if F.Reason <> '' then
    Result.Add('reason', F.Reason);
  Result.Add('text', F.Text);
end;

{ danh sách "kênh: vấn đề" (cho Telegram, web, MQTT) }
function RcLines(const R: TRecCheck; MaxN: Integer): TStrArr;

  procedure Put(const S: string);
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := S;
  end;

var
  i, k, n: Integer;
begin
  Result := nil;
  n := 0;
  for i := 0 to High(R.Retention) do
    Put(R.Retention[i].Text);
  for i := 0 to High(R.Chans) do
  begin
    for k := 0 to High(R.Chans[i].Findings) do
    begin
      if Length(Result) >= MaxN then
      begin
        Inc(n);
        Continue;
      end;
      Put(R.Chans[i].Title + ': ' + R.Chans[i].Findings[k].Text);
    end;
    Inc(n, R.Chans[i].More);
  end;
  if n > 0 then
    Put(Format(_('… và %d vấn đề khác'), [n]));
end;

function RecCheckSig(const R: TRecCheck): string;
var
  i, k: Integer;
begin
  if R.Problems = 0 then
    Exit('ok');   {noi18n}
  Result := '';
  for i := 0 to High(R.Retention) do
    Result := Result + 'retention:' + R.Retention[i].Reason + ';';   {noi18n}
  for i := 0 to High(R.Chans) do
    if R.Chans[i].Problems > 0 then
    begin
      Result := Result + R.Chans[i].Title + ':' + IntToStr(R.Chans[i].Problems);
      for k := 0 to High(R.Chans[i].Findings) do
        Result := Result + ',' + R.Chans[i].Findings[k].Kind;
      Result := Result + ';';
    end;
end;

function RecCheckJson(const R: TRecCheck): string;
var
  o, c, rt: TJSONObject;
  a, fa, ls: TJSONArray;
  i, k: Integer;
  lines: TStrArr;
begin
  o := TJSONObject.Create;
  try
    o.Add('app', 'tCamKit Gateway');
    o.Add('date', FormatDateTime('yyyy-mm-dd', R.Day));
    o.Add('checkedAt', RcIso(R.At));
    o.Add('ok', R.Problems = 0);
    o.Add('problems', R.Problems);
    o.Add('probed', R.Probed);
    if R.ProbeSkipped then
      o.Add('probeSkipped', True);
    o.Add('sig', RecCheckSig(R));
    rt := TJSONObject.Create;
    rt.Add('keepDays', R.KeepDays);
    if R.Oldest > 0 then
      rt.Add('oldestDay', FormatDateTime('yyyy-mm-dd', R.Oldest));
    rt.Add('daysKept', R.DaysKept);
    rt.Add('diskUsePercent', R.DiskUse);
    fa := TJSONArray.Create;
    for i := 0 to High(R.Retention) do
      fa.Add(RcFindingJson(R.Retention[i]));
    rt.Add('findings', fa);
    o.Add('retention', rt);
    a := TJSONArray.Create;
    for i := 0 to High(R.Chans) do
    begin
      c := TJSONObject.Create;
      c.Add('channel', R.Chans[i].Title);
      c.Add('mode', R.Chans[i].Mode);
      if R.Chans[i].IsNew then
        c.Add('new', True);
      c.Add('segments', R.Chans[i].Segs);
      c.Add('expectedMinutes', R.Chans[i].Expected);
      c.Add('recordedMinutes', R.Chans[i].Recorded);
      if R.Chans[i].Mode = 'motion' then   {noi18n}
        c.Add('motionEvents', R.Chans[i].Events);
      c.Add('problems', R.Chans[i].Problems);
      fa := TJSONArray.Create;
      for k := 0 to High(R.Chans[i].Findings) do
        fa.Add(RcFindingJson(R.Chans[i].Findings[k]));
      c.Add('findings', fa);
      if R.Chans[i].More > 0 then
        c.Add('more', R.Chans[i].More);
      a.Add(c);
    end;
    o.Add('channels', a);
    ls := TJSONArray.Create;
    lines := RcLines(R, 50);
    for i := 0 to High(lines) do
      ls.Add(lines[i]);
    o.Add('list', ls);
    Result := o.FormatJSON;
  finally
    o.Free;
  end;
end;

function RcStatusText(Problems: Integer): string;
begin
  if Problems = 0 then
    Result := _('ổn')
  else
    Result := Format(_('%d vấn đề'), [Problems]);
end;

function RecCheckText(const R: TRecCheck): string;
var
  i, k: Integer;
  st: string;
begin
  Result := Format(_('Kiểm tra bản ghi ngày %s: %s'), [FormatDateTime('yyyy-mm-dd', R.Day), RcStatusText(R.Problems)]) + LineEnding;
  for i := 0 to High(R.Chans) do
  begin
    if R.Chans[i].IsNew then
      st := _('kênh mới – chưa ghi ngày này')
    else if R.Chans[i].Expected > 0 then
      st := Format(_('%d đoạn, có hình %d / %d phút'), [R.Chans[i].Segs, R.Chans[i].Recorded, R.Chans[i].Expected])
    else
      st := Format(_('%d đoạn'), [R.Chans[i].Segs]);
    Result := Result + R.Chans[i].Title + ' (' + R.Chans[i].Mode + '): ' + st + ' – ' + RcStatusText(R.Chans[i].Problems) + LineEnding;
    for k := 0 to High(R.Chans[i].Findings) do
      Result := Result + '  • ' + R.Chans[i].Findings[k].Text + LineEnding;
    if R.Chans[i].More > 0 then
      Result := Result + '  • ' + Format(_('… và %d vấn đề khác'), [R.Chans[i].More]) + LineEnding;
  end;
  if R.Oldest > 0 then
    Result := Result + Format(_('Lưu trữ: cũ nhất %s (%d ngày, cài đặt %d ngày) · ổ dùng %d%%'),
      [FormatDateTime('yyyy-mm-dd', R.Oldest), R.DaysKept, R.KeepDays, R.DiskUse]) + LineEnding;
  for i := 0 to High(R.Retention) do
    Result := Result + '  • ' + R.Retention[i].Text + LineEnding;
  if R.ProbeSkipped then
    Result := Result + _('Chưa có ffprobe – chỉ kiểm tra cỡ tệp.') + LineEnding
  else
    Result := Result + Format(_('Đã đọc thử %d tệp bằng ffprobe.'), [R.Probed]) + LineEnding;
  Result := TrimRight(Result);
end;

{ kết quả lần trước (rec-check.json) → đoạn HTML cho trang chủ web (mọi chữ qua HtmlEsc) }
function RecCheckHtmlFrom(const JsonText: string): string;
var
  d: TJSONData;
  o: TJSONObject;
  a: TJSONArray;
  i, n: Integer;
  dt: string;
begin
  Result := '';
  if JsonText = '' then
    Exit;
  try
    d := GetJSON(JsonText);
  except
    Exit;
  end;
  try
    if not (d is TJSONObject) then
      Exit;
    o := TJSONObject(d);
    dt := o.Get('date', '');
    n := o.Get('problems', 0);
    Result := '<h3>' + HtmlEsc(_('Tự kiểm tra bản ghi')) + '</h3><p class="m">' + HtmlEsc(dt) + ' · ';
    if n = 0 then
      Result := Result + '<span class="n">' + HtmlEsc(_('Ổn – không mất đoạn, không tệp hỏng')) + '</span></p>'
    else
    begin
      Result := Result + '<span class="r">' + HtmlEsc(Format(_('%d vấn đề'), [n])) + '</span></p><ul class="m">';
      if o.Find('list', a) then
        for i := 0 to Min(a.Count, 30) - 1 do
          Result := Result + '<li>' + HtmlEsc(a.Items[i].AsString) + '</li>';
      Result := Result + '</ul>';
    end;
  finally
    d.Free;
  end;
end;

{ đọc "sig" của lần kiểm tra trước }
function RcPrevSig(const JsonText: string): string;
var
  d: TJSONData;
begin
  Result := '';
  if JsonText = '' then
    Exit;
  try
    d := GetJSON(JsonText);
  except
    Exit;
  end;
  try
    if d is TJSONObject then
      Result := TJSONObject(d).Get('sig', '');
  finally
    d.Free;
  end;
end;

constructor TGwRecCheckThread.Create(const Ins: TRecCheckIns; Day: TDateTime; const Root: string; const G: TGwConfig);
begin
  FIns := Ins;
  FDay := Day;
  FRoot := Root;
  FCfg := G;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TGwRecCheckThread.Execute;
var
  prev: string;
begin
  try
    Res := RecCheckRun(FIns, FDay, FRoot, FCfg, True, @Cancel);
    if Cancel then
      Exit;
    Json := RecCheckJson(Res);
    prev := RcPrevSig(ReadFileBytes(RecCheckFile));
    // báo khi có vấn đề, hoặc khi khác đêm trước (VD hết lỗi → báo "ổn" một lần)
    Notify := (Res.Problems > 0) or ((prev <> '') and (prev <> RecCheckSig(Res)));
    SaveTextFileSafe(RecCheckFile, Json);
    Html := RecCheckHtmlFrom(Json);
    Ok := True;
  except
    on E: Exception do
      Err := ScrubSecrets(E.Message);
  end;
end;

constructor TGateway.Create(const Cfg: TGwConfig);
var
  cams: TCameras;
  i, k: Integer;
  c: TGwChan;
begin
  FCfg := Cfg;
  FLock := TCriticalSection.Create;
  FEvents := TStringList.Create;
  FAuthOk := TStringList.Create;
  FAuthOk.Sorted := True;
  FAuthFail := TStringList.Create;
  FRoot := Cfg.OutDir;
  if FRoot = '' then
    FRoot := DefaultOutputDir;
  FToken := Unprotect(Cfg.TgToken);
  FMqttPass := Unprotect(Cfg.MqttPass);
  cams := LoadCams;
  for i := 0 to High(Cfg.Channels) do
  begin
    k := CamIndexOf(cams, Cfg.Channels[i].CamId);
    if k < 0 then
    begin
      Log(Format(_('Bỏ qua kênh: không còn thiết bị %s trong danh sách.'), [Cfg.Channels[i].CamId]));
      Continue;
    end;
    c := TGwChan.Create;
    c.Cfg := Cfg.Channels[i];
    c.Cam := cams[k];
    c.Dir := ChanRecDir(FRoot, c.Cam, c.Cfg.Ch);
    if IsNvr(c.Cam) then
      c.Title := c.Cam.Name + ' - ' + ChanName(c.Cam, c.Cfg.Ch)
    else
      c.Title := c.Cam.Name;
    c.Slug := GwChanSlug(c.Cam.Id, c.Cfg.Ch);
    SetLength(FChans, Length(FChans) + 1);
    c.Idx := High(FChans);
    FChans[High(FChans)] := c;
  end;
end;

destructor TGateway.Destroy;
var
  i: Integer;
  t: QWord;
begin
  FStopping := True;
  FreeAndNil(FAlerts);
  // chờ máy chủ web dừng và các yêu cầu đang chạy (MJPEG…) thoát rồi mới giải phóng kênh mà chúng đang dùng
  if FServer <> nil then
  begin
    try
      FServer.Active := False;
    except
    end;
    if FServerThread <> nil then
    begin
      t := GetTickCount64;
      while not TServerThread(FServerThread).Finished and (GetTickCount64 - t < 5000) do
        Sleep(50);
      if TServerThread(FServerThread).Finished then
        FreeAndNil(FServerThread);
    end;
    t := GetTickCount64;
    while (FBusy > 0) and (GetTickCount64 - t < 5000) do
      Sleep(50);
    if (FServerThread = nil) and (FBusy = 0) then
      FreeAndNil(FServer)
    else
      Exit;   // còn yêu cầu web chưa thoát (người xem chậm…): để rò kênh / khoá lúc thoát app thay vì giải phóng khi còn dùng
  end;
  for i := 0 to High(FChans) do
    FChans[i].Free;
  FAuthOk.Free;
  FAuthFail.Free;
  FEvents.Free;
  FLock.Free;
  inherited Destroy;
end;

procedure TGateway.Log(const S: string);
begin
  WriteLn(FormatDateTime('yyyy-mm-dd hh:nn:ss', Now), '  ', S);
  Flush(Output);
end;

procedure TGateway.AddEvent(Ch: TGwChan; const Kind, Snap: string);
var
  ln: string;
  f: TextFile;
  fn: string;
begin
  ln := Format('{"t":"%s","channel":"%s","kind":"%s","snap":"%s"}', [FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now),
    StringToJSONString(Ch.Title), Kind, StringToJSONString(ExtractFileName(Snap))]);
  FLock.Enter;
  try
    FEvents.Add(ln);
    while FEvents.Count > 200 do
      FEvents.Delete(0);
  finally
    FLock.Leave;
  end;
  fn := IncludeTrailingPathDelimiter(DataDir) + 'gateway-events.jsonl';
  AssignFile(f, fn);
  try
    if FileExists(fn) then
      Append(f)
    else
      Rewrite(f);
    WriteLn(f, ln);
    CloseFile(f);
  except
  end;
end;

{ việc mỗi giây của một kênh: bật / tắt ghi theo chế độ, theo dõi chuyển động, cảnh báo }
constructor TGwHealthThread.Create(const Cams: TCameras);
begin
  FCams := Cams;
  inherited Create(False);
end;

procedure TGwHealthThread.Execute;
var
  i: Integer;
begin
  SetLength(Res, Length(FCams));
  for i := 0 to High(FCams) do
  begin
    if Terminated then
      Exit;
    try
      Res[i] := DeviceHealth(FCams[i]);
    except
      // một thiết bị trả dữ liệu lạ không làm mất kết quả của các thiết bị còn lại
    end;
  end;
end;

{ sức khoẻ thiết bị: 2 phút sau khi chạy rồi mỗi 6 giờ; có vấn đề MỚI (ổ cứng lỗi, giờ lệch, kênh mất kết nối) → nhật ký + Telegram }
procedure TGateway.HealthTick;
var
  cams: TCameras;
  i, k: Integer;
  seen: Boolean;
  h: TDevHealth;
  txt, msg, err: string;
begin
  if FHealth <> nil then
  begin
    if not FHealth.Finished then
      Exit;
    for i := 0 to High(FHealth.Res) do
    begin
      h := FHealth.Res[i];
      if not (h.Level in [hlWarn, hlDanger]) then
      begin
        FHealthLast.Values[h.CamId] := '';
        Continue;
      end;
      txt := '';
      for k := 0 to High(h.Findings) do
        txt := txt + '• ' + h.Findings[k] + LineEnding;
      if FHealthLast.Values[h.CamId] = IntToStr(Length(txt)) + ':' + IntToStr(Ord(h.Level)) then
        Continue;   // như lần trước – không nhắc lại
      FHealthLast.Values[h.CamId] := IntToStr(Length(txt)) + ':' + IntToStr(Ord(h.Level));
      Log(Format(_('Sức khoẻ %s: %s'), [h.Name, HealthLevelText(h.Level)]) + LineEnding + Trim(txt));
      if (FToken <> '') and (FCfg.TgChat <> '') then
      begin
        msg := Format(_('Sức khoẻ thiết bị – %s: %s'), [h.Name, HealthLevelText(h.Level)]) + LineEnding + Trim(txt);
        if not TelegramSend(FToken, FCfg.TgChat, msg, '', err) then
          Log('Telegram: ' + err);
      end;
    end;
    FreeAndNil(FHealth);
  end;
  if Now < FHealthAt then
    Exit;
  FHealthAt := Now + 6 / 24;
  cams := nil;
  for i := 0 to High(FChans) do
  begin
    seen := False;
    for k := 0 to High(cams) do
      if cams[k].Id = FChans[i].Cam.Id then
        seen := True;
    if not seen and (FChans[i].Cam.Host <> '') then
    begin
      SetLength(cams, Length(cams) + 1);
      cams[High(cams)] := FChans[i].Cam;
    end;
  end;
  if Length(cams) > 0 then
    FHealth := TGwHealthThread.Create(cams);
end;

function RcNextAt(const HM: string; From: TDateTime): TDateTime;
var
  m: Integer;
begin
  if not ParseHM(HM, m) or (m >= 1440) then
    m := 210;
  Result := DateOf(From) + m / MinsPerDay;
  if Result <= From then
    Result := Result + 1;
end;

{ trạng thái MQTT <chủ đề>/rec_check (gọn) }
function RcMqttJson(const R: TRecCheck): string;
var
  o: TJSONObject;
  a: TJSONArray;
  lines: TStrArr;
  i: Integer;
begin
  o := TJSONObject.Create;
  try
    o.Add('date', FormatDateTime('yyyy-mm-dd', R.Day));
    o.Add('checkedAt', RcIso(R.At));
    o.Add('ok', R.Problems = 0);
    o.Add('problems', R.Problems);
    a := TJSONArray.Create;
    lines := RcLines(R, 20);
    for i := 0 to High(lines) do
      a.Add(lines[i]);
    o.Add('list', a);
    Result := o.AsJSON;
  finally
    o.Free;
  end;
end;

{ tự kiểm tra bản ghi hôm trước: mỗi ngày lúc RecCheckAt, ở luồng nền; xong → nhật ký, trang web, MQTT, Telegram (khi có vấn đề / khác đêm trước) }
procedure TGateway.RecCheckTick;
var
  ins: TRecCheckIns;
  i: Integer;
  job: TGwAlertJob;
  lines: TStrArr;
  msg, ln: string;
begin
  if FRecThread <> nil then
  begin
    if not FRecThread.Finished then
      Exit;
    if FRecThread.Ok then
    begin
      lines := RcLines(FRecThread.Res, 25);
      ln := Format(_('Tự kiểm tra bản ghi ngày %s: %s'), [FormatDateTime('yyyy-mm-dd', FRecThread.Res.Day),
        RcStatusText(FRecThread.Res.Problems)]);
      msg := '';
      for i := 0 to High(lines) do
        msg := msg + LineEnding + '• ' + lines[i];
      Log(ln + msg);
      FLock.Enter;
      try
        FRecHtml := FRecThread.Html;
      finally
        FLock.Leave;
      end;
      job := Default(TGwAlertJob);
      job.Op := gaRecCheck;
      job.At := Now;
      if FCfg.MqttHost <> '' then
        job.Url := RcMqttJson(FRecThread.Res);
      if FRecThread.Notify and (FToken <> '') and (FCfg.TgChat <> '') then
        job.Title := 'tCamKit Gateway – ' + ln + msg;   {noi18n}
      if (job.Url <> '') or (job.Title <> '') then
        PushJob(job);
    end
    else if FRecThread.Err <> '' then
      Log(Format(_('Tự kiểm tra bản ghi lỗi: %s'), [FRecThread.Err]));
    FreeAndNil(FRecThread);
  end;
  if (FRecNext = 0) or (Now < FRecNext) then
    Exit;
  FRecNext := RcNextAt(FCfg.RecCheckAt, Now + 1 / MinsPerDay);
  ins := nil;
  for i := 0 to High(FChans) do
    if FChans[i].Cfg.Mode <> grOff then
    begin
      SetLength(ins, Length(ins) + 1);
      ins[High(ins)].Title := FChans[i].Title;
      ins[High(ins)].Dir := FChans[i].Dir;
      ins[High(ins)].Cfg := FChans[i].Cfg;
    end;
  if Length(ins) > 0 then
    FRecThread := TGwRecCheckThread.Create(ins, Date - 1, FRoot, FCfg);
end;

{ kênh có nguồn phát hiện 'camera' → nghe cảnh báo của thiết bị đó (một kết nối mỗi thiết bị) }
procedure TGateway.StartCamListeners;
var
  i, k: Integer;
  have: Boolean;
begin
  for i := 0 to High(FChans) do
    if SameText(FChans[i].Cfg.Source, 'camera') and (FChans[i].Cfg.Motion or (FChans[i].Cfg.Mode = grMotion)) then   {noi18n}
    begin
      have := False;
      for k := 0 to High(FListeners) do
        if FListeners[k].CamId = FChans[i].Cam.Id then
          have := True;
      if have then
        Continue;
      SetLength(FListeners, Length(FListeners) + 1);
      FListeners[High(FListeners)] := TEventListener.Create(FChans[i].Cam);
      Log(Format(_('Nghe cảnh báo của camera: %s (%s)'), [FChans[i].Cam.Name, FListeners[High(FListeners)].Method]));
    end;
end;

procedure TGateway.PumpCamEvents;
var
  i, k, j: Integer;
  ev: TCamEvents;
begin
  for i := 0 to High(FListeners) do
  begin
    ev := FListeners[i].Take;
    for k := 0 to High(ev) do
    begin
      AppendEventLog(ev[k]);
      // kích hoạt ghi / cảnh báo: chuyển động, vượt hàng rào, xâm nhập, người / xe; che camera, mất tín hiệu chỉ báo
      if not ev[k].Active or (ev[k].Kind = ekOther) then
        Continue;
      for j := 0 to High(FChans) do
        if SameText(FChans[j].Cfg.Source, 'camera') and (FChans[j].Cam.Id = ev[k].CamId) and   {noi18n}
          ((FChans[j].Cfg.Ch = ev[k].Ch) or not IsNvr(FChans[j].Cam)) then
        begin
          Inc(FChans[j].CamEvents);
          FChans[j].CamLast := ev[k].T;
          FChans[j].CamKind := ev[k].Kind;
        end;
    end;
  end;
end;

procedure TGateway.TickChan(C: TGwChan);
var
  want, wantWatch, fromCam: Boolean;
  urls, labels: TStrArr;
  err: string;
  n: Integer;
  last: TDateTime;
  job: TGwAlertJob;
  old: TCamStream;
begin
  wantWatch := C.Cfg.Motion or (C.Cfg.Mode = grMotion);
  fromCam := SameText(C.Cfg.Source, 'camera');   {noi18n}
  // chuyển động: Gateway tự phân tích hình (ffmpeg) – trừ khi dùng cảnh báo của chính camera
  if wantWatch and not fromCam and (C.Watch = nil) then
  begin
    urls := StreamUrlsCh(C.Cam, C.Cfg.Ch, False, labels);
    if Length(urls) > 0 then
      C.Watch := TMotionWatch.Create(urls, C.Cfg.Sensitivity);
  end;
  n := -1;
  last := 0;
  if fromCam and wantWatch then
  begin
    n := C.CamEvents;
    last := C.CamLast;
  end
  else if C.Watch <> nil then
  begin
    n := C.Watch.Events(last);
    err := C.Watch.TakeErr;
    if (err <> '') and (err <> C.WatchErr) then
      Log(Format(_('Phát hiện chuyển động %s: %s'), [C.Title, err]));
    C.WatchErr := err;
  end;
  if n >= 0 then
  begin
    if n > C.SeenEvents then
    begin
      C.SeenEvents := n;
      C.LastMotion := last;
      // MQTT / Home Assistant: cảm biến chuyển động = ON ngay (không chờ khoảng nghỉ giữa 2 cảnh báo), OFF sau 30 giây yên
      C.MqttLast := Now;
      if (FCfg.MqttHost <> '') and not C.MqttOn and (InSchedule(C.Cfg.Hours, Now) or (C.Cfg.Mode <> grSchedule)) then
      begin
        C.MqttOn := True;
        PushMqtt(C, gaMotionOn);
      end;
      if (Now - C.LastAlert) * SecsPerDay >= FCfg.Cooldown then
      begin
        C.LastAlert := Now;
        Inc(C.MotionToday);
        if InSchedule(C.Cfg.Hours, Now) or (C.Cfg.Mode <> grSchedule) then
        begin
          urls := StreamUrlsCh(C.Cam, C.Cfg.Ch, False, labels);
          ForceDirectories(C.Dir);
          job := Default(TGwAlertJob);
          job.Ch := C;
          if Length(urls) > 0 then
            job.Url := urls[0];
          job.Snap := IncludeTrailingPathDelimiter(C.Dir) + 'snap_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', Now) + '.jpg';
          if fromCam then
          begin
            job.KindName := EvKindName(C.CamKind);
            job.KindKey := EvKindKey(C.CamKind);
          end
          else
          begin
            job.KindName := _('Chuyển động');
            job.KindKey := 'motion';   {noi18n}
          end;
          job.Title := C.Title;
          job.At := Now;
          PushJob(job);
        end;
      end;
    end;
  end;
  if C.MqttOn and ((Now - C.MqttLast) * SecsPerDay >= 30) then
  begin
    C.MqttOn := False;
    PushMqtt(C, gaMotionOff);
  end;
  // ghi hình
  case C.Cfg.Mode of
    grAlways: want := True;
    grSchedule: want := InSchedule(C.Cfg.Hours, Now);
    grMotion: want := (C.LastMotion > 0) and ((Now - C.LastMotion) * SecsPerDay < MOTION_POST_S) and InSchedule(C.Cfg.Hours, Now);
  else
    want := False;
  end;
  // ghi trước sự kiện bật: bộ đệm .pre chính là bản ghi (TickPre dời đoạn sang thư mục kênh) – không chạy thêm ffmpeg ghi riêng
  if want and not ((FCfg.PreSec > 0) and (C.Cfg.Mode = grMotion)) then
  begin
    if (C.Rec <> nil) and not C.Rec.Running then
    begin
      FreeAndNil(C.Rec);
      C.RecNext := Now + 20 / SecsPerDay;
      Log(Format(_('Mất kết nối khi ghi: %s – thử lại sau 20 giây'), [C.Title]));
    end;
    if (C.Rec = nil) and (Now >= C.RecNext) then
    begin
      urls := StreamUrlsCh(C.Cam, C.Cfg.Ch, True, labels);
      n := 0;
      while (n < High(urls)) and (UrlReachable(urls[n], 2500) = 0) do
        Inc(n);
      C.Rec := TCamRecorder.Create;
      if Length(urls) = 0 then
        err := _('Thiếu địa chỉ')
      else if C.Rec.Start(urls[n], C.Dir, err) then
      begin
        Log(Format(_('Bắt đầu ghi: %s'), [C.Title]));
        err := '';
      end;
      if err <> '' then
      begin
        FreeAndNil(C.Rec);
        C.RecErr := err;
        C.RecNext := Now + 60 / SecsPerDay;
        Log(Format(_('Không ghi được %s: %s'), [C.Title, MaskUrl(err)]));
      end;
    end;
  end
  else if C.Rec <> nil then
  begin
    C.Rec.Stop;
    FreeAndNil(C.Rec);
    Log(Format(_('Dừng ghi: %s'), [C.Title]));
  end;
  TickPre(C, want);
  // luồng xem trên web: tắt khi 60 giây không ai xem. Gỡ khỏi kênh trong khoá, dừng NGOÀI khoá – Stop chờ ffmpeg thoát (vài giây),
  // giữ khoá thì mọi yêu cầu web (kiểm tra mật khẩu, ảnh, HLS) đứng theo
  old := nil;
  FLock.Enter;
  try
    if (C.Live <> nil) and (GetTickCount64 - C.LiveUsed > 60000) then
    begin
      old := C.Live;
      C.Live := nil;
    end;
  finally
    FLock.Leave;
  end;
  if old <> nil then
  begin
    old.Stop;
    old.Free;
  end;
end;

procedure TGateway.PushJob(const J: TGwAlertJob);
begin
  if FAlerts = nil then
    FAlerts := TGwAlertThread.Create(Self);
  FAlerts.Push(J);
end;

procedure TGateway.PushMqtt(C: TGwChan; Op: TGwAlertOp);
var
  job: TGwAlertJob;
begin
  job := Default(TGwAlertJob);
  job.Op := Op;
  job.Ch := C;
  job.Title := C.Title;
  job.At := Now;
  PushJob(job);
end;

{ ───────── xem HLS (điện thoại, ít dữ liệu) ───────── }

function TGateway.HlsDir(I: Integer): string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'hls' + PathDelim + IntToStr(I);
end;

procedure TGateway.StartHls(C: TGwChan);
var
  urls, labels: TStrArr;
  dir, url: string;
  p: TProcess;
begin
  if FFmpegExe = '' then
    Exit;
  urls := StreamUrlsCh(C.Cam, C.Cfg.Ch, False, labels);   // luồng phụ
  if Length(urls) = 0 then
    Exit;
  url := urls[C.HlsUrl mod Length(urls)];
  dir := HlsDir(C.Idx);
  WipeDir(dir);
  ForceDirectories(dir);
  {$IFDEF UNIX}
  FpChmod(ExtractFileDir(dir), &700);
  FpChmod(dir, &700);
  {$ENDIF}
  p := TProcess.Create(nil);
  p.Executable := FFmpegExe;
  p.Parameters.AddStrings(['-hide_banner', '-nostdin', '-nostats', '-loglevel', 'error']);
  if StartsText('rtsp://', url) then
    p.Parameters.AddStrings(['-rtsp_transport', 'tcp']);
  p.Parameters.AddStrings(['-i', url, '-map', '0:v:0', '-map', '0:a:0?', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '64k',
    '-f', 'hls', '-hls_time', '2', '-hls_list_size', '6', '-hls_flags', 'delete_segments+omit_endlist',
    '-hls_segment_filename', IncludeTrailingPathDelimiter(dir) + 'seg_%05d.ts', IncludeTrailingPathDelimiter(dir) + 'index.m3u8']);
  p.Options := [poUsePipes, poStderrToOutPut, poNoConsole];
  try
    // gọi từ vòng chính: ffmpeg gắn với tiến trình Gateway (Linux PDEATHSIG, Windows Job Object)
    ExecuteGuarded(p);
  except
    on E: Exception do
    begin
      Log(Format(_('Xem HLS %s: %s'), [C.Title, ScrubSecrets(E.Message)]));
      p.Free;
      C.HlsNext := GetTickCount64 + 30000;
      Exit;
    end;
  end;
  C.Hls := p;
  C.HlsOut := '';
  Log(Format(_('Bắt đầu xem HLS: %s'), [C.Title]));
end;

procedure TGateway.StopHls(C: TGwChan);
begin
  if C.Hls <> nil then
  begin
    if C.Hls.Running then
      C.Hls.Terminate(0);
    FreeAndNil(C.Hls);
  end;
  C.HlsOut := '';
  WipeDir(HlsDir(C.Idx));
end;

{ mỗi giây (vòng chính): bật ffmpeg HLS khi có người xem, đọc bỏ đầu ra, tắt sau 60 giây không ai hỏi }
procedure TGateway.TickHls(C: TGwChan);
var
  want, idle: Boolean;
  buf: array[0..2047] of Char;
  n: Integer;
  e: string;
begin
  FLock.Enter;
  try
    idle := GetTickCount64 - C.HlsUsed > 60000;
    if idle then
      C.HlsWant := False;
    want := C.HlsWant;
  finally
    FLock.Leave;
  end;
  if C.Hls <> nil then
  begin
    while C.Hls.Output.NumBytesAvailable > 0 do
    begin
      n := C.Hls.Output.Read(buf, Min(C.Hls.Output.NumBytesAvailable, SizeOf(buf)));
      if n <= 0 then
        Break;
      C.HlsOut := RightStr(C.HlsOut + Copy(buf, 0, n), 4096);
    end;
    if not want then
    begin
      StopHls(C);
      Log(Format(_('Dừng xem HLS: %s (không ai xem)'), [C.Title]));
    end
    else if not C.Hls.Running then
    begin
      e := Trim(C.HlsOut);
      if Pos(#10, e) > 0 then
        e := Trim(Copy(e, RPos(#10, e) + 1, MaxInt));
      if e = '' then
        e := 'ffmpeg ' + IntToStr(C.Hls.ExitStatus);   {noi18n}
      Log(Format(_('Xem HLS %s: %s'), [C.Title, FriendlyErr(e)]));
      StopHls(C);
      Inc(C.HlsUrl);   // đường kế (LAN → VPN …)
      C.HlsNext := GetTickCount64 + 10000;
    end;
  end
  else if want and (GetTickCount64 >= C.HlsNext) then
    StartHls(C);
end;

{ /hls/<kênh>/index.m3u8 · /hls/<kênh>/seg_NNNNN.ts – chỉ hai dạng tên này (không đi ra ngoài thư mục) }
procedure TGateway.ServeHls(const Rest: string; AResponse: TFPHTTPConnectionResponse);
var
  p, i, k: Integer;
  name, fn: string;
  ok: Boolean;
  t0: QWord;
  ms: TMemoryStream;
begin
  p := Pos('/', Rest);
  name := Copy(Rest, p + 1, MaxInt);
  ok := (p > 1) and TryStrToInt(Copy(Rest, 1, p - 1), i) and (i >= 0) and (i <= High(FChans));
  if ok and (name <> 'index.m3u8') then
  begin
    ok := StartsStr('seg_', name) and EndsStr('.ts', name) and (Length(name) >= 12) and (Length(name) <= 16);
    if ok then
      for k := 5 to Length(name) - 3 do
        if not (name[k] in ['0'..'9']) then
          ok := False;
  end;
  if not ok then
  begin
    AResponse.Code := 404;
    AResponse.Content := 'Not found';
    Exit;
  end;
  if FFmpegExe = '' then
  begin
    AResponse.Code := 503;
    AResponse.Content := 'ffmpeg missing';
    Exit;
  end;
  FLock.Enter;
  try
    FChans[i].HlsUsed := GetTickCount64;
    FChans[i].HlsWant := True;
  finally
    FLock.Leave;
  end;
  fn := IncludeTrailingPathDelimiter(HlsDir(i)) + name;
  if name = 'index.m3u8' then
  begin
    // lần đầu: vòng chính bật ffmpeg (≤ 1 giây) + vài giây để có đoạn đầu tiên
    t0 := GetTickCount64;
    while not FileExists(fn) and not FStopping and (GetTickCount64 - t0 < 8000) do
      Sleep(200);
    if not FileExists(fn) then
    begin
      AResponse.Code := 503;
      AResponse.SetCustomHeader('Retry-After', '3');
      AResponse.Content := 'Starting';
      Exit;
    end;
  end;
  ms := TMemoryStream.Create;
  try
    ms.LoadFromFile(fn);   // đoạn có thể vừa bị ffmpeg xoá (delete_segments) → 404
  except
    ms.Free;
    AResponse.Code := 404;
    AResponse.Content := 'Not found';
    Exit;
  end;
  ms.Position := 0;
  if name = 'index.m3u8' then
    AResponse.ContentType := 'application/vnd.apple.mpegurl'
  else
    AResponse.ContentType := 'video/mp2t';
  AResponse.ContentStream := ms;
  AResponse.FreeContentStream := True;
  AResponse.ContentLength := ms.Size;
end;

{ ghi trước sự kiện (chế độ motion, PreSec > 0): một ffmpeg luôn ghi đoạn 10 giây vào <Dir>/.pre. Khi đang ghi vì chuyển động,
  các đoạn đã đóng trong bộ đệm (PreSec giây trước sự kiện) được dời sang <Dir> – tRec thấy liền mạch phần trước sự kiện; lúc
  không ghi thì xoá đoạn cũ hơn PreSec. Đoạn mới nhất đang ghi dở – không đụng tới }
procedure MovePreAll(C: TGwChan);
var
  pre: string;
  sr: TSearchRec;
begin
  pre := IncludeTrailingPathDelimiter(C.Dir) + '.pre' + PathDelim;
  if FindFirst(pre + '*.mp4', faAnyFile, sr) = 0 then
  begin
    repeat
      RenameFile(pre + sr.Name, IncludeTrailingPathDelimiter(C.Dir) + sr.Name);
    until FindNext(sr) <> 0;
    SysUtils.FindClose(sr);
  end;
end;

procedure TGateway.TickPre(C: TGwChan; Recording: Boolean);
var
  pre, e: string;
  sr: TSearchRec;
  names: TStringList;
  i: Integer;
  t: TDateTime;
  urls, labels: TStrArr;
begin
  pre := IncludeTrailingPathDelimiter(C.Dir) + '.pre';
  if Recording then
    C.PreUntil := Now;
  if (FCfg.PreSec <= 0) or (C.Cfg.Mode <> grMotion) or not InSchedule(C.Cfg.Hours, Now) then
  begin
    if C.Pre <> nil then
    begin
      // hết lịch giữa lúc đang / vừa ghi: dừng ffmpeg (đóng tệp) rồi dời nốt bộ đệm
      C.Pre.Stop;
      if (C.PreUntil > 0) and ((Now - C.PreUntil) * SecsPerDay < 30) then
        MovePreAll(C);
      FreeAndNil(C.Pre);
    end;
    Exit;
  end;
  if C.Pre = nil then
  begin
    urls := StreamUrlsCh(C.Cam, C.Cfg.Ch, True, labels);
    if Length(urls) = 0 then
      Exit;
    C.Pre := TCamRecorder.Create;
    C.Pre.SegmentSec := 10;
    if not C.Pre.Start(urls[0], pre, e) then
    begin
      FreeAndNil(C.Pre);
      Exit;
    end;
  end;
  C.Pre.Poll;   // rớt mạng → tự chạy lại
  names := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(pre) + '*.mp4', faAnyFile, sr) = 0 then
    begin
      repeat
        names.Add(sr.Name);
      until FindNext(sr) <> 0;
      SysUtils.FindClose(sr);
    end;
    names.Sort;   // tên theo giờ → thứ tự thời gian
    for i := 0 to names.Count - 2 do   // bỏ đoạn cuối (đang ghi)
    begin
      if not ParseSegName(names[i], t) then
        Continue;
      // thuộc bản ghi: đang ghi, hoặc đoạn bắt đầu trước lúc hết ghi (đoạn cuối đóng tệp sau khi want đã tắt)
      if Recording or ((C.PreUntil > 0) and (t <= C.PreUntil)) then
        RenameFile(IncludeTrailingPathDelimiter(pre) + names[i], IncludeTrailingPathDelimiter(C.Dir) + names[i])
      else if (Now - t) * SecsPerDay > FCfg.PreSec + 10 then
        SysUtils.DeleteFile(IncludeTrailingPathDelimiter(pre) + names[i]);
    end;
  finally
    names.Free;
  end;
end;

function TGateway.LiveFrame(I: Integer; WaitMs: Integer): TBytes;
var
  c: TGwChan;
  urls, labels: TStrArr;
  seq: Integer;
  t0: QWord;
begin
  Result := nil;
  c := FChans[I];
  FLock.Enter;
  try
    if c.Live = nil then
    begin
      urls := StreamUrlsCh(c.Cam, c.Cfg.Ch, False, labels);
      if Length(urls) = 0 then
        Exit;
      c.Live := TCamStream.CreateMulti(urls, labels, 5, 960);
    end;
    c.LiveUsed := GetTickCount64;
  finally
    FLock.Leave;
  end;
  t0 := GetTickCount64;
  repeat
    FLock.Enter;
    try
      if c.Live <> nil then
        Result := c.Live.Frame(seq);
    finally
      FLock.Leave;
    end;
    if Length(Result) > 0 then
      Exit;
    Sleep(150);
  until (GetTickCount64 - t0 > QWord(WaitMs)) or FStopping;
end;

procedure TGateway.ServeMjpeg(I: Integer; ARequest: TFPHTTPConnectionRequest);
var
  so: TStream;
  hdr, part: string;
  f: TBytes;
  t0: QWord;
  c: TGwChan;
  seq, last: Integer;
begin
  so := ARequest.Connection.Socket;
  hdr := 'HTTP/1.1 200 OK'#13#10'Content-Type: multipart/x-mixed-replace; boundary=tccframe'#13#10 +
    'Cache-Control: no-store'#13#10'Connection: close'#13#10#13#10;
  so.WriteBuffer(hdr[1], Length(hdr));
  c := FChans[I];
  last := -1;
  t0 := GetTickCount64;
  // tối đa 30 phút một lần mở (trang tự mở lại)
  while (GetTickCount64 - t0 < 30 * 60000) and not FStopping do
  begin
    LiveFrame(I, 8000);
    FLock.Enter;
    try
      f := nil;
      seq := last;
      if c.Live <> nil then
        f := c.Live.Frame(seq);
      c.LiveUsed := GetTickCount64;
    finally
      FLock.Leave;
    end;
    if (Length(f) > 0) and (seq <> last) then
    begin
      last := seq;
      part := '--tccframe'#13#10'Content-Type: image/jpeg'#13#10'Content-Length: ' + IntToStr(Length(f)) + #13#10#13#10;
      try
        so.WriteBuffer(part[1], Length(part));
        so.WriteBuffer(f[0], Length(f));
        part := #13#10;
        so.WriteBuffer(part[1], 2);
      except
        Exit;   // người xem đã đóng
      end;
    end;
    Sleep(150);
  end;
end;

type
  { đọc một khoảng [Off, Off+Len) của tệp – gửi tệp lớn không nạp vào bộ nhớ (đoạn ghi 15 phút luồng chính có thể > 512 MB) }
  TRangeStream = class(TStream)
  private
    FSrc: TFileStream;
    FOff, FLen, FPos: Int64;
  protected
    function GetSize: Int64; override;
  public
    constructor Create(const FN: string; AOff, ALen: Int64);
    destructor Destroy; override;
    function Read(var Buffer; Count: Longint): Longint; override;
    function Seek(const Offset: Int64; Origin: TSeekOrigin): Int64; override;
  end;

constructor TRangeStream.Create(const FN: string; AOff, ALen: Int64);
begin
  inherited Create;
  FSrc := TFileStream.Create(FN, fmOpenRead or fmShareDenyNone);
  FOff := AOff;
  FLen := ALen;
  FPos := 0;
end;

destructor TRangeStream.Destroy;
begin
  FSrc.Free;
  inherited Destroy;
end;

function TRangeStream.GetSize: Int64;
begin
  Result := FLen;
end;

function TRangeStream.Read(var Buffer; Count: Longint): Longint;
begin
  if FPos >= FLen then
    Exit(0);
  if Count > FLen - FPos then
    Count := FLen - FPos;
  FSrc.Position := FOff + FPos;
  Result := FSrc.Read(Buffer, Count);
  Inc(FPos, Result);
end;

function TRangeStream.Seek(const Offset: Int64; Origin: TSeekOrigin): Int64;
begin
  case Origin of
    soBeginning: FPos := Offset;
    soCurrent: FPos := FPos + Offset;
    soEnd: FPos := FLen + Offset;
  end;
  FPos := Max(0, Min(FPos, FLen));
  Result := FPos;
end;

procedure TGateway.ServeFile(const Path: string; ARequest: TFPHTTPConnectionRequest; AResponse: TFPHTTPConnectionResponse);
var
  rng: string;
  a, b, size: Int64;
  p: Integer;
  st: TRangeStream;
begin
  if not FileExists(Path) then
  begin
    AResponse.Code := 404;
    AResponse.Content := 'Not found';
    Exit;
  end;
  size := FileSizeOf(Path);
  if LowerCase(ExtractFileExt(Path)) = '.jpg' then
    AResponse.ContentType := 'image/jpeg'
  else
    AResponse.ContentType := 'video/mp4';
  AResponse.SetCustomHeader('Accept-Ranges', 'bytes');
  rng := ARequest.GetFieldByName('Range');
  a := 0;
  b := size - 1;
  if StartsText('bytes=', rng) then
  begin
    rng := Trim(Copy(rng, 7, MaxInt));
    p := Pos('-', rng);
    if p = 1 then
    begin
      // "bytes=-N": N byte cuối
      a := Max(0, size - StrToInt64Def(Copy(rng, 2, 30), 0));
      b := size - 1;
    end
    else if p > 0 then
    begin
      a := StrToInt64Def(Copy(rng, 1, p - 1), 0);
      b := StrToInt64Def(Copy(rng, p + 1, 30), size - 1);
    end;
    b := Min(b, size - 1);
    if (a < 0) or (a > b) then
    begin
      AResponse.Code := 416;
      AResponse.SetCustomHeader('Content-Range', 'bytes */' + IntToStr(size));
      Exit;
    end;
    AResponse.Code := 206;
    AResponse.SetCustomHeader('Content-Range', Format('bytes %d-%d/%d', [a, b, size]));
  end;
  st := TRangeStream.Create(Path, a, b - a + 1);
  AResponse.ContentStream := st;
  AResponse.FreeContentStream := True;
  AResponse.ContentLength := st.Size;
end;

const
  CSS = '<meta name="viewport" content="width=device-width,initial-scale=1"><style>' +
    'body{font-family:system-ui,sans-serif;margin:0;background:#F8FAFC;color:#0F172A}' +
    'header{background:#0F172A;color:#fff;padding:12px 16px;font-weight:700}header small{font-weight:400;color:#94A3B8}' +
    'main{padding:12px;max-width:1100px;margin:auto}.g{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:12px}' +
    '.c{background:#fff;border:1px solid #E2E8F0;border-radius:12px;overflow:hidden}.c img{width:100%;aspect-ratio:16/9;object-fit:cover;background:#0F172A;display:block}' +
    '.c div{padding:8px 12px}.n{color:#15803D;font-weight:600}.m{color:#64748B;font-size:13px}.r{color:#E11D48;font-weight:700}' +
    'a{color:#2563EB;text-decoration:none}table{width:100%;border-collapse:collapse;background:#fff}td{padding:6px 8px;border-bottom:1px solid #E2E8F0;font-size:14px}' +
    'video{width:100%;background:#000;border-radius:12px}</style>';

function TGateway.PageHome: string;
var
  i: Integer;
  fre, total: Int64;
  c: TGwChan;
  st, ev: string;
begin
  fre := DiskFreeOf(FRoot, total);
  Result := '<!doctype html><html><head><meta charset="utf-8"><title>tCamKit Gateway</title>' + CSS +
    '</head><body><header>tCamKit Gateway <small>' + AppVersion + '</small></header><main>';
  if total > 0 then
    Result := Result + '<p class="m">' + HtmlEsc(Format(_('Ổ ghi còn trống %.0f GB / %.0f GB · chạy từ %s'),
      [fre / 1073741824, total / 1073741824, FormatDateTime('dd/mm hh:nn', FStarted)])) + '</p>';
  FLock.Enter;
  try
    Result := Result + FRecHtml;   // đã thoát HTML khi dựng (RecCheckHtmlFrom)
  finally
    FLock.Leave;
  end;
  Result := Result + '<div class="g">';
  for i := 0 to High(FChans) do
  begin
    c := FChans[i];
    if c.Rec <> nil then
      st := '<span class="r">● REC</span> '
    else
      st := '';
    st := st + HtmlEsc(ModeKey(c.Cfg.Mode));
    if c.Watch <> nil then
      st := st + ' · ' + HtmlEsc(Format(_('chuyển động hôm nay: %d'), [c.MotionToday]));
    Result := Result + '<div class="c"><a href="/ch/' + IntToStr(i) + '"><img loading="lazy" src="/snap/' + IntToStr(i) +
      '.jpg" alt=""></a><div><div class="n">' + HtmlEsc(c.Title) + '</div><div class="m">' + st + ' · <a href="/ch/' + IntToStr(i) +
      '?hls=1">' + HtmlEsc(_('Xem mượt (HLS)')) + '</a></div></div></div>';
  end;
  Result := Result + '</div><h3>' + HtmlEsc(_('Sự kiện gần đây')) + '</h3><table>';
  FLock.Enter;
  try
    for i := FEvents.Count - 1 downto Max(0, FEvents.Count - 30) do
    begin
      ev := FEvents[i];
      Result := Result + '<tr><td>' + HtmlEsc(ev) + '</td></tr>';
    end;
  finally
    FLock.Leave;
  end;
  Result := Result + '</table><script>setInterval(function(){document.querySelectorAll("img").forEach(function(m){' +
    'm.src=m.src.split("?")[0]+"?t="+Date.now()})},5000)</script></main></body></html>';
end;

function TGateway.PageChannel(I: Integer; const Day: string; AutoHls: Boolean): string;
var
  c: TGwChan;
  days: TStrArr;
  segs: TSegs;
  d: TDateTime;
  k: Integer;
begin
  c := FChans[I];
  Result := '<!doctype html><html><head><meta charset="utf-8"><title>' + HtmlEsc(c.Title) + '</title>' + CSS +
    '</head><body><header><a href="/" style="color:#fff">‹</a> ' + HtmlEsc(c.Title) + '</header><main>' +
    '<img id="mj" src="/mjpeg/' + IntToStr(I) + '" style="width:100%;border-radius:12px;background:#0F172A" alt="">' +
    '<p class="m">' + HtmlEsc(_('Xem trực tiếp (luồng phụ). Bấm một đoạn ghi bên dưới để xem lại.')) + '</p>' +
    // HLS: video chép nguyên luồng phụ (không nén lại) – ít dữ liệu hơn MJPEG; bấm mới tải (không tốn khi chỉ xem danh sách)
    '<p><a id="hl" href="#" onclick="return hls()">' + HtmlEsc(_('Xem mượt (HLS, ít dữ liệu)')) + '</a></p>' +
    '<p class="m" id="hn">' + HtmlEsc(_('HLS phát được trên iPhone / Safari và Chrome Android. Luồng phụ H.265 có thể không phát trong trình duyệt – khi đó dùng ảnh trực tiếp ở trên.')) + '</p>' +
    '<script>function hls(){var m=document.getElementById("mj"),s=m.src,v=document.createElement("video");' +
    'm.style.display="none";m.src="data:,";v.controls=true;v.autoplay=true;v.muted=true;v.setAttribute("playsinline","");' +
    'v.src="/hls/' + IntToStr(I) + '/index.m3u8";v.onerror=function(){v.remove();m.src=s;m.style.display="block";' +
    'document.getElementById("hn").style.fontWeight="700"};m.parentNode.insertBefore(v,m);' +
    'document.getElementById("hl").style.display="none";return false}' + IfThen(AutoHls, 'hls();', '') + '</script><p>';
  days := SegDays(c.Dir);
  for k := High(days) downto Max(0, High(days) - 13) do
    Result := Result + '<a href="/ch/' + IntToStr(I) + '?day=' + days[k] + '">' + days[k] + '</a> &nbsp; ';
  Result := Result + '</p><div id="v"></div><table>';
  if (Day <> '') and TryStrToDate(Day, d, DefaultFormatSettings) then;
  if Day <> '' then
  begin
    if not TryEncodeDate(StrToIntDef(Copy(Day, 1, 4), 0), StrToIntDef(Copy(Day, 6, 2), 0), StrToIntDef(Copy(Day, 9, 2), 0), d) then
      d := Date;
  end
  else
    d := Date;
  segs := ListSegs(c.Dir, d);
  for k := High(segs) downto 0 do
    if segs[k].IsImage then
      Result := Result + '<tr><td>' + FormatDateTime('hh:nn:ss', segs[k].T0) + '</td><td><a href="/file/' + IntToStr(I) + '/' +
        UrlEnc(ExtractFileName(segs[k].Path)) + '">' + HtmlEsc(_('Ảnh')) + '</a></td></tr>'
    else
      Result := Result + '<tr><td>' + FormatDateTime('hh:nn', segs[k].T0) + ' – ' + FormatDateTime('hh:nn', segs[k].T1) +
        '</td><td><a href="#" onclick="document.getElementById(''v'').innerHTML=''<video controls autoplay src=&quot;/file/' + IntToStr(I) + '/' +
        UrlEnc(ExtractFileName(segs[k].Path)) + '&quot;></video>'';return false">' + HtmlEsc(_('Xem')) + '</a> · <a download href="/file/' +
        IntToStr(I) + '/' + UrlEnc(ExtractFileName(segs[k].Path)) + '">' + HtmlEsc(_('Tải')) + '</a></td></tr>';
  Result := Result + '</table></main></body></html>';
end;

function TGateway.StatusJson: string;
var
  i: Integer;
  fre, total: Int64;
begin
  fre := DiskFreeOf(FRoot, total);
  Result := Format('{"app":"tCamKit Gateway","version":"%s","diskFree":%d,"diskTotal":%d,"channels":[', [AppVersion, fre, total]);
  for i := 0 to High(FChans) do
    Result := Result + IfThen(i > 0, ',', '') + Format('{"name":"%s","record":"%s","recording":%s,"motion":%s,"motionToday":%d}',
      [StringToJSONString(FChans[i].Title), ModeKey(FChans[i].Cfg.Mode), BoolToStr(FChans[i].Rec <> nil, 'true', 'false'),
       BoolToStr(FChans[i].Watch <> nil, 'true', 'false'), FChans[i].MotionToday]);
  Result := Result + ']}';
end;

procedure TGateway.HandleRequest(Sender: TObject; var ARequest: TFPHTTPConnectionRequest; var AResponse: TFPHTTPConnectionResponse);
begin
  InterLockedIncrement(FBusy);
  try
    if FStopping then
    begin
      AResponse.Code := 503;
      Exit;
    end;
    HandleRequestInner(ARequest, AResponse);
  finally
    InterLockedDecrement(FBusy);
  end;
end;

function TGateway.AuthOk(const Auth, U, Pw, Ip: string): Boolean;
var
  tag: string;
  k, n: Integer;
  since: QWord;
begin
  Result := False;
  if Auth = '' then
    Exit;
  tag := BinToHexStr(Sha256Raw('tcc-gw|' + Auth));   {noi18n}
  FLock.Enter;
  try
    if FAuthOk.IndexOf(tag) >= 0 then
      Exit(True);
    // giới hạn lần sai theo địa chỉ: "ip=lần;tick đầu"
    k := FAuthFail.IndexOfName(Ip);
    if k >= 0 then
    begin
      n := StrToIntDef(ExtractWord(1, FAuthFail.ValueFromIndex[k], [';']), 0);
      since := StrToQWordDef(ExtractWord(2, FAuthFail.ValueFromIndex[k], [';']), 0);
      if GetTickCount64 - since > 5 * 60000 then
        FAuthFail.Delete(k)
      else if n >= 10 then
        Exit(False);
    end;
  finally
    FLock.Leave;
  end;
  Result := (U = FCfg.WebUser) and CheckWebPass(Pw, FCfg.WebHash);
  FLock.Enter;
  try
    if Result then
    begin
      if FAuthOk.Count > 64 then
        FAuthOk.Clear;
      FAuthOk.Add(tag);
      k := FAuthFail.IndexOfName(Ip);
      if k >= 0 then
        FAuthFail.Delete(k);
    end
    else
    begin
      k := FAuthFail.IndexOfName(Ip);
      if k < 0 then
        FAuthFail.Add(Ip + '=1;' + IntToStr(GetTickCount64))
      else
        FAuthFail.ValueFromIndex[k] := IntToStr(StrToIntDef(ExtractWord(1, FAuthFail.ValueFromIndex[k], [';']), 0) + 1) + ';' +
          ExtractWord(2, FAuthFail.ValueFromIndex[k], [';']);
      if FAuthFail.Count > 1000 then
        FAuthFail.Clear;
    end;
  finally
    FLock.Leave;
  end;
end;

procedure TGateway.HandleRequestInner(var ARequest: TFPHTTPConnectionRequest; var AResponse: TFPHTTPConnectionResponse);
var
  path, auth, u, pw, dec, q: string;
  i, p: Integer;
  f: TBytes;
  ms: TMemoryStream;
begin
  // xác thực Basic – bắt buộc (chưa đặt mật khẩu web thì Gateway không mở web)
  auth := ARequest.Authorization;
  u := '';
  pw := '';
  if StartsText('Basic ', auth) then
  begin
    dec := DecodeStringBase64(Trim(Copy(auth, 7, MaxInt)));
    p := Pos(':', dec);
    if p > 0 then
    begin
      u := Copy(dec, 1, p - 1);
      pw := Copy(dec, p + 1, MaxInt);
    end;
  end;
  // PBKDF2 100 000 vòng ~1 giây / lần (Pi chậm hơn nhiều): kiểm tra một lần rồi nhớ dấu SHA-256 của tiêu đề Authorization đã đúng –
  // trang có nhiều ảnh /snap làm mới mỗi 5 giây và video tải từng đoạn Range, mỗi yêu cầu kiểm lại thì web đứng, CPU luôn đầy.
  // Sai quá 10 lần / 5 phút từ một địa chỉ → 429 ngay (không tốn PBKDF2 – chống dò mật khẩu làm treo máy)
  if not AuthOk(auth, u, pw, ARequest.RemoteAddress) then
  begin
    Sleep(300);   // chậm đoán mật khẩu
    AResponse.Code := 401;
    AResponse.SetCustomHeader('WWW-Authenticate', 'Basic realm="tCamKit Gateway", charset="UTF-8"');
    AResponse.Content := 'Unauthorized';
    Exit;
  end;
  path := ARequest.PathInfo;
  if path = '' then
    path := ARequest.URI;
  p := Pos('?', path);
  q := '';
  if p > 0 then
  begin
    q := Copy(path, p + 1, MaxInt);
    path := Copy(path, 1, p - 1);
  end;
  AResponse.SetCustomHeader('Cache-Control', 'no-store');
  AResponse.SetCustomHeader('X-Content-Type-Options', 'nosniff');
  try
    if (path = '/') or (path = '') then
    begin
      AResponse.ContentType := 'text/html; charset=utf-8';
      AResponse.Content := PageHome;
    end
    else if path = '/api/status' then
    begin
      AResponse.ContentType := 'application/json';
      AResponse.Content := StatusJson;
    end
    else if StartsStr('/ch/', path) and TryStrToInt(Copy(path, 5, 9), i) and (i >= 0) and (i <= High(FChans)) then
    begin
      AResponse.ContentType := 'text/html; charset=utf-8';
      AResponse.Content := PageChannel(i, ARequest.QueryFields.Values['day'], ARequest.QueryFields.Values['hls'] = '1');
    end
    else if StartsStr('/snap/', path) and TryStrToInt(Copy(path, 7, Pos('.', path) - 7), i) and (i >= 0) and (i <= High(FChans)) then
    begin
      f := LiveFrame(i, 15000);
      if Length(f) = 0 then
      begin
        AResponse.Code := 503;
        AResponse.Content := 'No frame';
      end
      else
      begin
        ms := TMemoryStream.Create;
        ms.WriteBuffer(f[0], Length(f));
        ms.Position := 0;
        AResponse.ContentType := 'image/jpeg';
        AResponse.ContentStream := ms;
        AResponse.FreeContentStream := True;
        AResponse.ContentLength := ms.Size;
      end;
    end
    else if StartsStr('/mjpeg/', path) and TryStrToInt(Copy(path, 8, 9), i) and (i >= 0) and (i <= High(FChans)) then
    begin
      ServeMjpeg(i, ARequest);
      AResponse.Code := 200;
      AResponse.Content := '';
    end
    else if StartsStr('/hls/', path) then
      ServeHls(Copy(path, 6, MaxInt), AResponse)
    else if StartsStr('/file/', path) then
    begin
      Delete(path, 1, 6);
      p := Pos('/', path);
      u := HTTPDecode(Copy(path, p + 1, MaxInt));
      // chỉ tên tệp trong thư mục của kênh – không cho "..", "/"
      if (p > 0) and TryStrToInt(Copy(path, 1, p - 1), i) and (i >= 0) and (i <= High(FChans)) and (u <> '') and
        (Pos('/', u) = 0) and (Pos('\', u) = 0) and (Pos('..', u) = 0) then
        ServeFile(IncludeTrailingPathDelimiter(FChans[i].Dir) + u, ARequest, AResponse)
      else
      begin
        AResponse.Code := 404;
        AResponse.Content := 'Not found';
      end;
    end
    else
    begin
      AResponse.Code := 404;
      AResponse.Content := 'Not found';
    end;
  except
    on E: Exception do
    begin
      AResponse.Code := 500;
      AResponse.Content := 'Error';
      Log('web: ' + ScrubSecrets(E.Message));
    end;
  end;
end;

procedure TGateway.Run(var StopFlag: Boolean);
var
  sr: TSearchRec;
  i: Integer;
  nextClean: TDateTime;
  freed: Int64;
  n: Integer;
  day: Integer;
  last: string;
begin
  FStarted := Now;
  Log(Format(_('tCamKit Gateway %s – %d kênh, thư mục ghi %s'), [AppVersion, Length(FChans), FRoot]));
  if FFmpegExe = '' then
    Log(_('Chưa có ffmpeg – cài gói ffmpeg (Linux) hoặc chạy tCamKit một lần để tải.'));
  if FCfg.WebHash <> '' then
  begin
    FServer := TGwHttpServer.Create(nil);
    FServer.Port := FCfg.Port;
    if FCfg.Bind <> '' then
      TGwHttpServer(FServer).Address := FCfg.Bind;
    FServer.Threaded := True;
    FServer.OnRequest := @HandleRequest;
    FServerThread := TServerThread.Create(FServer);
    Log(Format(_('Web cho điện thoại: http://<địa chỉ máy này>:%d (tài khoản %s) – xem từ xa qua VPN (Tailscale / WireGuard)'),
      [FCfg.Port, FCfg.WebUser]));
  end
  else
    Log(_('Web tắt: chưa đặt mật khẩu web (tCamKit-cli --gateway web-pass).'));
  // thư mục HLS cũ (Gateway bị tắt ngang lần trước)
  if FindFirst(IncludeTrailingPathDelimiter(DataDir) + 'hls' + PathDelim + '*', faDirectory, sr) = 0 then
  begin
    repeat
      if (sr.Name <> '.') and (sr.Name <> '..') and ((sr.Attr and faDirectory) <> 0) then
        WipeDir(IncludeTrailingPathDelimiter(DataDir) + 'hls' + PathDelim + sr.Name);
    until FindNext(sr) <> 0;
    SysUtils.FindClose(sr);
  end;
  if FCfg.MqttHost <> '' then
  begin
    Log(Format(_('MQTT: gửi sự kiện tới %s:%d, chủ đề %s/…'), [FCfg.MqttHost, FCfg.MqttPort, FCfg.MqttTopic]));
    FAlerts := TGwAlertThread.Create(Self);   // kết nối + cấu hình Home Assistant ngay khi chạy
  end;
  nextClean := Now;
  day := DayOf(Now);
  StartCamListeners;
  FHealthLast := TStringList.Create;
  FHealthAt := Now + StrToIntDef(GetEnvironmentVariable('TCC_GW_HEALTH_DELAY'), 120) / SecsPerDay;   // kiểm thử: TCC_GW_HEALTH_DELAY=0
  // tự kiểm tra bản ghi: kết quả lần trước cho trang web; lỡ giờ kiểm tra hôm nay (máy tắt lúc đó) → chạy bù sau 10 phút
  last := ReadFileBytes(RecCheckFile);
  FRecHtml := RecCheckHtmlFrom(last);
  FRecNext := 0;
  if FCfg.RecCheck then
  begin
    FRecNext := RcNextAt(FCfg.RecCheckAt, Now);
    if (DateOf(FRecNext) > Date) and (Pos('"date" : "' + FormatDateTime('yyyy-mm-dd', Date - 1) + '"', last) = 0) then
      FRecNext := Now + 10 / MinsPerDay;
  end;
  if GetEnvironmentVariable('TCC_GW_RECCHECK_NOW') = '1' then   // kiểm thử: chạy sau ~5 giây
    FRecNext := Now + 5 / SecsPerDay;
  while not StopFlag do
  begin
    PumpCamEvents;
    HealthTick;
    RecCheckTick;
    for i := 0 to High(FChans) do
      try
        TickChan(FChans[i]);
        TickHls(FChans[i]);
      except
        on E: Exception do
          Log(FChans[i].Title + ': ' + ScrubSecrets(E.Message));
      end;
    if DayOf(Now) <> day then
    begin
      day := DayOf(Now);
      for i := 0 to High(FChans) do
        FChans[i].MotionToday := 0;
    end;
    if Now >= nextClean then
    begin
      nextClean := Now + 10 / MinsPerDay;
      n := CleanupOld(FRoot, FCfg.KeepDays, FCfg.MaxUse, freed);
      if n > 0 then
        Log(Format(_('Đã xoá %d đoạn ghi cũ (%s)'), [n, HumanBytes(freed)]));
    end;
    if (FServerThread <> nil) and (TServerThread(FServerThread).Err <> '') then
    begin
      Log('web: ' + TServerThread(FServerThread).Err);
      TServerThread(FServerThread).Err := '';
    end;
    Sleep(GW_TICK_MS);
  end;
  Log(_('Đang dừng Gateway…'));
  if FHealth <> nil then
  begin
    FHealth.Terminate;
    FHealth.WaitFor;
    FreeAndNil(FHealth);
  end;
  FreeAndNil(FHealthLast);
  if FRecThread <> nil then
  begin
    FRecThread.Cancel := True;
    FRecThread.WaitFor;
    FreeAndNil(FRecThread);
  end;
  for i := 0 to High(FListeners) do
    FListeners[i].Free;
  FListeners := nil;
  for i := 0 to High(FChans) do
    StopHls(FChans[i]);
  for i := 0 to High(FChans) do
  begin
    if FChans[i].Rec <> nil then
      FChans[i].Rec.SignalStop;
    if FChans[i].Pre <> nil then
      FChans[i].Pre.SignalStop;
  end;
  for i := 0 to High(FChans) do
  begin
    if FChans[i].Rec <> nil then
      FChans[i].Rec.Stop;
    if FChans[i].Pre <> nil then
    begin
      // tắt khi đang ghi theo chuyển động: dời cả đoạn cuối của bộ đệm (đã đóng tệp)
      FChans[i].Pre.Stop;
      if (FChans[i].LastMotion > 0) and ((Now - FChans[i].LastMotion) * SecsPerDay < MOTION_POST_S) then
        MovePreAll(FChans[i]);
      FreeAndNil(FChans[i].Pre);
    end;
  end;
  if FServer <> nil then
  begin
    try
      FServer.Active := False;
    except
    end;
  end;
end;

procedure RunGateway(var StopFlag: Boolean);
var
  g: TGateway;
begin
  g := TGateway.Create(LoadGwConfig);
  try
    g.Run(StopFlag);
  finally
    g.Free;
  end;
end;

function MqttTest(const G: TGwConfig; out Err: string): Boolean;
var
  m: TMqttClient;
begin
  Err := '';
  Result := False;
  if G.MqttHost = '' then
  begin
    Err := _('Chưa cài đặt MQTT (tCamKit-cli --gateway mqtt --host …).');
    Exit;
  end;
  m := TMqttClient.Create;
  try
    if m.Connect(G.MqttHost, G.MqttPort, 'tcamkit-test-' + LowerCase(BinToHexStr(RandomBytes(4))), G.MqttUser,   {noi18n}
      Unprotect(G.MqttPass), '', '', False, 60, 5000) and
      m.Publish(G.MqttTopic + '/test', Format('{"app":"tCamKit Gateway","version":"%s","time":"%s","message":"test"}',   {noi18n}
        [AppVersion, FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now)]), False) and m.Ping then
    begin
      m.Disconnect;
      Result := True;
    end
    else
      Err := ScrubSecrets(m.Err);
  finally
    m.Free;
  end;
end;

function SystemdUnit(const CliPath, DataDirPath: string): string;
begin
  Result :=
    '[Unit]'#10 +
    'Description=tCamKit Gateway (camera recording, motion alerts, web)'#10 +
    'After=network-online.target'#10 +
    'Wants=network-online.target'#10#10 +
    '[Service]'#10 +
    'ExecStart="' + CliPath + '" --gateway run'#10 +
    'Environment=TCC_DATA=' + DataDirPath + #10 +
    'Restart=always'#10 +
    'RestartSec=10'#10 +
    'Nice=5'#10#10 +
    '[Install]'#10 +
    'WantedBy=default.target'#10;
end;

end.
