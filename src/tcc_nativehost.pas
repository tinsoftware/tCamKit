{ tCamKit – chương trình nhận của extension trình duyệt "tKit tinsoftware" (Native Messaging, tkit_browser).
  Trình duyệt chạy tCamKit-cli với tham số chrome-extension://… (Firefox: <tệp khai báo> tkit@tinsoftware.net) → NativeHostRun.
  Lệnh tcc.* CHỈ mở bản giao diện với tham số có sẵn (skill tkit-link mục 5: --page · --camera) – không dò mạng, không đăng nhập
  camera ở đây. KHÔNG BAO GIỜ trả mật khẩu camera / đường dẫn RTSP có mật khẩu / token (chỉ tên, địa chỉ, hãng, số kênh).
  Khoá app bật (tcc_lock, 0.9): không trả tên / hãng / địa điểm / số thiết bị – chỉ mở tCamKit (app tự hỏi mật khẩu), như MCP cần TCC_LOCK_PASS.
  Hợp đồng: PROTOCOL.md (repo tinsoftware/tKit-extension) · quy tắc chung: skill tkit-link mục 7d. Không LCL. }
unit tcc_nativehost;

{$mode objfpc}{$H+}

interface

uses
  tcc_cams;

const
  { trang mở thẳng bằng "tCamKit --page <trang>" (tkit.open + nút popup) }
  TCC_PAGES: array[0..6] of string = ('live', 'scan', 'rec', 'tool', 'health', 'overview', 'events');

{ chạy vòng phục vụ tới khi trình duyệt đóng cổng nối }
procedure NativeHostRun;

{ chữ extension gửi (IP / tên máy / URL trang web của camera "http://192.168.1.64/") → địa chỉ máy ('' = không hợp lệ).
  Bỏ scheme, tài khoản (user:pass@), cổng, đường dẫn; chỉ nhận IPv4 hoặc tên máy (chữ, số, "-", "."). }
function HostOfValue(const V: string): string;
{ thiết bị có địa chỉ H (địa chỉ chính, địa chỉ dự phòng, hoặc máy trong đường dẫn tự nhập) – -1 nếu không có }
function CamIndexByHost(const Cams: TCameras; const H: string): Integer;
{ tên trang (đã dịch) }
function TccPageLabel(const Id: string): string;
{ bản dòng lệnh để trình duyệt chạy (tCamKit-cli cạnh exe đang chạy; không có thì chính exe này) }
function TccCliExe: string;

implementation

uses
  Classes, SysUtils, StrUtils, IniFiles, fpjson, tkit_link, tkit_browser, tcc_brand, tcc_i18n, tcc_sys, tcc_kitlink,
  tcc_license, tcc_update, tcc_lock;

const
  { nút trong popup (contexts: popup) → trang mở }
  POPUP_ACTS: array[0..3] of string = ('tcc.live', 'tcc.find', 'tcc.rec', 'tcc.health');
  POPUP_PAGES: array[0..3] of string = ('live', 'scan', 'rec', 'health');
  POPUP_ICONS: array[0..3] of string = ('cctv', 'radar', 'history', 'activity');

{ ---------------------------------------------------------------- tiện ích }

{ chữ theo ngôn ngữ extension gửi (vi / en), không thì theo Cài đặt › Ngôn ngữ của app (settings.ini) }
procedure UseLang;
var
  l: string;
  ini: TIniFile;
begin
  l := KitNativeLang;
  if (l <> 'vi') and (l <> 'en') then
  begin
    l := 'auto';
    try
      ini := TIniFile.Create(IncludeTrailingPathDelimiter(DataDir) + 'settings.ini');   {noi18n}
      try
        l := ini.ReadString('app', 'lang', 'auto');   {noi18n}
      finally
        ini.Free;
      end;
    except
      l := 'auto';
    end;
  end;
  I18nInit(l);
end;

function TccPageLabel(const Id: string): string;
begin
  case Id of
    'live': Result := _('Xem trực tiếp');
    'scan': Result := _('Tìm camera');
    'rec': Result := _('Ghi hình & xem lại');
    'tool': Result := _('Công cụ camera');
    'health': Result := _('Sức khoẻ & bàn giao');
    'overview': Result := _('Tổng quan');
    'events': Result := _('Sự kiện');
  else
    Result := Id;
  end;
