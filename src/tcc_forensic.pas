{ tCamKit 1.0 – công cụ xem lại nâng cao trên bản ghi của chính máy (không LCL, dùng chung giao diện + dòng lệnh):
  • Tua nhanh cả ngày (TimelapseArgs): chỉ giải mã khung khoá (-skip_frame nokey) → cả ngày còn vài phút, rất nhanh.
  • Tìm theo vùng (RegionSearchArgs / ParseRegionHits): cắt vùng chọn, ffmpeg select=gt(scene,…) + metadata=print → các thời điểm vùng đó đổi.
  • Vùng che riêng tư (masks.json theo thư mục ghi của kênh): MaskFilter (drawbox tô đen) – dùng khi xuất đoạn / gói bằng chứng.
  • Cố vấn chất lượng luồng (CheckQuality): ffprobe + chạy thử N giây đo FPS / bitrate / lỗi → nhận xét, gợi ý (chỉ đọc, không đổi thiết bị).
  • Gói bằng chứng (MakeEvidence): chép đoạn, SHA-256, ảnh tóm tắt (lưới khung hình), manifest.json + index.html – không chứa tài khoản / mật khẩu.
  Vùng (TZone) tính theo tỉ lệ 0..1 của khung hình. }
unit tcc_forensic;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams, tcc_timeline;

type
  TZone = record
    X, Y, W, H: Double;
  end;
  TZones = array of TZone;
  TDoubleArr = array of Double;

  TQualityReport = record
    Ok: Boolean;
    Err: string;
    Codec: string;
    Width, Height: Integer;
    NominalFps, MeasuredFps: Double;
    Kbps: Double;
    Seconds: Double;
    Frames: Integer;
    Errors: Integer;      // dòng lỗi giải mã / mất gói trong lúc đo
    Audio: string;
    Findings: TStrArr;    // nhận xét + gợi ý (đã dịch)
  end;

{ "x,y,w,h" (tỉ lệ 0..1, nhiều vùng cách nhau ';') ↔ TZones }
function ParseRegions(const S: string): TZones;
function RegionsToStr(const R: TZones): string;

{ vùng che của một thư mục ghi (tên thư mục camera / kênh) – DataDir/masks.json }
function LoadMasks(const Folder: string): TZones;
procedure SaveMasks(const Folder: string; const R: TZones);
{ bộ lọc ffmpeg tô đen các vùng ('' nếu không có vùng) }
function MaskFilter(const R: TZones): string;

{ tham số ffmpeg: tua nhanh danh sách ffconcat (SrcSec giây ghi) thành khoảng TargetSec giây, H.264 }
function TimelapseArgs(const ListFile, OutFile: string; SrcSec, TargetSec: Double; const Masks: TZones): TStrArr;
{ tham số ffmpeg: xuất đoạn có che vùng (mã hoá lại H.264 – chép nguyên không che được) }
function MaskedClipArgs(const ListFile, OutFile: string; const Masks: TZones): TStrArr;
{ tham số ffmpeg tìm thay đổi trong vùng R (danh sách ffconcat), độ nhạy Sens (0.005 – 0.3, nhỏ = nhạy) }
function RegionSearchArgs(const ListFile: string; const R: TZone; Sens: Double): TStrArr;
{ đầu ra ffmpeg của RegionSearchArgs → giây (tính từ đầu danh sách), gộp các lần cách nhau < MergeSec }
function ParseRegionHits(const Output: string; MergeSec: Double): TDoubleArr;

{ giây Sec trên dòng thời gian của danh sách WriteConcat(Segs, T0, T1) → giờ thật (bỏ qua khoảng trống giữa các đoạn ghi) }
function ConcatToWall(const Segs: TSegs; T0, T1: TDateTime; Sec: Double): TDateTime;

{ đầu ra ffmpeg của tìm theo vùng có báo đoạn ghi hỏng / đọc dở (ffmpeg vẫn thoát 0 và đọc tiếp) }
function RegionHadDamage(const Output: string): Boolean;

{ chạy thử luồng Seconds giây (ffprobe + ffmpeg -f null) → báo cáo chất lượng }
function CheckQuality(const Url: string; Seconds: Integer): TQualityReport;

