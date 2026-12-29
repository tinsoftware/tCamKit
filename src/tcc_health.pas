{ tCamKit – kiểm tra sức khoẻ camera / đầu ghi (CHỈ ĐỌC, API chính thức) và báo cáo bàn giao lắp đặt.
  - Hikvision / Ezviz (ISAPI): /ISAPI/System/deviceInfo (model, sê-ri, firmware + ngày phát hành, MAC) · /ISAPI/ContentMgmt/Storage (ổ cứng:
    dung lượng, còn trống, trạng thái) · /ISAPI/System/time (giờ thiết bị) · /ISAPI/ContentMgmt/InputProxy/channels/status (kênh đầu ghi
    trực tuyến / mất kết nối)
  - Dahua / KBVision / Imou (CGI): magicBox.cgi getSystemInfo / getSoftwareVersion / getDeviceType · storageDevice.cgi getDeviceAllInfo ·
    global.cgi getCurrentTime
  - thiết bị ONVIF khác: GetDeviceInformation · GetSystemDateAndTime
  Đánh giá: ổ cứng lỗi / chưa định dạng / đầu ghi không có ổ (nguy hiểm), giờ lệch > 2 phút (cần chú ý), kênh mất kết nối (cần chú ý),
  firmware phát hành hơn 3 năm (gợi ý kiểm tra bản mới trên trang hãng). Không đổi cấu hình, không đặt lại giờ, không nâng cấp firmware.
  Báo cáo bàn giao HTML (in / lưu PDF từ trình duyệt): địa điểm, thiết bị, model, sê-ri, firmware, địa chỉ, kênh + ảnh chụp từng kênh,
  ổ cứng và số ngày lưu ước tính, kết luận sức khoẻ – KHÔNG có tài khoản / mật khẩu. Không LCL. }
unit tcc_health;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams;

type
  THealthLevel = (hlUnknown, hlGood, hlWarn, hlDanger);

  THdd = record
    Name, Status: string;
    Total, Free: Int64;     // byte (-1 = không rõ)
    Ok: Boolean;
  end;

  TDevHealth = record
    CamId, Name, Site: string;
    Reached: Boolean;       // đọc được API
    Src, Err: string;       // isapi | dahua | onvif
    Model, Serial, Firmware, FwDate, Mac, Maker: string;
    DevTime: TDateTime;     // giờ thiết bị (giờ địa phương của máy tính để so) – 0 = không rõ
    DriftSec: Integer;      // thiết bị − máy tính (giây)
    Hdds: array of THdd;
    ChOnline, ChOffline: Integer;
    OfflineNames: string;
    Level: THealthLevel;
    Findings: TStringArray; // câu kết luận (đã dịch)
    Checked: TDateTime;
  end;
  TDevHealths = array of TDevHealth;

function DeviceHealth(const C: TCamera): TDevHealth;
function HealthLevelText(L: THealthLevel): string;
function HealthLevelKey(L: THealthLevel): string;
function HealthJson(const H: TDevHealth): string;
{ một dòng tóm tắt (bảng / Telegram) }
function HealthSummary(const H: TDevHealth): string;
{ báo cáo bàn giao: Snaps[i] = ảnh JPEG (đường dẫn) theo thứ tự kênh của Cams[i] ('' = không có) }
function HandoverHtml(const Cams: TCameras; const Hs: TDevHealths; const Snaps: array of TStringArray; const Title, Note: string): string;

implementation

uses
  StrUtils, DateUtils, Math, fpjson, base64, tcc_sys, tcc_i18n, tcc_onvif, tcc_brand;

function HealthLevelKey(L: THealthLevel): string;
const
  K: array[THealthLevel] of string = ('unknown', 'good', 'warning', 'danger');   {noi18n}
begin
  Result := K[L];
end;

function HealthLevelText(L: THealthLevel): string;
begin
  case L of
    hlGood: Result := _('Tốt');
    hlWarn: Result := _('Cần chú ý');
    hlDanger: Result := _('Nguy hiểm');
  else
    Result := _('Chưa rõ');
  end;
