{ tCamKit – đọc luồng camera bằng ffmpeg (tiến trình riêng, không liên kết thư viện):
  - TCamStream: ffmpeg giải mã luồng (thường là luồng phụ) → MJPEG qua stdout, luồng nền tách từng ảnh JPEG (FFD8…FFD9),
    giữ ảnh mới nhất; mất kết nối thì tự nối lại (chờ 2 → 4 → 8 … 30 giây). Giao diện hỏi Frame / Seq theo bộ đếm giờ.
  - TCamRecorder: ghi luồng chính ra MP4 phân mảnh (fMP4 – mất điện chỉ mất vài giây cuối, tệp vẫn mở được) cắt đoạn 15 phút
    (hình chép nguyên – không nén lại, tiếng đổi sang AAC);
    dừng nhẹ bằng phím q để tệp cuối đóng đúng.
  - Snapshot / OpenFullView (ffplay độ trễ thấp) / ProbeStream (ffprobe: mã hóa, độ phân giải, FPS).
  Không phụ thuộc LCL. }
unit tcc_stream;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, SyncObjs, tcc_cams;

type
  TStreamState = (ssIdle, ssConnecting, ssLive, ssRetry, ssAuth, ssError);

var
  { giải mã bằng card đồ hoạ khi có (ffmpeg -hwaccel auto) – Cài đặt › Xem trực tiếp; lỗi thì luồng đó tự quay về giải mã phần mềm }
  StreamHwAccel: Boolean = True;
  { tạm dừng xem khi tLive bị ẩn (chuyển chế độ) hoặc cửa sổ thu nhỏ – đang ghi vẫn ghi tiếp }
  LivePauseHidden: Boolean = True;
  { nghe cảnh báo do camera / đầu ghi phát hiện (tcc_events) khi tLive mở – Cài đặt › Xem trực tiếp }
  LiveCamEvents: Boolean = True;
  { tự ghi khi camera báo: 0 tắt · 1 người / xe · 2 mọi phát hiện (chuyển động, hàng rào, xâm nhập, người, xe) – ghi LiveEventRecMin phút }
  LiveEventRec: Integer = 0;
  LiveEventRecMin: Integer = 2;
  { tự xoá bản ghi cũ hơn N ngày (0 = không) – tLive chạy nền mỗi 30 phút }
  LiveKeepDays: Integer = 0;

type

  TCamStream = class(TThread)
  private
    FUrl: string;
    FUrls, FLabels: TStrArr;   // đường dẫn thử lần lượt (LAN → dự phòng), nhãn loại đường
    FIdx: Integer;              // đường đang dùng
    FInfo: string;              // "H.265 · 2560×1440 · 25 fps" của luồng gốc
    FInfoDone: Boolean;
    FFps, FWidth: Integer;
    FLock: TCriticalSection;
    FFrame: TBytes;
    FSeq: Integer;
    FState: TStreamState;
    FErr: string;
    FProc: TProcess;
    FStopFlag: Boolean;
    FLastFrame: QWord;
    FNoHw: Boolean;             // giải mã phần cứng lỗi với luồng này → dùng phần mềm
    procedure SetState(S: TStreamState; const E: string);
    function RunOnce: Boolean;
  protected
    procedure Execute; override;
  public
    { Fps ảnh mỗi giây cho lưới (1–10), Width bề rộng ảnh (0 = giữ nguyên) }
    constructor Create(const AUrl: string; AFps, AWidth: Integer);
    { nhiều đường: thử lần lượt; đường hỏng thì chuyển sang đường kế, hết vòng mới chờ }
    constructor CreateMulti(const AUrls, ALabels: TStrArr; AFps, AWidth: Integer);
    destructor Destroy; override;
    { nhãn đường đang dùng (LAN / WAN / VPN) và thông tin luồng gốc }
    function PathLabel: string;
    function StreamInfo: string;
    function PathIndex: Integer;
    procedure Stop;
    { ảnh JPEG mới nhất (rỗng nếu chưa có); Seq tăng mỗi ảnh mới }
    function Frame(out Seq: Integer): TBytes;
    function State: TStreamState;
    function ErrText: string;
    property Url: string read FUrl;
    property Width: Integer read FWidth;   // bề rộng ảnh đã xin ffmpeg (0 = gốc)
  end;

  TCamRecorder = class
  private
    FProc: TProcess;
    FDir, FUrl, FLastErr: string;
    FStarted: TDateTime;
    FWanted: Boolean;
    FRetryAt: QWord;
    FBackoff, FRestarts: Integer;
    FSegSec: Integer;
    FActive: QWord;             // lần cuối ffmpeg báo ghi thêm được (out_time_us đổi) – phát hiện ffmpeg treo
    FLastOut: string;
    FSignaled: Boolean;
    function Launch(out Err: string): Boolean;
    procedure Drain;
  public
    destructor Destroy; override;
    { ghi Url vào Dir (tự tạo), tên tệp theo ngày giờ; False + Err nếu không chạy được ffmpeg }
    function Start(const Url, Dir: string; out Err: string): Boolean;
    procedure Stop;
    { gửi phím q (ffmpeg đóng tệp) nhưng không chờ – dừng nhiều bản ghi: gửi hết rồi mới Stop / Free từng cái (chờ song song, không 5 giây × N) }
    procedure SignalStop;
    { đang chạy ffmpeg (đồng thời đọc bỏ đầu ra để ffmpeg không nghẽn ống – ghi 24/7) }
    function Running: Boolean;
    { gọi định kỳ: ffmpeg đã thoát (rớt mạng, camera khởi động lại) mà người dùng vẫn muốn ghi → chạy lại, chờ 5 → 60 giây;
      True khi vừa chạy lại }
    function Poll: Boolean;
    { muốn ghi nhưng ffmpeg đang không chạy (đang chờ chạy lại) }
    function Interrupted: Boolean;
    property Dir: string read FDir;
    property Started: TDateTime read FStarted;
    property Restarts: Integer read FRestarts;
    { độ dài mỗi tệp (giây) – mặc định 900; bộ đệm ghi trước sự kiện của Gateway dùng 10 }
    property SegmentSec: Integer read FSegSec write FSegSec;
    { dòng lỗi cuối của ffmpeg (đã che mật khẩu) }
    property LastErr: string read FLastErr;
  end;

  TStreamInfo = record
    Ok: Boolean;
    Codec: string;
    Width, Height: Integer;
    Fps: Double;
    Audio: string;
    Err: string;
  end;