{ gói bằng chứng: tạo thư mục OutDir/bang-chung_<tên>_<giờ>/ – trả đường dẫn thư mục, Err nếu lỗi }
function MakeEvidence(const Clip, CamTitle, OutDir: string; out Err: string; Start: TDateTime = 0): string;

implementation

uses
  Math, StrUtils, DateUtils, fpjson, jsonparser, tcc_sys, tcc_i18n, tcc_tools, tcc_stream, tcc_brand, tkit_sha256;

function F4(D: Double): string;
begin
  Result := FormatFloat('0.####', D, DotFmt);
end;

function ParseRegions(const S: string): TZones;
var
  parts, nums: TStringArray;
  i: Integer;
  r: TZone;
begin
  Result := nil;
  parts := S.Split([';']);
  for i := 0 to High(parts) do
  begin
    nums := Trim(parts[i]).Split([',']);
    if Length(nums) <> 4 then
      Continue;
    r.X := EnsureRange(StrToFloatDef(Trim(nums[0]), -1, DotFmt), 0, 1);
    r.Y := EnsureRange(StrToFloatDef(Trim(nums[1]), -1, DotFmt), 0, 1);
    r.W := EnsureRange(StrToFloatDef(Trim(nums[2]), 0, DotFmt), 0, 1 - r.X);
    r.H := EnsureRange(StrToFloatDef(Trim(nums[3]), 0, DotFmt), 0, 1 - r.Y);
    if (r.W >= 0.01) and (r.H >= 0.01) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := r;
    end;
  end;
end;

function RegionsToStr(const R: TZones): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(R) do
  begin
    if Result <> '' then
      Result := Result + ';';
    Result := Result + F4(R[i].X) + ',' + F4(R[i].Y) + ',' + F4(R[i].W) + ',' + F4(R[i].H);
  end;
end;

function MasksFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'masks.json';
end;

function ReadMasksJson: TJSONObject;
var
  sl: TStringList;
  d: TJSONData;
begin
  Result := nil;
  if FileExists(MasksFile) then
  begin
    sl := TStringList.Create;
    try
      try
        sl.LoadFromFile(MasksFile);
        d := GetJSON(sl.Text);
        if d is TJSONObject then
          Result := TJSONObject(d)
        else
          d.Free;
      except
      end;
    finally
      sl.Free;
    end;
  end;
  if Result = nil then
    Result := TJSONObject.Create;
end;

function LoadMasks(const Folder: string): TZones;
var
  o: TJSONObject;
begin
  o := ReadMasksJson;
  try
    Result := ParseRegions(o.Get(Folder, ''));
  finally
    o.Free;
  end;
end;

procedure SaveMasks(const Folder: string; const R: TZones);
var
  o: TJSONObject;
begin
  o := ReadMasksJson;
  try
    if o.Find(Folder) <> nil then
      o.Delete(Folder);
    if Length(R) > 0 then
      o.Add(Folder, RegionsToStr(R));
    try
      SaveTextFileSafe(MasksFile, o.FormatJSON);   // ghi tạm rồi đổi tên – như mọi tệp cấu hình (mất điện không mất vùng che đã vẽ)
    except
    end;
  finally
    o.Free;
  end;
end;

function MaskFilter(const R: TZones): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(R) do
  begin
    if Result <> '' then
      Result := Result + ',';
    Result := Result + Format('drawbox=x=iw*%s:y=ih*%s:w=iw*%s:h=ih*%s:color=black:t=fill', [F4(R[i].X), F4(R[i].Y), F4(R[i].W), F4(R[i].H)]);   {noi18n}
  end;
end;

function Join(const A: array of string): TStrArr;
var
  i: Integer;
begin
  Result := nil;
  SetLength(Result, Length(A));
  for i := 0 to High(A) do
    Result[i] := A[i];
end;

function TimelapseArgs(const ListFile, OutFile: string; SrcSec, TargetSec: Double; const Masks: TZones): TStrArr;
var
  k: Double;
  vf: string;
