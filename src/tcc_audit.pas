{ tCamKit – kiểm tra cấu hình toàn hệ thống (CHỈ ĐỌC) và kế hoạch lưu trữ theo bitrate thật.
  - AuditSystem: mỗi thiết bị → tcc_health.DeviceHealth (ổ cứng, giờ lệch, kênh mất kết nối, firmware cũ); mỗi kênh đang hiện, không
    riêng tư → tcc_forensic.CheckQuality trên LUỒNG PHỤ (thử ngắn, tối đa 4 việc song song); cộng các kiểm tra trên cấu hình đã lưu:
    tài khoản admin, nhiều thiết bị dùng chung một mật khẩu (so trong bộ nhớ – không bao giờ in mật khẩu), xem qua Internet bằng địa chỉ
    công cộng (mở cổng) thay vì VPN, luồng phụ H.265 / bitrate cao, độ phân giải cao bitrate thấp, > 25 hình / giây, chưa có địa chỉ dự
    phòng / địa điểm, kênh ẩn mà vẫn đang ghi. Mỗi kết luận: mức (nguy hiểm / cần chú ý / gợi ý), thiết bị, kênh, câu (đã dịch), gợi ý.
    Điểm 0–100 (100 trừ trọng số, mỗi loại có trần) + xếp loại.
  - StoragePlan: mỗi thư mục ghi (tcc_timeline) → dung lượng thật trung bình / ngày trong 7 ngày có bản ghi gần nhất, số ngày đang lưu,
    ổ ghi còn trống → số ngày tới khi đầy, số ngày lưu được nếu dành cả ổ; camera tăng dung lượng > 50 % so với các ngày trước.
  Không đổi cấu hình thiết bị, không thử mật khẩu. Báo cáo HTML / JSON không có tài khoản / mật khẩu / đường dẫn kèm mật khẩu. Không LCL. }
unit tcc_audit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams, tcc_health, tcc_forensic;

type
  TAuditSev = (asInfo, asWarn, asDanger);

  TAuditFinding = record
    Sev: TAuditSev;
    Code: string;        // khoá cố định (JSON / kiểm thử)
    CamId, Device: string;
    Ch: Integer;         // 0 = cả thiết bị / cả hệ thống
    ChName: string;
    Text, Hint: string;  // đã dịch, không có tài khoản / mật khẩu
  end;
  TAuditFindings = array of TAuditFinding;

  TAuditStream = record
    Cam, Ch: Integer;    // chỉ số thiết bị, số kênh thật
    Device, ChName: string;
    Q: TQualityReport;
  end;

  TCamUsage = record
    Folder: string;
    BytesPerDay: Double;     // trung bình / ngày (byte) – 0 = chưa đủ dữ liệu
    DaysUsed: Integer;       // số ngày đưa vào trung bình
    DaysKept: Integer;       // số ngày đang có bản ghi
    Oldest, Newest: TDateTime;
    TotalBytes: Int64;
    LastDay, PrevAvg: Double;   // byte ngày gần nhất / trung bình các ngày trước đó (phát hiện tăng đột biến)
    Jump: Boolean;
    JumpPct: Double;
  end;

  TStoragePlan = record
    Root: string;
    Ok: Boolean;             // có ít nhất một thư mục ghi
    Cams: array of TCamUsage;
    BytesPerDay: Double;
    TotalBytes: Int64;
    DiskFree, DiskTotal: Int64;   // -1 / 0 = không rõ
    DaysUntilFull: Double;   // -1 = không rõ
    DaysIfDedicated: Double; // -1 = không rõ
    MinKept, MaxKept: Integer;
  end;

  TAuditOptions = record
    StreamTest: Boolean;
    StreamSecs: Integer;     // 5..120 (mặc định 6)
    RecRoot: string;         // '' = không làm kế hoạch lưu trữ / kiểm tra kênh ẩn đang ghi
  end;

  { trạng thái chia sẻ với luồng gọi: Done / Total để hiện tiến độ, Cancel = dừng sớm (đặt từ luồng khác) }
  TAuditState = record
    Done, Total: LongInt;
    Cancel: Boolean;
  end;

  TAuditReport = record
    Started, Finished: TDateTime;
    Devices, Channels, Reached: Integer;
    Cancelled: Boolean;
    StreamTested: Boolean;
    Healths: TDevHealths;
    Streams: array of TAuditStream;
    Findings: TAuditFindings;   // nguy hiểm trước
    Score: Integer;
    Grade: string;           // A / B / C / D
    Plan: TStoragePlan;
    HasPlan: Boolean;
  end;

function DefaultAuditOptions: TAuditOptions;
function AuditSystem(const Cams: TCameras; const Opt: TAuditOptions; var St: TAuditState): TAuditReport;
function AuditSevKey(S: TAuditSev): string;
function AuditSevText(S: TAuditSev): string;
function AuditGradeText(const G: string): string;
function AuditJson(const R: TAuditReport): string;
function AuditHtml(const R: TAuditReport): string;
{ tóm tắt nhiều dòng (dòng lệnh / hộp thông báo): điểm + Top kết luận nặng nhất }
function AuditSummary(const R: TAuditReport; Top: Integer): string;

function StoragePlan(const RecRoot: string): TStoragePlan;
function StoragePlanJson(const P: TStoragePlan): string;
function StoragePlanText(const P: TStoragePlan): string;

implementation

uses
  StrUtils, DateUtils, Math, fpjson, tcc_sys, tcc_i18n, tcc_brand, tcc_timeline, tcc_events;

const
  MAX_STREAMS = 64;
  CODE_CAP = 20;     // một loại kết luận trừ tối đa ngần này điểm (16 kênh cùng một lỗi không thành 0 điểm)

{ ───────── việc nền song song ───────── }

type
  TAuditWorker = class(TThread)
  public
    Kind: Integer;       // 0 = sức khoẻ thiết bị, 1 = thử luồng
    Idx: Integer;        // chỉ số trong danh sách việc
    Cam: TCamera;
    Url: string;
    Secs: Integer;
    H: TDevHealth;
    Q: TQualityReport;
    Fin: Boolean;
    procedure Execute; override;
  end;

  TJob = record
    Kind, Cam, Ch: Integer;
  end;

procedure TAuditWorker.Execute;
begin
  try
    if Kind = 0 then
      H := DeviceHealth(Cam)
    else
      Q := CheckQuality(Url, Secs);
  except
    on E: Exception do
      Q.Err := ScrubSecrets(E.Message);
  end;
  Fin := True;
end;

function DefaultAuditOptions: TAuditOptions;
begin
  Result := Default(TAuditOptions);
  Result.StreamTest := True;
  Result.StreamSecs := 6;
end;

function AuditSevKey(S: TAuditSev): string;
const
  K: array[TAuditSev] of string = ('info', 'warning', 'danger');   {noi18n}