type
  TChanFound = array of Boolean;   // chỉ số 0 = kênh 1

{ dò kênh có hình của đầu ghi: thử luồng phụ kênh 1..MaxCh (song song 8 kênh, mỗi kênh tối đa ~10 giây);
  Progress 0..100, Cancel để dừng. Url(ch) do người gọi dựng (kèm tài khoản). }
type
  TChanUrlFunc = function(Ch: Integer): string of object;
function DetectChannels(UrlOf: TChanUrlFunc; MaxCh: Integer; var Progress: Integer; var Cancel: Boolean): TChanFound;

{ chụp một ảnh độ phân giải gốc (luồng chính) → Dst (.jpg) }
function Snapshot(const Url, Dst: string; out Err: string): Boolean;
{ mở cửa sổ ffplay xem luồng độ trễ thấp (không chờ) }
function OpenFullView(const Url, Title: string; out Err: string): Boolean;
{ ffprobe luồng: mã hóa, độ phân giải, FPS, tiếng – tối đa ~10 giây }
function ProbeStream(const Url: string): TStreamInfo;
{ thư mục lưu của camera: <thư mục ghi>/<tên camera> }
function CamDir(const Root, CamName: string): string;
{ thông báo lỗi ffmpeg → câu dễ hiểu (đã dịch) }
{ mã trạng thái HTTP / RTSP đứng riêng trong chữ lỗi (không khớp số nằm trong địa chỉ bộ nhớ / bitrate) }
function HasStatus(const S, Code: string): Boolean;
function FriendlyErr(const E: string): string;

{ máy chủ trong đường dẫn có nhận kết nối TCP không: 1 có · 0 không · -1 không kiểm tra được (Tổng quan) }
function UrlReachable(const Url: string; Ms: Integer): Integer;
{ chạy tiến trình con gắn với app (Linux PR_SET_PDEATHSIG theo LUỒNG gọi – gọi từ vòng chính; Windows Job Object) – app chết
  thì ffmpeg chết theo. Lỗi Execute → ngoại lệ như TProcess.Execute }
procedure ExecuteGuarded(P: TProcess);

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  {$IFDEF LINUX}syscall,{$ENDIF}
  Math, StrUtils, ssockets, fpjson, jsonparser, tcc_sys, tcc_tools, tcc_i18n;

{ ffmpeg ghi hình không được sống sót khi tCamKit bị tắt ngang (crash, kill, tắt máy dở): nó giữ ống stdin, không tự thoát và
  ghi mãi không ai quản. Linux: PR_SET_PDEATHSIG – tiến trình cha (luồng đã tạo nó: vòng chính) chết → con nhận SIGTERM (ffmpeg
  đóng tệp tử tế). Windows: Job Object KILL_ON_JOB_CLOSE – app thoát thì Windows đóng job và dừng mọi ffmpeg trong đó. }
type
  TOrphanGuard = class
    procedure ChildForked(Sender: TObject);
  end;

var
  GOrphan: TOrphanGuard;
  {$IFDEF WINDOWS}
  GJob: THandle = 0;
  {$ENDIF}

procedure TOrphanGuard.ChildForked(Sender: TObject);
{$IFDEF LINUX}
var
  fd: Integer;
{$ENDIF}
begin
  {$IFDEF LINUX}
  // chạy trong tiến trình con ngay sau fork (trước exec) – chỉ gọi lệnh hệ thống
  Do_SysCall(syscall_nr_prctl, 1 {PR_SET_PDEATHSIG}, 15 {SIGTERM});
  // ống chuẩn đã dup2 vào 0/1/2 → đóng mọi fd thừa hưởng khác: socket nghe của web Gateway, ống của ffmpeg khác… (FPC không đặt CLOEXEC).
  // Không đóng thì một ffmpeg mồ côi giữ cổng 8787 → Gateway chạy lại báo "Binding of socket failed".
  for fd := 3 to 1023 do
    Do_SysCall(syscall_nr_close, fd);
  {$ENDIF}
end;

{$IFDEF WINDOWS}
type
  DWORD = LongWord;     // không dùng unit Windows ở đây: TCriticalSection của nó che SyncObjs.TCriticalSection
  BOOL = LongBool;
  TJobBasicLimit = record
    PerProcessUserTimeLimit, PerJobUserTimeLimit: Int64;
    LimitFlags: DWORD;
    MinimumWorkingSetSize, MaximumWorkingSetSize: PtrUInt;
    ActiveProcessLimit: DWORD;
    Affinity: PtrUInt;
    PriorityClass, SchedulingClass: DWORD;
  end;
  TIoCounters = record
    R, W, O, RB, WB, OB: UInt64;
  end;
  TJobExtLimit = record
    Basic: TJobBasicLimit;
    Io: TIoCounters;
    ProcessMemoryLimit, JobMemoryLimit, PeakProcessMemoryUsed, PeakJobMemoryUsed: PtrUInt;
  end;