begin
  // khung khoá thường 1 – 4 giây / khung → setpts nén theo tỉ lệ thời lượng; fps 25 cho đầu ra mượt, scale ≤ 1280
  k := EnsureRange(TargetSec / Max(1, SrcSec), 0.0005, 1);
  vf := 'setpts=' + FormatFloat('0.######', k, DotFmt) + '*PTS,scale=''min(1280,iw)'':-2';   {noi18n}
  if Length(Masks) > 0 then
    vf := MaskFilter(Masks) + ',' + vf;
  Result := Join(['-hide_banner', '-loglevel', 'error', '-y', '-skip_frame', 'nokey', '-f', 'concat', '-safe', '0', '-i', ListFile,
    '-an', '-vf', vf, '-r', '25', '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '27', '-pix_fmt', 'yuv420p', '-movflags', '+faststart',
    OutFile]);
end;

function MaskedClipArgs(const ListFile, OutFile: string; const Masks: TZones): TStrArr;
begin
  Result := Join(['-hide_banner', '-loglevel', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', ListFile,
    '-vf', MaskFilter(Masks), '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '22', '-pix_fmt', 'yuv420p',
    '-c:a', 'aac', '-b:a', '64k', '-movflags', '+faststart', OutFile]);
end;

function RegionSearchArgs(const ListFile: string; const R: TZone; Sens: Double): TStrArr;
var
  vf: string;
begin
  // 2 hình / giây đủ bắt người / xe đi qua; thu nhỏ trước khi cắt cho nhanh
  vf := Format('fps=2,scale=640:-2,crop=iw*%s:ih*%s:iw*%s:ih*%s,select=gt(scene\,%s),metadata=print',   {noi18n}
    [F4(R.W), F4(R.H), F4(R.X), F4(R.Y), F4(EnsureRange(Sens, 0.002, 0.5))]);
  Result := Join(['-hide_banner', '-nostats', '-loglevel', 'info', '-f', 'concat', '-safe', '0', '-i', ListFile,
    '-an', '-vf', vf, '-f', 'null', '-']);
end;

function ParseRegionHits(const Output: string; MergeSec: Double): TDoubleArr;
var
  sl: TStringList;
  i, p, q: Integer;
  t, last: Double;
begin
  Result := nil;
  last := -1E9;
  sl := TStringList.Create;
  try
    sl.Text := Output;
    for i := 0 to sl.Count - 1 do
    begin
      // "[Parsed_metadata_4 @ …] frame:12 pts:6 pts_time:6"
      p := Pos('pts_time:', sl[i]);
      if p = 0 then
        Continue;
      q := p + 9;
      while (q <= Length(sl[i])) and (sl[i][q] in ['0'..'9', '.', '-']) do
        Inc(q);
      t := StrToFloatDef(Copy(sl[i], p + 9, q - p - 9), -1, DotFmt);
      if t < 0 then
        Continue;
      if t - last >= MergeSec then
      begin
        SetLength(Result, Length(Result) + 1);
        Result[High(Result)] := t;
      end;
      last := t;
    end;
  finally
    sl.Free;
  end;
end;

function ConcatToWall(const Segs: TSegs; T0, T1: TDateTime; Sec: Double): TDateTime;
var
  i: Integer;
  a, b, d: Double;
begin
  Result := T0 + Sec / SecsPerDay;
  for i := 0 to High(Segs) do
  begin
    if Segs[i].IsImage or (Segs[i].T1 <= T0) or (Segs[i].T0 >= T1) then
      Continue;
    a := Max(Segs[i].T0, T0);
    b := Min(Segs[i].T1, T1);
    d := (b - a) * SecsPerDay;
    if Sec <= d then
      Exit(a + Sec / SecsPerDay);
    Sec := Sec - d;
    Result := b + Sec / SecsPerDay;
  end;
end;

function RegionHadDamage(const Output: string): Boolean;
begin
  Result := ContainsText(Output, 'moov atom not found') or ContainsText(Output, 'Invalid data found') or
    ContainsText(Output, 'Impossible to open') or ContainsText(Output, 'error while decoding');
end;

{ ───────── cố vấn chất lượng luồng ───────── }

function LastValue(const S, Key: string): string;
var
  p, q: Integer;