begin
  Result := K[S];
end;

function AuditSevText(S: TAuditSev): string;
begin
  case S of
    asDanger: Result := _('Nguy hiểm');
    asWarn: Result := _('Cần chú ý');
  else
    Result := _('Gợi ý');
  end;
end;

function AuditGradeText(const G: string): string;
begin
  case G of
    'A': Result := _('Tốt');
    'B': Result := _('Khá');
    'C': Result := _('Cần cải thiện');
  else
    Result := _('Kém');
  end;
end;

procedure AddF(var R: TAuditReport; Sev: TAuditSev; const Code: string; const C: TCamera; Ch: Integer; const Text, Hint: string);
var
  f: TAuditFinding;
begin
  f := Default(TAuditFinding);
  f.Sev := Sev;
  f.Code := Code;
  f.CamId := C.Id;
  f.Device := C.Name;
  f.Ch := Ch;
  if (Ch > 0) and IsNvr(C) then
    f.ChName := ChanName(C, Ch);
  f.Text := ScrubSecrets(Text);
  f.Hint := ScrubSecrets(Hint);
  SetLength(R.Findings, Length(R.Findings) + 1);
  R.Findings[High(R.Findings)] := f;
end;

function HostOf(const C: TCamera): string;
var
  sch, u, pw, path: string;
  port: Integer;
begin
  Result := C.Host;
  if (Result = '') and (C.Url <> '') and SplitUrl(C.Url, sch, u, pw, Result, port, path) then
    Exit;
end;

{ tên kênh offline của sức khoẻ trừ kênh riêng tư (báo cáo có thể đưa cho người khác) }
function OfflineVisible(const C: TCamera; const Names: string; out N: Integer): string;
var
  parts: TStringArray;
  i, k, ch: Integer;
  priv: Boolean;
begin
  Result := '';
  N := 0;
  parts := Names.Split([', ']);
  for i := 0 to High(parts) do
  begin
    priv := False;
    for k := 0 to ChanCount(C) - 1 do
    begin
      ch := ChanNo(C, k);
      if ChanPrivate(C, ch) and (ChanName(C, ch) = parts[i]) then
        priv := True;
    end;
    if priv or (Trim(parts[i]) = '') then
      Continue;
    Inc(N);
    Result := Result + IfThen(Result <> '', ', ', '') + parts[i];
  end;
end;

procedure HealthFindings(var R: TAuditReport; const C: TCamera; const H: TDevHealth);
var
  i, n: Integer;
  allBad: Boolean;
  fw: TDateTime;
  names: string;
begin
  if not H.Reached then
  begin
    if H.Err = _('Sai tài khoản hoặc mật khẩu.') then
      AddF(R, asWarn, 'wrong_password', C, 0, _('Sai tài khoản hoặc mật khẩu.'),   {noi18n}
        _('Sửa thiết bị và nhập lại tài khoản – nếu chưa đổi mật khẩu thì có thể người khác đã đổi.'))
    else
      AddF(R, asWarn, 'health_unreachable', C, 0, Format(_('Không đọc được sức khoẻ thiết bị: %s'), [H.Err]),   {noi18n}
        _('Kiểm tra thiết bị còn bật, cùng mạng, cổng web / ONVIF đúng.'));
    Exit;
  end;
  Inc(R.Reached);
  if IsNvr(C) and (H.Src <> 'onvif') and (Length(H.Hdds) = 0) then   {noi18n}
    AddF(R, asDanger, 'no_hdd', C, 0, _('Đầu ghi không có ổ cứng (hoặc không đọc được) – không ghi hình được.'),   {noi18n}
      _('Lắp / định dạng ổ cứng trên đầu ghi.'));
  allBad := Length(H.Hdds) > 0;
  for i := 0 to High(H.Hdds) do
    if H.Hdds[i].Ok then
      allBad := False
    else
      AddF(R, asDanger, 'hdd_error', C, 0, Format(_('Ổ cứng %s: %s – cần kiểm tra / thay ổ.'), [H.Hdds[i].Name, H.Hdds[i].Status]),   {noi18n}
        _('Sao lưu bản ghi quan trọng rồi thay ổ chuyên dụng cho camera.'));
  if allBad then
    AddF(R, asDanger, 'hdd_error', C, 0, _('Không còn ổ cứng nào ghi được.'), '');   {noi18n}
  if (H.DevTime > 0) and (Abs(H.DriftSec) > 120) then
    AddF(R, asWarn, 'clock_drift', C, 0, Format(_('Giờ thiết bị lệch %d giây so với máy tính.'), [H.DriftSec]),   {noi18n}
      _('Bật đồng bộ giờ (NTP) trên thiết bị – bản ghi sai giờ khó tìm lại, khó làm bằng chứng.'));
  if H.ChOffline > 0 then
  begin
    names := OfflineVisible(C, H.OfflineNames, n);
    if n > 0 then
      AddF(R, asWarn, 'channel_offline', C, 0, Format(_('%d kênh mất kết nối: %s'), [n, names]),   {noi18n}
        _('Kiểm tra nguồn, dây mạng / PoE của camera trên các kênh này.'));
  end;
  fw := 0;
  if (Length(H.FwDate) >= 10) and TryEncodeDate(StrToIntDef(Copy(H.FwDate, 1, 4), 0), StrToIntDef(Copy(H.FwDate, 6, 2), 0),
    StrToIntDef(Copy(H.FwDate, 9, 2), 0), fw) and (Now - fw > 3 * 365) then
    AddF(R, asInfo, 'firmware_old', C, 0, Format(_('Firmware phát hành %s (hơn 3 năm) – nên xem bản mới trên trang của hãng.'),   {noi18n}
      [Copy(H.FwDate, 1, 10)]), _('Firmware mới thường vá lỗ hổng bảo mật – chỉ tải từ trang chính thức của hãng.'));
end;

procedure StreamFindings(var R: TAuditReport; const C: TCamera; Ch: Integer; const Q: TQualityReport);
var
  px: Double;