function CreateJobObjectW(Attr: Pointer; Name: PWideChar): THandle; stdcall; external 'kernel32.dll';
function SetInformationJobObject(Job: THandle; Cls: Integer; Info: Pointer; Len: DWORD): BOOL; stdcall; external 'kernel32.dll';
function AssignProcessToJobObject(Job, Proc: THandle): BOOL; stdcall; external 'kernel32.dll';

procedure GuardWinProcess(H: THandle);
var
  li: TJobExtLimit;
begin
  if GJob = 0 then
  begin
    GJob := CreateJobObjectW(nil, nil);
    if GJob = 0 then
      Exit;
    FillChar(li, SizeOf(li), 0);
    li.Basic.LimitFlags := $2000;   // JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE
    SetInformationJobObject(GJob, 9 {JobObjectExtendedLimitInformation}, @li, SizeOf(li));
  end;
  AssignProcessToJobObject(GJob, H);
end;
{$ENDIF}

procedure ExecuteGuarded(P: TProcess);
begin
  {$IFDEF LINUX}
  if GOrphan = nil then
    GOrphan := TOrphanGuard.Create;
  P.OnForkEvent := @GOrphan.ChildForked;
  {$ENDIF}
  P.Execute;
  {$IFDEF WINDOWS}
  GuardWinProcess(P.ProcessHandle);
  {$ENDIF}
end;

function InputArgs(const Url: string): TStringArray;
begin
  if StartsText('rtsp', Url) then
    Result := ['-rtsp_transport', 'tcp', '-timeout', '6000000', '-i', Url]
  else
    Result := ['-i', Url];
end;

{ mã trạng thái HTTP / RTSP đứng riêng (" 401 ", "401)", "RTSP/1.0 401") – không khớp số nằm trong địa chỉ "[tcp @ 0x55d4401a…]" hay
  "bitrate: 1401 kb/s" (đã gặp: camera tắt mạng → báo nhầm "Sai mật khẩu" và chờ 60 giây mới thử lại) }
function HasStatus(const S, Code: string): Boolean;
var
  p, q: Integer;
begin
  Result := False;
  p := 1;
  repeat
    p := PosEx(Code, S, p);
    if p = 0 then
      Exit;
    q := p + Length(Code);
    if ((p = 1) or not (S[p - 1] in ['0'..'9', 'a'..'z', 'A'..'Z', '.', '_'])) and
      ((q > Length(S)) or not (S[q] in ['0'..'9', 'a'..'z', 'A'..'Z', '.', '_'])) then
      Exit(True);
    p := q;
  until False;
end;

function FriendlyErr(const E: string): string;
var
  l: string;
begin
  l := LowerCase(E);
  if HasStatus(l, '401') or (Pos('unauthorized', l) > 0) then
    Result := _('Sai tài khoản hoặc mật khẩu.')
  else if HasStatus(l, '404') or (Pos('not found', l) > 0) then
    Result := _('Sai đường dẫn luồng (kênh / luồng không có).')
  else if (Pos('connection refused', l) > 0) then
    Result := _('Camera từ chối kết nối – kiểm tra cổng RTSP và đã bật RTSP chưa.')
  else if (Pos('timed out', l) > 0) or (Pos('timeout', l) > 0) or (Pos('no route', l) > 0) or (Pos('unreachable', l) > 0) then
    Result := _('Không kết nối được – camera tắt, sai địa chỉ IP hoặc khác mạng.')
  else if HasStatus(l, '461') or (Pos('unsupported transport', l) > 0) then
    Result := _('Camera không nhận RTSP qua TCP.')
  else if Trim(E) = '' then
    Result := _('Mất kết nối.')
  else
    // không khớp mẫu nào: trả chữ gốc nhưng LUÔN che tài khoản / mật khẩu (ffmpeg in "Error opening input file rtsp://user:pass@…")
    Result := Trim(RightStr(Trim(ScrubSecrets(E)), 160));
end;

{ chỉ giữ dòng báo lỗi trong đầu ra ffmpeg (mức info có nhiều dòng thông tin) }
function ErrLines(const S: string): string;
var
  sl: TStringList;
  i: Integer;
  l: string;
begin
  Result := '';
  sl := TStringList.Create;
  try
    sl.Text := S;
    for i := 0 to sl.Count - 1 do
    begin
      l := LowerCase(sl[i]);
      if (Pos('error', l) > 0) or (Pos('failed', l) > 0) or (Pos('refused', l) > 0) or HasStatus(l, '401') or
        HasStatus(l, '404') or (Pos('timed out', l) > 0) or (Pos('timeout', l) > 0) or (Pos('not found', l) > 0) or
        (Pos('unauthorized', l) > 0) or (Pos('invalid', l) > 0) or (Pos('unreachable', l) > 0) or HasStatus(l, '461') then
        Result := Result + ScrubSecrets(sl[i]) + LineEnding;
    end;
  finally
    sl.Free;
  end;
end;

{ ───────── TCamStream ───────── }

constructor TCamStream.Create(const AUrl: string; AFps, AWidth: Integer);
begin
  CreateMulti([AUrl], [''], AFps, AWidth);
