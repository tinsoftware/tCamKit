{ tCamKit – gom cảnh báo do CHÍNH camera / đầu ghi phát hiện (chuyển động, vượt hàng rào, xâm nhập vùng, người / xe, che camera,
  mất tín hiệu, ngõ vào báo động) – không tốn CPU máy tính vì thiết bị đã tự phân tích. Chỉ dùng API chính thức / chuẩn mở, CHỈ ĐỌC:
  - Hikvision / Ezviz (ISAPI):  GET /ISAPI/Event/notification/alertStream – luồng multipart, mỗi phần một <EventNotificationAlert>
  - Dahua / KBVision / Imou:    GET /cgi-bin/eventManager.cgi?action=attach&codes=[All]&heartbeat=5 – luồng dòng "Code=…;action=…;index=…"
  - camera ONVIF khác:          CreatePullPointSubscription → PullMessages (WS-BaseNotification, Profile S / T)
  Tài khoản đưa cho curl qua tệp cấu hình tạm quyền 600 (xoá ngay khi curl đã đọc) – không nằm trong danh sách tiến trình.
  Không đăng ký nhận đẩy (push) về máy, không đổi cấu hình phát hiện trên thiết bị – bật / vẽ vùng phát hiện vẫn làm trên thiết bị.
  Nhật ký DataDir/camera-events.jsonl (MCP camera_events, tRec đánh dấu trên thanh thời gian, tCam Gateway ghi theo sự kiện).
  Không LCL. }
unit tcc_events;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, SyncObjs, tcc_cams;

type
  TEvKind = (ekMotion, ekLine, ekIntrusion, ekHuman, ekVehicle, ekTamper, ekVideoLoss, ekAlarmIn, ekOther);

  TCamEvent = record
    T: TDateTime;
    CamId, CamName: string;
    Ch: Integer;          // kênh (từ 1)
    ChName: string;
    Folder: string;       // thư mục ghi của kênh (giống ChanRecDir) – tRec khớp hàng thanh thời gian
    Kind: TEvKind;
    Active: Boolean;      // bắt đầu (True) / kết thúc
    Src, Code: string;    // isapi | dahua | onvif · mã gốc của thiết bị (VMD, VideoMotion, tns1:…)
  end;
  TCamEvents = array of TCamEvent;

  TEvState = (esIdle, esConnecting, esListening, esAuth, esUnsupported, esError);

  { một luồng nghe cho một thiết bị: tự nối lại (2 → 60 giây), sai mật khẩu thì chờ 5 phút (tránh khoá tài khoản) }
  TEventListener = class(TThread)
  private
    FCam: TCamera;
    FLock: TCriticalSection;
    FQueue: TCamEvents;
    FState: TEvState;
    FErr, FMethod: string;
    FStop: Boolean;
    FPid: THandle;
    FLast: TStringList;   // "kênh|loại" = trạng thái:tick – gộp sự kiện lặp (camera gửi lại "đang chuyển động" mỗi giây)
    procedure Push(const E: TCamEvent);
    procedure SetState(S: TEvState; const E: string);
    function RunStream(const Url: string; IsHik: Boolean): Boolean;
    function RunOnvif: Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(const C: TCamera);
    destructor Destroy; override;
    procedure Stop;
    { lấy các sự kiện mới (rỗng nếu không có) }
    function Take: TCamEvents;
    function State: TEvState;
    function ErrText: string;
    property Method: string read FMethod;
    property CamId: string read FCam.Id;
  end;

{ isapi | dahua | onvif theo hãng / thông tin thiết bị }
function EventMethod(const C: TCamera): string;
function EvKindKey(K: TEvKind): string;
function EvKindName(K: TEvKind): string;
function EvKindOfKey(const S: string): TEvKind;
{ tên thư mục ghi của kênh – giống tcc_gateway.ChanRecDir / CamDir }
function EvFolder(const C: TCamera; Ch: Integer): string;

{ bộ phân tích (thuần – kiểm thử được): lấy các khối / dòng hoàn chỉnh ra khỏi Buf, phần dở giữ lại }
function ParseHikAlerts(var Buf: string): TCamEvents;
function ParseDahuaEvents(var Buf: string): TCamEvents;
function ParseOnvifMessages(const Xml: string): TCamEvents;
{ điền thông tin thiết bị (tên, thư mục…) cho sự kiện vừa phân tích }
procedure FillCam(var E: TCamEvent; const C: TCamera);