begin
  if not Q.Ok then
  begin
    AddF(R, asWarn, 'stream_failed', C, Ch, Format(_('Không mở được luồng phụ: %s'), [Q.Err]),   {noi18n}
      _('Kiểm tra camera còn hình, tài khoản, cổng RTSP; luồng phụ phải được bật trên thiết bị.'));
    Exit;
  end;
  px := Q.Width * Q.Height;
  if SameText(Q.Codec, 'hevc') or SameText(Q.Codec, 'h265') or SameText(Q.Codec, 'H.265') then   {noi18n}
    AddF(R, asWarn, 'sub_h265', C, Ch, _('Luồng phụ dùng H.265.'),   {noi18n}
      _('Đặt luồng phụ H.264 – điện thoại, trình duyệt, máy yếu xem mượt hơn; luồng chính giữ H.265 để tiết kiệm ổ.'));
  if (px > 0) and (px <= 1280 * 720) and (Q.Kbps > 1500) then
    AddF(R, asWarn, 'sub_bitrate_high', C, Ch, Format(_('Luồng phụ %.0f kbps – quá cao.'), [Q.Kbps], DotFmt),   {noi18n}
      _('256 – 1024 kbps là đủ cho luồng phụ; xem nhiều ô và xem từ xa sẽ nhẹ hơn.'));
  if px > 1280 * 720 then
    AddF(R, asInfo, 'sub_res_high', C, Ch, Format(_('Luồng phụ độ phân giải %dx%d – lớn cho lưới nhiều ô.'), [Q.Width, Q.Height]),   {noi18n}
      _('Đặt luồng phụ 640x360 – 704x576 (D1) để lưới 16 ô vẫn nhẹ.'));
  if (px >= 2560 * 1440) and (Q.Kbps > 0) and (Q.Kbps < 1200) then
    AddF(R, asWarn, 'bitrate_low_hires', C, Ch, Format(_('Độ phân giải cao nhưng bitrate chỉ %.0f kbps.'), [Q.Kbps], DotFmt),   {noi18n}
      _('Tăng bitrate trần (VBR) – hình sẽ vỡ khi có chuyển động.'));
  if Q.NominalFps > 25.5 then
    AddF(R, asInfo, 'fps_high', C, Ch, Format(_('%.0f hình / giây.'), [Q.NominalFps], DotFmt),   {noi18n}
      _('15 – 25 hình / giây là đủ cho giám sát – tiết kiệm ổ cứng và băng thông.'));
  if (Q.NominalFps > 0) and (Q.MeasuredFps < Q.NominalFps * 0.8) then
    AddF(R, asWarn, 'fps_drop', C, Ch, Format(_('Đo được %.1f hình / giây, thấp hơn khai báo %.0f.'), [Q.MeasuredFps, Q.NominalFps], DotFmt),   {noi18n}
      _('Mạng chập chờn hoặc camera quá tải – kiểm tra dây mạng, wifi, giảm bitrate.'));
  if Q.Errors > 3 then
    AddF(R, asWarn, 'stream_errors', C, Ch, Format(_('%d lỗi luồng trong lúc đo (mất gói / khung hỏng).'), [Q.Errors]),   {noi18n}
      _('Kiểm tra dây mạng, switch, wifi giữa camera và máy xem.'));
end;

function SevWeight(S: TAuditSev): Integer;
begin
  case S of
    asDanger: Result := 15;
    asWarn: Result := 6;
  else
    Result := 2;
  end;
end;

procedure SortAndScore(var R: TAuditReport);
var
  sorted: TAuditFindings;
  s: TAuditSev;
  i, k, total: Integer;
  codes: TStringList;
begin
  sorted := nil;
  for s := High(TAuditSev) downto Low(TAuditSev) do
    for i := 0 to High(R.Findings) do
      if R.Findings[i].Sev = s then
      begin
        SetLength(sorted, Length(sorted) + 1);
        sorted[High(sorted)] := R.Findings[i];
      end;
  R.Findings := sorted;
  codes := TStringList.Create;
  try
    for i := 0 to High(R.Findings) do
    begin
      k := codes.IndexOfName(R.Findings[i].Code);
      if k < 0 then
        k := codes.Add(R.Findings[i].Code + '=0');
      codes.ValueFromIndex[k] := IntToStr(Min(CODE_CAP, StrToIntDef(codes.ValueFromIndex[k], 0) + SevWeight(R.Findings[i].Sev)));
    end;
    total := 0;
    for i := 0 to codes.Count - 1 do
      Inc(total, StrToIntDef(codes.ValueFromIndex[i], 0));
  finally
    codes.Free;
  end;
  R.Score := EnsureRange(100 - total, 0, 100);
  if R.Score >= 90 then
    R.Grade := 'A'
  else if R.Score >= 75 then
    R.Grade := 'B'
  else if R.Score >= 55 then
    R.Grade := 'C'
  else
    R.Grade := 'D';
end;

procedure StaticFindings(var R: TAuditReport; const Cams: TCameras; const Opt: TAuditOptions);
var
  i, j, k, ch, n, noAlt, noSite: Integer;
  used: array of Boolean;
  names, h, k2, dir: string;
  segs: TSegs;
  none: TCamera;