end;

constructor TCamStream.CreateMulti(const AUrls, ALabels: TStrArr; AFps, AWidth: Integer);
begin
  FUrls := Copy(AUrls);
  FLabels := Copy(ALabels);
  SetLength(FLabels, Length(FUrls));
  FIdx := 0;
  if Length(FUrls) > 0 then
    FUrl := FUrls[0];
  FFps := AFps;
  if FFps < 1 then FFps := 1;
  if FFps > 15 then FFps := 15;
  FWidth := AWidth;
  FLock := TCriticalSection.Create;
  FState := ssConnecting;
  FreeOnTerminate := False;
  inherited Create(False);
end;

destructor TCamStream.Destroy;
begin
  Stop;
  WaitFor;
  FLock.Free;
  inherited Destroy;
end;

procedure TCamStream.Stop;
begin
  FStopFlag := True;
  Terminate;
  FLock.Enter;
  try
    if (FProc <> nil) and FProc.Running then
      FProc.Terminate(0);
  finally
    FLock.Leave;
  end;
end;

procedure TCamStream.SetState(S: TStreamState; const E: string);
begin
  FLock.Enter;
  try
    FState := S;
    FErr := ScrubSecrets(E);
  finally
    FLock.Leave;
  end;
end;

function TCamStream.State: TStreamState;
begin
  FLock.Enter;
  try
    Result := FState;
  finally
    FLock.Leave;
  end;
end;

function TCamStream.ErrText: string;
begin
  FLock.Enter;
  try
    Result := FErr;
  finally
    FLock.Leave;
  end;
end;

function TCamStream.PathLabel: string;
begin
  FLock.Enter;
  try
    if (FIdx >= 0) and (FIdx <= High(FLabels)) then
      Result := FLabels[FIdx]
    else
      Result := '';
  finally
    FLock.Leave;
  end;
end;

function TCamStream.PathIndex: Integer;
begin
  FLock.Enter;
  Result := FIdx;
  FLock.Leave;
end;

function TCamStream.StreamInfo: string;
begin
  FLock.Enter;
  try
    Result := FInfo;
  finally
    FLock.Leave;
  end;
end;

{ host:cổng của đường dẫn có mở không (thử nhanh trước khi gọi ffmpeg – đường chết thì chuyển ngay) }
function UrlReachable(const Url: string; Ms: Integer): Integer;
var
  sch, u, pw, h, path: string;
  port: Integer;
  so: TInetSocket;
begin
  Result := -1;
  if not SplitUrl(Url, sch, u, pw, h, port, path) or (h = '') then
    Exit;
  if port <= 0 then
    if sch = 'https' then port := 443
    else if sch = 'rtsp' then port := 554
    else if sch = 'http' then port := 80
    else Exit;
  try
    so := TInetSocket.Create(h, port, Ms);
    so.Free;
    Result := 1;
  except
    Result := 0;
  end;
end;

function TcpReach(const Url: string; Ms: Integer): Boolean;
var
  sch, u, pw, h, path: string;
  port: Integer;
  so: TInetSocket;
begin
  Result := True;
  // chỉ RTSP (máy chủ RTSP của camera nhận nhiều kết nối); HTTP để ffmpeg tự báo lỗi
  if not SplitUrl(Url, sch, u, pw, h, port, path) or (h = '') or (port <= 0) or (sch <> 'rtsp') then
    Exit;
  try
    so := TInetSocket.Create(h, port, Ms);
    so.Free;
  except
    Result := False;
  end;
end;

{ "Stream #0:0: Video: hevc (Main), yuvj420p(pc), 2560x1440, 25 fps, …" (phần Input) → "H.265 · 2560×1440 · 25 fps" }
function ParseInputInfo(const Errs: string): string;
var
  p, q, i: Integer;
  ln, codec, res, fps: string;
  sl: TStringList;
begin
  Result := '';
  p := Pos('Output #0', Errs);
  if p > 0 then
    ln := Copy(Errs, 1, p)
  else
    ln := Errs;
  sl := TStringList.Create;
  try
    sl.Text := ln;
    for i := 0 to sl.Count - 1 do
      if (Pos('Stream #', sl[i]) > 0) and (Pos('Video:', sl[i]) > 0) then
      begin
        ln := sl[i];
        q := Pos('Video:', ln) + 7;
        codec := LowerCase(ExtractWord(1, Copy(ln, q, 40), [' ', ',', '(']));
        if codec = 'hevc' then codec := 'H.265'
        else if codec = 'h264' then codec := 'H.264'
        else codec := UpperCase(codec);
        res := '';
        fps := '';
        for q := 1 to WordCount(ln, [' ', ',']) do
        begin
          if (res = '') and (Pos('x', ExtractWord(q, ln, [' ', ','])) > 1) and
            (StrToIntDef(Copy(ExtractWord(q, ln, [' ', ',']), 1, Pos('x', ExtractWord(q, ln, [' ', ','])) - 1), 0) > 15) then
            res := StringReplace(ExtractWord(q, ln, [' ', ',']), 'x', '×', []);
          if (ExtractWord(q, ln, [' ', ',']) = 'fps') and (q > 1) then
            fps := ExtractWord(q - 1, ln, [' ', ',']) + ' fps';
        end;
        Result := codec;
        if res <> '' then Result := Result + ' · ' + res;
        if fps <> '' then Result := Result + ' · ' + fps;
        Exit;
      end;
  finally
    sl.Free;
  end;
end;