end;

function TccCliExe: string;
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

function IsHostChars(const H: string): Boolean;
var
  c: Char;
begin
  Result := (H <> '') and (Length(H) <= 253) and (H[1] <> '-') and (H[1] <> '.') and (H[Length(H)] <> '-');
  if Result then
    for c in H do
      if not (c in ['A'..'Z', 'a'..'z', '0'..'9', '-', '.']) then
        Exit(False);
  // toàn số và dấu chấm → phải là IPv4 đủ 4 phần, mỗi phần 0..255
  if Result and (Length(H) = Length(StringReplace(H, '-', '', [rfReplaceAll]))) then
  begin
    for c in H do
      if not (c in ['0'..'9', '.']) then
        Exit(True);
    Result := (WordCount(H, ['.']) = 4) and (Pos('..', H) = 0) and (H[Length(H)] <> '.') and
      (StrToIntDef(ExtractWord(1, H, ['.']), 256) <= 255) and (StrToIntDef(ExtractWord(2, H, ['.']), 256) <= 255) and
      (StrToIntDef(ExtractWord(3, H, ['.']), 256) <= 255) and (StrToIntDef(ExtractWord(4, H, ['.']), 256) <= 255);
  end;
end;

{ máy[:cổng] của phần sau "scheme://" – cắt ở / ? # rồi bỏ tài khoản "user:pass@" }
function AuthorityHost(const S: string; out Broken: Boolean): string;
var
  p, i: Integer;
  port: string;
begin
  Result := S;
  for i := 1 to Length(Result) do
    if Result[i] in ['/', '?', '#'] then
    begin
      Result := Copy(Result, 1, i - 1);
      Break;
    end;
  p := RPos('@', Result);
  if p > 0 then
    Delete(Result, 1, p);
  Broken := False;
  p := Pos(':', Result);    // máy:cổng – cổng phải là số; không thì mật khẩu chứa / ? # (chưa mã hoá) đã bị cắt nhầm
  if p > 0 then
  begin
    port := Copy(Result, p + 1, MaxInt);
    Result := Copy(Result, 1, p - 1);
    for i := 1 to Length(port) do
      if not (port[i] in ['0'..'9']) then
        Broken := True;
  end;
end;

function HostOfValue(const V: string): string;
var
  s: string;
  p: Integer;
  broken: Boolean;
begin
  s := Trim(V);
  // chữ chọn trên trang hay có ngoặc / dấu câu bao quanh
  while (Length(s) >= 2) and (s[1] in ['"', '''', '<', '(', '[']) and (s[Length(s)] in ['"', '''', '>', ')', ']']) do
    s := Trim(Copy(s, 2, Length(s) - 2));
  p := Pos('://', s);
  if p > 0 then
    Delete(s, 1, p + 2);
  Result := AuthorityHost(s, broken);
  if broken and (RPos('@', s) > 0) then
    // "admin:a/b#c@192.168.1.64/…" – tài khoản không bao giờ dùng / trả lại: lấy phần sau dấu @ cuối
    Result := AuthorityHost(Copy(s, RPos('@', s) + 1, MaxInt), broken);
  if (Result <> '') and (Result[Length(Result)] = '.') then
    Delete(Result, Length(Result), 1);   // "cam.local."
  if not IsHostChars(Result) then
    Result := '';
end;

function SameHost(const A, H: string): Boolean;
begin
  Result := (A <> '') and SameText(HostOfValue(A), H);
end;

function CamIndexByHost(const Cams: TCameras; const H: string): Integer;
var
  i, k: Integer;
begin
  Result := -1;
  if H = '' then
    Exit;
  for i := 0 to High(Cams) do
  begin
    if SameHost(Cams[i].Host, H) or SameHost(Cams[i].Url, H) or SameHost(Cams[i].UrlSub, H) then
      Exit(i);
  end;
  // địa chỉ dự phòng (DDNS, IP VPN…) – sau địa chỉ chính của mọi thiết bị
  for i := 0 to High(Cams) do
    for k := 0 to High(Cams[i].Alt) do
      if SameHost(Cams[i].Alt[k], H) then
        Exit(i);
end;

{ mở bản giao diện tCamKit với tham số }
function LaunchGui(const Args: array of string; out ErrCode, ErrMsg: string): Boolean;
var
  f: TKitFound;
begin
  Result := False;
  f := KitFind('tcc');   {noi18n}
  {$IFDEF TCC_CONSOLE}
  // bản dòng lệnh không mở được cửa sổ – thiếu tCamKit(.exe) bên cạnh thì báo
  if f.Ok and SameText(ExpandFileName(f.Path), ExpandFileName(ParamStr(0))) then
    f.Ok := False;
  {$ENDIF}
  if not f.Ok then
  begin
    ErrCode := 'not_found';
    ErrMsg := _('Không thấy bản giao diện tCamKit trên máy này (tCamKit.exe cạnh tCamKit-cli.exe).');
    Exit;
  end;
  Result := KitNativeLaunch(f, Args);   // tkit_browser: tách khỏi Job của trình duyệt (Windows)
  if not Result then
  begin
    ErrCode := 'internal';
    ErrMsg := _('Không mở được tCamKit.');
  end;
end;

{ ---------------------------------------------------------------- lệnh }

function DoOpen(P: TJSONObject; out ErrCode, ErrMsg: string): TJSONData;
var
  v, h: string;
  cams: TCameras;
  i, nch: Integer;
  r: TJSONObject;
begin
  Result := nil;
  v := Trim(P.Get('value', ''));
  h := HostOfValue(v);
  if h = '' then
  begin
    ErrCode := 'bad_params';
    if v = '' then
      ErrMsg := _('Chưa có địa chỉ camera / đầu ghi.')
    else
      ErrMsg := Format(_('"%s" không phải địa chỉ IP / tên máy của camera.'), [Copy(ScrubSecrets(v), 1, 80)]);
    Exit;
  end;
  cams := LoadCams;   // chỉ đọc tên / địa chỉ để báo – mật khẩu giải mã trong bộ nhớ, không đưa ra ngoài
  i := CamIndexByHost(cams, h);
  if not LaunchGui(['--camera', h], ErrCode, ErrMsg) then
    Exit;
  if not CamsLocked and LockEnabled then
  begin
    r := KitResult('tCamKit – ' + h, _('tCamKit đang khoá bằng mật khẩu – nhập mật khẩu trong cửa sổ tCamKit'), 'info');
    KitResultRow(r, _('Địa chỉ'), h);
    Exit(r);
  end;
  if i >= 0 then
  begin
    r := KitResult('tCamKit – ' + cams[i].Name, _('Đã mở tCamKit ở thiết bị này'), 'ok');
    KitResultRow(r, _('Tên thiết bị'), cams[i].Name);
    KitResultRow(r, _('Địa chỉ'), h);
    KitResultRow(r, _('Hãng'), BrandName(cams[i].Brand));
    nch := ChanCount(cams[i]);
    if nch > 1 then
      KitResultRow(r, _('Số kênh'), IntToStr(nch));
    if Trim(cams[i].Site) <> '' then
      KitResultRow(r, _('Địa điểm'), cams[i].Site);
    KitResultButton(r, TccPageLabel('health'), 'tkit.open', TJSONObject.Create(['page', 'health']));
  end
  else
  begin
    r := KitResult('tCamKit – ' + h, _('Chưa có trong danh sách – đã mở hộp Thêm camera điền sẵn địa chỉ'), 'info');
    KitResultRow(r, _('Địa chỉ'), h);
    if CamsLocked then
      KitResultText(r, _('Danh sách camera trên máy này đang bị khoá (chép từ máy khác) – xem trong tCamKit.'))
    else
      KitResultText(r, _('Chọn hãng, nhập tài khoản / mật khẩu của camera trong tCamKit rồi bấm Lưu. Extension không gửi và không lưu thông tin đăng nhập.'));
    KitResultButton(r, TccPageLabel('scan'), 'tkit.open', TJSONObject.Create(['page', 'scan']));
  end;
  Result := r;
end;

{ nút popup: mở một trang chính của tCamKit }
function DoPage(const Page: string; out ErrCode, ErrMsg: string): TJSONData;
var
  r: TJSONObject;
begin
  Result := nil;
  if not LaunchGui(['--page', Page], ErrCode, ErrMsg) then
    Exit;
  r := KitResult('tCamKit – ' + TccPageLabel(Page), _('Đã mở trong tCamKit'), 'ok');
  Result := r;
end;

{ popup: số thiết bị / kênh đã thêm (đọc danh sách trên máy – không dò mạng, không đăng nhập camera).
  App chưa ghi tệp trạng thái trực tuyến nên không báo số camera đang trực tuyến / mất kết nối. }
function DoStatus: TJSONData;
var
  lines: TJSONArray;
  cams: TCameras;
  i, nch: Integer;
begin
  lines := TJSONArray.Create;
  cams := LoadCams;
  if CamsLocked then
    lines.Add(TJSONObject.Create(['icon', 'lock', 'level', 'warn', 'text',
      _('Danh sách camera đang bị khoá (chép từ máy khác) – mở tCamKit để xem.')]))
  else if LockEnabled then
    lines.Add(TJSONObject.Create(['icon', 'lock', 'level', 'info', 'text',
      _('tCamKit đang khoá bằng mật khẩu – mở tCamKit để xem.')]))
  else if Length(cams) = 0 then
    lines.Add(TJSONObject.Create(['icon', 'cctv', 'level', 'info', 'text', _('Chưa thêm camera nào.')]))
  else
  begin
    nch := 0;
    for i := 0 to High(cams) do
      Inc(nch, ChanCount(cams[i]));
    if nch > Length(cams) then
      lines.Add(TJSONObject.Create(['icon', 'cctv', 'level', 'info', 'text',
        Format(_('%d thiết bị · %d kênh đã thêm'), [Length(cams), nch])]))
    else
      lines.Add(TJSONObject.Create(['icon', 'cctv', 'level', 'info', 'text',
        Format(_('%d camera đã thêm'), [Length(cams)])]));
  end;
  Result := TJSONObject.Create(['lines', lines, 'badge', '']);
end;

procedure Hello(H: TJSONObject);
var
  pg, ac: TJSONArray;
  i: Integer;
  latest: string;
begin
  UseLang;
  pg := TJSONArray.Create;
  for i := 0 to High(TCC_PAGES) do
    pg.Add(TJSONObject.Create(['id', TCC_PAGES[i], 'label', TccPageLabel(TCC_PAGES[i])]));
  H.Add('pages', pg);
  ac := TJSONArray.Create;
  ac.Add(KitAction('tcc.open', _('Mở camera trong tCamKit'), 'cctv', 'selection,page', 'ipOrHost', 'action'));
  for i := 0 to High(POPUP_ACTS) do
    ac.Add(KitAction(POPUP_ACTS[i], TccPageLabel(POPUP_PAGES[i]), POPUP_ICONS[i], 'popup', 'any', 'action'));
  H.Add('actions', ac);
  H.Add('pro', ProActive);
  latest := UpdLatestKnown;
  H.Add('update', IfThen(KitCompareVersions(latest, AppVersion) > 0, latest, ''));
  H.Add('page', AppPageUrl);
end;

function Handler(const Method: string; Params: TJSONObject; out ErrCode, ErrMsg: string): TJSONData;
var
  i: Integer;
begin
  UseLang;
  ErrCode := '';
  ErrMsg := '';
  Result := nil;
  if Method = 'tcc.open' then
    Exit(DoOpen(Params, ErrCode, ErrMsg));
  if (Method = 'tkit.status') or (Method = 'tcc.status') then
    Exit(DoStatus);
  for i := 0 to High(POPUP_ACTS) do
    if Method = POPUP_ACTS[i] then
      Exit(DoPage(POPUP_PAGES[i], ErrCode, ErrMsg));
  ErrCode := 'unknown_method';
end;

procedure NativeHostRun;
begin
  UseLang;
  KitLinkInit;   // nối dịch / ghi danh – tkit.open & tcc.* cần KitFind('tcc')
  KitNativeHostRun('tcc', AppVersion, TCC_CAPS, TCC_PAGES, @Hello, @Handler);   {noi18n}
end;

end.