{ nhật ký }
function EventLogFile: string;
function EventJson(const E: TCamEvent): string;
procedure AppendEventLog(const E: TCamEvent);
{ đọc nhật ký: mới nhất trước, tối đa Limit, từ Since (0 = mọi lúc) }
function ReadEventLog(Since: TDateTime; Limit: Integer): TCamEvents;
{ như trên nhưng chỉ lấy sự kiện trong [Since, UpTo) (UpTo = 0: tới hiện tại) – sự kiện mới hơn UpTo không tính vào Limit;
  đọc cả tệp đã xoay vòng (.1) khi tệp hiện tại chưa đủ }
function ReadEventLogRange(Since, UpTo: TDateTime; Limit: Integer): TCamEvents;
{ dấu kích thước + giờ sửa của nhật ký – không đổi thì khỏi đọc lại }
function EventLogStamp: string;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF} Process, StrUtils, DateUtils, Math, fpjson, jsonparser, tcc_sys, tcc_i18n, tcc_onvif, tcc_stream;

const
  KIND_KEYS: array[TEvKind] of string = ('motion', 'line', 'intrusion', 'human', 'vehicle', 'tamper', 'videoloss', 'alarm', 'other');   {noi18n}

function EvKindKey(K: TEvKind): string;
begin
  Result := KIND_KEYS[K];
end;

function EvKindOfKey(const S: string): TEvKind;
var
  k: TEvKind;
begin
  for k := Low(TEvKind) to High(TEvKind) do
    if SameText(KIND_KEYS[k], S) then
      Exit(k);
  Result := ekOther;
end;

function EvKindName(K: TEvKind): string;
begin
  case K of
    ekMotion: Result := _('Chuyển động');
    ekLine: Result := _('Vượt hàng rào ảo');
    ekIntrusion: Result := _('Xâm nhập vùng');
    ekHuman: Result := _('Phát hiện người');
    ekVehicle: Result := _('Phát hiện xe');
    ekTamper: Result := _('Che / phá camera');
    ekVideoLoss: Result := _('Mất tín hiệu');
    ekAlarmIn: Result := _('Ngõ vào báo động');
  else
    Result := _('Sự kiện khác');
  end;
end;

function EventMethod(const C: TCamera): string;
var
  b: string;
begin
  b := LowerCase(C.Brand);
  if (b = 'hikvision') or (b = 'ezviz') or (b = 'hilook') then   {noi18n}
    Result := 'isapi'   {noi18n}
  else if (b = 'dahua') or (b = 'kbvision') or (b = 'imou') then   {noi18n}
    Result := 'dahua'   {noi18n}
  else
    Result := 'onvif';   {noi18n}
end;

function EvFolder(const C: TCamera; Ch: Integer): string;
begin
  if IsNvr(C) then
    Result := SafeFileName(C.Name + ' - ' + ChanName(C, Ch), 60)
  else
    Result := SafeFileName(C.Name, 60);
end;

procedure FillCam(var E: TCamEvent; const C: TCamera);
begin
  E.CamId := C.Id;
  E.CamName := C.Name;
  if (E.Ch < 1) or not IsNvr(C) then
    E.Ch := IfThen(IsNvr(C), Max(1, E.Ch), ChanNo(C, 0));
  E.ChName := ChanName(C, E.Ch);
  E.Folder := EvFolder(C, E.Ch);
end;

{ ───────── phân tích ───────── }

function NewEv(K: TEvKind; Active: Boolean; Ch: Integer; const Src, Code: string): TCamEvent;
begin
  Result := Default(TCamEvent);
  Result.T := Now;
  Result.Kind := K;
  Result.Active := Active;
  Result.Ch := Ch;
  Result.Src := Src;
  Result.Code := Code;
end;

procedure AddEv(var A: TCamEvents; const E: TCamEvent);
begin
  SetLength(A, Length(A) + 1);
  A[High(A)] := E;
end;

function HikKind(const T, Blk: string): TEvKind;
var
  l: string;