function TCamStream.Frame(out Seq: Integer): TBytes;
begin
  FLock.Enter;
  try
    Result := Copy(FFrame);
    Seq := FSeq;
  finally
    FLock.Leave;
  end;
end;

{ một lần chạy ffmpeg tới khi luồng dừng; True nếu đã nhận được ít nhất một ảnh }
function TCamStream.RunOnce: Boolean;
var
  p: TProcess;
  a: TStringArray;
  i, n, st, en: Integer;
  buf: array[0..65535] of Byte;
  acc: TBytes;
  accLen: Integer;
  errs, vf, chunk: string;
  got, usedHw: Boolean;

  procedure Take(Start, Stop: Integer);   // acc[Start..Stop] là một ảnh JPEG
  var
    f: TBytes;
  begin
    SetLength(f, Stop - Start + 1);
    Move(acc[Start], f[0], Length(f));
    FLock.Enter;
    try
      FFrame := f;
      Inc(FSeq);
      FState := ssLive;
      FErr := '';
    finally
      FLock.Leave;
    end;
    FLastFrame := GetTickCount64;
    got := True;
  end;

begin
  Result := False;
  got := False;
  errs := '';
  if FFmpegExe = '' then
  begin
    SetState(ssError, _('Chưa có ffmpeg – mở Cài đặt › Công cụ hoặc bấm Xem để tải.'));
    Exit;
  end;
  FLock.Enter;
  if (FIdx >= 0) and (FIdx <= High(FUrls)) then
    FUrl := FUrls[FIdx];
  FLock.Leave;
  if not TcpReach(FUrl, 2500) then
  begin
    SetState(ssRetry, _('Không kết nối được – camera tắt, sai địa chỉ IP hoặc khác mạng.'));
    Exit;
  end;
  vf := 'fps=' + IntToStr(FFps);
  if FWidth > 0 then
    vf := vf + ',scale=' + IntToStr(FWidth) + ':-2';
  p := TProcess.Create(nil);
  try
    p.Executable := FFmpegExe;
    p.Parameters.Add('-hide_banner');
    p.Parameters.Add('-nostats');
    p.Parameters.Add('-loglevel');
    p.Parameters.Add('info');
    p.Parameters.Add('-nostdin');
    // ô nhỏ (luồng phụ, vài hình / giây): một luồng giải mã là đủ – mặc định ffmpeg mở luồng theo số nhân, mỗi tiến trình ~17 MB thừa
    if (FWidth > 0) and (FWidth <= 640) then
      p.Parameters.AddStrings(['-threads', '1']);
    usedHw := StreamHwAccel and not FNoHw;
    if usedHw then
      p.Parameters.AddStrings(['-hwaccel', 'auto']);
    a := InputArgs(FUrl);
    for i := 0 to High(a) do
      p.Parameters.Add(a[i]);
    p.Parameters.AddStrings(['-an', '-vf', vf, '-q:v', '7', '-f', 'mjpeg', 'pipe:1']);
    p.Options := [poUsePipes, poNoConsole];
    FLock.Enter;
    FProc := p;
    FLock.Leave;
    try
      ExecuteGuarded(p);   // luồng này sống tới khi ffmpeg dừng → PDEATHSIG an toàn
    except
      on E: Exception do
      begin
        SetState(ssError, E.Message);
        Exit;
      end;
    end;
    SetLength(acc, 0);
    accLen := 0;
    FLastFrame := GetTickCount64;
    while not FStopFlag do
    begin
      n := 0;
      if p.Output.NumBytesAvailable > 0 then
      begin
        n := p.Output.Read(buf, SizeOf(buf));
        if n > 0 then
        begin
          if accLen + n > Length(acc) then
            SetLength(acc, (accLen + n) * 2);
          Move(buf, acc[accLen], n);
          Inc(accLen, n);
          // tách ảnh: tìm FFD8 … FFD9, giữ phần dư
          st := -1;
          i := 0;
          while i < accLen - 1 do
          begin
            if (acc[i] = $FF) and (acc[i + 1] = $D8) and (st < 0) then
              st := i
            else if (acc[i] = $FF) and (acc[i + 1] = $D9) and (st >= 0) then
            begin
              en := i + 1;
              Take(st, en);
              st := -1;
              // bỏ phần đã dùng
              Move(acc[en + 1], acc[0], accLen - en - 1);
              Dec(accLen, en + 1);
              i := -1;
            end;
            Inc(i);
          end;
          // phòng rác: bộ đệm quá 8 MB mà không có ảnh → xả
          if accLen > 8 * 1024 * 1024 then
            accLen := 0;
        end;
      end;
      if p.Stderr.NumBytesAvailable > 0 then
      begin
        n := p.Stderr.Read(buf, SizeOf(buf));
        if n > 0 then
        begin
          SetString(chunk, PChar(@buf[0]), n);
          errs := RightStr(errs + chunk, 6000);
          if (not FInfoDone) and (Pos('Output #0', errs) > 0) then
          begin
            FLock.Enter;
            FInfo := ParseInputInfo(errs);
            FLock.Leave;
            FInfoDone := True;
          end;
        end;
      end;
      // không ảnh 20 giây → coi như treo, nối lại (kiểm cả khi ffmpeg vẫn in lỗi liên tục ra stderr mà không ra ảnh)
      if GetTickCount64 - FLastFrame > 20000 then
      begin
        p.Terminate(0);
        errs := errs + ' timeout';
        Break;
      end;
      if n = 0 then
      begin
        if not p.Running then
          Break;
        Sleep(20);
      end;
    end;
    if p.Running then
      p.Terminate(0);
    Result := got;
    // có -hwaccel mà không ra ảnh nào (máy không có / driver lỗi) → lần sau giải mã phần mềm, thử lại ngay
    if usedHw and not got and not FStopFlag and not HasStatus(errs, '401') and (Pos('Unauthorized', errs) = 0) then
      FNoHw := True;
    errs := ErrLines(errs);
    if not FStopFlag then
    begin
      if HasStatus(errs, '401') or (Pos('Unauthorized', errs) > 0) then
        SetState(ssAuth, FriendlyErr(errs))
      else
        SetState(ssRetry, FriendlyErr(errs));
    end;
  finally
    FLock.Enter;
    FProc := nil;
    FLock.Leave;
    p.Free;
  end;
