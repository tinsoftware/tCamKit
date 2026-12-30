{ tCamKit – máy chủ MCP (Model Context Protocol, JSON-RPC 2.0 qua stdio: "tCamKit-cli --mcp") cho trợ lý AI (Claude Desktop,
  Claude Code, Cursor…) – khuôn tFolderAudit (tfa_mcp.pas), skill tkit-link mục 7a. Không LCL.
  Công cụ CHỈ ĐỌC: danh sách thiết bị, tình trạng trực tuyến, bản ghi đã lưu, sự kiện tCam Gateway, chụp ảnh một kênh, dò camera
  trong mạng, ước tính ổ cứng, đường dẫn RTSP theo hãng. Không thêm / sửa / xoá camera, không đổi cấu hình thiết bị.
  Bảo mật (đã chốt – thông tin camera là dữ liệu cá nhân): KHÔNG BAO GIỜ trả mật khẩu / tài khoản / đường dẫn có mật khẩu – mọi
  đường dẫn qua MaskUrl; chỉ báo "has_password". Kiểm tra trực tuyến chỉ mở kết nối TCP, không đăng nhập. Nhật ký mcp-log.csv
  (giờ · công cụ · kết quả – không ghi tham số có thể chứa dữ liệu cá nhân ngoài tên công cụ). }
unit tcc_mcp;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ xử lý một thông điệp JSON-RPC (hoặc lô); '' = không cần trả lời (thông báo) }
function McpHandle(const Body: string): string;
{ vòng stdio: đọc từng dòng JSON ở stdin, ghi trả lời một dòng ở stdout (stdout chỉ có JSON) }
procedure RunMcpStdio;
{ đoạn cấu hình mcpServers để dán tay (Exe = đường dẫn tCamKit-cli) }
function McpConfigSnippet(const Exe: string): string;

implementation

uses
  {$IFDEF UNIX}BaseUnix,{$ENDIF} StrUtils, Math, DateUtils, fpjson, jsonparser, base64,
  tcc_brand, tcc_sys, tcc_cams, tcc_stream, tcc_onvif, tcc_timeline, tcc_tools, tcc_events, tcc_health, tcc_lock, tcc_gateway, tcc_audit;

const
  PROTO_VERSIONS: array[0..2] of string = ('2025-06-18', '2025-03-26', '2024-11-05');   {noi18n}
  MAX_ROWS = 500;

type
  EMcpError = class(Exception);

{ ───────── tiện ích JSON ───────── }

function JStr(O: TJSONObject; const K: string; const Def: string = ''): string;
var
  d: TJSONData;
begin
  Result := Def;
  if O = nil then
    Exit;
  d := O.Find(K);
  if (d <> nil) and not (d.JSONType in [jtNull, jtObject, jtArray]) then
    Result := d.AsString;
end;

function JInt(O: TJSONObject; const K: string; Def: Integer): Integer;
var
  d: TJSONData;
begin
  Result := Def;
  if O = nil then
    Exit;
  d := O.Find(K);
  if d = nil then
    Exit;
  if d.JSONType = jtNumber then
    Result := d.AsInteger
  else if d.JSONType = jtString then
    Result := StrToIntDef(d.AsString, Def);
end;

function JNum(O: TJSONObject; const K: string; Def: Double): Double;
var
  d: TJSONData;
begin
  Result := Def;
  if O = nil then
    Exit;
  d := O.Find(K);
  if d = nil then
    Exit;
  if d.JSONType = jtNumber then
    Result := d.AsFloat
  else if d.JSONType = jtString then
    Result := StrToFloatDef(d.AsString, Def, DotFmt);
end;

function JBool(O: TJSONObject; const K: string; Def: Boolean): Boolean;
var
  d: TJSONData;
begin
  Result := Def;
  if O = nil then
    Exit;
  d := O.Find(K);
  if (d <> nil) and (d.JSONType = jtBoolean) then
    Result := d.AsBoolean;
end;

function IsoTime(T: TDateTime): string;
begin
  Result := FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', T);   {noi18n}
end;

procedure McpLog(const Tool, Res: string);
var
  f: TextFile;
  fn: string;
begin
  fn := IncludeTrailingPathDelimiter(DataDir) + 'mcp-log.csv';   {noi18n}
  try
    ForceDirectories(DataDir);
    AssignFile(f, fn);
    if FileExists(fn) then
      Append(f)
    else
    begin
      Rewrite(f);
      WriteLn(f, 'time;tool;result');   {noi18n}
    end;
    WriteLn(f, NowStamp + ';' + Tool + ';' + StringReplace(Res, ';', ',', [rfReplaceAll]));
    CloseFile(f);
  except
  end;
end;

{ ───────── thiết bị ───────── }