end;

procedure AddFinding(var H: TDevHealth; L: THealthLevel; const S: string);
begin
  SetLength(H.Findings, Length(H.Findings) + 1);
  H.Findings[High(H.Findings)] := S;
  if Ord(L) > Ord(H.Level) then
    H.Level := L;
end;

function WebBase(const C: TCamera): string;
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

{ "2026-12-22T10:00:00+07:00" / "...Z" / không múi giờ → giờ địa phương của máy tính }
function IsoToLocal(const S: string; out T: TDateTime): Boolean;
var
  base: TDateTime;
  rest: string;
  sign, oh, om: Integer;
begin
  Result := TryEncodeDateTime(StrToIntDef(Copy(S, 1, 4), 0), StrToIntDef(Copy(S, 6, 2), 0), StrToIntDef(Copy(S, 9, 2), 0),
    StrToIntDef(Copy(S, 12, 2), 0), StrToIntDef(Copy(S, 15, 2), 0), StrToIntDef(Copy(S, 18, 2), 0), 0, base);
  if not Result then
    Exit;
  rest := Copy(S, 20, 10);
  while (rest <> '') and (rest[1] in ['.', '0'..'9']) do   // phần lẻ giây
    Delete(rest, 1, 1);
  if (rest = '') then
    T := base   // không múi giờ – coi như giờ địa phương
  else if rest[1] in ['Z', 'z'] then
    T := UniversalTimeToLocal(base)
  else if rest[1] in ['+', '-'] then
  begin
    sign := IfThen(rest[1] = '-', -1, 1);
    oh := StrToIntDef(Copy(rest, 2, 2), 0);
    om := StrToIntDef(Copy(rest, 5, 2), 0);
    T := UniversalTimeToLocal(base - sign * (oh * 60 + om) / MinsPerDay);
  end
  else
    T := base;
end;

procedure SetDrift(var H: TDevHealth; DevLocal, PcAt: TDateTime);
begin
  H.DevTime := DevLocal;
  H.DriftSec := Round((DevLocal - PcAt) * SecsPerDay);
end;

{ ───────── Hikvision ISAPI ───────── }

function HikHealth(const C: TCamera; var H: TDevHealth): Boolean;
var
  base, b: string;
  code, i: Integer;
  L: TStringList;
  hd: THdd;
  t, pc: TDateTime;