end;

procedure TCamStream.Execute;
var
  wait, k, tried: Integer;
  hwBefore: Boolean;
begin
  wait := 2;
  tried := 0;
  while not FStopFlag do
  begin
    SetState(ssConnecting, '');
    FInfoDone := False;
    hwBefore := FNoHw;
    if RunOnce then
    begin
      wait := 2;
      tried := 0;
    end
    else
    begin
      // giải mã phần cứng vừa hỏng → thử ngay bằng phần mềm, cùng đường dẫn
      if (FNoHw <> hwBefore) and not FStopFlag and (State <> ssError) then
        Continue;
      Inc(tried);
    end;
    if FStopFlag then
      Break;
    if State = ssError then
      Break;
    // đường này hỏng → thử ngay đường kế (LAN → DDNS → VPN); hết một vòng mới chờ
    if (Length(FUrls) > 1) and (State <> ssAuth) and (tried < Length(FUrls)) then
    begin
      FLock.Enter;
      FIdx := (FIdx + 1) mod Length(FUrls);
      FLock.Leave;
      Continue;
    end;
    tried := 0;
    if Length(FUrls) > 1 then
    begin
      FLock.Enter;
      FIdx := (FIdx + 1) mod Length(FUrls);
      FLock.Leave;
    end;
    // sai mật khẩu: thử lại thưa (tránh camera khoá tài khoản vì đăng nhập sai nhiều lần)
    if State = ssAuth then
      wait := 60;
    for k := 1 to wait * 10 do
    begin
      if FStopFlag then
        Break;
      Sleep(100);
    end;
    if wait < 30 then
      wait := wait * 2;
  end;
  SetState(ssIdle, ErrText);
end;

{ ───────── ghi hình ───────── }

function CamDir(const Root, CamName: string): string;
begin
  Result := IncludeTrailingPathDelimiter(Root) + SafeFileName(CamName, 60);
end;

destructor TCamRecorder.Destroy;
begin
  Stop;
  inherited Destroy;
end;

{ ffmpeg treo quá chừng này (ms) mà không ghi thêm được gì → dừng để Poll / Gateway chạy lại }
const
  REC_STALL_MS = 90000;

procedure TCamRecorder.Drain;
var
  buf: array[0..4095] of Byte;
  n, p, q: Integer;
  t, v: string;
begin
  if (FProc = nil) or (FProc.Output = nil) then
    Exit;
  try
    while FProc.Output.NumBytesAvailable > 0 do
    begin
      n := FProc.Output.Read(buf, SizeOf(buf));
      if n <= 0 then
        Break;
      SetString(t, PAnsiChar(@buf[0]), n);
      // -progress pipe:1: "out_time_us=…" tăng khi ffmpeg còn ghi được gói vào tệp
      p := RPos('out_time_us=', t);
      if p > 0 then
      begin
        q := p + 12;
        while (q <= Length(t)) and (t[q] in ['0'..'9']) do
          Inc(q);
        v := Copy(t, p + 12, q - p - 12);
        if (v <> '') and (v <> FLastOut) then
        begin
          FLastOut := v;
          FActive := GetTickCount64;
        end;
      end;
      t := Trim(ErrLines(t));
      if t <> '' then
        FLastErr := RightStr(t, 300);
    end;
  except
  end;
end;

function TCamRecorder.Running: Boolean;
begin
  Drain;
  Result := (FProc <> nil) and FProc.Running;
  // ffmpeg còn sống nhưng không ghi thêm gì 90 giây (luồng HTTP không có thời hạn, camera giữ kết nối mà ngừng gửi hình…)
  // → dừng hẳn; FWanted giữ nguyên nên Poll (tLive) / Gateway coi như rớt mạng và chạy lại
  if Result and (FActive > 0) and (GetTickCount64 - FActive > REC_STALL_MS) then
  begin
    FLastErr := _('ffmpeg không ghi thêm được – đang kết nối lại.');
    FProc.Terminate(0);
    FProc.WaitOnExit(300);   // gọi cả từ Paint của ô lưới – không chờ lâu trên luồng giao diện; Poll lần sau thấy đã thoát
    Result := FProc.Running;
  end;
end;

function TCamRecorder.Interrupted: Boolean;
begin
  Result := FWanted and not Running;
end;

function TCamRecorder.Poll: Boolean;
var
  e: string;