function FindDevice(const A: TCameras; const Key: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  if Key = '' then
    Exit;
  for i := 0 to High(A) do
    if (A[i].Id = Key) or SameText(A[i].Name, Key) then
      Exit(i);
  // số thứ tự (1 = thiết bị đầu)
  i := StrToIntDef(Key, 0);
  if (i >= 1) and (i <= Length(A)) then
    Result := i - 1;
end;

function NeedDevice(const A: TCameras; Args: TJSONObject; out C: TCamera): Integer;
var
  k: string;
begin
  k := JStr(Args, 'device');
  Result := FindDevice(A, k);
  if Result < 0 then
    raise EMcpError.CreateFmt('device "%s" not found – call list_devices for ids / names', [k]);   {noi18n}
  C := A[Result];
end;

function DeviceJson(const C: TCamera): TJSONObject;
var
  chans: TJSONArray;
  i, ch: Integer;
  alts: TJSONArray;
begin
  // không có User / Pass / Url có mật khẩu – chỉ báo có mật khẩu hay không
  Result := TJSONObject.Create(['id', C.Id, 'name', C.Name, 'site', C.Site, 'brand', C.Brand, 'brand_name', BrandName(C.Brand),
    'host', C.Host, 'port', C.Port, 'is_nvr', IsNvr(C), 'channel_count', ChanCount(C),
    'has_password', C.Pass <> '', 'playback_supported', CanPlayback(C), 'onvif', C.Onvif <> '']);
  if C.Serial <> '' then
    Result.Add('serial', C.Serial);
  alts := TJSONArray.Create;
  for i := 0 to High(C.Alt) do
    alts.Add(TJSONObject.Create(['address', C.Alt[i], 'kind', PathKind(C.Alt[i])]));
  Result.Add('backup_addresses', alts);
  chans := TJSONArray.Create;
  for i := 0 to ChanCount(C) - 1 do
  begin
    ch := ChanNo(C, i);
    if ChanPrivate(C, ch) then
      Continue;   // kênh riêng tư (0.9): trợ lý AI không bao giờ thấy
    chans.Add(TJSONObject.Create(['channel', ch, 'name', ChanName(C, ch), 'hidden', ChanHidden(C, ch)]));
  end;
  Result.Add('channels', chans);
  Result.Add('main_stream_masked', MaskUrl(StreamUrlCh(C, ChanNo(C, 0), True)));
end;

function ToolListDevices(Args: TJSONObject): TJSONObject;
var
  a: TCameras;
  arr: TJSONArray;
  sites: TJSONArray;
  i: Integer;
  site: string;
  s: TStrArr;
begin
  a := LoadCams;
  site := JStr(Args, 'site');
  arr := TJSONArray.Create;
  for i := 0 to High(a) do
    if (site = '') or SameText(a[i].Site, site) then
      arr.Add(DeviceJson(a[i]));
  sites := TJSONArray.Create;
  s := SiteList(a);
  for i := 0 to High(s) do
    sites.Add(s[i]);
  Result := TJSONObject.Create(['count', arr.Count, 'locked', CamsLocked]);
  Result.Add('sites', sites);
  Result.Add('devices', arr);
  if CamsLocked then
    Result.Add('note', 'The camera list on this computer could not be decrypted (copied from another computer?) – open tCamKit to restore a backup.');   {noi18n}
end;

{ trực tuyến: chỉ mở kết nối TCP tới địa chỉ chính rồi các địa chỉ dự phòng – không đăng nhập }
function ToolDeviceStatus(Args: TJSONObject): TJSONObject;
var
  a: TCameras;
  arr: TJSONArray;
  i, k, r, on1: Integer;
  urls, labels: TStrArr;
  o: TJSONObject;
  key, path: string;
begin
  a := LoadCams;
  key := JStr(Args, 'device');
  arr := TJSONArray.Create;
  on1 := 0;
  for i := 0 to High(a) do
  begin
    if (key <> '') and (FindDevice(a, key) <> i) then
      Continue;
    urls := StreamUrlsCh(a[i], ChanNo(a[i], 0), False, labels);
    r := -1;
    path := '';
    for k := 0 to High(urls) do
    begin
      r := UrlReachable(urls[k], 2500);
      if r = 1 then
      begin
        path := labels[k];
        Break;
      end;
    end;
    if r = 1 then
      Inc(on1);
    o := TJSONObject.Create(['id', a[i].Id, 'name', a[i].Name, 'site', a[i].Site,
      'status', IfThen(r = 1, 'online', IfThen(r = 0, 'offline', 'unknown'))]);   {noi18n}
    if path <> '' then
      o.Add('path', path);
    arr.Add(o);
    if arr.Count >= MAX_ROWS then
      Break;
  end;
  if (key <> '') and (arr.Count = 0) then
  begin
    arr.Free;
    raise EMcpError.CreateFmt('device "%s" not found', [key]);   {noi18n}
  end;
  Result := TJSONObject.Create(['checked', arr.Count, 'online', on1,
    'method', 'TCP connect to the stream port only (no login)']);   {noi18n}
  Result.Add('devices', arr);
end;

function RecRoot(Args: TJSONObject): string;
begin
  Result := JStr(Args, 'folder');
  if Result = '' then
    Result := DefaultOutputDir;
end;

{ kênh riêng tư (0.9): tên thư mục ghi + tên kênh kiểu Gateway ("Camera - Kênh 2") – trợ lý AI không thấy bản ghi / sự kiện của chúng }
function CmpTimeDesc(List: TStringList; I1, I2: Integer): Integer;
begin
  Result := CompareValue(PtrInt(List.Objects[I2]), PtrInt(List.Objects[I1]));
end;

function PrivateNames: TStringList;
var
  a: TCameras;
  i, k, ch: Integer;
begin
  Result := TStringList.Create;
  Result.CaseSensitive := False;
  Result.Sorted := True;
  Result.Duplicates := dupIgnore;
  a := LoadCams;
  for i := 0 to High(a) do
    for k := 0 to ChanCount(a[i]) - 1 do
    begin
      ch := ChanNo(a[i], k);
      if not ChanPrivate(a[i], ch) then
        Continue;
      Result.Add(ExtractFileName(ExcludeTrailingPathDelimiter(ChanRecDir('x', a[i], ch))));
      Result.Add(a[i].Name + ' - ' + ChanName(a[i], ch));
      if not IsNvr(a[i]) then
        Result.Add(a[i].Name);
      Result.Add('id:' + a[i].Id + '#' + IntToStr(ch));
    end;
end;

function ToolRecordings(Args: TJSONObject): TJSONObject;
var
  priv: TStringList;
  root, cam, dir, date: string;
  folders, days: TStrArr;
  arr, darr: TJSONArray;
  segs: TSegs;
  i, k, nVid, nImg: Integer;
  sz: Int64;
  day: TDateTime;
  t0, t1: TDateTime;
  o: TJSONObject;
begin
  root := RecRoot(Args);
  cam := JStr(Args, 'camera');
  date := JStr(Args, 'date');
  priv := PrivateNames;
  try
  if (cam <> '') and (priv.IndexOf(ExtractFileName(ExcludeTrailingPathDelimiter(cam))) >= 0) then
    raise EMcpError.CreateFmt('no recordings folder for camera "%s" – call recordings without camera to list folders', [cam]);   {noi18n}
  Result := TJSONObject.Create(['folder', root]);
  if cam = '' then
  begin
    // tóm tắt mọi camera: số ngày, ngày gần nhất, số đoạn, dung lượng
    folders := CamFolders(root);
    arr := TJSONArray.Create;
    for i := 0 to High(folders) do
    begin
      if priv.IndexOf(folders[i]) >= 0 then
        Continue;
      dir := IncludeTrailingPathDelimiter(root) + folders[i];
      days := SegDays(dir);
      segs := ListSegs(dir, 0);
      sz := 0;
      nVid := 0;
      nImg := 0;
      for k := 0 to High(segs) do
      begin
        Inc(sz, segs[k].Size);
        if segs[k].IsImage then
          Inc(nImg)
        else
          Inc(nVid);
      end;
      o := TJSONObject.Create(['camera', folders[i], 'days', Length(days), 'segments', nVid, 'snapshots', nImg, 'bytes', sz,
        'size', HumanBytes(sz)]);
      if Length(days) > 0 then
      begin
        o.Add('first_day', days[0]);
        o.Add('last_day', days[High(days)]);
      end;
      arr.Add(o);
    end;
    Result.Add('cameras', arr);
    Exit;
  end;
  dir := cam;
  if not DirectoryExists(dir) then
    dir := IncludeTrailingPathDelimiter(root) + cam;
  if not DirectoryExists(dir) then
    dir := IncludeTrailingPathDelimiter(root) + SafeFileName(cam, 60);
  if not DirectoryExists(dir) then
  begin
    Result.Free;
    raise EMcpError.CreateFmt('no recordings folder for camera "%s" – call recordings without camera to list folders', [cam]);   {noi18n}
  end;
  Result.Add('camera', ExtractFileName(ExcludeTrailingPathDelimiter(dir)));
  if date = '' then
  begin
    darr := TJSONArray.Create;
    days := SegDays(dir);
    for i := 0 to High(days) do
      darr.Add(days[i]);
    Result.Add('days', darr);
    Exit;
  end;
  if not TryEncodeDate(StrToIntDef(Copy(date, 1, 4), 0), StrToIntDef(Copy(date, 6, 2), 0), StrToIntDef(Copy(date, 9, 2), 0), day) then
  begin
    Result.Free;
    raise EMcpError.Create('date must be yyyy-mm-dd');   {noi18n}
  end;
  segs := ListSegs(dir, day);
  arr := TJSONArray.Create;
  for i := 0 to Min(High(segs), MAX_ROWS - 1) do
  begin
    t0 := segs[i].T0;
    t1 := segs[i].T1;
    arr.Add(TJSONObject.Create(['start', IsoTime(t0), 'end', IsoTime(t1), 'kind', IfThen(segs[i].IsImage, 'snapshot', 'video'),   {noi18n}
      'bytes', segs[i].Size, 'file', segs[i].Path]));
  end;
  Result.Add('date', date);
  Result.Add('items', arr);
  if Length(segs) > MAX_ROWS then
    Result.Add('truncated', True);
  finally
    priv.Free;
  end;
end;

function ToolGatewayEvents(Args: TJSONObject): TJSONObject;
var
  L: TStringList;
  arr: TJSONArray;
  fn, since: string;
  i, lim: Integer;
  d: TJSONData;
  priv: TStringList;
begin
  fn := IncludeTrailingPathDelimiter(DataDir) + 'gateway-events.jsonl';   {noi18n}
  lim := EnsureRange(JInt(Args, 'limit', 50), 1, MAX_ROWS);
  since := JStr(Args, 'since');
  arr := TJSONArray.Create;
  L := TStringList.Create;
  priv := PrivateNames;
  try
    if FileExists(fn) then
      L.LoadFromFile(fn);
    for i := L.Count - 1 downto 0 do
    begin
      if arr.Count >= lim then
        Break;
      try
        d := GetJSON(L[i]);
      except
        Continue;
      end;
      if (d is TJSONObject) and ((since = '') or (JStr(TJSONObject(d), 't') >= since)) and
        (priv.IndexOf(JStr(TJSONObject(d), 'channel')) < 0) then
        arr.Add(d)
      else
        d.Free;
    end;
  finally
    priv.Free;
    L.Free;
  end;
  Result := TJSONObject.Create(['count', arr.Count, 'source', 'tCam Gateway (tCamKit-cli --gateway)']);   {noi18n}
  if not FileExists(fn) then
    Result.Add('note', 'No events yet – tCam Gateway has not run on this computer.');   {noi18n}
  Result.Add('events', arr);   // mới nhất trước
end;

{ sức khoẻ thiết bị (tcc_health – chỉ đọc API của hãng / ONVIF) }
function ToolDeviceHealth(Args: TJSONObject): TJSONObject;
var
  a: TCameras;
  arr: TJSONArray;
  i, bad: Integer;
  key: string;
  hh: TDevHealth;
begin
  a := LoadCams;
  key := JStr(Args, 'device');
  if (key <> '') and (FindDevice(a, key) < 0) then
    raise EMcpError.CreateFmt('device "%s" not found', [key]);   {noi18n}
  arr := TJSONArray.Create;
  bad := 0;
  for i := 0 to High(a) do
    if (key = '') or (FindDevice(a, key) = i) then
    begin
      hh := DeviceHealth(a[i]);
      if hh.Level in [hlWarn, hlDanger] then
        Inc(bad);
      arr.Add(GetJSON(HealthJson(hh)));
      if arr.Count >= 64 then
        Break;
    end;
  Result := TJSONObject.Create(['checked', arr.Count, 'with_problems', bad,
    'method', 'Read-only vendor APIs (Hikvision ISAPI, Dahua CGI) or ONVIF – HDD status, clock drift, NVR channel status, firmware']);   {noi18n}
  Result.Add('devices', arr);
end;

{ kiểm tra cấu hình toàn hệ thống (tcc_audit – chỉ đọc): sức khoẻ, luồng phụ, cấu hình đã lưu, kế hoạch lưu trữ. Kênh riêng tư không được
  thử luồng / không có trong kết quả (tcc_audit bỏ sẵn); mật khẩu chỉ so trong bộ nhớ, không bao giờ trả về }
function ToolSystemAudit(Args: TJSONObject): TJSONObject;
var
  a, sel: TCameras;
  i: Integer;
  site: string;
  opt: TAuditOptions;
  st: TAuditState;
  rep: TAuditReport;
  d: TJSONData;
begin
  a := LoadCams;
  site := JStr(Args, 'site');
  sel := nil;
  for i := 0 to High(a) do
    if (site = '') or SameText(a[i].Site, site) then
    begin
      SetLength(sel, Length(sel) + 1);
      sel[High(sel)] := a[i];
    end;
  if Length(sel) = 0 then
    raise EMcpError.Create('no devices – add cameras in tCamKit first (or check the site name with list_devices)');   {noi18n}
  opt := DefaultAuditOptions;
  opt.StreamTest := JBool(Args, 'stream_test', True) and (FFmpegExe <> '');
  opt.StreamSecs := EnsureRange(JInt(Args, 'seconds', 6), 5, 30);
  opt.RecRoot := RecRoot(Args);
  st := Default(TAuditState);
  rep := AuditSystem(sel, opt, st);
  d := GetJSON(AuditJson(rep));
  if d is TJSONObject then
    Result := TJSONObject(d)
  else
  begin
    d.Free;
    raise EMcpError.Create('audit failed');   {noi18n}
  end;
end;

{ cảnh báo do camera / đầu ghi phát hiện (nhật ký tcc_events – tLive / Gateway ghi) }
function ToolCameraEvents(Args: TJSONObject): TJSONObject;
var
  ev: TCamEvents;
  arr: TJSONArray;
  i, lim: Integer;
  since: TDateTime;
  dev, kind, s1: string;
  priv: TStringList;
begin
  lim := EnsureRange(JInt(Args, 'limit', 100), 1, MAX_ROWS);
  since := 0;
  s1 := JStr(Args, 'since');
  if s1 <> '' then
    if not TryEncodeDateTime(StrToIntDef(Copy(s1, 1, 4), 0), StrToIntDef(Copy(s1, 6, 2), 0), StrToIntDef(Copy(s1, 9, 2), 0),
      StrToIntDef(Copy(s1, 12, 2), 0), StrToIntDef(Copy(s1, 15, 2), 0), StrToIntDef(Copy(s1, 18, 2), 0), 0, since) then
      raise EMcpError.Create('since must be yyyy-mm-dd or yyyy-mm-ddThh:mm:ss');   {noi18n}
  dev := JStr(Args, 'device');
  kind := LowerCase(JStr(Args, 'kind'));
  ev := ReadEventLog(since, 20000);
  arr := TJSONArray.Create;
  priv := PrivateNames;
  try
  for i := 0 to High(ev) do
  begin
    if arr.Count >= lim then
      Break;
    if (priv.IndexOf('id:' + ev[i].CamId + '#' + IntToStr(ev[i].Ch)) >= 0) or
      ((ev[i].Folder <> '') and (priv.IndexOf(ExtractFileName(ExcludeTrailingPathDelimiter(ev[i].Folder))) >= 0)) then
      Continue;
    if (dev <> '') and not (SameText(ev[i].CamName, dev) or (ev[i].CamId = dev)) then
      Continue;
    if (kind <> '') and (EvKindKey(ev[i].Kind) <> kind) then
      Continue;
    if JBool(Args, 'only_start', True) and not ev[i].Active then
      Continue;
    arr.Add(GetJSON(EventJson(ev[i])));
  end;
  finally
    priv.Free;
  end;
  Result := TJSONObject.Create(['count', arr.Count,
    'source', 'Events detected by the cameras / NVRs themselves (ISAPI, Dahua CGI, ONVIF), logged while tCamKit or tCam Gateway runs']);   {noi18n}
  if not FileExists(EventLogFile) then
    Result.Add('note', 'No camera events logged yet – open tCamKit (tLive) or run tCam Gateway with --source camera.');   {noi18n}
  Result.Add('events', arr);
end;

{ giữ N ảnh mới nhất trong mcp-snapshots – trước đây không bao giờ dọn }
procedure PruneSnapshots(const Dir: string; Keep: Integer);
var
  sr: TSearchRec;
  sl: TStringList;
  i: Integer;
begin
  sl := TStringList.Create;
  try
    if FindFirst(Dir + '*.jpg', faAnyFile, sr) = 0 then
    try
      repeat
        sl.Add(sr.Name);   // tên có ngày giờ yyyy-mm-dd_hh-nn-ss nhưng tiền tố tên camera khác nhau → sắp theo thời điểm sửa
        sl.Objects[sl.Count - 1] := TObject(PtrInt(sr.Time));
      until FindNext(sr) <> 0;
    finally
      FindClose(sr);
    end;
    if sl.Count <= Keep then
      Exit;
    sl.CustomSort(@CmpTimeDesc);
    for i := Keep to sl.Count - 1 do
      DeleteFile(Dir + sl[i]);
  finally
    sl.Free;
  end;
end;

function ToolSnapshot(Args: TJSONObject; out ImgB64: string): TJSONObject;
var
  a: TCameras;
  c: TCamera;
  ch: Integer;
  dir, fn, err: string;
  fs: TFileStream;
  raw: string;
begin
  ImgB64 := '';
  a := LoadCams;
  NeedDevice(a, Args, c);
  ch := JInt(Args, 'channel', 0);
  if ch <= 0 then
    ch := ChanNo(c, 0);
  if ChanPrivate(c, ch) then
    raise EMcpError.Create('this channel is private – not available to AI assistants');   {noi18n}
  if FFmpegExe = '' then
    raise EMcpError.Create('ffmpeg is not installed yet – open tCamKit once (Settings › Tools) to download it.');   {noi18n}
  dir := IncludeTrailingPathDelimiter(DataDir) + 'mcp-snapshots' + PathDelim;   {noi18n}
  ForceDirectories(dir);
  {$IFDEF UNIX}
  FpChmod(dir, &700);   // ảnh camera (dữ liệu cá nhân) – chỉ tài khoản này đọc được
  {$ENDIF}
  PruneSnapshots(dir, 50);
  fn := dir + SafeFileName(c.Name + '_' + IntToStr(ch), 60) + '_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', Now) + '.jpg';   {noi18n}
  // luồng phụ: nhanh, ảnh vừa đủ cho trợ lý AI xem
  if not Snapshot(StreamUrlCh(c, ch, JBool(Args, 'main_stream', False)), fn, err) then
    raise EMcpError.Create('snapshot failed: ' + FriendlyErr(err));   {noi18n}
  fs := TFileStream.Create(fn, fmOpenRead or fmShareDenyNone);
  try
    SetLength(raw, fs.Size);
    if fs.Size > 0 then
      fs.ReadBuffer(raw[1], fs.Size);
  finally
    fs.Free;
  end;
  ImgB64 := EncodeStringBase64(raw);
  Result := TJSONObject.Create(['device', c.Name, 'channel', ch, 'channel_name', ChanName(c, ch), 'file', fn, 'bytes', Length(raw),
    'time', IsoTime(Now)]);