begin
  base := WebBase(C);
  Result := HttpAuthGet(base + '/ISAPI/System/deviceInfo', C.User, C.Pass, b, code);   {noi18n}
  if not Result then
  begin
    if code = 401 then
      H.Err := _('Sai tài khoản hoặc mật khẩu.')
    else if code = 0 then
      H.Err := _('Không kết nối được trang quản trị của thiết bị.')
    else
      H.Err := Format(_('Thiết bị trả lỗi HTTP %d.'), [code]);
    Exit;
  end;
  H.Src := 'isapi';   {noi18n}
  H.Maker := 'Hikvision';   {noi18n}
  H.Model := Trim(TagValue(b, 'model'));
  H.Serial := Trim(TagValue(b, 'serialNumber'));
  H.Firmware := Trim(TagValue(b, 'firmwareVersion'));
  H.FwDate := Trim(TagValue(b, 'firmwareReleasedDate'));
  // "build 200917" (yymmdd) → 2020-09-17
  if StartsText('build ', H.FwDate) and (Length(Trim(Copy(H.FwDate, 7, 10))) = 6) then   {noi18n}
    H.FwDate := '20' + Copy(Trim(Copy(H.FwDate, 7, 10)), 1, 2) + '-' + Copy(Trim(Copy(H.FwDate, 7, 10)), 3, 2) + '-' +
      Copy(Trim(Copy(H.FwDate, 7, 10)), 5, 2);
  H.Mac := Trim(TagValue(b, 'macAddress'));
  // ổ cứng
  if HttpAuthGet(base + '/ISAPI/ContentMgmt/Storage', C.User, C.Pass, b, code) then   {noi18n}
  begin
    L := TagValues(b, 'hdd');
    try
      for i := 0 to L.Count - 1 do
      begin
        hd := Default(THdd);
        hd.Name := Trim(TagValue(L[i], 'hddName'));
        if hd.Name = '' then
          hd.Name := 'HDD ' + Trim(TagValue(L[i], 'id'));   {noi18n}
        hd.Status := LowerCase(Trim(TagValue(L[i], 'status')));
        hd.Total := StrToInt64Def(Trim(TagValue(L[i], 'capacity')), -1);
        hd.Free := StrToInt64Def(Trim(TagValue(L[i], 'freeSpace')), -1);
        if hd.Total > 0 then hd.Total := hd.Total * 1024 * 1024;   // MB
        if hd.Free >= 0 then hd.Free := hd.Free * 1024 * 1024;
        hd.Ok := (hd.Status = 'ok') or (hd.Status = 'idle') or (hd.Status = 'sleep');   {noi18n}
        SetLength(H.Hdds, Length(H.Hdds) + 1);
        H.Hdds[High(H.Hdds)] := hd;
      end;
    finally
      L.Free;
    end;
  end;
  // giờ
  pc := Now;
  if HttpAuthGet(base + '/ISAPI/System/time', C.User, C.Pass, b, code) and IsoToLocal(Trim(TagValue(b, 'localTime')), t) then   {noi18n}
    SetDrift(H, t, pc);
  // kênh đầu ghi
  if IsNvr(C) and HttpAuthGet(base + '/ISAPI/ContentMgmt/InputProxy/channels/status', C.User, C.Pass, b, code) then   {noi18n}
  begin
    L := TagValues(b, 'InputProxyChannelStatus');
    try
      for i := 0 to L.Count - 1 do
        if SameText(Trim(TagValue(L[i], 'online')), 'true') then
          Inc(H.ChOnline)
        else
        begin
          Inc(H.ChOffline);
          H.OfflineNames := H.OfflineNames + IfThen(H.OfflineNames <> '', ', ', '') +
            ChanName(C, StrToIntDef(Trim(TagValue(L[i], 'id')), 0));
        end;
    finally
      L.Free;
    end;
  end;
end;

{ ───────── Dahua CGI ───────── }

function KeyVal(const Body, Key: string): string;
var
  L: TStringList;
  i: Integer;
begin
  Result := '';
  L := TStringList.Create;
  try
    L.Text := Body;
    for i := 0 to L.Count - 1 do
      if StartsText(Key + '=', Trim(L[i])) then
        Exit(Trim(Copy(Trim(L[i]), Length(Key) + 2, MaxInt)));
  finally
    L.Free;
  end;
end;

function DahuaHealth(const C: TCamera; var H: TDevHealth): Boolean;
var
  base, b, k, st: string;
  code, i, n: Integer;
  hd: THdd;
  t, pc: TDateTime;
  L: TStringList;