begin
  Result := False;
  if not FWanted or Running then
  begin
    if FWanted and (FProc <> nil) and (Now - FStarted > 2 / 1440) then
      FBackoff := 0;   // chạy ổn hơn 2 phút → lần rớt sau chờ lại từ đầu
    Exit;
  end;
  if FRetryAt = 0 then
  begin
    // vừa phát hiện thoát: hẹn giờ chạy lại
    FBackoff := Min(60, Max(5, FBackoff * 2));
    FRetryAt := GetTickCount64 + QWord(FBackoff) * 1000;
    Exit;
  end;
  if GetTickCount64 < FRetryAt then
    Exit;
  FRetryAt := 0;
  if FProc <> nil then
    FreeAndNil(FProc);
  if Launch(e) then
  begin
    Inc(FRestarts);
    Result := True;
  end
  else
    FLastErr := e;
end;

function TCamRecorder.Start(const Url, Dir: string; out Err: string): Boolean;
begin
  FUrl := Url;
  FDir := Dir;
  FBackoff := 0;
  FRetryAt := 0;
  Result := Launch(Err);
  FWanted := Result;
end;

function TCamRecorder.Launch(out Err: string): Boolean;
var
  a: TStringArray;
  i: Integer;
  w: Boolean;
begin
  Err := '';
  w := FWanted;
  Stop;
  FWanted := w;
  Result := False;
  if FFmpegExe = '' then
  begin
    Err := _('Chưa có ffmpeg.');
    Exit;
  end;
  ForceDirectories(FDir);
  FProc := TProcess.Create(nil);
  FProc.Executable := FFmpegExe;
  FProc.Parameters.AddStrings(['-hide_banner', '-loglevel', 'error']);
  a := InputArgs(FUrl);
  for i := 0 to High(a) do
    FProc.Parameters.Add(a[i]);
  FProc.Parameters.AddStrings(['-map', '0:v:0', '-map', '0:a:0?', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '64k',
    '-f', 'segment', '-segment_time', IntToStr(IfThen(FSegSec > 0, FSegSec, 900)), '-reset_timestamps', '1', '-strftime', '1',
    '-segment_format', 'mp4', '-segment_format_options', 'movflags=+frag_keyframe+empty_moov+default_base_moof',
    '-progress', 'pipe:1', IncludeTrailingPathDelimiter(FDir) + '%Y-%m-%d_%H-%M-%S.mp4']);
  FProc.Options := [poUsePipes, poNoConsole, poStderrToOutPut];
  {$IFDEF LINUX}
  if GOrphan = nil then
    GOrphan := TOrphanGuard.Create;
  FProc.OnForkEvent := @GOrphan.ChildForked;
  {$ENDIF}
  try
    FProc.Execute;
  except
    on E: Exception do
    begin
      Err := E.Message;
      FreeAndNil(FProc);
      Exit;
    end;
  end;
  {$IFDEF WINDOWS}
  GuardWinProcess(FProc.ProcessHandle);
  {$ENDIF}
  FStarted := Now;
  FActive := GetTickCount64;
  FLastOut := '';
  Result := True;
end;

procedure TCamRecorder.SignalStop;
var
  q: string;
begin
  FWanted := False;
  FRetryAt := 0;
  if (FProc = nil) or FSignaled or not FProc.Running then
    Exit;
  q := 'q';
  try
    FProc.Input.Write(q[1], 1);
  except
  end;
  FSignaled := True;
end;

procedure TCamRecorder.Stop;
var
  t: QWord;
  buf: array[0..4095] of Byte;
begin
  FWanted := False;
  FRetryAt := 0;
  if FProc = nil then
    Exit;
  if FProc.Running then
  begin
    // phím q: ffmpeg ghi nốt và đóng tệp MP4 đúng chuẩn
    SignalStop;
    t := GetTickCount64;
    while FProc.Running and (GetTickCount64 - t < 5000) do
    begin
      if FProc.Output.NumBytesAvailable > 0 then
        FProc.Output.Read(buf, SizeOf(buf));
      Sleep(50);
    end;
    if FProc.Running then
      FProc.Terminate(0);
  end;
  FreeAndNil(FProc);
  FSignaled := False;
end;

{ ───────── dò kênh ───────── }

type
  TChanShared = class
    Lock: TCriticalSection;
    Urls: array of string;
    Found: TChanFound;
    Next, Done: Integer;
    CancelPtr: PBoolean;
  end;

  TChanWorker = class(TThread)
  private
    FSh: TChanShared;
  protected
    procedure Execute; override;
  public
    constructor Create(Sh: TChanShared);
  end;

constructor TChanWorker.Create(Sh: TChanShared);
begin
  FSh := Sh;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TChanWorker.Execute;
var
  i: Integer;
  ok: Boolean;
begin
  while not FSh.CancelPtr^ do
  begin
    FSh.Lock.Enter;
    i := FSh.Next;
    Inc(FSh.Next);
    FSh.Lock.Leave;
    if i > High(FSh.Urls) then
      Break;
    ok := (FSh.Urls[i] <> '') and ProbeStream(FSh.Urls[i]).Ok;
    FSh.Lock.Enter;
    FSh.Found[i] := ok;
    Inc(FSh.Done);
    FSh.Lock.Leave;
  end;
end;

function DetectChannels(UrlOf: TChanUrlFunc; MaxCh: Integer; var Progress: Integer; var Cancel: Boolean): TChanFound;
var
  sh: TChanShared;
  w: array of TChanWorker;
  i: Integer;
  alive: Boolean;