end;

function ToolFindCameras(Args: TJSONObject): TJSONObject;
var
  f: TFoundDevices;
  cancel: Boolean;
  prog, i, k: Integer;
  arr, ports: TJSONArray;
  o: TJSONObject;
begin
  cancel := False;
  prog := 0;
  // trợ lý AI (có thể làm theo chữ chèn vào nội dung nó đọc) chỉ được quét dải mạng riêng – không quét cổng dải công cộng từ máy người dùng
  if (JStr(Args, 'subnet_prefix') <> '') and
    ((NormalizePrefix(JStr(Args, 'subnet_prefix')) = '') or not IsPrivateIPv4(NormalizePrefix(JStr(Args, 'subnet_prefix')) + '.1')) then
    raise EMcpError.Create('subnet_prefix must be a private /24 such as 192.168.1 (10.x, 172.16–31.x, 192.168.x)');   {noi18n}
  f := DiscoverAll(JStr(Args, 'subnet_prefix'), cancel, prog);
  arr := TJSONArray.Create;
  for i := 0 to Min(High(f), MAX_ROWS - 1) do
  begin
    ports := TJSONArray.Create;
    for k := 0 to High(f[i].Ports) do
      ports.Add(f[i].Ports[k]);
    o := TJSONObject.Create(['ip', f[i].Ip, 'brand', f[i].Brand, 'maker', f[i].Maker, 'model', f[i].Model, 'name', f[i].Name,
      'mac', f[i].Mac, 'serial', f[i].Serial, 'found_via', f[i].Via, 'onvif', f[i].Onvif <> '', 'not_activated', f[i].NotActivated]);
    o.Add('open_ports', ports);
    arr.Add(o);
  end;
  Result := TJSONObject.Create(['count', arr.Count,
    'method', 'ONVIF WS-Discovery, Hikvision SADP, Dahua DHIP and a camera-port scan of the local /24 – read-only, no passwords tried']);   {noi18n}
  Result.Add('devices', arr);