begin
  base := WebBase(C);
  Result := HttpAuthGet(base + '/cgi-bin/magicBox.cgi?action=getSystemInfo', C.User, C.Pass, b, code);   {noi18n}
  if not Result then
  begin
    if code = 401 then
      H.Err := _('Sai tài khoản hoặc mật khẩu.')
    else if code = 0 then
      H.Err := _('Không kết nối được trang quản trị của thiết bị.')
    else
      H.Err := Format(_('Thiết bị trả lỗi HTTP %d.'), [code]);
    Exit;
  end;
  H.Src := 'dahua';   {noi18n}
  H.Maker := 'Dahua';   {noi18n}
  H.Serial := KeyVal(b, 'serialNumber');
  H.Model := KeyVal(b, 'deviceType');
  if HttpAuthGet(base + '/cgi-bin/magicBox.cgi?action=getDeviceType', C.User, C.Pass, b, code) and (KeyVal(b, 'type') <> '') then   {noi18n}
    H.Model := KeyVal(b, 'type');
  if HttpAuthGet(base + '/cgi-bin/magicBox.cgi?action=getSoftwareVersion', C.User, C.Pass, b, code) then   {noi18n}
  begin
    H.Firmware := KeyVal(b, 'version');
    // "2.800.0000000.10.R, Build Date: 2021-05-20"
    i := Pos('Build Date:', H.Firmware);
    if i > 0 then
    begin
      H.FwDate := Trim(Copy(H.Firmware, i + 11, 12));
      H.Firmware := Trim(TrimRightSet(Copy(H.Firmware, 1, i - 1), [',', ' ']));
    end;
  end;
  // ổ cứng: list.info[0].Detail[0].TotalBytes=…  UsedBytes=…  IsError=false  · list.info[0].State=Success
  if HttpAuthGet(base + '/cgi-bin/storageDevice.cgi?action=getDeviceAllInfo', C.User, C.Pass, b, code) then   {noi18n}
  begin
    L := TStringList.Create;
    try
      L.Text := b;
      for n := 0 to 15 do
      begin
        k := Format('list.info[%d].', [n]);   {noi18n}
        if Pos(k, b) = 0 then
          Break;
        hd := Default(THdd);
        hd.Name := KeyVal(b, k + 'Name');
        if hd.Name = '' then
          hd.Name := 'HDD ' + IntToStr(n + 1);   {noi18n}
        st := KeyVal(b, k + 'State');
        hd.Total := Round(StrToFloatDef(KeyVal(b, k + 'Detail[0].TotalBytes'), -1, DotFmt));
        hd.Free := -1;
        if hd.Total > 0 then
          hd.Free := hd.Total - Round(StrToFloatDef(KeyVal(b, k + 'Detail[0].UsedBytes'), 0, DotFmt));
        hd.Ok := SameText(st, 'Success') and not SameText(KeyVal(b, k + 'Detail[0].IsError'), 'true');   {noi18n}
        hd.Status := IfThen(hd.Ok, 'ok', LowerCase(IfThen(st <> '', st, 'error')));   {noi18n}
        SetLength(H.Hdds, Length(H.Hdds) + 1);
        H.Hdds[High(H.Hdds)] := hd;
      end;
    finally
      L.Free;
    end;
  end;
  pc := Now;
  if HttpAuthGet(base + '/cgi-bin/global.cgi?action=getCurrentTime', C.User, C.Pass, b, code) and   {noi18n}
    IsoToLocal(StringReplace(KeyVal(b, 'result'), ' ', 'T', []), t) then
    SetDrift(H, t, pc);
end;

{ ───────── ONVIF ───────── }

function OnvifHealth(const C: TCamera; var H: TDevHealth): Boolean;
var
  xa, r, err: string;
  utc, pc: TDateTime;
  dt: string;
begin
  xa := C.Onvif;
  if xa = '' then
    xa := OnvifDefaultXAddr(C.Host);
  Result := SoapEx(xa, C.User, C.Pass, '', '<tds:GetDeviceInformation/>', r, err, 6);
  if not Result then
  begin
    H.Err := err;
    Exit;
  end;
  H.Src := 'onvif';   {noi18n}
  H.Maker := Trim(TagValue(r, 'Manufacturer'));
  H.Model := Trim(TagValue(r, 'Model'));
  H.Firmware := Trim(TagValue(r, 'FirmwareVersion'));
  H.Serial := Trim(TagValue(r, 'SerialNumber'));
  pc := Now;
  if SoapEx(xa, C.User, C.Pass, '', '<tds:GetSystemDateAndTime/>', r, err, 6) then
  begin
    dt := TagValue(r, 'UTCDateTime');
    if (dt <> '') and TryEncodeDateTime(StrToIntDef(TagValue(TagValue(dt, 'Date'), 'Year'), 0),
      StrToIntDef(TagValue(TagValue(dt, 'Date'), 'Month'), 0), StrToIntDef(TagValue(TagValue(dt, 'Date'), 'Day'), 0),
      StrToIntDef(TagValue(TagValue(dt, 'Time'), 'Hour'), 0), StrToIntDef(TagValue(TagValue(dt, 'Time'), 'Minute'), 0),
      StrToIntDef(TagValue(TagValue(dt, 'Time'), 'Second'), 0), 0, utc) then
      SetDrift(H, UniversalTimeToLocal(utc), pc);
  end;