begin
  l := LowerCase(T);
  if (l = 'vmd') or (l = 'motiondetection') then
    Result := ekMotion
  else if l = 'linedetection' then
    Result := ekLine
  else if (l = 'fielddetection') or (l = 'regionentrance') or (l = 'regionexiting') or (l = 'intrusion') then
    Result := ekIntrusion
  else if (l = 'shelteralarm') or (l = 'tamperdetection') or (l = 'scenechangedetection') then
    Result := ekTamper
  else if l = 'videoloss' then
    Result := ekVideoLoss
  else if l = 'io' then
    Result := ekAlarmIn
  else
    Result := ekOther;
  // phân loại mục tiêu của camera AcuSense: <targetType>human|vehicle</targetType>
  l := LowerCase(TagValue(Blk, 'targetType'));
  if (Result in [ekMotion, ekLine, ekIntrusion, ekOther]) and (l <> '') then
    if Pos('human', l) > 0 then
      Result := ekHuman
    else if Pos('vehicle', l) > 0 then
      Result := ekVehicle;
end;

function ParseHikAlerts(var Buf: string): TCamEvents;
var
  p, q: Integer;
  blk, typ, st: string;
  ch: Integer;
  e: TCamEvent;
begin
  Result := nil;
  repeat
    p := Pos('<EventNotificationAlert', Buf);
    if p = 0 then
    begin
      // giữ phần cuối (có thể là đầu khối dở)
      if Length(Buf) > 4096 then
        Delete(Buf, 1, Length(Buf) - 64);
      Exit;
    end;
    q := PosEx('</EventNotificationAlert>', Buf, p);
    if q = 0 then
    begin
      if p > 1 then
        Delete(Buf, 1, p - 1);
      if Length(Buf) > 262144 then   // phòng rác
        Buf := '';
      Exit;
    end;
    blk := Copy(Buf, p, q + Length('</EventNotificationAlert>') - p);
    Delete(Buf, 1, q + Length('</EventNotificationAlert>') - 1);
    typ := Trim(TagValue(blk, 'eventType'));
    st := LowerCase(Trim(TagValue(blk, 'activeState')));
    // đầu ghi đời cũ báo kênh IP là 33, 34… ở channelID – dynChannelID (nếu có) là số kênh người dùng thấy
    ch := StrToIntDef(Trim(TagValue(blk, 'dynChannelID')), 0);
    if ch = 0 then
      ch := StrToIntDef(Trim(TagValue(blk, 'channelID')), 0);
    // nhịp "videoloss inactive" mỗi vài giây là tín hiệu còn sống – không phải sự kiện
    if SameText(typ, 'videoloss') and (st = 'inactive') then
      Continue;
    if typ = '' then
      Continue;
    e := NewEv(HikKind(typ, blk), st <> 'inactive', ch, 'isapi', typ);   {noi18n}
    AddEv(Result, e);
  until False;
end;

function DahuaKind(const Code: string): TEvKind;
var
  l: string;
begin
  l := LowerCase(Code);
  if (l = 'videomotion') or (l = 'smartmotion') then
    Result := ekMotion
  else if l = 'crosslinedetection' then
    Result := ekLine
  else if (l = 'crossregiondetection') or (l = 'leftdetection') then
    Result := ekIntrusion
  else if (l = 'smartmotionhuman') or (Pos('human', l) > 0) or (Pos('facedetection', l) > 0) then
    Result := ekHuman
  else if (l = 'smartmotionvehicle') or (Pos('vehicle', l) > 0) or (Pos('trafficjunction', l) > 0) then
    Result := ekVehicle
  else if (l = 'videoblind') or (l = 'videoabnormaldetection') or (l = 'scenechange') then
    Result := ekTamper
  else if l = 'videoloss' then
    Result := ekVideoLoss
  else if (l = 'alarmlocal') or (l = 'alarmoutput') then
    Result := ekAlarmIn
  else
    Result := ekOther;
end;

function KvOf(const Line, Key: string): string;
var
  p, q: Integer;
begin
  Result := '';
  p := Pos(Key + '=', Line);
  if p = 0 then
    Exit;
  Inc(p, Length(Key) + 1);
  q := PosEx(';', Line, p);
  if q = 0 then
    q := Length(Line) + 1;
  Result := Trim(Copy(Line, p, q - p));
end;

function ParseDahuaEvents(var Buf: string): TCamEvents;
var
  p: Integer;
  ln, code, act: string;
  idx: Integer;