end;

function ResIdx(const S: string): Integer;
var
  i: Integer;
begin
  Result := StrToIntDef(S, -1);
  if (Result >= 0) and (Result <= High(RES_PRESETS)) then
    Exit;
  for i := 0 to High(RES_PRESETS) do
    if (S <> '') and (Pos(LowerCase(S), LowerCase(RES_PRESETS[i].Name)) > 0) then
      Exit(i);
  Result := 1;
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

function ToolStorage(Args: TJSONObject): TJSONObject;
var
  kbps, cams, mot: Integer;
  hrs, days, hdd, b: Double;
begin
  kbps := JInt(Args, 'kbps', 0);
  if kbps <= 0 then
    kbps := EstimateKbps(ResIdx(JStr(Args, 'resolution', '2MP')), CodecIdx(JStr(Args, 'codec', 'h265')), JInt(Args, 'fps', 25));   {noi18n}
  cams := Max(1, JInt(Args, 'cameras', 4));
  hrs := JNum(Args, 'hours_per_day', 24);
  days := JNum(Args, 'days', 30);
  mot := EnsureRange(JInt(Args, 'motion_percent', 100), 1, 100);
  hdd := JNum(Args, 'hdd_tb', 0);
  Result := TJSONObject.Create(['kbps_per_camera', kbps, 'cameras', cams, 'hours_per_day', hrs, 'motion_percent', mot]);
  if hdd > 0 then
  begin
    Result.Add('hdd_tb', hdd);
    Result.Add('days_of_recording', RoundTo(StorageDays(kbps, cams, hrs, mot, hdd), -1));
  end
  else
  begin
    b := StorageBytes(kbps, cams, hrs, days, mot);
    Result.Add('days', days);
    Result.Add('bytes', Round(b));
    Result.Add('size', HumanBytes(Round(b)));
    Result.Add('suggested_hdd', SuggestHdd(b));
  end;