end;

function DeviceHealth(const C: TCamera): TDevHealth;
var
  b: string;
  ok: Boolean;
  i: Integer;
  fw: TDateTime;
  allBad: Boolean;
begin
  Result := Default(TDevHealth);
  Result.CamId := C.Id;
  Result.Name := C.Name;
  Result.Site := C.Site;
  Result.Checked := Now;
  Result.Level := hlGood;
  if C.Host = '' then
  begin
    Result.Level := hlUnknown;
    Result.Err := _('Thiết bị chưa có địa chỉ IP.');
    Exit;
  end;
  b := LowerCase(C.Brand);
  if (b = 'hikvision') or (b = 'ezviz') then   {noi18n}
    ok := HikHealth(C, Result)
  else if (b = 'dahua') or (b = 'kbvision') or (b = 'imou') then   {noi18n}
    ok := DahuaHealth(C, Result)
  else
    ok := False;
  // không có API riêng / API riêng lỗi (không phải sai mật khẩu) → thử ONVIF
  if not ok and (Result.Err <> _('Sai tài khoản hoặc mật khẩu.')) then
  begin
    Result.Err := '';
    ok := OnvifHealth(C, Result);
  end;
  Result.Reached := ok;
  if not ok then
  begin
    Result.Level := hlUnknown;
    if Result.Err = '' then
      Result.Err := _('Không đọc được thông tin thiết bị.');
    AddFinding(Result, hlUnknown, Result.Err);
    Exit;
  end;
  // ── đánh giá
  if IsNvr(C) and (Result.Src <> 'onvif') and (Length(Result.Hdds) = 0) then   {noi18n}
    AddFinding(Result, hlDanger, _('Đầu ghi không có ổ cứng (hoặc không đọc được) – không ghi hình được.'));
  allBad := Length(Result.Hdds) > 0;
  for i := 0 to High(Result.Hdds) do
    if Result.Hdds[i].Ok then
      allBad := False
    else
      AddFinding(Result, hlDanger, Format(_('Ổ cứng %s: %s – cần kiểm tra / thay ổ.'), [Result.Hdds[i].Name, Result.Hdds[i].Status]));
  if allBad then
    AddFinding(Result, hlDanger, _('Không còn ổ cứng nào ghi được.'));
  if Result.DevTime > 0 then
    if Abs(Result.DriftSec) > 120 then
      AddFinding(Result, hlWarn, Format(_('Giờ thiết bị lệch %s so với máy tính – bản ghi sai giờ, khó tìm lại. Bật đồng bộ giờ (NTP) trên thiết bị.'),
        [IfThen(Abs(Result.DriftSec) >= 3600, Format(_('%d giờ'), [Abs(Result.DriftSec) div 3600]), Format(_('%d phút'), [Abs(Result.DriftSec) div 60]))]));
  if Result.ChOffline > 0 then
    AddFinding(Result, hlWarn, Format(_('%d kênh mất kết nối: %s'), [Result.ChOffline, Result.OfflineNames]));
  fw := 0;
  if (Length(Result.FwDate) >= 10) and TryEncodeDate(StrToIntDef(Copy(Result.FwDate, 1, 4), 0), StrToIntDef(Copy(Result.FwDate, 6, 2), 0),
    StrToIntDef(Copy(Result.FwDate, 9, 2), 0), fw) and (Now - fw > 3 * 365) then
    AddFinding(Result, hlGood, Format(_('Firmware phát hành %s (hơn 3 năm) – nên xem bản mới trên trang của hãng.'), [Copy(Result.FwDate, 1, 10)]));
  if Length(Result.Findings) = 0 then
    AddFinding(Result, hlGood, _('Không phát hiện vấn đề.'));
end;

function HealthSummary(const H: TDevHealth): string;
var
  i: Integer;
  tot, fr: Int64;