begin
  Result := nil;
  repeat
    p := Pos(#10, Buf);
    if p = 0 then
    begin
      if Length(Buf) > 65536 then
        Buf := '';
      Exit;
    end;
    ln := Trim(Copy(Buf, 1, p - 1));
    Delete(Buf, 1, p);
    if Pos('Code=', ln) = 0 then
      Continue;
    code := KvOf(ln, 'Code');
    act := LowerCase(KvOf(ln, 'action'));
    if SameText(code, 'HeartBeat') or (code = '') then   {noi18n}
      Continue;
    idx := StrToIntDef(KvOf(ln, 'index'), 0);
    // Start / Pulse = bắt đầu · Stop = kết thúc
    AddEv(Result, NewEv(DahuaKind(code), act <> 'stop', idx + 1, 'dahua', code));   {noi18n}
  until False;
end;

function OnvifKind(const Topic: string): TEvKind;
var
  l: string;
begin
  l := LowerCase(Topic);
  if (Pos('people', l) > 0) or (Pos('human', l) > 0) or (Pos('person', l) > 0) then
    Result := ekHuman
  else if (Pos('vehicle', l) > 0) or (Pos('/car', l) > 0) or (Pos(':car', l) > 0) or EndsStr('car', l) and not EndsStr('sdcard', l) then
    Result := ekVehicle
  else if (Pos('linedetector', l) > 0) or (Pos('linecross', l) > 0) then
    Result := ekLine
  else if (Pos('fielddetector', l) > 0) or (Pos('intrusion', l) > 0) then
    Result := ekIntrusion
  else if (Pos('motion', l) > 0) then
    Result := ekMotion
  else if (Pos('tamper', l) > 0) or (Pos('globalscenechange', l) > 0) then
    Result := ekTamper
  else if (Pos('videoloss', l) > 0) or (Pos('signalloss', l) > 0) then
    Result := ekVideoLoss
  else if (Pos('digitalinput', l) > 0) or (Pos('logicalstate', l) > 0) then
    Result := ekAlarmIn
  else
    Result := ekOther;
end;

{ <tt:SimpleItem Name="X" Value="Y"/> trong một khối }
function SimpleItem(const Blk, AName: string): string;
var
  p, q, v: Integer;
  s: string;
begin
  Result := '';
  p := 1;
  repeat
    p := PosEx('SimpleItem', Blk, p);
    if p = 0 then
      Exit;
    q := PosEx('>', Blk, p);
    if q = 0 then
      Exit;
    s := Copy(Blk, p, q - p);
    if Pos('Name="' + AName + '"', s) > 0 then
    begin
      v := Pos('Value="', s);
      if v > 0 then
      begin
        Delete(s, 1, v + 6);
        Exit(Copy(s, 1, Pos('"', s) - 1));
      end;
    end;
    p := q;
  until False;
end;

function DigitsTail(const S: string): Integer;
var
  i: Integer;
begin
  i := Length(S);
  while (i > 0) and (S[i] in ['0'..'9']) do
    Dec(i);
  Result := StrToIntDef(Copy(S, i + 1, 9), 0);
end;

function ParseOnvifMessages(const Xml: string): TCamEvents;
var
  msgs: TStringList;
  i, ch: Integer;
  blk, topic, op, v, src, dataPart: string;
  active: Boolean;
  k: TEvKind;
begin
  Result := nil;
  msgs := TagValues(Xml, 'NotificationMessage');
  try
    for i := 0 to msgs.Count - 1 do
    begin
      blk := msgs[i];
      topic := Trim(TagValue(blk, 'Topic'));
      op := '';
      if Pos('PropertyOperation="', blk) > 0 then
      begin
        op := Copy(blk, Pos('PropertyOperation="', blk) + 19, 12);
        op := Copy(op, 1, Pos('"', op) - 1);
      end;
      // Initialized = bản kê trạng thái lúc đăng ký, không phải sự kiện mới
      if SameText(op, 'Initialized') then
        Continue;
      k := OnvifKind(topic);
      dataPart := TagValue(blk, 'Data');
      v := LowerCase(SimpleItem(dataPart, 'IsMotion'));
      if v = '' then v := LowerCase(SimpleItem(dataPart, 'State'));
      if v = '' then v := LowerCase(SimpleItem(dataPart, 'IsInside'));
      if v = '' then v := LowerCase(SimpleItem(dataPart, 'LogicalState'));
      if v = '' then v := LowerCase(SimpleItem(dataPart, 'Active'));
      active := (v = '') or (v = 'true') or (v = '1');
      src := SimpleItem(TagValue(blk, 'Source'), 'VideoSourceConfigurationToken');
      if src = '' then src := SimpleItem(TagValue(blk, 'Source'), 'VideoSourceToken');
      if src = '' then src := SimpleItem(TagValue(blk, 'Source'), 'Source');
      if src = '' then src := SimpleItem(TagValue(blk, 'Source'), 'InputToken');
      // token có số ở cuối (VideoSource_2 → kênh 2); không số / số 0 → kênh 1
      ch := Max(1, DigitsTail(src));
      if topic = '' then
        Continue;
      AddEv(Result, NewEv(k, active, ch, 'onvif', topic));   {noi18n}
    end;
  finally
    msgs.Free;
  end;
end;

{ ───────── nhật ký ───────── }

function EventLogFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'camera-events.jsonl';   {noi18n}
end;

function EventJson(const E: TCamEvent): string;
var
  o: TJSONObject;
begin
  o := TJSONObject.Create(['t', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', E.T), 'device', E.CamName, 'deviceId', E.CamId,
    'ch', E.Ch, 'channel', E.ChName, 'folder', E.Folder, 'kind', EvKindKey(E.Kind), 'active', E.Active, 'src', E.Src, 'code', E.Code]);
  try
    Result := o.AsJSON;
  finally
    o.Free;
  end;
end;

var
  GLogLock: TCriticalSection;

procedure AppendEventLog(const E: TCamEvent);
var
  f: TextFile;
  fn: string;
begin
  fn := EventLogFile;
  GLogLock.Enter;
  try
    try
      ForceDirectories(ExtractFilePath(fn));
      // xoay vòng: quá 5 MB → giữ một bản cũ .1
      if FileExists(fn) and (FileSizeOf(fn) > 5 * 1024 * 1024) then
      begin
        SysUtils.DeleteFile(fn + '.1');
        RenameFile(fn, fn + '.1');
      end;
      AssignFile(f, fn);
      if FileExists(fn) then
        Append(f)
      else
        Rewrite(f);
      WriteLn(f, EventJson(E));
      CloseFile(f);
    except
    end;
  finally
    GLogLock.Leave;
  end;
end;

function ParseIso(const S: string; out T: TDateTime): Boolean;
begin
  Result := TryEncodeDateTime(StrToIntDef(Copy(S, 1, 4), 0), StrToIntDef(Copy(S, 6, 2), 0), StrToIntDef(Copy(S, 9, 2), 0),
    StrToIntDef(Copy(S, 12, 2), 0), StrToIntDef(Copy(S, 15, 2), 0), StrToIntDef(Copy(S, 18, 2), 0), 0, T);
end;

function ReadLogFile(const FN: string; Since, UpTo: TDateTime; Limit: Integer; var Res: TCamEvents): Boolean;
var
  L: TStringList;
  i: Integer;
  d: TJSONData;
  o: TJSONObject;
  e: TCamEvent;
begin
  Result := True;   // True = có thể còn cũ hơn ở tệp trước
  if not FileExists(FN) then
    Exit;
  L := TStringList.Create;
  try
    GLogLock.Enter;
    try
      try
        L.LoadFromFile(FN);
      except
      end;
    finally
      GLogLock.Leave;
    end;
    for i := L.Count - 1 downto 0 do
    begin
      if (Limit > 0) and (Length(Res) >= Limit) then
        Exit(False);
      try
        d := GetJSON(L[i]);
      except
        Continue;
      end;
      try
        if not (d is TJSONObject) then
          Continue;
        o := TJSONObject(d);
        e := Default(TCamEvent);
        if not ParseIso(o.Get('t', ''), e.T) then
          Continue;
        if (Since > 0) and (e.T < Since) then
          Exit(False);   // tệp ghi theo thời gian – cũ hơn thì dừng
        if (UpTo > 0) and (e.T >= UpTo) then
          Continue;
        e.CamName := o.Get('device', '');
        e.CamId := o.Get('deviceId', '');
        e.Ch := o.Get('ch', 0);
        e.ChName := o.Get('channel', '');
        e.Folder := o.Get('folder', '');
        e.Kind := EvKindOfKey(o.Get('kind', ''));
        e.Active := o.Get('active', True);
        e.Src := o.Get('src', '');
        e.Code := o.Get('code', '');
        AddEv(Res, e);
      finally
        d.Free;
      end;
    end;
  finally
    L.Free;
  end;
end;

function ReadEventLogRange(Since, UpTo: TDateTime; Limit: Integer): TCamEvents;
begin
  Result := nil;
  if ReadLogFile(EventLogFile, Since, UpTo, Limit, Result) then
    ReadLogFile(EventLogFile + '.1', Since, UpTo, Limit, Result);
end;

function ReadEventLog(Since: TDateTime; Limit: Integer): TCamEvents;
begin
  Result := ReadEventLogRange(Since, 0, Limit);
end;

function EventLogStamp: string;
var
  sr: TSearchRec;
begin
  Result := '';
  if FindFirst(EventLogFile, faAnyFile, sr) = 0 then
  begin
    Result := IntToStr(sr.Size) + '@' + IntToStr(sr.Time);
    SysUtils.FindClose(sr);
  end;
end;

{ ───────── luồng nghe ───────── }

constructor TEventListener.Create(const C: TCamera);
begin
  FCam := C;
  FLock := TCriticalSection.Create;
  FLast := TStringList.Create;
  FMethod := EventMethod(C);
  FState := esIdle;
  inherited Create(False);
end;

destructor TEventListener.Destroy;
begin
  Stop;
  WaitFor;
  FLock.Free;
  FLast.Free;
  inherited Destroy;
end;

procedure TEventListener.Stop;
begin
  FStop := True;
  Terminate;
end;

procedure TEventListener.Push(const E: TCamEvent);
var
  x: TCamEvent;
  key, v: string;
  now1: QWord;
begin
  x := E;
  FillCam(x, FCam);
  // cùng kênh, cùng loại, cùng trạng thái trong 10 giây → bỏ (chỉ ghi lúc bắt đầu / kết thúc và nhắc lại mỗi 10 giây)
  key := IntToStr(x.Ch) + '|' + EvKindKey(x.Kind);
  now1 := GetTickCount64;
  v := FLast.Values[key];
  if (v <> '') and ((v[1] = '1') = x.Active) and (now1 - StrToQWordDef(Copy(v, 3, 20), 0) < 10000) then
    Exit;
  FLast.Values[key] := IfThen(x.Active, '1', '0') + ':' + IntToStr(now1);
  FLock.Enter;
  try
    if Length(FQueue) < 1000 then
      AddEv(FQueue, x);
  finally
    FLock.Leave;
  end;
end;

function TEventListener.Take: TCamEvents;
begin
  FLock.Enter;
  try
    Result := FQueue;
    FQueue := nil;
  finally
    FLock.Leave;
  end;
end;

procedure TEventListener.SetState(S: TEvState; const E: string);
begin
  FLock.Enter;
  try
    FState := S;
    FErr := E;
  finally
    FLock.Leave;
  end;
end;

function TEventListener.State: TEvState;
begin
  FLock.Enter;
  try
    Result := FState;
  finally
    FLock.Leave;
  end;
end;

function TEventListener.ErrText: string;
begin
  FLock.Enter;
  try
    Result := FErr;
  finally
    FLock.Leave;
  end;
end;

{ trang quản trị của thiết bị: cổng lấy từ địa chỉ ONVIF đã lưu (cùng máy) nếu có – nhiều nơi đổi cổng web khác 80;
  không có thì cổng web mặc định của hãng }
function HttpBase(const C: TCamera): string;
var
  bi, port, op: Integer;
  sch, u, pw, h, path: string;
begin
  bi := BrandIndex(C.Brand);
  port := 80;
  if (bi >= 0) and (BRANDS[bi].HttpPort > 0) then
    port := BRANDS[bi].HttpPort;
  if (C.Onvif <> '') and SplitUrl(C.Onvif, sch, u, pw, h, op, path) and SameText(h, C.Host) then
    port := IfThen(op > 0, op, 80);
  Result := 'http://' + C.Host + IfThen(port = 80, '', ':' + IntToStr(port));   {noi18n}
end;

{ curl đọc luồng sự kiện (multipart / dòng) không giới hạn thời gian; trả False khi ngắt }
function TEventListener.RunStream(const Url: string; IsHik: Boolean): Boolean;
var
  p: TProcess;
  cfg, buf, chunk, errs, codeMark: string;
  sl: TStringList;
  b: array[0..16383] of Byte;
  n, i, code: Integer;
  ev: TCamEvents;
  t0: QWord;
  gotData: Boolean;
begin
  Result := False;
  cfg := UniqueTempFile('tcce', '.cfg');
  sl := TStringList.Create;
  try
    sl.Add('user = "' + StringReplace(StringReplace(FCam.User + ':' + FCam.Pass, '\', '\\', [rfReplaceAll]), '"', '\"', [rfReplaceAll]) + '"');   {noi18n}
    if not WritePrivateFile(cfg, sl.Text) then   // tên đã có (người khác tạo sẵn) → không để curl đọc tệp lạ
      Exit;
  finally
    sl.Free;
  end;
  codeMark := #10'__TCC_HTTP_CODE__';   {noi18n}
  p := TProcess.Create(nil);
  try
    p.Executable := CurlExe;
    p.Parameters.AddStrings(['-s', '-N', '--anyauth', '-K', cfg, '--connect-timeout', '6', '-w', codeMark + '%{http_code}', Url]);   {noi18n}
    p.Options := [poUsePipes, poNoConsole];
    try
      ExecuteGuarded(p);   // curl -N nghe mãi: chết theo app / Gateway
    except
      on E: Exception do
      begin
        SysUtils.DeleteFile(cfg);
        SetState(esError, E.Message);
        Exit;
      end;
    end;
    FPid := p.ProcessID;
    buf := '';
    errs := '';
    t0 := GetTickCount64;
    gotData := False;
    SetState(esListening, '');
    while not FStop do
    begin
      // curl đã đọc tệp cấu hình ngay khi chạy – xoá sớm, không để mật khẩu nằm trên ổ
      if (cfg <> '') and (GetTickCount64 - t0 > 1500) then
      begin
        SysUtils.DeleteFile(cfg);
        cfg := '';
      end;
      n := 0;
      if p.Output.NumBytesAvailable > 0 then
      begin
        n := p.Output.Read(b, SizeOf(b));
        if n > 0 then
        begin
          SetString(chunk, PChar(@b[0]), n);
          gotData := True;
          buf := buf + chunk;
          errs := RightStr(errs + chunk, 200);
          if IsHik then
            ev := ParseHikAlerts(buf)
          else
            ev := ParseDahuaEvents(buf);
          for i := 0 to High(ev) do
            Push(ev[i]);
        end;
      end;
      if p.Stderr.NumBytesAvailable > 0 then
        p.Stderr.Read(b, SizeOf(b));
      if n = 0 then
      begin
        if not p.Running then
          Break;
        Sleep(50);
      end;
    end;
    if p.Running then
      p.Terminate(0);
    // mã HTTP ở cuối (curl -w) khi luồng kết thúc
    code := 0;
    i := Pos('__TCC_HTTP_CODE__', errs);
    if i > 0 then
      code := StrToIntDef(Trim(Copy(errs, i + 17, 4)), 0);
    if not FStop then
      if code = 401 then
        SetState(esAuth, _('Sai tài khoản hoặc mật khẩu.'))
      else if (code = 404) or (code = 403) or (code = 501) then
        SetState(esUnsupported, Format(_('Thiết bị không cung cấp luồng sự kiện (HTTP %d).'), [code]))
      else
        SetState(esError, IfThen(gotData, _('Mất kết nối luồng sự kiện.'), _('Không kết nối được trang quản trị của thiết bị.')));
    Result := gotData;
  finally
    if cfg <> '' then
      SysUtils.DeleteFile(cfg);
    FPid := 0;
    p.Free;
  end;
end;

{ ONVIF PullPoint: tạo đăng ký, kéo sự kiện mỗi lần chờ tới 10 giây, gia hạn ~ mỗi 50 giây }
function TEventListener.RunOnvif: Boolean;
var
  xa, evUrl, sub, r, err, hdr: string;
  blocks: TStringList;
  i: Integer;
  ev: TCamEvents;
  renewAt: QWord;
  got: Boolean;
begin
  Result := False;
  got := False;
  xa := FCam.Onvif;
  if xa = '' then
    xa := OnvifDefaultXAddr(FCam.Host);
  if not SoapEx(xa, FCam.User, FCam.Pass, '', '<tds:GetCapabilities><tds:Category>Events</tds:Category></tds:GetCapabilities>', r, err, 8) then
  begin
    if err = _('Sai tài khoản hoặc mật khẩu (hoặc giờ trên camera lệch quá nhiều).') then
      SetState(esAuth, err)
    else
      SetState(esError, err);
    Exit;
  end;
  evUrl := '';
  blocks := TagValues(r, 'Events');
  try
    for i := 0 to blocks.Count - 1 do
      if (evUrl = '') and (TagValue(blocks[i], 'XAddr') <> '') then
        evUrl := Trim(TagValue(blocks[i], 'XAddr'));
  finally
    blocks.Free;
  end;
  if evUrl = '' then
  begin
    SetState(esUnsupported, _('Thiết bị ONVIF không có dịch vụ sự kiện.'));
    Exit;
  end;
  if not SoapEx(evUrl, FCam.User, FCam.Pass,
    '<wsa:Action>http://www.onvif.org/ver10/events/wsdl/EventPortType/CreatePullPointSubscriptionRequest</wsa:Action><wsa:To>' + XmlEscape(evUrl) + '</wsa:To>',   {noi18n}
    '<tev:CreatePullPointSubscription><tev:InitialTerminationTime>PT120S</tev:InitialTerminationTime></tev:CreatePullPointSubscription>', r, err, 8) then   {noi18n}
  begin
    SetState(esUnsupported, err);
    Exit;
  end;
  sub := Trim(TagValue(TagValue(r, 'SubscriptionReference'), 'Address'));
  if sub = '' then
    sub := evUrl;
  SetState(esListening, '');
  renewAt := GetTickCount64 + 50000;
  while not FStop do
  begin
    hdr := '<wsa:Action>http://www.onvif.org/ver10/events/wsdl/PullPointSubscription/PullMessagesRequest</wsa:Action><wsa:To>' + XmlEscape(sub) + '</wsa:To>';   {noi18n}
    if not SoapEx(sub, FCam.User, FCam.Pass, hdr,
      '<tev:PullMessages><tev:Timeout>PT5S</tev:Timeout><tev:MessageLimit>50</tev:MessageLimit></tev:PullMessages>', r, err, 8) then   {noi18n}
    begin
      SetState(esError, err);
      Break;
    end;
    got := True;
    ev := ParseOnvifMessages(r);
    for i := 0 to High(ev) do
      Push(ev[i]);
    if GetTickCount64 > renewAt then
    begin
      SoapEx(sub, FCam.User, FCam.Pass,
        '<wsa:Action>http://docs.oasis-open.org/wsn/bw-2/SubscriptionManager/RenewRequest</wsa:Action><wsa:To>' + XmlEscape(sub) + '</wsa:To>',   {noi18n}
        '<wsnt:Renew><wsnt:TerminationTime>PT120S</wsnt:TerminationTime></wsnt:Renew>', r, err, 8);   {noi18n}
      renewAt := GetTickCount64 + 50000;
    end;
  end;
  // huỷ đăng ký khi dừng (không bắt buộc – hết hạn tự huỷ)
  if FStop then
    SoapEx(sub, FCam.User, FCam.Pass,
      '<wsa:Action>http://docs.oasis-open.org/wsn/bw-2/SubscriptionManager/UnsubscribeRequest</wsa:Action><wsa:To>' + XmlEscape(sub) + '</wsa:To>',   {noi18n}
      '<wsnt:Unsubscribe/>', r, err, 4);   {noi18n}
  Result := got;
end;

procedure TEventListener.Execute;
var
  wait, k: Integer;
  ok: Boolean;
begin
  wait := 2;
  while not FStop do
  begin
    SetState(esConnecting, '');
    if (FCam.Host = '') then
    begin
      SetState(esUnsupported, _('Thiết bị chưa có địa chỉ IP.'));
      Break;
    end;
    // lỗi lạ (JSON / XML hỏng, hết bộ nhớ tạm…) không được kết thúc luồng âm thầm – sự kiện camera sẽ ngừng tới khi mở lại app
    try
      if FMethod = 'isapi' then   {noi18n}
        ok := RunStream(HttpBase(FCam) + '/ISAPI/Event/notification/alertStream', True)   {noi18n}
      else if FMethod = 'dahua' then   {noi18n}
        ok := RunStream(HttpBase(FCam) + '/cgi-bin/eventManager.cgi?action=attach&codes=%5BAll%5D&heartbeat=5', False)   {noi18n}
      else
        ok := RunOnvif;
    except
      on E: Exception do
      begin
        ok := False;
        SetState(esError, ScrubSecrets(E.Message));
      end;
    end;
    if FStop then
      Break;
    if State = esUnsupported then
      wait := 600   // thiết bị không có – thử lại thưa
    else if State = esAuth then
      wait := 300   // sai mật khẩu – thưa, tránh khoá tài khoản
    else if ok then
      wait := 2
    else
      wait := Min(60, wait * 2);
    for k := 1 to wait * 10 do
    begin
      if FStop then
        Break;
      Sleep(100);
    end;
  end;
  SetState(esIdle, ErrText);
end;

initialization
  GLogLock := TCriticalSection.Create;

finalization
  GLogLock.Free;

end.