end;

function ToolRtspUrl(Args: TJSONObject): TJSONObject;
var
  brand, host, u: string;
  ch, port: Integer;
  sub: Boolean;
begin
  brand := LowerCase(JStr(Args, 'brand'));
  host := JStr(Args, 'host', '192.168.1.64');   {noi18n}
  if BrandIndex(brand) < 0 then
    raise EMcpError.CreateFmt('unknown brand "%s" – call brands for the list', [brand]);   {noi18n}
  ch := Max(1, JInt(Args, 'channel', 1));
  port := JInt(Args, 'port', 0);
  sub := JBool(Args, 'sub_stream', False);
  // không nhận mật khẩu: chỗ mật khẩu luôn là PASSWORD để người dùng tự điền
  u := BuildUrl(brand, host, port, JStr(Args, 'user', BRANDS[BrandIndex(brand)].User), 'PASSWORD', ch, not sub);   {noi18n}
  Result := TJSONObject.Create(['brand', brand, 'brand_name', BrandName(brand), 'channel', ch, 'stream', IfThen(sub, 'sub', 'main'),   {noi18n}
    'url', u, 'note', BrandNote(brand)]);
end;

function ToolBrands: TJSONObject;
var
  arr: TJSONArray;
  i: Integer;
begin
  arr := TJSONArray.Create;
  for i := 0 to High(BRANDS) do
    arr.Add(TJSONObject.Create(['key', BRANDS[i].Key, 'name', BRANDS[i].Name, 'scheme', BRANDS[i].Scheme, 'port', BRANDS[i].Port,
      'main_path', BRANDS[i].Main, 'sub_path', BRANDS[i].Sub, 'default_user', BRANDS[i].User]));
  Result := TJSONObject.Create(['count', arr.Count]);
  Result.Add('brands', arr);
