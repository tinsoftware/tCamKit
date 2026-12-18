{ tCamKit – đọc luồng camera bằng ffmpeg (tiến trình riêng, không liên kết thư viện):
  - TCamStream: ffmpeg giải mã luồng (thường là luồng phụ) → MJPEG qua stdout, luồng nền tách từng ảnh JPEG (FFD8…FFD9),
    giữ ảnh mới nhất; mất kết nối thì tự nối lại (chờ 2 → 4 → 8 … 30 giây). Giao diện hỏi Frame / Seq theo bộ đếm giờ.
  - TCamRecorder: ghi luồng chính ra MP4 cắt đoạn 15 phút (hình chép nguyên – không nén lại, tiếng đổi sang AAC);
    dừng nhẹ bằng phím q để tệp cuối đóng đúng.
  - Snapshot / OpenFullView (ffplay độ trễ thấp) / ProbeStream (ffprobe: mã hóa, độ phân giải, FPS).
  Không phụ thuộc LCL. }
unit tcc_stream;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, SyncObjs;

type
  TStreamState = (ssIdle, ssConnecting, ssLive, ssRetry, ssAuth, ssError);

  TCamStream = class(TThread)
  private
    FUrl: string;
    FFps, FWidth: Integer;
    FLock: TCriticalSection;
    FFrame: TBytes;
    FSeq: Integer;
    FState: TStreamState;
    FErr: string;
    FProc: TProcess;
    FStopFlag: Boolean;
    FLastFrame: QWord;
    procedure SetState(S: TStreamState; const E: string);
    function RunOnce: Boolean;
  protected
    procedure Execute; override;
  public
    { Fps ảnh mỗi giây cho lưới (1–10), Width bề rộng ảnh (0 = giữ nguyên) }
    constructor Create(const AUrl: string; AFps, AWidth: Integer);
    destructor Destroy; override;
    procedure Stop;
    { ảnh JPEG mới nhất (rỗng nếu chưa có); Seq tăng mỗi ảnh mới }
    function Frame(out Seq: Integer): TBytes;
    function State: TStreamState;
    function ErrText: string;
    property Url: string read FUrl;
  end;

  TCamRecorder = class
  private
    FProc: TProcess;
    FDir: string;
    FStarted: TDateTime;
  public
    destructor Destroy; override;
    { ghi Url vào Dir (tự tạo), tên tệp theo ngày giờ; False + Err nếu không chạy được ffmpeg }
    function Start(const Url, Dir: string; out Err: string): Boolean;
    procedure Stop;
    function Running: Boolean;
    property Dir: string read FDir;
    property Started: TDateTime read FStarted;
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
function FriendlyErr(const E: string): string;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  Math, StrUtils, fpjson, jsonparser, tcc_sys, tcc_tools, tcc_i18n, tcc_cams;

function InputArgs(const Url: string): TStringArray;
begin
  if StartsText('rtsp', Url) then
    Result := ['-rtsp_transport', 'tcp', '-timeout', '6000000', '-i', Url]
  else
    Result := ['-i', Url];
end;

function FriendlyErr(const E: string): string;
var
  l: string;
begin
  l := LowerCase(E);
  if (Pos('401', l) > 0) or (Pos('unauthorized', l) > 0) then
    Result := _('Sai tài khoản hoặc mật khẩu.')
  else if (Pos('404', l) > 0) or (Pos('not found', l) > 0) then
    Result := _('Sai đường dẫn luồng (kênh / luồng không có).')
  else if (Pos('connection refused', l) > 0) then
    Result := _('Camera từ chối kết nối – kiểm tra cổng RTSP và đã bật RTSP chưa.')
  else if (Pos('timed out', l) > 0) or (Pos('timeout', l) > 0) or (Pos('no route', l) > 0) or (Pos('unreachable', l) > 0) then
    Result := _('Không kết nối được – camera tắt, sai địa chỉ IP hoặc khác mạng.')
  else if (Pos('461', l) > 0) or (Pos('unsupported transport', l) > 0) then
    Result := _('Camera không nhận RTSP qua TCP.')
  else if Trim(E) = '' then
    Result := _('Mất kết nối.')
  else
    Result := Trim(RightStr(Trim(E), 160));