begin
  Result := '';
  p := RPos(Key, S);
  if p = 0 then
    Exit;
  q := p + Length(Key);
  while (q <= Length(S)) and (S[q] = ' ') do
    Inc(q);
  p := q;
  while (q <= Length(S)) and not (S[q] in [' ', #13, #10]) do
    Inc(q);
  Result := Copy(S, p, q - p);
end;

procedure AddF(var R: TQualityReport; const S: string);
begin
  SetLength(R.Findings, Length(R.Findings) + 1);
  R.Findings[High(R.Findings)] := S;
end;

function CheckQuality(const Url: string; Seconds: Integer): TQualityReport;
var
  info: TStreamInfo;
  o, v, tmp: string;
  sl: TStringList;
  i: Integer;
  args: TStrArr;
  bitsK, px: Double;
begin
  Result := Default(TQualityReport);
  Seconds := EnsureRange(Seconds, 5, 120);
  if FFmpegExe = '' then
  begin
    Result.Err := _('Chưa có ffmpeg.');
    Exit;
  end;
  info := ProbeStream(Url);
  if not info.Ok then
  begin
    Result.Err := info.Err;
    Exit;
  end;
  Result.Codec := info.Codec;
  Result.Width := info.Width;
  Result.Height := info.Height;
  Result.NominalFps := info.Fps;
  Result.Audio := info.Audio;
  // chạy thử: chép nguyên luồng (không giải mã → đo đúng bitrate mạng) ra tệp tạm; -progress in frame / total_size / out_time_us
  tmp := UniqueTempFile('tccq', '.mkv');   // MKV: MPEG-TS biến MJPEG (camera HTTP) thành luồng dữ liệu riêng → đếm 0 gói
  if StartsText('rtsp', Url) then
    args := Join(['-hide_banner', '-loglevel', 'warning', '-nostats', '-progress', 'pipe:1', '-rtsp_transport', 'tcp', '-timeout', '8000000',
      '-i', Url, '-t', IntToStr(Seconds), '-map', '0:v:0', '-c', 'copy', '-f', 'matroska', '-y', tmp])
  else
    args := Join(['-hide_banner', '-loglevel', 'warning', '-nostats', '-progress', 'pipe:1', '-i', Url,
      '-t', IntToStr(Seconds), '-map', '0:v:0', '-c', 'copy', '-f', 'matroska', '-y', tmp]);
  Result.Frames := 0;
  try
    RunCapture(FFmpegExe, args, o, (Seconds + 25) * 1000);
    // chép nguyên thì -progress không có frame= → đếm gói hình trong tệp tạm
    v := '';
    if (FFprobeExe <> '') and FileExists(tmp) then
      RunCapture(FFprobeExe, ['-v', 'error', '-count_packets', '-select_streams', 'v:0',
        '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', tmp], v, 60000);
    // MPEG-TS: ffprobe in số gói cả ở mục chương trình lẫn mục luồng ("125\n\n125") → lấy dòng đầu
    v := Trim(v);
    if Pos(#10, v) > 0 then
      v := Trim(Copy(v, 1, Pos(#10, v) - 1));
    Result.Frames := StrToIntDef(v, 0);
  finally
    DeleteFile(tmp);
  end;
  o := ScrubSecrets(o);
  v := StringReplace(o, #13, LineEnding, [rfReplaceAll]);
  Result.Seconds := StrToInt64Def(LastValue(v, 'out_time_us='), 0) / 1E6;
  if Result.Seconds > 0.5 then
  begin
    Result.MeasuredFps := Result.Frames / Result.Seconds;
    Result.Kbps := StrToInt64Def(LastValue(v, 'total_size='), 0) * 8 / 1000 / Result.Seconds;
  end;
  sl := TStringList.Create;
  try
    sl.Text := v;
    for i := 0 to sl.Count - 1 do
      if ContainsText(sl[i], 'corrupt') or ContainsText(sl[i], 'missing') or ContainsText(sl[i], 'error') or
        ContainsText(sl[i], 'non monotonic') or ContainsText(sl[i], 'non-monotonic') or ContainsText(sl[i], 'max delay') or ContainsText(sl[i], 'RTP: PT') then
        Inc(Result.Errors);
  finally
    sl.Free;
  end;
  Result.Ok := Result.Frames > 0;
  if not Result.Ok then
  begin
    Result.Err := FriendlyErr(o);
    Exit;
  end;
  // ── nhận xét
  px := Result.Width * Result.Height;
  bitsK := Result.Kbps;
  if (Result.NominalFps > 0) and (Result.MeasuredFps < Result.NominalFps * 0.8) then
    AddF(Result, Format(_('FPS đo được %.1f thấp hơn khai báo %.0f – mạng chập chờn hoặc camera quá tải; thử giảm độ phân giải / bitrate.'),
      [Result.MeasuredFps, Result.NominalFps], DotFmt));
  if Result.Errors > 3 then
    AddF(Result, Format(_('%d lỗi luồng trong lúc đo (mất gói / khung hỏng) – kiểm tra dây mạng, wifi, switch; xem từ xa nên dùng luồng phụ.'), [Result.Errors]));
  if (SameText(Result.Codec, 'hevc') or SameText(Result.Codec, 'H.265')) and (px <= 1280 * 720) then
    AddF(Result, _('Luồng nhỏ dùng H.265: máy yếu / trình duyệt có thể không giải mã được – luồng phụ nên để H.264.'));
  if (px <= 1280 * 720) and (bitsK > 1500) then
    AddF(Result, Format(_('Luồng nhỏ mà bitrate %.0f kbps – cao cho luồng phụ; 256 – 1024 kbps là đủ, lưới nhiều ô sẽ nhẹ hơn.'), [bitsK], DotFmt));
  if (px >= 2560 * 1440) and (bitsK > 0) and (bitsK < 1200) then
    AddF(Result, Format(_('Độ phân giải cao nhưng bitrate chỉ %.0f kbps – hình sẽ vỡ khi có chuyển động; tăng bitrate trần (VBR).'), [bitsK], DotFmt));
  if Result.NominalFps > 25.5 then
    AddF(Result, _('Trên 25 hình / giây hiếm khi cần cho giám sát – giảm còn 15 – 25 để tiết kiệm ổ cứng và băng thông.'));
  if Length(Result.Findings) = 0 then
    AddF(Result, _('Luồng ổn định, thông số hợp lý.'));
end;

{ ───────── gói bằng chứng ───────── }

function JsonEsc(const S: string): string;
begin
  Result := StringToJSONString(S);
end;

function HtmlE(const S: string): string;
begin
  Result := StringReplace(StringReplace(StringReplace(S, '&', '&amp;', [rfReplaceAll]), '<', '&lt;', [rfReplaceAll]), '>', '&gt;', [rfReplaceAll]);
end;

function MakeEvidence(const Clip, CamTitle, OutDir: string; out Err: string; Start: TDateTime): string;
var
  dir, dst, sheet, hash, o, name, html: string;
  src, fs: TFileStream;
  info: TStreamInfo;
  t0: TDateTime;
  sl: TStringList;
  size: Int64;
  dur: Double;
  root: TJSONObject;
begin
  Result := '';
  Err := '';
  if not FileExists(Clip) then
  begin
    Err := _('Không thấy tệp.');
    Exit;
  end;
  name := ChangeFileExt(ExtractFileName(Clip), '');
  dir := IncludeTrailingPathDelimiter(OutDir) + 'bang-chung_' + SafeFileName(CamTitle + '_' + name, 80) + '_' +   {noi18n}
    FormatDateTime('yyyymmdd-hhnnss', Now) + PathDelim;
  if not ForceDirectories(dir) then
  begin
    Err := _('Không tạo được thư mục.');
    Exit;
  end;
  dst := dir + ExtractFileName(Clip);
  // 1. chép nguyên (không nén lại – giữ giá trị bằng chứng) + SHA-256 của bản chép
  try
    src := TFileStream.Create(Clip, fmOpenRead or fmShareDenyNone);
    try
      size := src.Size;
      fs := TFileStream.Create(dst, fmCreate);
      try
        fs.CopyFrom(src, 0);
      finally
        fs.Free;
      end;
    finally
      src.Free;
    end;
    fs := TFileStream.Create(dst, fmOpenRead or fmShareDenyWrite);
    try
      hash := LowerCase(Sha256Stream(fs));
    finally
      fs.Free;
    end;
  except
    on E: Exception do
    begin
      Err := E.Message;
      Exit;
    end;
  end;
  // 2. thông tin luồng + thời lượng
  info := ProbeStream(Clip);
  dur := 0;
  if (FFprobeExe <> '') and (RunCapture(FFprobeExe, ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', Clip], o, 30000) = 0) then
    dur := StrToFloatDef(Trim(o), 0, DotFmt);
  // 3. ảnh tóm tắt: 12 khung hình đều nhau trong lưới 4×3
  sheet := dir + 'tom-tat.jpg';   {noi18n}
  if (FFmpegExe <> '') and (dur > 0) then
    RunCapture(FFmpegExe, ['-hide_banner', '-loglevel', 'error', '-y', '-i', Clip, '-vf',
      'fps=' + FormatFloat('0.#####', 12 / dur, DotFmt) + ',scale=320:-2,tile=4x3', '-frames:v', '1', sheet], o, 120000);   {noi18n}
  // Start: giờ đầu của đoạn chọn trên thanh thời gian (tệp xuất clip_… không mang tên dạng đoạn ghi)
  if Start > 0 then
    t0 := Start
  else if not ParseSegName(ExtractFileName(Clip), t0) then
    t0 := 0;
  // 4. manifest.json – không tài khoản / mật khẩu / địa chỉ camera
  root := TJSONObject.Create;
  sl := TStringList.Create;
  try
    root.Add('kind', 'tcamkit-evidence');   {noi18n}
    root.Add('created', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now));
    root.Add('app', AppName + ' ' + AppVersion);
    root.Add('camera', CamTitle);
    root.Add('file', ExtractFileName(Clip));
    root.Add('sha256', hash);
    root.Add('bytes', size);
    if t0 > 0 then
      root.Add('recordedStart', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', t0));
    root.Add('durationSec', RoundTo(dur, -2));
    root.Add('codec', info.Codec);
    root.Add('resolution', Format('%dx%d', [info.Width, info.Height]));
    root.Add('note', 'Times are the recorder clock (check NVR / PC clock drift). File copied byte-for-byte, not re-encoded.');   {noi18n}
    sl.Text := root.FormatJSON;
    sl.WriteBOM := False;
    sl.SaveToFile(dir + 'manifest.json');
    // 5. index.html – mở bằng trình duyệt, in ra giấy được
    html := '<!doctype html><html><head><meta charset="utf-8"><title>' + HtmlE(_('Gói bằng chứng')) + '</title>' +
      '<style>body{font-family:system-ui,sans-serif;max-width:900px;margin:24px auto;color:#0F172A}td{padding:6px 10px;border-bottom:1px solid #E2E8F0}' +
      'code{word-break:break-all}img{max-width:100%;border:1px solid #E2E8F0}</style></head><body>' +
      '<h1>' + HtmlE(_('Gói bằng chứng')) + '</h1><table>' +
      '<tr><td>' + HtmlE(_('Camera')) + '</td><td>' + HtmlE(CamTitle) + '</td></tr>' +
      '<tr><td>' + HtmlE(_('Tệp')) + '</td><td>' + HtmlE(ExtractFileName(Clip)) + '</td></tr>' +
      '<tr><td>' + HtmlE(_('Bắt đầu ghi')) + '</td><td>' + IfThen(t0 > 0, FormatDateTime('yyyy-mm-dd hh:nn:ss', t0), '–') + '</td></tr>' +
      '<tr><td>' + HtmlE(_('Thời lượng')) + '</td><td>' + FormatFloat('0.0', dur, DotFmt) + ' s</td></tr>' +
      '<tr><td>' + HtmlE(_('Dung lượng')) + '</td><td>' + IntToStr(size) + ' bytes</td></tr>' +
      '<tr><td>SHA-256</td><td><code>' + hash + '</code></td></tr>' +
      '<tr><td>' + HtmlE(_('Tạo lúc')) + '</td><td>' + FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' · ' + HtmlE(AppName + ' ' + AppVersion) + '</td></tr></table>' +
      '<p>' + HtmlE(_('Tệp video được chép nguyên từng byte, không nén lại. Kiểm tra tính nguyên vẹn: tính SHA-256 của tệp và so với mã trên. Giờ ghi theo đồng hồ của máy ghi / đầu ghi.')) + '</p>' +
      IfThen(FileExists(sheet), '<img src="tom-tat.jpg" alt="">', '') + '</body></html>';
    sl.Text := html;
    sl.SaveToFile(dir + 'index.html');
  finally
    sl.Free;
    root.Free;
  end;
  Result := dir;
end;

end.