end;

{ ───────── danh sách công cụ ───────── }

{ Props: bộ ba (tên, kiểu JSON, mô tả) }
function Schema(const Props: array of string; const Req: array of string): TJSONObject;
var
  p: TJSONObject;
  r: TJSONArray;
  i: Integer;
begin
  p := TJSONObject.Create;
  i := 0;
  while i + 2 <= High(Props) do
  begin
    p.Add(Props[i], TJSONObject.Create(['type', Props[i + 1], 'description', Props[i + 2]]));
    Inc(i, 3);
  end;
  Result := TJSONObject.Create(['type', 'object']);
  Result.Add('properties', p);
  if Length(Req) > 0 then
  begin
    r := TJSONArray.Create;
    for i := 0 to High(Req) do
      r.Add(Req[i]);
    Result.Add('required', r);
  end;
end;

function Tool(const Name, Title, Desc: string; InSchema: TJSONObject): TJSONObject;
begin
  Result := TJSONObject.Create(['name', Name, 'title', Title, 'description', Desc]);
  Result.Add('inputSchema', InSchema);
  Result.Add('annotations', TJSONObject.Create(['readOnlyHint', True, 'destructiveHint', False, 'openWorldHint', False]));
end;

function ToolsList: TJSONArray;
begin
  Result := TJSONArray.Create;
  Result.Add(Tool('list_devices', 'List cameras & NVRs',
    'Cameras and NVRs saved in tCamKit on this computer: id, name, site, brand, address, backup addresses (DDNS / VPN), channels ' +
    'with names, whether a password is set. Never returns usernames, passwords or URLs with credentials.',
    Schema(['site', 'string', 'Only devices of this site (optional)'], [])));
  Result.Add(Tool('device_status', 'Online status',
    'Checks whether each device (or one device) is reachable by opening a TCP connection to its stream port – main address first, ' +
    'then backup addresses. Does not log in.',
    Schema(['device', 'string', 'Device id, name or number from list_devices (optional – all devices)'], [])));
  Result.Add(Tool('recordings', 'Recordings on disk',
    'Recordings and snapshots saved by tCamKit / tCam Gateway. Without camera: per-camera summary (days, segments, size). ' +
    'With camera: days that have recordings. With camera + date: each 15-minute segment with start / end time.',
    Schema(['camera', 'string', 'Camera folder name (from the summary) or device name (optional)',
      'date', 'string', 'Day yyyy-mm-dd (optional, needs camera)',
      'folder', 'string', 'Recordings root folder (optional – default: tCamKit output folder)'], [])));
  Result.Add(Tool('gateway_events', 'tCam Gateway events',
    'Latest motion events from tCam Gateway (newest first) with channel and snapshot file name.',
    Schema(['limit', 'integer', 'Max events (default 50)', 'since', 'string', 'Only events at or after yyyy-mm-ddThh:mm:ss (optional)'], [])));
  Result.Add(Tool('device_health', 'Device health',
    'Health of cameras / NVRs: HDD status and free space, clock drift vs this computer, NVR channels offline, model, serial, firmware ' +
    'and release date, with findings (good / warning / danger). Read-only – never changes device settings.',
    Schema(['device', 'string', 'Device id, name or number from list_devices (optional – all devices, max 64)'], [])));
  Result.Add(Tool('system_audit', 'System configuration audit',
    'Audits the whole CCTV setup read-only: device health (HDD, clock, offline channels, firmware age), a short test of each visible ' +
    'channel''s sub stream (codec, bitrate, fps), saved-configuration checks (admin account used for viewing, one password shared by several ' +
    'devices, RTSP over a public address without VPN, no backup address / site, hidden channels still recording) and a storage plan from ' +
    'real recording sizes. Returns a score 0–100, grade and findings with suggestions. Never returns passwords; private channels are skipped. ' +
    'Takes 10 s – a few minutes.',
    Schema(['site', 'string', 'Only devices of this site (optional)', 'stream_test', 'boolean', 'Test sub streams (default true)',
      'seconds', 'integer', 'Seconds per stream test (5–30, default 6)',
      'folder', 'string', 'Recordings root folder for the storage plan (optional – default: tCamKit output folder)'], [])));
  Result.Add(Tool('camera_events', 'Camera alerts',
    'Alerts detected by the cameras / NVRs themselves – motion, line crossing, intrusion, person, vehicle, tamper, video loss – ' +
    'newest first, with device, channel and time.',
    Schema(['limit', 'integer', 'Max events (default 100)', 'since', 'string', 'From yyyy-mm-dd or yyyy-mm-ddThh:mm:ss (optional)',
      'device', 'string', 'Only this device name or id (optional)',
      'kind', 'string', 'motion, line, intrusion, human, vehicle, tamper, videoloss or alarm (optional)',
      'only_start', 'boolean', 'Only the start of each alert (default true)'], [])));
  Result.Add(Tool('snapshot', 'Snapshot of a channel',
    'Takes a JPEG snapshot of one camera / NVR channel right now (sub stream by default) and returns the image. ' +
    'The file is also saved in the tCamKit data folder.',
    Schema(['device', 'string', 'Device id, name or number from list_devices', 'channel', 'integer', 'Channel number (default: first channel)',
      'main_stream', 'boolean', 'Use the high-resolution main stream (slower)'], ['device'])));
  Result.Add(Tool('find_cameras', 'Find cameras on the network',
    'Discovers cameras and NVRs on the local network (ONVIF, Hikvision SADP, Dahua DHIP, camera-port scan of the local /24). ' +
    'Read-only: never tries passwords or changes device settings. Takes 10–40 seconds.',
    Schema(['subnet_prefix', 'string', 'Subnet to scan as a.b.c (optional – this computer''s network)'], [])));
  Result.Add(Tool('storage_estimate', 'CCTV storage estimate',
    'Estimates disk space for CCTV recording, or how many days fit on a given drive.',
    Schema(['cameras', 'integer', 'Number of cameras (default 4)', 'resolution', 'string', '1MP, 2MP, 4MP, 5MP, 8MP… (default 2MP)',
      'codec', 'string', 'h264, h265 or h265+ (default h265)', 'fps', 'integer', 'Frames per second (default 25)',
      'kbps', 'integer', 'Known bitrate per camera (overrides resolution / codec / fps)',
      'hours_per_day', 'number', 'Recording hours per day (default 24)', 'days', 'number', 'Days to keep (default 30)',
      'motion_percent', 'integer', 'Share of time recorded with motion-only recording (default 100)',
      'hdd_tb', 'number', 'Drive size in TB – returns days of recording instead'], [])));
  Result.Add(Tool('rtsp_url', 'RTSP URL for a brand',
    'Builds the RTSP URL pattern of a camera / NVR brand for a channel. The password is shown as PASSWORD for the user to fill in.',
    Schema(['brand', 'string', 'Brand key from brands (hikvision, dahua, imou, tapo, uniview, reolink…)', 'host', 'string', 'IP / host',
      'channel', 'integer', 'Channel (default 1)', 'sub_stream', 'boolean', 'Sub stream instead of main',
      'port', 'integer', 'RTSP port (default: brand default)', 'user', 'string', 'Username (default: brand default)'], ['brand'])));
  Result.Add(Tool('brands', 'Supported brands', 'Camera / NVR brands tCamKit knows with their RTSP path patterns and default ports.',
    Schema([], [])));