end;

{ ───────── TCamStream ───────── }

constructor TCamStream.Create(const AUrl: string; AFps, AWidth: Integer);
begin
  FUrl := AUrl;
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
    FErr := E;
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
  got: Boolean;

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
  vf := 'fps=' + IntToStr(FFps);
  if FWidth > 0 then
    vf := vf + ',scale=' + IntToStr(FWidth) + ':-2';
  p := TProcess.Create(nil);
  try
    p.Executable := FFmpegExe;
    p.Parameters.Add('-hide_banner');
    p.Parameters.Add('-loglevel');
    p.Parameters.Add('error');
    p.Parameters.Add('-nostdin');
    a := InputArgs(FUrl);
    for i := 0 to High(a) do
      p.Parameters.Add(a[i]);
    p.Parameters.AddStrings(['-an', '-vf', vf, '-q:v', '7', '-f', 'mjpeg', 'pipe:1']);
    p.Options := [poUsePipes, poNoConsole];
    FLock.Enter;
    FProc := p;
    FLock.Leave;
    try
      p.Execute;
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
          errs := RightStr(errs + chunk, 2000);
        end;
      end;
      if n = 0 then
      begin
        if not p.Running then
          Break;
        // không ảnh 20 giây → coi như treo, nối lại
        if GetTickCount64 - FLastFrame > 20000 then
        begin
          p.Terminate(0);
          errs := errs + ' timeout';
          Break;
        end;
        Sleep(20);
      end;
    end;
    if p.Running then
      p.Terminate(0);
    Result := got;
    if not FStopFlag then
    begin
      if (Pos('401', errs) > 0) or (Pos('Unauthorized', errs) > 0) then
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
  wait, k: Integer;
begin
  wait := 2;
  while not FStopFlag do
  begin
    SetState(ssConnecting, '');
    if RunOnce then
      wait := 2;
    if FStopFlag then
      Break;
    if State = ssError then
      Break;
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

function TCamRecorder.Running: Boolean;
begin
  Result := (FProc <> nil) and FProc.Running;
end;

function TCamRecorder.Start(const Url, Dir: string; out Err: string): Boolean;
var
  a: TStringArray;
  i: Integer;
begin
  Err := '';
  Stop;
  Result := False;
  if FFmpegExe = '' then
  begin
    Err := _('Chưa có ffmpeg.');
    Exit;
  end;
  FDir := Dir;
  ForceDirectories(Dir);
  FProc := TProcess.Create(nil);
  FProc.Executable := FFmpegExe;
  FProc.Parameters.AddStrings(['-hide_banner', '-loglevel', 'error']);
  a := InputArgs(Url);
  for i := 0 to High(a) do
    FProc.Parameters.Add(a[i]);
  FProc.Parameters.AddStrings(['-map', '0:v:0', '-map', '0:a:0?', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '64k',
    '-f', 'segment', '-segment_time', '900', '-reset_timestamps', '1', '-strftime', '1',
    '-segment_format', 'mp4', '-segment_format_options', 'movflags=+faststart',
    IncludeTrailingPathDelimiter(Dir) + '%Y-%m-%d_%H-%M-%S.mp4']);
  FProc.Options := [poUsePipes, poNoConsole, poStderrToOutPut];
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
  FStarted := Now;
  Result := True;
end;

procedure TCamRecorder.Stop;
var
  t: QWord;
  q: string;
  buf: array[0..4095] of Byte;
begin
  if FProc = nil then
    Exit;
  if FProc.Running then
  begin
    // phím q: ffmpeg ghi nốt và đóng tệp MP4 đúng chuẩn
    q := 'q';
    try
      FProc.Input.Write(q[1], 1);
    except
    end;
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