begin
  none := Default(TCamera);
  SetLength(used, Length(Cams));
  noAlt := 0;
  noSite := 0;
  for i := 0 to High(Cams) do
  begin
    h := HostOf(Cams[i]);
    // tài khoản quản trị dùng để xem
    if SameText(Trim(Cams[i].User), 'admin') then   {noi18n}
      AddF(R, asWarn, 'admin_account', Cams[i], 0, _('Đang xem bằng tài khoản quản trị (admin).'),   {noi18n}
        _('Tạo tài khoản chỉ xem trên thiết bị cho phần mềm / điện thoại – lộ mật khẩu cũng không đổi được cấu hình (blog: tài khoản chỉ xem).'));
    // không mật khẩu (thiết bị có tài khoản mà không có mật khẩu)
    if (Cams[i].Pass = '') and (Cams[i].User <> '') then
      AddF(R, asDanger, 'no_password', Cams[i], 0, _('Thiết bị không có mật khẩu.'),   {noi18n}
        _('Đặt mật khẩu mạnh trên thiết bị rồi nhập lại trong tCamKit – ai trong mạng cũng xem được camera không mật khẩu.'));
    // xem qua Internet bằng địa chỉ công cộng / DDNS = mở cổng trên router
    if (h <> '') and (PathKind(h) = 'WAN') then   {noi18n}
      AddF(R, asDanger, 'wan_exposed', Cams[i], 0, _('Kết nối RTSP qua địa chỉ Internet (mở cổng / DDNS) – không qua VPN.'),   {noi18n}
        _('Đóng cổng chuyển tiếp trên router, xem từ xa qua VPN (WireGuard / Tailscale) – camera mở cổng thường bị dò mật khẩu.'));
    for k := 0 to High(Cams[i].Alt) do
    begin
      k2 := Cams[i].Alt[k];
      if Pos(':', k2) > 0 then
        k2 := Copy(k2, 1, Pos(':', k2) - 1);
      if PathKind(k2) = 'WAN' then   {noi18n}
      begin
        AddF(R, asWarn, 'wan_backup', Cams[i], 0, _('Địa chỉ dự phòng là địa chỉ Internet (mở cổng / DDNS).'),   {noi18n}
          _('Dùng địa chỉ VPN (Tailscale 100.x / .ts.net) làm địa chỉ dự phòng thay cho mở cổng.'));
        Break;
      end;
    end;
    if (Length(Cams[i].Alt) = 0) and (h <> '') then
      Inc(noAlt);
    if Cams[i].Site = '' then
      Inc(noSite);
    // kênh ẩn mà vẫn đang ghi (bản ghi trong 24 giờ qua)
    if Opt.RecRoot <> '' then
      for k := 0 to ChanCount(Cams[i]) - 1 do
      begin
        ch := ChanNo(Cams[i], k);
        if not ChanHidden(Cams[i], ch) or ChanPrivate(Cams[i], ch) then
          Continue;
        dir := IncludeTrailingPathDelimiter(Opt.RecRoot) + EvFolder(Cams[i], ch);
        if not DirectoryExists(dir) then
          Continue;
        segs := ListSegs(dir, Date);
        if (Length(segs) > 0) and (segs[High(segs)].T1 > Now - 1) then
          AddF(R, asInfo, 'hidden_recorded', Cams[i], ch, _('Kênh đang ẩn khỏi lưới nhưng vẫn đang ghi hình.'),   {noi18n}
            _('Kiểm tra có cần ghi kênh này không – kênh ẩn vẫn tốn ổ cứng; nếu cần riêng tư hãy dùng kênh riêng tư.'));
      end;
  end;
  // nhiều thiết bị dùng chung một mật khẩu – so trong bộ nhớ, chỉ báo tên thiết bị
  for i := 0 to High(Cams) do
  begin
    if used[i] or (Cams[i].Pass = '') then
      Continue;
    n := 1;
    names := Cams[i].Name;
    for j := i + 1 to High(Cams) do
      if not used[j] and (Cams[j].Pass = Cams[i].Pass) then
      begin
        used[j] := True;
        Inc(n);
        if n <= 6 then
          names := names + ', ' + Cams[j].Name
        else if n = 7 then
          names := names + ', …';
      end;
    used[i] := True;
    if n >= 2 then
    begin
      AddF(R, TAuditSev(IfThen(n >= 4, Ord(asDanger), Ord(asWarn))), 'shared_password', none, 0,   {noi18n}
        Format(_('%d thiết bị dùng chung một mật khẩu: %s'), [n, names]),
        _('Mỗi thiết bị một mật khẩu riêng – lộ một mật khẩu không mở được cả hệ thống.'));
    end;
  end;
  if (noAlt > 0) and (Length(Cams) > 0) then
    AddF(R, asInfo, 'no_backup_address', none, 0, Format(_('%d thiết bị chưa có địa chỉ dự phòng (VPN / DDNS).'), [noAlt]),   {noi18n}
      _('Thêm địa chỉ VPN làm địa chỉ dự phòng để xem từ xa không cần mở cổng.'));
  if (noSite > 0) and (Length(Cams) >= 4) then
    AddF(R, asInfo, 'no_site', none, 0, Format(_('%d thiết bị chưa xếp địa điểm.'), [noSite]),   {noi18n}
      _('Đặt địa điểm (nhà, cửa hàng, chi nhánh) – tổng quan, sơ đồ và báo cáo gọn hơn.'));
end;

function AuditSystem(const Cams: TCameras; const Opt: TAuditOptions; var St: TAuditState): TAuditReport;
var
  jobs: array of TJob;
  w: array[0..3] of TAuditWorker;
  i, k, ch, nextJ, slot, nStreams, secs: Integer;
  running: Boolean;
  jb: TJob;
  st1: TAuditStream;
  plan: TStoragePlan;
  privDirs: TStringList;
  cu: array of TCamUsage;
begin
  Result := Default(TAuditReport);
  Result.Started := Now;
  Result.Devices := Length(Cams);
  Result.StreamTested := Opt.StreamTest;
  secs := EnsureRange(IfThen(Opt.StreamSecs > 0, Opt.StreamSecs, 6), 5, 120);
  SetLength(Result.Healths, Length(Cams));
  // danh sách việc: sức khoẻ mọi thiết bị có địa chỉ IP, rồi luồng phụ các kênh đang hiện, không riêng tư
  jobs := nil;
  nStreams := 0;
  for i := 0 to High(Cams) do
  begin
    Result.Healths[i] := Default(TDevHealth);
    Result.Healths[i].CamId := Cams[i].Id;
    Result.Healths[i].Name := Cams[i].Name;
    Result.Healths[i].Site := Cams[i].Site;
    Inc(Result.Channels, ChanCount(Cams[i]));
    if Cams[i].Host <> '' then
    begin
      jb.Kind := 0;
      jb.Cam := i;
      jb.Ch := 0;
      SetLength(jobs, Length(jobs) + 1);
      jobs[High(jobs)] := jb;
    end;
  end;
  if Opt.StreamTest then
    for i := 0 to High(Cams) do
      for k := 0 to ChanCount(Cams[i]) - 1 do
      begin
        ch := ChanNo(Cams[i], k);
        if ChanHidden(Cams[i], ch) or ChanPrivate(Cams[i], ch) or (nStreams >= MAX_STREAMS) then
          Continue;
        if StreamUrlCh(Cams[i], ch, False) = '' then
          Continue;
        jb.Kind := 1;
        jb.Cam := i;
        jb.Ch := ch;
        SetLength(jobs, Length(jobs) + 1);
        jobs[High(jobs)] := jb;
        Inc(nStreams);
      end;
  St.Done := 0;
  St.Total := Length(jobs) + 1;
  FillChar(w, SizeOf(w), 0);
  nextJ := 0;
  repeat
    running := False;
    for slot := 0 to High(w) do
      if w[slot] <> nil then
      begin
        if not w[slot].Fin then
        begin
          running := True;
          Continue;
        end;
        w[slot].WaitFor;
        jb := jobs[w[slot].Idx];
        if w[slot].Kind = 0 then
        begin
          Result.Healths[jb.Cam] := w[slot].H;
          HealthFindings(Result, Cams[jb.Cam], w[slot].H);
        end
        else
        begin
          st1 := Default(TAuditStream);
          st1.Cam := jb.Cam;
          st1.Ch := jb.Ch;
          st1.Device := Cams[jb.Cam].Name;
          if IsNvr(Cams[jb.Cam]) then
            st1.ChName := ChanName(Cams[jb.Cam], jb.Ch);
          st1.Q := w[slot].Q;
          SetLength(Result.Streams, Length(Result.Streams) + 1);
          Result.Streams[High(Result.Streams)] := st1;
          StreamFindings(Result, Cams[jb.Cam], jb.Ch, w[slot].Q);
        end;
        FreeAndNil(w[slot]);
        InterlockedIncrement(St.Done);
      end;
    if not St.Cancel then
      for slot := 0 to High(w) do
        if (w[slot] = nil) and (nextJ <= High(jobs)) then
        begin
          w[slot] := TAuditWorker.Create(True);
          w[slot].FreeOnTerminate := False;
          w[slot].Idx := nextJ;
          w[slot].Kind := jobs[nextJ].Kind;
          w[slot].Cam := Cams[jobs[nextJ].Cam];
          w[slot].Secs := secs;
          if jobs[nextJ].Kind = 1 then
            w[slot].Url := StreamUrlCh(Cams[jobs[nextJ].Cam], jobs[nextJ].Ch, False);
          w[slot].Start;
          running := True;
          Inc(nextJ);
        end;
    if running then
      Sleep(60);
  until not running and (St.Cancel or (nextJ > High(jobs)));
  Result.Cancelled := St.Cancel;
  StaticFindings(Result, Cams, Opt);
  // kế hoạch lưu trữ: bỏ hàng thư mục của kênh riêng tư (tổng vẫn tính)
  if (Opt.RecRoot <> '') and not St.Cancel then
  begin
    plan := StoragePlan(Opt.RecRoot);
    privDirs := TStringList.Create;
    try
      privDirs.CaseSensitive := False;
      for i := 0 to High(Cams) do
        for k := 0 to ChanCount(Cams[i]) - 1 do
          if ChanPrivate(Cams[i], ChanNo(Cams[i], k)) then
            privDirs.Add(EvFolder(Cams[i], ChanNo(Cams[i], k)));
      cu := nil;
      for i := 0 to High(plan.Cams) do
        if privDirs.IndexOf(plan.Cams[i].Folder) < 0 then
        begin
          SetLength(cu, Length(cu) + 1);
          cu[High(cu)] := plan.Cams[i];
        end;
      plan.Cams := cu;
    finally
      privDirs.Free;
    end;
    Result.Plan := plan;
    Result.HasPlan := plan.Ok;
    if plan.Ok and (plan.DaysUntilFull >= 0) and (plan.DaysUntilFull < 14) then
      AddF(Result, TAuditSev(IfThen(plan.DaysUntilFull < 3, Ord(asDanger), Ord(asWarn))), 'disk_full_soon', Default(TCamera), 0,   {noi18n}
        Format(_('Ổ ghi đầy sau khoảng %.0f ngày với mức ghi hiện tại.'), [plan.DaysUntilFull], DotFmt),
        _('Bật tự xoá bản ghi cũ (số ngày lưu) hoặc thêm ổ – ổ đầy thì ngừng ghi.'));
    for i := 0 to High(plan.Cams) do
      if plan.Cams[i].Jump then
        AddF(Result, asInfo, 'bitrate_jump', Default(TCamera), 0,   {noi18n}
          Format(_('%s: dung lượng ghi ngày gần nhất tăng %.0f%% so với các ngày trước.'), [plan.Cams[i].Folder, plan.Cams[i].JumpPct], DotFmt),
          _('Có thể bitrate bị đổi, nhiễu ban đêm (IR) hoặc cây lay trong khung hình – xem lại cài đặt luồng chính.'));
  end;
  InterlockedIncrement(St.Done);
  SortAndScore(Result);
  Result.Finished := Now;