end;

{ ───────── JSON-RPC ───────── }

function ErrObj(Id: TJSONData; Code: Integer; const Msg: string): TJSONObject;
begin
  Result := TJSONObject.Create(['jsonrpc', '2.0']);
  if Id <> nil then
    Result.Add('id', Id.Clone)
  else
    Result.Add('id', TJSONNull.Create);
  Result.Add('error', TJSONObject.Create(['code', Code, 'message', Msg]));
end;

var
  GLockOkFor: string = '';   // CamsLockJson lúc mật khẩu khoá đã được kiểm đúng trong phiên này

function CallTool(const Name: string; Args: TJSONObject; Content: TJSONArray): TJSONObject;
var
  img, lockErr: string;
begin
  // khoá app: công cụ đụng tới camera / bản ghi cần TCC_LOCK_PASS trong cấu hình máy chủ MCP của trợ lý AI
  if not ((Name = 'brands') or (Name = 'rtsp_url') or (Name = 'storage_estimate')) then
  begin
    LoadCams;
    // PBKDF2 ~1 giây mỗi lần: nhớ lần đúng cho cả phiên MCP, theo đúng cấu hình khoá đã kiểm (đổi / đặt lại mật khẩu → kiểm lại)
    if (GLockOkFor = '') or (GLockOkFor <> CamsLockJson) then
    begin
      if not LockCliOk(lockErr) then
        raise EMcpError.Create(lockErr);
      GLockOkFor := CamsLockJson;
    end;
  end;
  case Name of
    'list_devices': Result := ToolListDevices(Args);
    'device_status': Result := ToolDeviceStatus(Args);
    'recordings': Result := ToolRecordings(Args);
    'gateway_events': Result := ToolGatewayEvents(Args);
    'camera_events': Result := ToolCameraEvents(Args);
    'device_health': Result := ToolDeviceHealth(Args);
    'system_audit': Result := ToolSystemAudit(Args);
    'snapshot':
      begin
        Result := ToolSnapshot(Args, img);
        Content.Add(TJSONObject.Create(['type', 'image', 'data', img, 'mimeType', 'image/jpeg']));
      end;
    'find_cameras': Result := ToolFindCameras(Args);
    'storage_estimate': Result := ToolStorage(Args);
    'rtsp_url': Result := ToolRtspUrl(Args);
    'brands': Result := ToolBrands;
  else
    raise EMcpError.Create('unknown tool: ' + Name);   {noi18n}
  end;
end;