begin
  Result := HealthLevelText(H.Level);
  if H.Model <> '' then
    Result := Result + ' · ' + H.Model;
  tot := 0;
  fr := 0;
  for i := 0 to High(H.Hdds) do
    if H.Hdds[i].Total > 0 then
    begin
      Inc(tot, H.Hdds[i].Total);
      Inc(fr, Max(0, H.Hdds[i].Free));
    end;
  if tot > 0 then
    Result := Result + ' · ' + Format(_('ổ %s (trống %s)'), [HumanBytes(tot), HumanBytes(fr)]);
  if H.DevTime > 0 then
    Result := Result + ' · ' + Format(_('giờ lệch %d giây'), [H.DriftSec]);
end;

function HealthJson(const H: TDevHealth): string;
var
  o: TJSONObject;
  a, f: TJSONArray;
  i: Integer;
begin
  o := TJSONObject.Create(['device', H.Name, 'deviceId', H.CamId, 'site', H.Site, 'level', HealthLevelKey(H.Level),
    'reached', H.Reached, 'source', H.Src, 'maker', H.Maker, 'model', H.Model, 'serial', H.Serial, 'firmware', H.Firmware,
    'firmware_date', H.FwDate, 'mac', H.Mac, 'clock_drift_seconds', H.DriftSec, 'channels_online', H.ChOnline,
    'channels_offline', H.ChOffline, 'checked', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', H.Checked)]);
  if H.DevTime > 0 then
    o.Add('device_time', FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', H.DevTime));
  a := TJSONArray.Create;
  for i := 0 to High(H.Hdds) do
    a.Add(TJSONObject.Create(['name', H.Hdds[i].Name, 'status', H.Hdds[i].Status, 'ok', H.Hdds[i].Ok,
      'total_bytes', H.Hdds[i].Total, 'free_bytes', H.Hdds[i].Free]));
  o.Add('hdds', a);
  f := TJSONArray.Create;
  for i := 0 to High(H.Findings) do
    f.Add(ScrubSecrets(H.Findings[i]));   // báo cáo đưa cho khách – che mọi tài khoản lọt vào chữ lỗi
  o.Add('findings', f);
  if H.Err <> '' then
    o.Add('error', H.Err);
  try
    Result := o.AsJSON;
  finally
    o.Free;
  end;
end;

{ ───────── báo cáo bàn giao ───────── }

function Esc(const S: string): string;
begin
  Result := StringReplace(StringReplace(StringReplace(StringReplace(S, '&', '&amp;', [rfReplaceAll]), '<', '&lt;', [rfReplaceAll]),
    '>', '&gt;', [rfReplaceAll]), '"', '&quot;', [rfReplaceAll]);
end;

function ImgData(const FN: string): string;
var
  fs: TFileStream;
  raw: string;
begin
  Result := '';
  if (FN = '') or not FileExists(FN) then
    Exit;
  fs := TFileStream.Create(FN, fmOpenRead or fmShareDenyNone);
  try
    SetLength(raw, fs.Size);
    if fs.Size > 0 then
      fs.ReadBuffer(raw[1], fs.Size);
  finally
    fs.Free;
  end;
  Result := 'data:image/jpeg;base64,' + EncodeStringBase64(raw);   {noi18n}
end;

function HandoverHtml(const Cams: TCameras; const Hs: TDevHealths; const Snaps: array of TStringArray; const Title, Note: string): string;
var
  sb: TStringBuilder;
  i, k, ch, nCh: Integer;
  hh: TDevHealth;
  tot, fr, okTot: Int64;
  kbps: Integer;
  days: Double;
  lvlClr, img, sites: string;
  s: TStrArr;
begin
  sb := TStringBuilder.Create;
  try
    nCh := 0;
    for i := 0 to High(Cams) do
      Inc(nCh, ChanCount(Cams[i]));
    s := SiteList(Cams);
    sites := '';
    for i := 0 to High(s) do
      sites := sites + IfThen(sites <> '', ', ', '') + s[i];
    sb.Append('<!DOCTYPE html><html lang="' + IfThen(CurLang = 'en', 'en', 'vi') + '"><head><meta charset="utf-8"><title>' + Esc(Title) + '</title>');   {noi18n}
    sb.Append('<style>body{font:14px/1.5 "Exo 2",system-ui,sans-serif;color:#1f2430;margin:24px auto;max-width:1000px;padding:0 16px}' +   {noi18n}
      'h1{font-family:"Chakra Petch",sans-serif;margin:0}h2{font-family:"Chakra Petch",sans-serif;border-bottom:2px solid #e5e7eb;padding-bottom:4px;margin-top:32px}' +   {noi18n}
      '.t{color:#F87171}.s{color:#3d9bff}.mut{color:#6b7280}table{border-collapse:collapse;width:100%;margin:8px 0}' +   {noi18n}
      'td,th{border:1px solid #e5e7eb;padding:6px 8px;text-align:left;vertical-align:top}th{background:#f3f4f6}' +   {noi18n}
      '.ok{color:#15803d;font-weight:600}.warn{color:#b45309;font-weight:600}.bad{color:#b91c1c;font-weight:600}' +   {noi18n}
      '.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:10px}.grid figure{margin:0}' +   {noi18n}
      '.grid img{width:100%;border-radius:6px;background:#111827;aspect-ratio:16/9;object-fit:cover}.grid figcaption{font-size:12px;color:#374151}' +   {noi18n}
      '.dev{page-break-inside:avoid}@media print{.noprint{display:none}body{margin:0}}</style></head><body>');   {noi18n}
    sb.Append('<p class="noprint"><button onclick="print()">' + Esc(_('In / lưu PDF')) + '</button></p>');   {noi18n}
    sb.Append('<h1>' + Esc(Title) + '</h1>');
    sb.Append('<p class="mut">' + Esc(Format(_('Lập ngày %s bằng %s %s – %s'), [FormatDateTime('dd"/"mm"/"yyyy hh:nn', Now), AppName, AppVersion, AppPageUrl])) + '</p>');
    if Note <> '' then
      sb.Append('<p>' + Esc(Note) + '</p>');
    sb.Append('<table><tr><th>' + Esc(_('Địa điểm')) + '</th><td>' + Esc(IfThen(sites <> '', sites, '–')) + '</td></tr>');   {noi18n}
    sb.Append('<tr><th>' + Esc(_('Thiết bị')) + '</th><td>' + IntToStr(Length(Cams)) + '</td></tr>');   {noi18n}
    sb.Append('<tr><th>' + Esc(_('Kênh')) + '</th><td>' + IntToStr(nCh) + '</td></tr></table>');   {noi18n}
    sb.Append('<p class="mut">' + Esc(_('Báo cáo không chứa tài khoản / mật khẩu thiết bị. Mật khẩu bàn giao riêng cho chủ nhà / người quản lý.')) + '</p>');
    for i := 0 to High(Cams) do
    begin
      hh := Default(TDevHealth);
      for k := 0 to High(Hs) do
        if Hs[k].CamId = Cams[i].Id then
          hh := Hs[k];
      case hh.Level of
        hlGood: lvlClr := 'ok';   {noi18n}
        hlWarn: lvlClr := 'warn';   {noi18n}
        hlDanger: lvlClr := 'bad';   {noi18n}
      else
        lvlClr := 'mut';   {noi18n}
      end;
      sb.Append('<div class="dev"><h2>' + Esc(Cams[i].Name) + '</h2><table>');   {noi18n}
      sb.Append('<tr><th>' + Esc(_('Địa điểm')) + '</th><td>' + Esc(IfThen(Cams[i].Site <> '', Cams[i].Site, '–')) + '</td>' +   {noi18n}
        '<th>' + Esc(_('Hãng / model')) + '</th><td>' + Esc(Trim(BrandName(Cams[i].Brand) + ' ' + hh.Model)) + '</td></tr>');   {noi18n}
      sb.Append('<tr><th>' + Esc(_('Địa chỉ')) + '</th><td>' + Esc(Cams[i].Host) + '</td>' +   {noi18n}
        '<th>' + Esc(_('Số sê-ri')) + '</th><td>' + Esc(IfThen(hh.Serial <> '', hh.Serial, Cams[i].Serial)) + '</td></tr>');   {noi18n}
      sb.Append('<tr><th>' + Esc(_('Firmware')) + '</th><td>' + Esc(Trim(hh.Firmware + IfThen(hh.FwDate <> '', ' (' + hh.FwDate + ')', ''))) + '</td>' +   {noi18n}
        '<th>' + Esc(_('Sức khoẻ')) + '</th><td class="' + lvlClr + '">' + Esc(HealthLevelText(hh.Level)) + '</td></tr>');   {noi18n}
      tot := 0;
      fr := 0;
      okTot := 0;
      for k := 0 to High(hh.Hdds) do
        if hh.Hdds[k].Total > 0 then
        begin
          Inc(tot, hh.Hdds[k].Total);
          Inc(fr, Max(0, hh.Hdds[k].Free));
          if hh.Hdds[k].Ok then
            Inc(okTot, hh.Hdds[k].Total);
        end;
      if tot > 0 then
      begin
        // số ngày lưu ước tính (chỉ ổ đang ghi được): mỗi kênh 2MP H.265 25 hình / giây, ghi liên tục
        kbps := EstimateKbps(1, 2, 25);
        days := StorageDays(kbps, Max(1, ChanCount(Cams[i])), 24, 100, okTot / 1e12);
        sb.Append('<tr><th>' + Esc(_('Ổ cứng')) + '</th><td colspan="3">' + Esc(Format(_('%d ổ · %s · còn trống %s · lưu khoảng %s ngày (ước tính: %d kênh 2MP H.265 ghi liên tục)'),
          [Length(hh.Hdds), HumanBytes(tot), HumanBytes(fr), FormatFloat('0', days), ChanCount(Cams[i])])) + '</td></tr>');
      end;
      if hh.DevTime > 0 then
        sb.Append('<tr><th>' + Esc(_('Giờ thiết bị')) + '</th><td colspan="3">' + Esc(Format(_('%s (lệch %d giây so với máy lập báo cáo)'),
          [FormatDateTime('dd"/"mm"/"yyyy hh:nn:ss', hh.DevTime), hh.DriftSec])) + '</td></tr>');
      sb.Append('<tr><th>' + Esc(_('Kết luận')) + '</th><td colspan="3"><ul>');   {noi18n}
      for k := 0 to High(hh.Findings) do
        sb.Append('<li>' + Esc(hh.Findings[k]) + '</li>');   {noi18n}
      if Length(hh.Findings) = 0 then
        sb.Append('<li class="mut">' + Esc(_('Chưa kiểm tra.')) + '</li>');   {noi18n}
      sb.Append('</ul></td></tr></table>');   {noi18n}
      // kênh + ảnh chụp
      sb.Append('<div class="grid">');   {noi18n}
      for k := 0 to ChanCount(Cams[i]) - 1 do
      begin
        ch := ChanNo(Cams[i], k);
        img := '';
        if (i <= High(Snaps)) and (k <= High(Snaps[i])) then
          img := ImgData(Snaps[i][k]);
        sb.Append('<figure>');   {noi18n}
        if img <> '' then
          sb.Append('<img src="' + img + '" alt="">')   {noi18n}
        else
          sb.Append('<img alt="">');   {noi18n}
        sb.Append('<figcaption>' + Esc(Format('%d · %s', [ch, ChanName(Cams[i], ch)])) + IfThen(ChanHidden(Cams[i], ch), ' · ' + Esc(_('ẩn')), '') +   {noi18n}
          IfThen(img = '', ' · ' + Esc(_('không chụp được')), '') + '</figcaption></figure>');   {noi18n}
      end;
      sb.Append('</div></div>');   {noi18n}
    end;
    sb.Append('<p class="mut" style="margin-top:32px">' + Esc(Format(_('Báo cáo do %s lập – %s'), [AppName, AppPageUrl])) + '</p></body></html>');   {noi18n}
    Result := sb.ToString;
  finally
    sb.Free;
  end;
end;

end.