end;

{ ───────── kế hoạch lưu trữ ───────── }

function StoragePlan(const RecRoot: string): TStoragePlan;
var
  folders: TStrArr;
  i, k, n, a, b: Integer;
  segs: TSegs;
  dayKey: array of string;
  dayBytes: array of Int64;
  dk, today: string;
  u: TCamUsage;
  sum: Double;
  todayFirst: TDateTime;
  tot: Int64;
begin
  Result := Default(TStoragePlan);
  Result.Root := RecRoot;
  Result.DiskFree := -1;
  Result.DaysUntilFull := -1;
  Result.DaysIfDedicated := -1;
  Result.MinKept := MaxInt;
  if (RecRoot = '') or not DirectoryExists(RecRoot) then
  begin
    Result.MinKept := 0;
    Exit;
  end;
  today := FormatDateTime('yyyy-mm-dd', Date);
  folders := CamFolders(RecRoot);
  for i := 0 to High(folders) do
  begin
    segs := ListSegs(IncludeTrailingPathDelimiter(RecRoot) + folders[i], 0);
    if Length(segs) = 0 then
      Continue;
    u := Default(TCamUsage);
    u.Folder := folders[i];
    u.Oldest := segs[0].T0;
    u.Newest := segs[High(segs)].T1;
    dayKey := nil;
    dayBytes := nil;
    todayFirst := 0;
    for k := 0 to High(segs) do
    begin
      Inc(u.TotalBytes, segs[k].Size);
      dk := FormatDateTime('yyyy-mm-dd', segs[k].T0);
      if (Length(dayKey) = 0) or (dayKey[High(dayKey)] <> dk) then
      begin
        SetLength(dayKey, Length(dayKey) + 1);
        SetLength(dayBytes, Length(dayBytes) + 1);
        dayKey[High(dayKey)] := dk;
        dayBytes[High(dayBytes)] := 0;
      end;
      Inc(dayBytes[High(dayBytes)], segs[k].Size);
      if (dk = today) and (todayFirst = 0) then
        todayFirst := segs[k].T0;
    end;
    u.DaysKept := Length(dayKey);
    // ngày đủ: bỏ hôm nay (đang ghi dở); có từ 3 ngày thì bỏ cả ngày cũ nhất (thường ghi dở / đã bị xoá bớt)
    b := High(dayKey);
    if (b >= 0) and (dayKey[b] = today) then
      Dec(b);
    a := 0;
    if b - a + 1 >= 3 then
      Inc(a);
    a := Max(a, b - 6);   // 7 ngày gần nhất
    n := b - a + 1;
    if n > 0 then
    begin
      sum := 0;
      for k := a to b do
        sum := sum + dayBytes[k];
      u.BytesPerDay := sum / n;
      u.DaysUsed := n;
      u.LastDay := dayBytes[b];
      if n >= 3 then
      begin
        u.PrevAvg := (sum - dayBytes[b]) / (n - 1);
        if (u.PrevAvg > 0) and (u.LastDay > u.PrevAvg * 1.5) then
        begin
          u.Jump := True;
          u.JumpPct := (u.LastDay / u.PrevAvg - 1) * 100;
        end;
      end;
    end
    else if (todayFirst > 0) and (Now - todayFirst > 1 / 24) then
    begin
      // chỉ có bản ghi hôm nay: suy ra theo số giờ đã ghi
      u.BytesPerDay := dayBytes[High(dayBytes)] / (Now - todayFirst);
      u.DaysUsed := 0;
    end;
    SetLength(Result.Cams, Length(Result.Cams) + 1);
    Result.Cams[High(Result.Cams)] := u;
    Result.BytesPerDay := Result.BytesPerDay + u.BytesPerDay;
    Inc(Result.TotalBytes, u.TotalBytes);
    Result.MinKept := Min(Result.MinKept, u.DaysKept);
    Result.MaxKept := Max(Result.MaxKept, u.DaysKept);
  end;
  Result.Ok := Length(Result.Cams) > 0;
  if not Result.Ok then
    Result.MinKept := 0;
  tot := 0;
  Result.DiskFree := DiskFreeOf(RecRoot, tot);
  Result.DiskTotal := tot;
  if Result.BytesPerDay > 0 then
  begin
    if Result.DiskFree >= 0 then
      Result.DaysUntilFull := Result.DiskFree / Result.BytesPerDay;
    if Result.DiskTotal > 0 then
      Result.DaysIfDedicated := Result.DiskTotal / Result.BytesPerDay;
  end;