function Dispatch(Req: TJSONObject): TJSONData;
var
  id, prm: TJSONData;
  method, ver, name: string;
  params, args, res, sc: TJSONObject;
  content: TJSONArray;
  out1: TJSONObject;
begin
  Result := nil;
  id := Req.Find('id');
  method := JStr(Req, 'method');
  prm := Req.Find('params');
  params := nil;
  if (prm <> nil) and (prm.JSONType = jtObject) then
    params := TJSONObject(prm);
  if id = nil then
    Exit;   // thông báo – không trả lời
  res := nil;
  try
    case method of
      'initialize':
        begin
          ver := JStr(params, 'protocolVersion');
          if AnsiIndexStr(ver, PROTO_VERSIONS) < 0 then
            ver := PROTO_VERSIONS[0];
          res := TJSONObject.Create(['protocolVersion', ver]);
          res.Add('capabilities', TJSONObject.Create(['tools', TJSONObject.Create(['listChanged', False]),
            'resources', TJSONObject.Create(['listChanged', False, 'subscribe', False]),
            'prompts', TJSONObject.Create(['listChanged', False])]));
          res.Add('serverInfo', TJSONObject.Create(['name', 'tcamkit', 'title', 'tCamKit', 'version', AppVersion]));
          res.Add('instructions', 'tCamKit: security cameras and NVRs of every brand (RTSP / ONVIF) saved on this computer. ' +
            'Start with list_devices, then device_status, recordings, gateway_events or snapshot. All tools are read-only; ' +
            'passwords are never returned.');
        end;
      'ping':
        res := TJSONObject.Create;
      'tools/list':
        begin
          res := TJSONObject.Create;
          res.Add('tools', ToolsList);
        end;
      'tools/call':
        begin
          name := JStr(params, 'name');
          args := nil;
          if (params <> nil) and (params.Find('arguments') is TJSONObject) then
            args := TJSONObject(params.Find('arguments'));
          res := TJSONObject.Create;
          content := TJSONArray.Create;
          try
            sc := CallTool(name, args, content);
            content.Insert(0, TJSONObject.Create(['type', 'text', 'text', sc.FormatJSON([foSingleLineArray], 1)]));
            res.Add('content', content);
            res.Add('structuredContent', sc);
            res.Add('isError', False);
            McpLog(name, 'ok');
          except
            on E: Exception do
            begin
              // lỗi đầu vào: trả như kết quả lỗi để trợ lý AI tự sửa tham số
              content.Clear;
              content.Add(TJSONObject.Create(['type', 'text', 'text', ScrubSecrets(E.Message)]));
              res.Add('content', content);
              res.Add('isError', True);
              McpLog(name, 'error');
            end;
          end;
        end;
      'resources/list':
        begin
          res := TJSONObject.Create;
          res.Add('resources', TJSONArray.Create);
        end;
      'resources/templates/list':
        begin
          res := TJSONObject.Create;
          res.Add('resourceTemplates', TJSONArray.Create);
        end;
      'prompts/list':
        begin
          res := TJSONObject.Create;
          res.Add('prompts', TJSONArray.Create);
        end;
      'logging/setLevel', 'completion/complete':
        res := TJSONObject.Create;
    else
      Exit(ErrObj(id, -32601, 'method not found: ' + method));   {noi18n}
    end;
  except
    on E: Exception do
    begin
      FreeAndNil(res);
      Exit(ErrObj(id, -32603, ScrubSecrets(E.Message)));
    end;
  end;
  out1 := TJSONObject.Create(['jsonrpc', '2.0']);
  out1.Add('id', id.Clone);
  out1.Add('result', res);
  Result := out1;
end;

function McpHandle(const Body: string): string;
var
  d, r: TJSONData;
  arr: TJSONArray;
  i: Integer;
begin
  Result := '';
  if Trim(Body) = '' then
    Exit;
  try
    d := GetJSON(Body);
  except
    on E: Exception do
    begin
      r := ErrObj(nil, -32700, 'parse error: ' + E.Message);   {noi18n}
      Result := r.AsJSON;
      r.Free;
      Exit;
    end;
  end;
  try
    if d is TJSONArray then
    begin
      arr := TJSONArray.Create;
      try
        for i := 0 to TJSONArray(d).Count - 1 do
          if TJSONArray(d).Items[i] is TJSONObject then
          begin
            r := Dispatch(TJSONObject(TJSONArray(d).Items[i]));
            if r <> nil then
              arr.Add(r);
          end;
        if arr.Count > 0 then
          Result := arr.AsJSON;
      finally
        arr.Free;
      end;
    end
    else if d is TJSONObject then
    begin
      r := Dispatch(TJSONObject(d));
      if r <> nil then
      begin
        Result := r.AsJSON;
        r.Free;
      end;
    end
    else
    begin
      r := ErrObj(nil, -32600, 'invalid request');   {noi18n}
      Result := r.AsJSON;
      r.Free;
    end;
  finally
    d.Free;
  end;
end;

procedure RunMcpStdio;
var
  ln, outp: string;
begin
  // stdout chỉ có JSON-RPC: mọi thông báo khác đã tắt (bản dòng lệnh không in gì khác ở chế độ này)
  while not EOF(Input) do
  begin
    ReadLn(Input, ln);
    outp := McpHandle(ln);
    if outp <> '' then
    begin
      WriteLn(Output, outp);
      Flush(Output);
    end;
  end;
end;

function McpConfigSnippet(const Exe: string): string;
var
  o, srv: TJSONObject;
  args: TJSONArray;
begin
  args := TJSONArray.Create(['--mcp']);
  srv := TJSONObject.Create(['command', Exe]);
  srv.Add('args', args);
  o := TJSONObject.Create;
  o.Add('mcpServers', TJSONObject.Create(['tcamkit', srv]));
  try
    Result := o.FormatJSON;
  finally
    o.Free;
  end;
end;

end.