begin
  Result := nil;
  if MaxCh < 1 then
    Exit;
  sh := TChanShared.Create;
  sh.Lock := TCriticalSection.Create;
  try
    SetLength(sh.Urls, MaxCh);
    SetLength(sh.Found, MaxCh);
    for i := 0 to MaxCh - 1 do
      sh.Urls[i] := UrlOf(i + 1);
    sh.CancelPtr := @Cancel;
    SetLength(w, Min(8, MaxCh));
    for i := 0 to High(w) do
      w[i] := TChanWorker.Create(sh);
    repeat
      Sleep(150);
      Progress := sh.Done * 100 div MaxCh;
      alive := False;
      for i := 0 to High(w) do
        if not w[i].Finished then
          alive := True;
    until not alive;
    for i := 0 to High(w) do
    begin
      w[i].WaitFor;
      w[i].Free;
    end;
    Result := sh.Found;
  finally
    sh.Lock.Free;
    sh.Free;
  end;
end;

{ ───────── chụp ảnh / xem toàn màn hình / kiểm tra luồng ───────── }

function Snapshot(const Url, Dst: string; out Err: string): Boolean;
var
  args: array of string;
  a: TStringArray;
  i: Integer;
  o: string;
begin
  Err := '';
  if FFmpegExe = '' then
  begin
    Err := _('Chưa có ffmpeg.');
    Exit(False);
  end;
  if ExtractFileDir(Dst) <> '' then
    ForceDirectories(ExtractFileDir(Dst));
  args := ['-hide_banner', '-loglevel', 'error', '-y'];
  a := InputArgs(Url);
  for i := 0 to High(a) do
  begin
    SetLength(args, Length(args) + 1);
    args[High(args)] := a[i];
  end;
  SetLength(args, Length(args) + 4);
  args[High(args) - 3] := '-frames:v';
  args[High(args) - 2] := '1';
  args[High(args) - 1] := '-q:v';
  args[High(args)] := '2';
  SetLength(args, Length(args) + 1);
  args[High(args)] := Dst;
  Result := (RunCapture(FFmpegExe, args, o, 20000) = 0) and FileExists(Dst);
  if not Result then
    Err := FriendlyErr(o);
end;

function OpenFullView(const Url, Title: string; out Err: string): Boolean;
var
  p: TProcess;
begin
  Err := '';
  Result := False;
  if FFplayExe = '' then
  begin
    Err := _('Chưa có ffplay (đi kèm ffmpeg).');
    Exit;
  end;
  p := TProcess.Create(nil);
  try
    p.Executable := FFplayExe;
    p.Parameters.AddStrings(['-hide_banner', '-loglevel', 'error', '-fflags', 'nobuffer', '-flags', 'low_delay',
      '-framedrop', '-window_title', Title]);
    if StartsText('rtsp', Url) then
      p.Parameters.AddStrings(['-rtsp_transport', 'tcp']);
    p.Parameters.Add(Url);
    p.Options := [poNoConsole];
    try
      p.Execute;
      Result := True;
    except
      on E: Exception do
        Err := E.Message;
    end;
  finally
    p.Free;   // ffplay chạy tiếp độc lập
  end;
end;

function ProbeStream(const Url: string): TStreamInfo;
var
  o, rate: string;
  d: TJSONData;
  arr: TJSONArray;
  i, k: Integer;
  st: TJSONObject;
  args: array of string;
begin
  Result := Default(TStreamInfo);
  if FFprobeExe = '' then
  begin
    Result.Err := _('Chưa có ffprobe (đi kèm ffmpeg).');
    Exit;
  end;
  if StartsText('rtsp', Url) then
    args := ['-v', 'error', '-rtsp_transport', 'tcp', '-timeout', '6000000', '-show_streams', '-of', 'json', Url]
  else
    args := ['-v', 'error', '-show_streams', '-of', 'json', Url];
  RunCapture(FFprobeExe, args, o, 15000);
  k := Pos('{', o);
  if k = 0 then
  begin
    Result.Err := FriendlyErr(o);
    Exit;
  end;
  try
    d := GetJSON(Copy(o, k, MaxInt));
  except
    Result.Err := FriendlyErr(o);
    Exit;
  end;
  try
    if (d is TJSONObject) and (TJSONObject(d).Find('streams') is TJSONArray) then
    begin
      arr := TJSONArray(TJSONObject(d).Find('streams'));
      for i := 0 to arr.Count - 1 do
        if arr[i] is TJSONObject then
        begin
          st := TJSONObject(arr[i]);
          if (st.Get('codec_type', '') = 'video') and (Result.Codec = '') then
          begin
            Result.Codec := UpperCase(st.Get('codec_name', ''));
            if Result.Codec = 'HEVC' then
              Result.Codec := 'H.265';
            if Result.Codec = 'H264' then
              Result.Codec := 'H.264';
            Result.Width := st.Get('width', 0);
            Result.Height := st.Get('height', 0);
            rate := st.Get('avg_frame_rate', '');
            if (rate = '') or (rate = '0/0') then
              rate := st.Get('r_frame_rate', '');
            if Pos('/', rate) > 0 then
            begin
              if StrToFloatDef(Copy(rate, Pos('/', rate) + 1, 20), 0, DotFmt) > 0 then
                Result.Fps := StrToFloatDef(Copy(rate, 1, Pos('/', rate) - 1), 0, DotFmt) /
                  StrToFloatDef(Copy(rate, Pos('/', rate) + 1, 20), 1, DotFmt);
            end;
          end
          else if st.Get('codec_type', '') = 'audio' then
            Result.Audio := st.Get('codec_name', '');
        end;
    end;
  finally
    d.Free;
  end;
  Result.Ok := Result.Codec <> '';
  if not Result.Ok then
    Result.Err := FriendlyErr(o);
end;

end.