end;

function F1(D: Double): string;
begin
  Result := FormatFloat('0.#', D, DotFmt);
end;

function PlanJsonObj(const P: TStoragePlan): TJSONObject;
var
  a: TJSONArray;
  i: Integer;
  o: TJSONObject;
begin
  Result := TJSONObject.Create(['folder', P.Root, 'ok', P.Ok, 'bytes_per_day', Round(P.BytesPerDay),
    'total_bytes', P.TotalBytes, 'disk_free_bytes', P.DiskFree, 'disk_total_bytes', P.DiskTotal,
    'days_until_full', Round(P.DaysUntilFull), 'days_if_dedicated', Round(P.DaysIfDedicated),
    'days_kept_min', P.MinKept, 'days_kept_max', P.MaxKept]);
  a := TJSONArray.Create;
  for i := 0 to High(P.Cams) do
  begin
    o := TJSONObject.Create(['camera', P.Cams[i].Folder, 'bytes_per_day', Round(P.Cams[i].BytesPerDay),
      'days_averaged', P.Cams[i].DaysUsed, 'days_kept', P.Cams[i].DaysKept, 'total_bytes', P.Cams[i].TotalBytes,
      'oldest', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', P.Cams[i].Oldest), 'newest', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', P.Cams[i].Newest),
      'jump', P.Cams[i].Jump]);
    if P.Cams[i].Jump then
      o.Add('jump_percent', Round(P.Cams[i].JumpPct));
    a.Add(o);
  end;
  Result.Add('cameras', a);
end;

function StoragePlanJson(const P: TStoragePlan): string;
var
  o: TJSONObject;
begin
  o := PlanJsonObj(P);
  try
    Result := o.FormatJSON;
  finally
    o.Free;
  end;
end;

function DaysText(D: Double): string;
begin
  if D < 0 then
    Result := '–'
  else
    Result := Format(_('%s ngày'), [FormatFloat('0', D)]);
end;

function StoragePlanText(const P: TStoragePlan): string;
var
  sb: TStringList;
  i: Integer;
begin
  sb := TStringList.Create;
  try
    if not P.Ok then
      sb.Add(Format(_('Chưa có bản ghi trong %s.'), [P.Root]))
    else
    begin
      sb.Add(Format(_('Thư mục ghi: %s'), [P.Root]));
      sb.Add(Format(_('Ghi thật: %s / ngày (%d camera) · đang lưu %s, %d – %d ngày'),
        [HumanBytes(Round(P.BytesPerDay)), Length(P.Cams), HumanBytes(P.TotalBytes), P.MinKept, P.MaxKept]));
      if P.DiskTotal > 0 then
        sb.Add(Format(_('Ổ ghi: trống %s / %s · đầy sau: %s · nếu dành cả ổ: lưu được %s'),
          [HumanBytes(Max(0, P.DiskFree)), HumanBytes(P.DiskTotal), DaysText(P.DaysUntilFull), DaysText(P.DaysIfDedicated)]));
      for i := 0 to High(P.Cams) do
        sb.Add('  ' + Format(_('%s: %s / ngày · %d ngày bản ghi%s'), [P.Cams[i].Folder, HumanBytes(Round(P.Cams[i].BytesPerDay)),
          P.Cams[i].DaysKept, IfThen(P.Cams[i].Jump, ' · ' + Format(_('tăng %.0f%% so với các ngày trước'), [P.Cams[i].JumpPct], DotFmt), '')]));
    end;
    Result := TrimRight(sb.Text);
  finally
    sb.Free;
  end;
end;

{ ───────── JSON / tóm tắt ───────── }

function AuditJson(const R: TAuditReport): string;
var
  o, f: TJSONObject;
  a: TJSONArray;
  i, nD, nW, nI: Integer;
  hh: TDevHealth;
begin
  nD := 0; nW := 0; nI := 0;
  for i := 0 to High(R.Findings) do
    case R.Findings[i].Sev of
      asDanger: Inc(nD);
      asWarn: Inc(nW);
    else
      Inc(nI);
    end;
  o := TJSONObject.Create(['score', R.Score, 'grade', R.Grade, 'grade_text', AuditGradeText(R.Grade), 'devices', R.Devices,
    'channels', R.Channels, 'devices_reached', R.Reached, 'streams_tested', Length(R.Streams), 'cancelled', R.Cancelled,
    'danger', nD, 'warning', nW, 'info', nI,
    'checked', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', R.Finished),
    'method', 'Read-only: vendor health APIs / ONVIF, short sub-stream tests, checks on the saved configuration. Never changes device settings, never outputs passwords.']);   {noi18n}
  a := TJSONArray.Create;
  for i := 0 to High(R.Findings) do
  begin
    f := TJSONObject.Create(['severity', AuditSevKey(R.Findings[i].Sev), 'code', R.Findings[i].Code, 'device', R.Findings[i].Device,
      'device_id', R.Findings[i].CamId, 'channel', R.Findings[i].Ch, 'text', ScrubSecrets(R.Findings[i].Text),
      'suggestion', ScrubSecrets(R.Findings[i].Hint)]);
    if R.Findings[i].ChName <> '' then
      f.Add('channel_name', R.Findings[i].ChName);
    a.Add(f);
  end;
  o.Add('findings', a);
  a := TJSONArray.Create;
  for i := 0 to High(R.Healths) do
  begin
    hh := R.Healths[i];
    a.Add(TJSONObject.Create(['device', hh.Name, 'device_id', hh.CamId, 'site', hh.Site, 'reached', hh.Reached,
      'level', HealthLevelKey(hh.Level), 'model', hh.Model, 'firmware', hh.Firmware, 'firmware_date', hh.FwDate,
      'clock_drift_seconds', hh.DriftSec, 'hdds', Length(hh.Hdds)]));
  end;
  o.Add('device_health', a);
  a := TJSONArray.Create;
  for i := 0 to High(R.Streams) do
    a.Add(TJSONObject.Create(['device', R.Streams[i].Device, 'channel', R.Streams[i].Ch, 'channel_name', R.Streams[i].ChName,
      'ok', R.Streams[i].Q.Ok, 'codec', R.Streams[i].Q.Codec, 'width', R.Streams[i].Q.Width, 'height', R.Streams[i].Q.Height,
      'fps', StrToFloat(F1(R.Streams[i].Q.NominalFps), DotFmt), 'measured_fps', StrToFloat(F1(R.Streams[i].Q.MeasuredFps), DotFmt),
      'kbps', Round(R.Streams[i].Q.Kbps), 'errors', R.Streams[i].Q.Errors, 'error', ScrubSecrets(R.Streams[i].Q.Err)]));
  o.Add('sub_streams', a);
  if R.HasPlan then
    o.Add('storage_plan', PlanJsonObj(R.Plan));
  try
    Result := o.FormatJSON;
  finally
    o.Free;
  end;
end;

function AuditSummary(const R: TAuditReport; Top: Integer): string;
var
  i: Integer;
  dev: string;
begin
  Result := Format(_('Điểm %d / 100 – %s (%d thiết bị, %d kênh, %d kết luận)'),
    [R.Score, AuditGradeText(R.Grade), R.Devices, R.Channels, Length(R.Findings)]);
  if R.Cancelled then
    Result := Result + LineEnding + _('Đã dừng giữa chừng – kết quả chưa đủ.');
  for i := 0 to Min(Top, Length(R.Findings)) - 1 do
  begin
    dev := R.Findings[i].Device;
    if R.Findings[i].ChName <> '' then
      dev := dev + ' · ' + R.Findings[i].ChName;
    Result := Result + LineEnding + '• [' + AuditSevText(R.Findings[i].Sev) + '] ' + IfThen(dev <> '', dev + ': ', '') + R.Findings[i].Text;
  end;
  Result := ScrubSecrets(Result);
end;

{ ───────── báo cáo HTML ───────── }

function Esc(const S: string): string;
begin
  Result := StringReplace(StringReplace(StringReplace(StringReplace(ScrubSecrets(S), '&', '&amp;', [rfReplaceAll]), '<', '&lt;', [rfReplaceAll]),
    '>', '&gt;', [rfReplaceAll]), '"', '&quot;', [rfReplaceAll]);
end;

function AuditHtml(const R: TAuditReport): string;
var
  sb: TStringBuilder;
  i, k: Integer;
  cls, dev, clr: string;
  hh: TDevHealth;
  tot, fr: Int64;
  q: TQualityReport;
begin
  sb := TStringBuilder.Create;
  try
    case R.Grade of
      'A': clr := '#15803d';   {noi18n}
      'B': clr := '#3d9bff';   {noi18n}
      'C': clr := '#b45309';   {noi18n}
    else
      clr := '#b91c1c';   {noi18n}
    end;
    sb.Append('<!DOCTYPE html><html lang="' + IfThen(CurLang = 'en', 'en', 'vi') + '"><head><meta charset="utf-8">' +   {noi18n}
      '<meta name="viewport" content="width=device-width,initial-scale=1"><title>' + Esc(_('Kiểm tra cấu hình hệ thống camera')) + '</title>');   {noi18n}
    sb.Append('<style>body{font:14px/1.5 "Exo 2",system-ui,sans-serif;color:#1f2430;margin:24px auto;max-width:1000px;padding:0 16px}' +   {noi18n}
      'h1,h2{font-family:"Chakra Petch",sans-serif}h1{margin:0}h2{border-bottom:2px solid #e5e7eb;padding-bottom:4px;margin-top:32px}' +   {noi18n}
      '.mut{color:#6b7280}table{border-collapse:collapse;width:100%;margin:8px 0}' +   {noi18n}
      'td,th{border:1px solid #e5e7eb;padding:6px 8px;text-align:left;vertical-align:top}th{background:#f3f4f6}' +   {noi18n}
      '.danger{color:#b91c1c;font-weight:600}.warning{color:#b45309;font-weight:600}.info{color:#2563eb;font-weight:600}.ok{color:#15803d;font-weight:600}' +   {noi18n}
      '.score{display:flex;gap:20px;align-items:center;margin:16px 0}.big{font:700 56px/1 "Chakra Petch",sans-serif}' +   {noi18n}
      '.chip{display:inline-block;padding:2px 10px;border-radius:12px;background:#f3f4f6;margin-right:6px}' +   {noi18n}
      '@media print{.noprint{display:none}body{margin:0}}</style></head><body>');   {noi18n}
    sb.Append('<p class="noprint"><button onclick="print()">' + Esc(_('In / lưu PDF')) + '</button></p>');   {noi18n}
    sb.Append('<h1>' + Esc(_('Kiểm tra cấu hình hệ thống camera')) + '</h1>');   {noi18n}
    sb.Append('<p class="mut">' + Esc(Format(_('Lập ngày %s bằng %s %s – %s'), [FormatDateTime('dd"/"mm"/"yyyy hh:nn', R.Finished), AppName, AppVersion, AppPageUrl])) + '</p>');   {noi18n}
    sb.Append('<div class="score"><div class="big" style="color:' + clr + '">' + IntToStr(R.Score) + '</div><div><b style="color:' + clr + '">' +   {noi18n}
      Esc(Format(_('Xếp loại %s – %s'), [R.Grade, AuditGradeText(R.Grade)])) + '</b><br>' +
      Esc(Format(_('%d thiết bị · %d kênh · đọc được %d thiết bị · thử %d luồng phụ'), [R.Devices, R.Channels, R.Reached, Length(R.Streams)])) + '</div></div>');   {noi18n}
    if R.Cancelled then
      sb.Append('<p class="warning">' + Esc(_('Đã dừng giữa chừng – kết quả chưa đủ.')) + '</p>');   {noi18n}
    if not R.StreamTested then
      sb.Append('<p class="mut">' + Esc(_('Không thử luồng (bỏ qua kiểm tra luồng phụ).')) + '</p>');   {noi18n}
    sb.Append('<p class="mut">' + Esc(_('Chỉ đọc: không đổi cấu hình thiết bị, không thử mật khẩu. Báo cáo không chứa tài khoản / mật khẩu.')) + '</p>');   {noi18n}
    // kết luận
    sb.Append('<h2>' + Esc(_('Kết luận và gợi ý')) + '</h2>');   {noi18n}
    if Length(R.Findings) = 0 then
      sb.Append('<p class="ok">' + Esc(_('Không phát hiện vấn đề.')) + '</p>')   {noi18n}
    else
    begin
      sb.Append('<table><tr><th>' + Esc(_('Mức')) + '</th><th>' + Esc(_('Thiết bị')) + '</th><th>' + Esc(_('Kết luận')) + '</th><th>' +   {noi18n}
        Esc(_('Gợi ý')) + '</th></tr>');   {noi18n}
      for i := 0 to High(R.Findings) do
      begin
        dev := R.Findings[i].Device;
        if R.Findings[i].ChName <> '' then
          dev := dev + ' · ' + R.Findings[i].ChName;
        sb.Append('<tr><td class="' + AuditSevKey(R.Findings[i].Sev) + '">' + Esc(AuditSevText(R.Findings[i].Sev)) + '</td><td>' +   {noi18n}
          Esc(IfThen(dev <> '', dev, _('Cả hệ thống'))) + '</td><td>' + Esc(R.Findings[i].Text) + '</td><td>' + Esc(R.Findings[i].Hint) + '</td></tr>');   {noi18n}
      end;
      sb.Append('</table>');   {noi18n}
    end;
    // thiết bị
    sb.Append('<h2>' + Esc(_('Thiết bị')) + '</h2><table><tr><th>' + Esc(_('Tên')) + '</th><th>' + Esc(_('Địa điểm')) + '</th><th>' +   {noi18n}
      Esc(_('Model / firmware')) + '</th><th>' + Esc(_('Ổ cứng')) + '</th><th>' + Esc(_('Sức khoẻ')) + '</th></tr>');   {noi18n}
    for i := 0 to High(R.Healths) do
    begin
      hh := R.Healths[i];
      case hh.Level of
        hlGood: cls := 'ok';   {noi18n}
        hlWarn: cls := 'warning';   {noi18n}
        hlDanger: cls := 'danger';   {noi18n}
      else
        cls := 'mut';   {noi18n}
      end;
      tot := 0;
      fr := 0;
      for k := 0 to High(hh.Hdds) do
        if hh.Hdds[k].Total > 0 then
        begin
          Inc(tot, hh.Hdds[k].Total);
          Inc(fr, Max(0, hh.Hdds[k].Free));
        end;
      sb.Append('<tr><td>' + Esc(hh.Name) + '</td><td>' + Esc(IfThen(hh.Site <> '', hh.Site, '–')) + '</td><td>' +   {noi18n}
        Esc(Trim(hh.Model + ' ' + hh.Firmware + IfThen(hh.FwDate <> '', ' (' + hh.FwDate + ')', ''))) + '</td><td>' +   {noi18n}
        Esc(IfThen(tot > 0, Format(_('%s, trống %s'), [HumanBytes(tot), HumanBytes(fr)]), '–')) + '</td><td class="' + cls + '">' +   {noi18n}
        Esc(IfThen(hh.Reached, HealthLevelText(hh.Level), IfThen(hh.Err <> '', hh.Err, _('Chưa kiểm tra.')))) + '</td></tr>');   {noi18n}
    end;
    sb.Append('</table>');   {noi18n}
    // luồng phụ
    if Length(R.Streams) > 0 then
    begin
      sb.Append('<h2>' + Esc(_('Luồng phụ (thử ngắn)')) + '</h2><table><tr><th>' + Esc(_('Kênh')) + '</th><th>' + Esc(_('Mã hoá')) + '</th><th>' +   {noi18n}
        Esc(_('Độ phân giải')) + '</th><th>' + Esc(_('Hình / giây')) + '</th><th>' + Esc(_('Bitrate')) + '</th></tr>');   {noi18n}
      for i := 0 to High(R.Streams) do
      begin
        q := R.Streams[i].Q;
        dev := R.Streams[i].Device + IfThen(R.Streams[i].ChName <> '', ' · ' + R.Streams[i].ChName, '');
        if q.Ok then
          sb.Append('<tr><td>' + Esc(dev) + '</td><td>' + Esc(UpperCase(q.Codec)) + '</td><td>' + Format('%dx%d', [q.Width, q.Height]) +   {noi18n}
            '</td><td>' + Esc(F1(q.MeasuredFps) + ' / ' + F1(q.NominalFps)) + '</td><td>' + Esc(Format('%.0f kbps', [q.Kbps], DotFmt)) + '</td></tr>')   {noi18n}
        else
          sb.Append('<tr><td>' + Esc(dev) + '</td><td colspan="4" class="warning">' + Esc(q.Err) + '</td></tr>');   {noi18n}
      end;
      sb.Append('</table>');   {noi18n}
    end;
    // kế hoạch lưu trữ
    if R.HasPlan then
    begin
      sb.Append('<h2>' + Esc(_('Kế hoạch lưu trữ (theo dung lượng ghi thật)')) + '</h2>');   {noi18n}
      sb.Append('<p><span class="chip">' + Esc(Format(_('Ghi thật: %s / ngày'), [HumanBytes(Round(R.Plan.BytesPerDay))])) + '</span>');   {noi18n}
      if R.Plan.DiskTotal > 0 then
        sb.Append('<span class="chip">' + Esc(Format(_('Ổ trống %s / %s'), [HumanBytes(Max(0, R.Plan.DiskFree)), HumanBytes(R.Plan.DiskTotal)])) + '</span>' +   {noi18n}
          '<span class="chip">' + Esc(Format(_('Đầy sau: %s'), [DaysText(R.Plan.DaysUntilFull)])) + '</span>' +   {noi18n}
          '<span class="chip">' + Esc(Format(_('Dành cả ổ: lưu được %s'), [DaysText(R.Plan.DaysIfDedicated)])) + '</span>');   {noi18n}
      sb.Append('</p><table><tr><th>' + Esc(_('Camera')) + '</th><th>' + Esc(_('Mỗi ngày')) + '</th><th>' + Esc(_('Đang lưu')) + '</th><th>' +   {noi18n}
        Esc(_('Ghi chú')) + '</th></tr>');   {noi18n}
      for i := 0 to High(R.Plan.Cams) do
        sb.Append('<tr><td>' + Esc(R.Plan.Cams[i].Folder) + '</td><td>' + Esc(HumanBytes(Round(R.Plan.Cams[i].BytesPerDay))) + '</td><td>' +   {noi18n}
          Esc(Format(_('%d ngày · %s'), [R.Plan.Cams[i].DaysKept, HumanBytes(R.Plan.Cams[i].TotalBytes)])) + '</td><td>' +   {noi18n}
          IfThen(R.Plan.Cams[i].Jump, '<span class="warning">' + Esc(Format(_('tăng %.0f%% so với các ngày trước'), [R.Plan.Cams[i].JumpPct], DotFmt)) + '</span>', '') +   {noi18n}
          '</td></tr>');   {noi18n}
      sb.Append('</table>');   {noi18n}
    end;
    sb.Append('<p class="mut" style="margin-top:32px">' + Esc(Format(_('Báo cáo do %s lập – %s'), [AppName, AppPageUrl])) + '</p></body></html>');   {noi18n}
    Result := sb.ToString;
  finally
    sb.Free;
  end;
end;

end.
