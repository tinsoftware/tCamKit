{ tCamKit – cài đặt chung (settings.ini trong thư mục dữ liệu) + hộp thoại Cài đặt và Giới thiệu theo tGKIT
  (docs/tGKIT.md mục 7, giống tVideoAuto / tFolderAudit): thanh đầu · nội dung cuộn được · chân cố định.
  Cài đặt có các trang bên trái: Chung · Công cụ · Ứng dụng liên kết (tKit Link) · Bản quyền & cập nhật. }
unit tcc_settings;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ ngôn ngữ: 'auto' | 'vi' | 'en' }
function CfgLang: string;
procedure SetCfgLang(const V: string);
{ cỡ chữ & giao diện (%) }
function CfgZoom: Integer;
procedure SetCfgZoom(V: Integer);
{ ô giới thiệu app ở thanh trạng thái }
function CfgPromoHidden: Boolean;
procedure SetCfgPromoHidden(V: Boolean);
{ tScan: đã xem hướng dẫn tường lửa (không hiện lại trước mỗi lần dò) }
function CfgFwHintDone: Boolean;
procedure SetCfgFwHintDone(V: Boolean);
{ tLive: giải mã bằng card đồ hoạ (GPU) · tạm dừng xem khi ẩn / thu nhỏ – ApplyLiveCfg đưa vào tcc_stream }
function CfgHwDecode: Boolean;
procedure SetCfgHwDecode(V: Boolean);
function CfgPauseHidden: Boolean;
procedure SetCfgPauseHidden(V: Boolean);
function CfgCamEvents: Boolean;
procedure SetCfgCamEvents(V: Boolean);
{ tự ghi theo cảnh báo của camera (0 / 1 / 2) và số phút · tự xoá bản ghi cũ (ngày, 0 = không) }
function CfgEventRec: Integer;
function CfgEventRecMin: Integer;
function CfgKeepDays: Integer;
procedure SetCfgRecording(EvRec, EvMin, Keep: Integer);
{ khi mở app (0.9): 'home' trang chủ · 'live' tLive bố cục lần trước · 'view:<tên>' tLive bố cục đã lưu ·
  'kiosk:' / 'kiosk:<tên>' chế độ trưng bày (toàn màn hình, chỉ lưới) với bố cục lần trước / bố cục đã lưu }
function CfgStartup: string;
procedure SetCfgStartup(const V: string);
{ đóng cửa sổ khi đang ghi → thu xuống khay hệ thống (vẫn ghi) }
function CfgTray: Boolean;
procedure SetCfgTray(V: Boolean);
{ khởi động cùng máy tính: Windows HKCU …\Run, Linux ~/.config/autostart – mở "--minimized" (xuống khay, ghi tiếp kênh đang ghi lần trước) }
function AutostartSupported: Boolean;
function AutostartOn: Boolean;
procedure SetAutostart(V: Boolean);
procedure ApplyLiveCfg;

const
  SP_GENERAL = 0;
  SP_TOOLS = 1;
  SP_LINK = 2;
  SP_AI = 3;
  SP_SEC = 4;
  SP_PRO = 5;

{ OnCheckUpdate: kiểm tra bản mới (cửa sổ chính báo kết quả) · OnRelaunch: đã đổi ngôn ngữ / cỡ chữ – hộp tự đóng, cửa sổ chính
  áp dụng ngay (dựng lại giao diện) rồi mở lại Cài đặt }
procedure ShowSettings(AOwner: TComponent; Page: Integer; OnCheckUpdate, OnRelaunch: TNotifyEvent);
procedure ShowAbout(AOwner: TComponent; OnUpdate, OnGuide: TNotifyEvent);

implementation

uses
  {$IFDEF WINDOWS}Windows, Registry,{$ENDIF}
  IniFiles, Math, StrUtils, Process, Forms, Controls, Graphics, StdCtrls, ExtCtrls, Dialogs, LCLIntf,
  tkit_link, tcc_brand, tcc_ui, tcc_sys, tcc_i18n, tcc_tools, tcc_media, tcc_update, tcc_license, tcc_proform,
  tcc_kitlink, tcc_stream, tcc_xmenu, tcc_mcp, tcc_mcpclients, tcc_cams, tcc_lock, tcc_quick, tkit_browser, tcc_nativehost;

{ ───────── settings.ini ───────── }

function IniName: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'settings.ini';
end;

function ReadS(const Key, Def: string): string;
var
  ini: TIniFile;
begin
  Result := Def;
  try
    ini := TIniFile.Create(IniName);
    try
      Result := ini.ReadString('app', Key, Def);   {noi18n}
    finally
      ini.Free;
    end;
  except
  end;
end;

procedure WriteS(const Key, V: string);
var
  ini: TIniFile;
begin
  try
    ForceDirectories(DataDir);
    ini := TIniFile.Create(IniName);
    try
      ini.WriteString('app', Key, V);   {noi18n}
    finally
      ini.Free;
    end;
  except
  end;
end;

function CfgLang: string;
begin
  Result := ReadS('lang', 'auto');
  if (Result <> 'vi') and (Result <> 'en') then
    Result := 'auto';
end;

procedure SetCfgLang(const V: string);
begin
  WriteS('lang', V);
end;

function CfgZoom: Integer;
var
  i, z: Integer;
begin
  z := StrToIntDef(ReadS('zoom', IntToStr(UI_ZOOM_DEFAULT)), UI_ZOOM_DEFAULT);
  Result := UI_ZOOM_DEFAULT;
  for i := 0 to High(UI_ZOOMS) do
    if UI_ZOOMS[i] = z then
      Result := z;
end;

procedure SetCfgZoom(V: Integer);
begin
  WriteS('zoom', IntToStr(V));
end;

function CfgPromoHidden: Boolean;
begin
  Result := ReadS('promoHidden', '0') = '1';
end;

procedure SetCfgPromoHidden(V: Boolean);
begin
  WriteS('promoHidden', IfThen(V, '1', '0'));
end;

function CfgFwHintDone: Boolean;
begin
  Result := ReadS('fwHintDone', '0') = '1';
end;

procedure SetCfgFwHintDone(V: Boolean);
begin
  WriteS('fwHintDone', IfThen(V, '1', '0'));
end;

function CfgHwDecode: Boolean;
begin
  Result := ReadS('hwDecode', '1') = '1';
end;

procedure SetCfgHwDecode(V: Boolean);
begin
  WriteS('hwDecode', IfThen(V, '1', '0'));
  ApplyLiveCfg;
end;

function CfgPauseHidden: Boolean;
begin
  Result := ReadS('pauseHidden', '1') = '1';
end;

procedure SetCfgPauseHidden(V: Boolean);
begin
  WriteS('pauseHidden', IfThen(V, '1', '0'));
  ApplyLiveCfg;
end;

function CfgCamEvents: Boolean;
begin
  Result := ReadS('camEvents', '1') = '1';
end;

procedure SetCfgCamEvents(V: Boolean);
begin
  WriteS('camEvents', IfThen(V, '1', '0'));
  ApplyLiveCfg;
end;

function CfgEventRec: Integer;
begin
  Result := EnsureRange(StrToIntDef(ReadS('eventRec', '0'), 0), 0, 2);
end;

function CfgEventRecMin: Integer;
begin
  Result := EnsureRange(StrToIntDef(ReadS('eventRecMin', '2'), 2), 1, 30);
end;

function CfgKeepDays: Integer;
begin
  Result := EnsureRange(StrToIntDef(ReadS('keepDays', '0'), 0), 0, 3650);
end;

procedure SetCfgRecording(EvRec, EvMin, Keep: Integer);
begin
  WriteS('eventRec', IntToStr(EvRec));
  WriteS('eventRecMin', IntToStr(EvMin));
  WriteS('keepDays', IntToStr(Keep));
  ApplyLiveCfg;
end;

function CfgTray: Boolean;
begin
  Result := ReadS('tray', '1') = '1';
end;

function CfgStartup: string;
begin
  Result := ReadS('startup', 'home');   {noi18n}
end;

procedure SetCfgStartup(const V: string);
begin
  WriteS('startup', V);
end;

procedure SetCfgTray(V: Boolean);
begin
  WriteS('tray', IfThen(V, '1', '0'));
end;

function AutostartSupported: Boolean;
begin
  {$IF DEFINED(WINDOWS) or DEFINED(LINUX)}
  Result := True;
  {$ELSE}
  Result := False;
  {$ENDIF}
end;

{$IFDEF LINUX}
function AutostartFile: string;
var
  base: string;
begin
  base := GetEnvironmentVariable('XDG_CONFIG_HOME');
  if base = '' then
    base := IncludeTrailingPathDelimiter(GetUserDir) + '.config';
  Result := IncludeTrailingPathDelimiter(base) + 'autostart' + PathDelim + 'tcamkit.desktop';   {noi18n}
end;
{$ENDIF}

function AutostartOn: Boolean;
{$IFDEF WINDOWS}
var
  r: TRegistry;
{$ENDIF}
begin
  Result := False;
  {$IFDEF WINDOWS}
  r := TRegistry.Create(KEY_READ);
  try
    r.RootKey := HKEY_CURRENT_USER;
    if r.OpenKeyReadOnly('Software\Microsoft\Windows\CurrentVersion\Run') then   {noi18n}
      Result := r.ValueExists('tCamKit');   {noi18n}
  finally
    r.Free;
  end;
  {$ENDIF}
  {$IFDEF LINUX}
  Result := FileExists(AutostartFile);
  {$ENDIF}
end;

procedure SetAutostart(V: Boolean);
var
  exe: string;
  {$IFDEF WINDOWS}
  r: TRegistry;
  {$ENDIF}
  {$IFDEF LINUX}
  L: TStringList;
  {$ENDIF}
begin
  exe := ExpandFileName(ParamStr(0));
  {$IFDEF WINDOWS}
  r := TRegistry.Create(KEY_WRITE);
  try
    r.RootKey := HKEY_CURRENT_USER;
    if r.OpenKey('Software\Microsoft\Windows\CurrentVersion\Run', True) then   {noi18n}
    begin
      if V then
        r.WriteString('tCamKit', '"' + exe + '" --minimized')   {noi18n}
      else if r.ValueExists('tCamKit') then   {noi18n}
        r.DeleteValue('tCamKit');   {noi18n}
    end;
  finally
    r.Free;
  end;
  {$ENDIF}
  {$IFDEF LINUX}
  if V then
  begin
    ForceDirectories(ExtractFilePath(AutostartFile));
    L := TStringList.Create;
    try
      L.Add('[Desktop Entry]');   {noi18n}
      L.Add('Type=Application');   {noi18n}
      L.Add('Name=tCamKit');   {noi18n}
      // Desktop Entry: trong "…" phải thoát \ " ` $ ; % viết %% (đường dẫn cài có ký tự lạ làm hỏng dòng Exec)
      L.Add('Exec="' + StringReplace(StringReplace(StringReplace(StringReplace(StringReplace(exe, '\', '\\', [rfReplaceAll]),
        '"', '\"', [rfReplaceAll]), '`', '\`', [rfReplaceAll]), '$', '\$', [rfReplaceAll]), '%', '%%', [rfReplaceAll]) + '" --minimized');   {noi18n}
      L.Add('X-GNOME-Autostart-enabled=true');   {noi18n}
      L.WriteBOM := False;
      L.SaveToFile(AutostartFile);
    finally
      L.Free;
    end;
  end
  else
    SysUtils.DeleteFile(AutostartFile);
  {$ENDIF}
end;

procedure ApplyLiveCfg;
begin
  StreamHwAccel := CfgHwDecode;
  LivePauseHidden := CfgPauseHidden;
  LiveCamEvents := CfgCamEvents;
  LiveEventRec := CfgEventRec;
  LiveEventRecMin := CfgEventRecMin;
  LiveKeepDays := CfgKeepDays;
end;

{ đường dẫn bản dòng lệnh cho trợ lý AI chạy "--mcp" }
function McpCliPath: string;
begin
  Result := ExtractFilePath(ExpandFileName(ParamStr(0))) + ExeName('tCamKit-cli');   {noi18n}
  if not FileExists(Result) then
    Result := ExpandFileName(ParamStr(0));   // bản giao diện cũng chạy được --mcp
end;


{ ───────── đo chữ (nhãn chưa hiện thì AutoSize chưa tính được – tGKIT mục 7) ───────── }

function TextW(const Txt: string; AFont: TFont): Integer;
var
  b: TBitmap;
begin
  b := TBitmap.Create;
  try
    b.Canvas.Font.Assign(AFont);
    if b.Canvas.Font.Size = 0 then
      b.Canvas.Font.Size := FS(9);
    Result := b.Canvas.TextWidth(Txt);
  finally
    b.Free;
  end;
end;

function WrapH(const Txt: string; AFont: TFont; W: Integer): Integer;
var
  b: TBitmap;
  i, lines, lh, k: Integer;
  line, t, wd, para: string;
  sl: TStringList;
begin
  b := TBitmap.Create;
  sl := TStringList.Create;
  try
    b.Canvas.Font.Assign(AFont);
    if b.Canvas.Font.Size = 0 then
      b.Canvas.Font.Size := FS(9);
    lh := b.Canvas.TextHeight('ÁgỹQ') + S(1);   {noi18n}
    sl.Text := Txt;
    lines := 0;
    for k := 0 to Max(0, sl.Count - 1) do
    begin
      if sl.Count = 0 then
        para := ''
      else
        para := sl[k];
      Inc(lines);
      line := '';
      for i := 1 to WordCount(para, [' ']) do
      begin
        wd := ExtractWord(i, para, [' ']);
        if line = '' then
          t := wd
        else
          t := line + ' ' + wd;
        if (line <> '') and (b.Canvas.TextWidth(t) > W - S(4)) then
        begin
          Inc(lines);
          line := wd;
        end
        else
          line := t;
      end;
    end;
    Result := lines * lh + S(2);
  finally
    sl.Free;
    b.Free;
  end;
end;

{ ───────── khung hộp thoại chung: thanh đầu · cuộn · chân ───────── }

type
  TShellDlg = class(TForm)
  protected
    FHd: TTccHeader;
    FFoot: TPanel;
    FClose: TTccButton;
    procedure CloseClick(Sender: TObject);
    procedure FootResize(Sender: TObject);
    function FootBtn(const Cap, AIcon: string; X: Integer; Ev: TNotifyEvent): TTccButton;
  public
    constructor CreateShell(AOwner: TComponent; const ACaption, ASub: string; W: Integer);
  end;

constructor TShellDlg.CreateShell(AOwner: TComponent; const ACaption, ASub: string; W: Integer);
var
  ln: TPanel;
begin
  inherited CreateNew(AOwner, 1);
  Caption := ACaption;
  BorderStyle := bsSizeable;
  BorderIcons := [biSystemMenu];
  Position := poOwnerFormCenter;
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := clWhite;
  ClientWidth := Min(W, Screen.WorkAreaWidth - S(40));
  FHd := TTccHeader.Create(Self);
  FHd.Parent := Self;
  FHd.Align := alTop;
  FHd.Height := S(60);
  FHd.SubTitle := ASub;
  FFoot := TPanel.Create(Self);
  FFoot.Parent := Self;
  FFoot.Align := alBottom;
  FFoot.SetBounds(0, 0, ClientWidth, S(60));
  FFoot.BevelOuter := bvNone;
  FFoot.Color := ClrSoft;
  FFoot.ParentColor := False;
  ln := TPanel.Create(Self);
  ln.Parent := FFoot;
  ln.Align := alTop;
  ln.Height := 1;
  ln.BevelOuter := bvNone;
  ln.Color := ClrLine;
  ln.ParentColor := False;
  FClose := TTccButton.Create(Self);
  FClose.Parent := FFoot;
  FClose.Kind := bkPrimary;
  FClose.Upper := True;
  FClose.Caption := _('Đóng');
  FClose.SetBounds(ClientWidth - S(24) - S(110), S(12), S(110), S(36));
  FClose.OnClick := @CloseClick;
  FFoot.OnResize := @FootResize;
  KeyPreview := True;
end;

procedure TShellDlg.CloseClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TShellDlg.FootResize(Sender: TObject);
begin
  FClose.Left := FFoot.ClientWidth - FClose.Width - S(24);
end;

function TShellDlg.FootBtn(const Cap, AIcon: string; X: Integer; Ev: TNotifyEvent): TTccButton;
begin
  Result := TTccButton.Create(Self);
  Result.Parent := FFoot;
  Result.Caption := Cap;
  Result.Icon := AIcon;
  Result.Height := S(36);
  Result.FitWidth;
  Result.SetBounds(X, S(12), Result.Width, S(36));
  Result.OnClick := Ev;
end;

{ ───────── Cài đặt ───────── }

type
  TSettingsForm = class(TShellDlg)
  private
    FNav: TPanel;
    FNavBtn: array[0..5] of TTccButton;
    FPages: array[0..5] of TScrollBox;
    FCur: TScrollBox;
    FY, FW: Integer;
    FOnCheck, FOnRelaunch: TNotifyEvent;
    CLang, CZoom: TComboBox;
    XPromo, XUpd, XHw, XPause, XMenu, XEvents: TCheckBox;
    CEvRec, CEvMin, CKeep: TComboBox;
    LblLock: TLabel;
    CStart: TComboBox;
    FStartKeys: TStringList;
    BtnLockSet, BtnLockOff: TTccButton;
    CLockLevel, CLockIdle: TComboBox;
    XLockTray, XLockKiosk: TCheckBox;
    XTray, XAuto: TCheckBox;
    LblTools, LblPro, LblClean, LblTmp: TLabel;
    LblLink: array of TLabel;
    LnkMove, LnkAbout: array of TTccButton;   // Di chuyển… – chỉ hiện khi app đó đã có trên máy (skill tkit-link mục 6c)
    LblInstDir: TLabel;
    LblBrowser: TLabel;   // Ứng dụng liên kết › Trình duyệt (extension tKit tinsoftware – tkit_browser)
    LblMcp: array of TLabel;
    MemoMcp: TMemo;
    FLoading: Boolean;
    procedure NavClick(Sender: TObject);
    procedure ShowPage(I: Integer);
    procedure NewPage(I: Integer; const Cap, AIcon: string);
    procedure EndPage;
    procedure Sec(const Cap: string);
    function Note(const Txt: string; Clr: TColor = clDefault): TLabel;
    function Btn(const Cap, AIcon: string; K: TBtnKind; X: Integer; Ev: TNotifyEvent): TTccButton;
    function Combo(const Cap: string; const Items: array of string): TComboBox;
    function Check(const Cap: string): TCheckBox;
    procedure LangChange(Sender: TObject);
    procedure RecChange(Sender: TObject);
    procedure AddStart(const Key, Cap: string);
    procedure StartChange(Sender: TObject);
    procedure RefreshLock;
    procedure LockSetClick(Sender: TObject);
    procedure LockOffClick(Sender: TObject);
    procedure LockOptChange(Sender: TObject);
    procedure ActivityClick(Sender: TObject);
    procedure TrayChange(Sender: TObject);
    procedure ZoomChange(Sender: TObject);
    procedure PromoChange(Sender: TObject);
    procedure LiveChange(Sender: TObject);
    procedure MenuChange(Sender: TObject);
    procedure UpdChange(Sender: TObject);
    procedure DataClick(Sender: TObject);
    procedure ToolsDirClick(Sender: TObject);
    procedure TempClick(Sender: TObject);
    procedure LinkClick(Sender: TObject);
    procedure InstOpenClick(Sender: TObject);
    procedure MoveSelfClick(Sender: TObject);
    procedure ProClick(Sender: TObject);
    procedure BuyClick(Sender: TObject);
    procedure CheckClick(Sender: TObject);
    procedure CleanClick(Sender: TObject);
    procedure RefreshTools;
    procedure RefreshLinks;
    procedure RefreshMcp;
    procedure RefreshBrowser;
    procedure BrowserConnectClick(Sender: TObject);
    procedure BrowserRemoveClick(Sender: TObject);
    procedure McpAllClick(Sender: TObject);
    procedure McpOneClick(Sender: TObject);
    procedure RefreshClean;
    procedure AskRelaunch;
  public
    constructor CreateDlg(AOwner: TComponent; OnCheck, OnRelaunch: TNotifyEvent);
  end;

function IndexOfInt(const A: array of Integer; V: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(A) do
    if A[i] = V then
      Exit(i);
  Result := -1;
end;

constructor TSettingsForm.CreateDlg(AOwner: TComponent; OnCheck, OnRelaunch: TNotifyEvent);
const
  PAGE_ICONS: array[0..5] of string = ('sliders-horizontal', 'wrench', 'link', 'bot', 'shield-check', 'badge-check');
var
  i: Integer;
  b: TTccButton;
  ka: TKitAction;
  v: string;
begin
  inherited CreateShell(AOwner, _('Cài đặt') + ' – ' + AppName, _('Cài đặt'), S(860));
  FOnCheck := OnCheck;
  FOnRelaunch := OnRelaunch;
  FLoading := True;
  FNav := TPanel.Create(Self);
  FNav.Parent := Self;
  FNav.Align := alLeft;
  FNav.Width := S(220);
  FNav.BevelOuter := bvNone;
  FNav.Color := ClrSoft;
  FNav.ParentColor := False;
  FW := ClientWidth - FNav.Width - S(48) - S(16);

  // ── Chung
  NewPage(SP_GENERAL, _('Chung'), PAGE_ICONS[0]);
  Sec(_('Ngôn ngữ & giao diện'));
  CLang := Combo(_('Ngôn ngữ'), [_('Theo hệ thống'), 'Tiếng Việt', 'English']);   {noi18n}
  case CfgLang of
    'vi': CLang.ItemIndex := 1;
    'en': CLang.ItemIndex := 2;
  else
    CLang.ItemIndex := 0;
  end;
  CLang.OnChange := @LangChange;
  CZoom := Combo(_('Cỡ chữ & giao diện'), []);
  for i := 0 to High(UI_ZOOMS) do
  begin
    CZoom.Items.Add(IntToStr(UI_ZOOMS[i]) + '%');
    if UI_ZOOMS[i] = CfgZoom then
      CZoom.ItemIndex := i;
  end;
  CZoom.OnChange := @ZoomChange;
  Note(_('Đổi nhanh bằng nút trên thanh đầu. Áp dụng ngay, không cần mở lại app.'), ClrMuted);
  XPromo := Check(_('Hiện ô giới thiệu app tinsoftware ở thanh trạng thái'));
  XPromo.Checked := not CfgPromoHidden;
  XPromo.OnChange := @PromoChange;
  if XMenuSupported then
  begin
    XMenu := Check(Format(_('Menu chuột phải Explorer (%s): xem lại thư mục ghi, video, mở danh sách camera'), [XMenuTitle]));
    XMenu.Checked := XMenuInstalled;
    XMenu.OnChange := @MenuChange;
  end;
  Sec(_('Khi mở app'));
  CStart := Combo(_('Mở ra'), []);
  FStartKeys := TStringList.Create;
  AddStart('home', _('Trang chủ (có Xem nhanh)'));   {noi18n}
  AddStart('live', _('tLive – bố cục lần trước'));   {noi18n}
  for v in SavedViewNames do
    AddStart('view:' + v, Format(_('tLive – bố cục "%s"'), [v]));   {noi18n}
  AddStart('kiosk:', _('Trưng bày (kiosk) – bố cục lần trước'));   {noi18n}
  for v in SavedViewNames do
    AddStart('kiosk:' + v, Format(_('Trưng bày (kiosk) – bố cục "%s"'), [v]));   {noi18n}
  CStart.ItemIndex := Max(0, FStartKeys.IndexOf(CfgStartup));
  CStart.OnChange := @StartChange;
  Note(_('Trưng bày (kiosk): toàn màn hình chỉ có lưới camera, tự xoay trang theo bố cục – hợp TV ở quầy / phòng bảo vệ. Esc để thoát (cần mật khẩu nếu bật ở Bảo mật).') + ' ' +
    _('Ghim kênh lên trang chủ: chuột phải ô trong tLive › Ghim lên trang chủ; bố cục: Lưới › Ghim lên trang chủ.'), ClrMuted);
  Sec(_('Xem trực tiếp'));
  XHw := Check(_('Giải mã hình bằng card đồ hoạ (GPU) khi máy có – nhẹ CPU khi xem nhiều camera'));
  XHw.Checked := CfgHwDecode;
  XHw.OnChange := @LiveChange;
  XPause := Check(_('Tạm dừng xem khi thu nhỏ cửa sổ hoặc chuyển sang chế độ khác (đang ghi vẫn ghi tiếp)'));
  XPause.Checked := CfgPauseHidden;
  XPause.OnChange := @LiveChange;
  XEvents := Check(_('Nhận cảnh báo do camera / đầu ghi phát hiện (chuyển động, vượt hàng rào, người / xe…)'));
  XEvents.Checked := CfgCamEvents;
  XEvents.OnChange := @LiveChange;
  Note(_('Lưới nhiều ô tự dùng luồng phụ và giảm số hình / giây; phóng to một ô dùng luồng chính. GPU lỗi thì kênh đó tự chuyển sang giải mã bằng CPU.'), ClrMuted);
  Sec(_('Ghi hình'));
  CEvRec := Combo(_('Tự ghi khi camera báo'), [_('Tắt'), _('Phát hiện người / xe'), _('Mọi phát hiện')]);
  CEvRec.ItemIndex := CfgEventRec;
  CEvRec.OnChange := @RecChange;
  CEvMin := Combo(_('Ghi trong'), ['1 ' + _('phút'), '2 ' + _('phút'), '5 ' + _('phút'), '10 ' + _('phút')]);
  CEvMin.ItemIndex := Max(0, IndexOfInt([1, 2, 5, 10], CfgEventRecMin));
  CEvMin.OnChange := @RecChange;
  CKeep := Combo(_('Tự xoá bản ghi cũ hơn'), [_('Không xoá'), '7 ' + _('ngày'), '15 ' + _('ngày'), '30 ' + _('ngày'), '60 ' + _('ngày'), '90 ' + _('ngày')]);
  CKeep.ItemIndex := Max(0, IndexOfInt([0, 7, 15, 30, 60, 90], CfgKeepDays));
  CKeep.OnChange := @RecChange;
  XTray := Check(_('Đóng cửa sổ khi đang ghi hình → thu xuống khay hệ thống (vẫn ghi tiếp)'));
  XTray.Checked := CfgTray;
  XTray.OnChange := @TrayChange;
  if AutostartSupported then
  begin
    XAuto := Check(_('Khởi động cùng máy tính (xuống khay, tự ghi tiếp các kênh đang ghi lần trước)'));
    XAuto.Checked := AutostartOn;
    XAuto.OnChange := @TrayChange;
  end;
  Note(_('Tự ghi cần bật "Nhận cảnh báo do camera…" ở trên; ghi luồng chính vào thư mục ghi như khi bấm Ghi hình. Đoạn đã khoá trong tRec không bị tự xoá. Ổ ghi còn dưới 5% thì app báo ở dòng trạng thái.'), ClrMuted);
  Sec(_('Dữ liệu'));
  Note(_('Dữ liệu lưu tại: ') + DataDir + IfThen(IsPortable, _('  (portable – cạnh file exe)'), ''), ClrMuted);
  b := Btn(_('Mở thư mục dữ liệu'), 'folder-open', bkLight, S(24), @DataClick);
  LblTmp := TLabel.Create(Self);
  LblTmp.Parent := FCur;
  LblTmp.ShowAccelChar := False;
  LblTmp.Font.Color := ClrMuted;
  Btn(_('Dọn file tạm'), 'trash-2', bkLight, b.Left + b.Width + S(10), @TempClick);
  Inc(FY, S(48));
  EndPage;

  // ── Công cụ
  NewPage(SP_TOOLS, _('Công cụ'), PAGE_ICONS[1]);
  Sec(_('Công cụ xử lý (tự tải khi cần)'));
  Note(_('tCamKit dùng các công cụ mã nguồn mở chạy ngay trên máy. App tự tải ffmpeg (đọc luồng camera, chụp ảnh, ghi hình) lần đầu cần dùng.'),
    ClrText);
  LblTools := Note('', ClrText);
  LblTools.Height := S(110);
  Inc(FY, S(90));
  Btn(_('Mở thư mục công cụ'), 'folder-open', bkLight, S(24), @ToolsDirClick);
  Inc(FY, S(48));
  Note(_('Linux: cài ffmpeg bằng trình quản lý gói (VD: sudo apt install ffmpeg). Windows / macOS: app tự tải lần đầu xem camera.'),
    ClrMuted);
  RefreshTools;
  EndPage;

  // ── Ứng dụng liên kết (tKit Link – skill tkit-link mục 6a: chữ & biểu tượng lấy từ tkit_link)
  NewPage(SP_LINK, KitLinkTitle, PAGE_ICONS[2]);
  Sec(KitLinkTitle);
  Note(KitLinkIntro, ClrText);
  SetLength(LblLink, Length(KIT_APPS));
  SetLength(LnkMove, Length(KIT_APPS));
  SetLength(LnkAbout, Length(KIT_APPS));
  for i := 0 to High(KIT_APPS) do
  begin
    LblLink[i] := nil;
    Sec(KIT_APPS[i].Name);
    Note(KitAppDesc(KIT_APPS[i].Key), ClrText);
    LblLink[i] := Note(' ', ClrMuted);
    b := nil;
    for ka := Low(TKitAction) to High(TKitAction) do
    begin
      if b = nil then
        b := Btn(KitActionCaption(ka), KIT_ACTION_ICON[ka], bkPrimary, S(24), @LinkClick)
      else
        b := Btn(KitActionCaption(ka), KIT_ACTION_ICON[ka], bkLight, b.Left + b.Width + S(10), @LinkClick);
      b.Tag := i * 10 + Ord(ka);
      if ka = kaMove then
        LnkMove[i] := b
      else if ka = kaAbout then
        LnkAbout[i] := b;
    end;
    Inc(FY, S(48));
  end;
  RefreshLinks;
  { extension trình duyệt tKit tinsoftware (Native Messaging – tkit_browser, giống hệt mọi app tKit – skill tkit-link mục 7d) }
  Sec(_('Trình duyệt – extension tKit tinsoftware'));
  Note(_('Kết nối để extension tKit tinsoftware (Chrome, Edge, Brave, Cốc Cốc, Firefox) gọi được tCamKit trên máy này.') + ' ' +
    _('Chuột phải lên IP camera / đầu ghi hoặc trang web của camera › Mở camera trong tCamKit; nút trong extension mở Xem trực tiếp, Tìm camera, Ghi hình, Sức khoẻ.') + ' ' +
    _('Không mở cổng mạng; extension không bao giờ nhận mật khẩu camera.'), ClrText);
  LblBrowser := Note(' ', ClrMuted);
  LblBrowser.Height := S(40);   // nhiều trình duyệt → 2 dòng
  Inc(FY, S(10));
  b := Btn(_('Kết nối trình duyệt'), 'link', bkPrimary, S(24), @BrowserConnectClick);
  b.Upper := True;
  b.FitWidth;   // chữ HOA rộng hơn
  Btn(_('Gỡ kết nối'), 'trash-2', bkLight, b.Left + b.Width + S(10), @BrowserRemoveClick);
  Inc(FY, S(48));
  RefreshBrowser;
  EndPage;

  // ── Bản quyền & cập nhật
  // ── Trợ lý AI (MCP) – skill tkit-link mục 7a (bố cục giống mọi app tKit có --mcp)
  NewPage(SP_AI, _('Trợ lý AI (MCP)'), PAGE_ICONS[3]);
  Sec(_('Trợ lý AI (MCP)'));
  Note(_('Hỏi trợ lý AI bằng lời: "Camera nào đang mất kết nối?", "Hôm qua cổng trước ghi được những giờ nào?", "Chụp kênh 2 của đầu ghi kho".') + ' ' +
    _('Trợ lý AI tự chạy tCamKit-cli --mcp, không cần mở app. Chỉ đọc – không thêm / sửa / xoá camera và không bao giờ trả mật khẩu camera.'), ClrText);
  Sec(_('Thêm nhanh vào trợ lý AI trên máy này'));
  Btn(_('Thêm vào mọi trợ lý AI có trên máy'), 'plug', bkPrimary, S(24), @McpAllClick);
  Inc(FY, S(48));
  SetLength(LblMcp, Length(MCP_CLIENTS));
  for i := 0 to High(MCP_CLIENTS) do
  begin
    LblMcp[i] := Note(MCP_CLIENTS[i].Name, ClrText);
    LblMcp[i].Width := FW - S(250);
    b := Btn(_('Thêm / sửa'), 'plus', bkLight, S(24) + FW - S(230), @McpOneClick);
    b.Top := LblMcp[i].Top - S(6);
    b.Tag := i;
    b := Btn(_('Gỡ'), 'trash-2', bkLight, b.Left + b.Width + S(8), @McpOneClick);
    b.Top := LblMcp[i].Top - S(6);
    b.Tag := 100 + i;
    Inc(FY, S(16));
  end;
  RefreshMcp;
  Sec(_('Tự sửa tay (nếu cần)'));
  Note(_('Claude Desktop: Settings › Developer › Edit Config, dán đoạn dưới vào rồi thoát hẳn và mở lại. Claude Code: claude mcp add --scope user tcamkit -- "<đường dẫn tCamKit-cli>" --mcp rồi claude mcp list.'), ClrMuted);
  MemoMcp := TMemo.Create(Self);
  MemoMcp.Parent := FCur;
  MemoMcp.ReadOnly := True;
  MemoMcp.ScrollBars := ssAutoBoth;
  MemoMcp.Font.Name := 'Consolas';   {noi18n}
  MemoMcp.Text := McpConfigSnippet(McpCliPath);
  MemoMcp.SetBounds(S(24), FY, FW, S(150));
  Inc(FY, S(160));
  Note(_('Câu hỏi mẫu: "Liệt kê camera ở cửa hàng" · "Kiểm tra camera nào đang offline" · "Ổ 4 TB lưu được bao nhiêu ngày cho 8 camera 4MP H.265?" · "Tìm camera trong mạng".'), ClrMuted);
  EndPage;

  // ── Bảo mật (0.9): khoá app bằng mật khẩu, nhật ký thao tác
  NewPage(SP_SEC, _('Bảo mật'), PAGE_ICONS[4]);
  Sec(_('Khoá app bằng mật khẩu'));
  LblLock := Note('', ClrText);
  Inc(FY, S(4));
  BtnLockSet := Btn(_('Đặt mật khẩu…'), 'lock-keyhole', bkPrimary, S(24), @LockSetClick);
  BtnLockOff := Btn(_('Gỡ khoá…'), 'trash-2', bkLight, BtnLockSet.Left + BtnLockSet.Width + S(10), @LockOffClick);
  Inc(FY, S(48));
  CLockLevel := Combo(_('Khi khoá'), [_('Khoá cả app khi mở'), _('Vẫn xem trực tiếp – việc khác cần mật khẩu (Pro)')]);
  CLockLevel.OnChange := @LockOptChange;
  CLockIdle := Combo(_('Tự khoá sau (Pro)'), [_('Không'), '5 ' + _('phút'), '10 ' + _('phút'), '30 ' + _('phút'), '60 ' + _('phút')]);
  CLockIdle.OnChange := @LockOptChange;
  XLockTray := Check(_('Khoá khi mở lại từ khay hệ thống (Pro)'));
  XLockTray.OnChange := @LockOptChange;
  XLockKiosk := Check(_('Thoát chế độ trưng bày (kiosk) cần mật khẩu (Pro)'));
  XLockKiosk.OnChange := @LockOptChange;
  Note(_('Ghi hình vẫn chạy khi app khoá. Quên mật khẩu: không có cách mở nào khác – đặt lại sẽ cất danh sách camera (bản ghi giữ nguyên). ') +
    _('Khi đã khoá, dòng lệnh và trợ lý AI (MCP) cần biến môi trường TCC_LOCK_PASS; tCam Gateway chạy như cũ (có mật khẩu web riêng).'), ClrMuted);
  Note(_('Kênh riêng tư (Pro): chuột phải ô › Kênh riêng tư – chỉ hiện khi app đã mở khoá (lưới, cây, sơ đồ, xem nhanh); trợ lý AI không bao giờ thấy.'), ClrMuted);
  Sec(_('Nhật ký thao tác'));
  Note(_('Ghi lại mở khoá / sai mật khẩu, xoá / khoá / xuất đoạn ghi, thêm / sửa / xoá camera – không bao giờ ghi mật khẩu.'), ClrText);
  Btn(_('Mở nhật ký thao tác'), 'file-text', bkLight, S(24), @ActivityClick);
  Inc(FY, S(48));
  RefreshLock;
  EndPage;

  NewPage(SP_PRO, _('Bản quyền & cập nhật'), PAGE_ICONS[5]);
  Sec(_('Bản quyền Pro'));
  LblPro := Note(ProSettingsText, ClrText);
  LblPro.Height := S(44);
  Inc(FY, S(20));
  b := Btn(_('Kích hoạt Pro…'), 'key-round', bkPrimary, S(24), @ProClick);
  Btn(_('Mua bản quyền'), 'shopping-cart', bkLight, b.Left + b.Width + S(10), @BuyClick);
  Inc(FY, S(48));
  Note(_('Tính năng PRO:') + ' ' + ProFeatureList + '. ' +
    _('Máy không có Internet: Kích hoạt Pro hiện "Mã máy này" – lấy mã cho máy đó ở tbox.tinsoftware.net/activate bằng điện thoại hoặc máy khác.'),
    ClrMuted);
  Sec(_('Cập nhật tCamKit'));
  XUpd := Check(_('Tự kiểm tra bản mới khi mở app (tối đa 1 lần / ngày)'));
  XUpd.Checked := UpdateAutoCheck;
  XUpd.OnChange := @UpdChange;
  Note(Format(_('Đang dùng bản %s. Bản mới lấy từ trang phát hành chính thức (GitHub Releases), có kiểm tra mã SHA-256 trước khi cài.'),
    [AppVersion]), ClrMuted);
  Btn(_('Kiểm tra bản mới'), 'cloud-download', bkLight, S(24), @CheckClick);
  Inc(FY, S(48));
  Btn(_('Dọn dẹp bản cũ'), 'trash-2', bkLight, S(24), @CleanClick);
  LblClean := TLabel.Create(Self);
  LblClean.Parent := FCur;
  LblClean.ShowAccelChar := False;
  LblClean.AutoSize := False;
  LblClean.WordWrap := True;
  LblClean.Font.Color := ClrMuted;
  LblClean.SetBounds(S(24) + S(190), FY + S(8), FW - S(190), S(40));
  RefreshClean;
  Inc(FY, S(52));
  // thư mục cài & Di chuyển… chính tCamKit (Chuẩn tKit 12/2026 – skill tkit-link mục 6c)
  Sec(_('Thư mục cài'));
  LblInstDir := Note(ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0)))), ClrText);
  b := Btn(_('Mở thư mục'), 'folder-open', bkLight, S(24), @InstOpenClick);
  b := Btn(_('Di chuyển…'), 'folder-input', bkLight, b.Left + b.Width + S(10), @MoveSelfClick);
  b.Enabled := KitApp('tcc') >= 0;   // cần dòng tcc trong KIT_APPS (bản gốc tkit_link.pas ở tFolderAudit)
  if not b.Enabled then
  begin
    b.ShowHint := True;
    b.Hint := _('Sẽ dùng được ở bản tCamKit kế tiếp (khi lõi liên kết tKit có tCamKit). Tạm thời: đóng app, chép cả thư mục sang chỗ mới rồi mở từ đó.');
  end;
  Inc(FY, S(48));
  Note(_('Di chuyển… chép cả thư mục cài sang chỗ mới (giữ cấu hình, danh sách camera đã mã hóa, giấy phép, dữ liệu portable), mở lại app ở chỗ mới rồi xoá chỗ cũ; tự sửa lối tắt Desktop / Start menu.'), ClrMuted);
  EndPage;

  for i := 0 to 4 do
    FNavBtn[i].Tag := i;
  ClientHeight := Min(S(640), Screen.WorkAreaHeight * 85 div 100 - S(40));
  FLoading := False;
end;

procedure TSettingsForm.NewPage(I: Integer; const Cap, AIcon: string);
var
  b: TTccButton;
begin
  b := TTccButton.Create(Self);
  b.Parent := FNav;
  b.Kind := bkGhost;
  b.Caption := Cap;
  b.Icon := AIcon;
  b.SetBounds(S(10), S(14) + I * S(44), FNav.Width - S(20), S(38));
  b.OnClick := @NavClick;
  FNavBtn[I] := b;
  FCur := TScrollBox.Create(Self);
  FCur.Parent := Self;
  FCur.Align := alClient;
  FCur.BorderStyle := bsNone;
  FCur.Color := clWhite;
  FCur.HorzScrollBar.Visible := False;
  FCur.VertScrollBar.Tracking := True;
  FCur.VertScrollBar.Increment := S(24);
  FCur.Visible := False;
  FPages[I] := FCur;
  FY := S(8);
end;

procedure TSettingsForm.EndPage;
var
  p: TPanel;
begin
  // chừa đáy trang để cuộn hết
  p := TPanel.Create(Self);
  p.Parent := FCur;
  p.BevelOuter := bvNone;
  p.SetBounds(0, FY, 1, S(16));
end;

procedure TSettingsForm.Sec(const Cap: string);
var
  l: TLabel;
begin
  Inc(FY, S(12));
  l := TLabel.Create(Self);
  l.Parent := FCur;
  l.ShowAccelChar := False;
  l.Caption := Cap;
  l.Font.Name := UIFontHead;
  l.Font.Style := [fsBold];
  l.Font.Size := FS(11);
  l.Font.Color := ClrInk;
  l.SetBounds(S(24), FY, FW, S(24));
  Inc(FY, S(30));
end;

function TSettingsForm.Note(const Txt: string; Clr: TColor): TLabel;
var
  h: Integer;
begin
  Result := TLabel.Create(Self);
  Result.Parent := FCur;
  Result.ShowAccelChar := False;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.Caption := Txt;
  if Clr <> clDefault then
    Result.Font.Color := Clr
  else
    Result.Font.Color := ClrText;
  h := Max(S(20), WrapH(Txt, Result.Font, FW));
  Result.SetBounds(S(24), FY, FW, h);
  Inc(FY, h + S(6));
end;

function TSettingsForm.Btn(const Cap, AIcon: string; K: TBtnKind; X: Integer; Ev: TNotifyEvent): TTccButton;
begin
  Result := TTccButton.Create(Self);
  Result.Parent := FCur;
  Result.Kind := K;
  Result.Caption := Cap;
  Result.Icon := AIcon;
  Result.Height := S(36);
  Result.FitWidth;
  Result.SetBounds(X, FY, Result.Width, S(36));
  Result.OnClick := Ev;
end;

function TSettingsForm.Combo(const Cap: string; const Items: array of string): TComboBox;
var
  l: TLabel;
  s_: string;
begin
  l := TLabel.Create(Self);
  l.Parent := FCur;
  l.ShowAccelChar := False;
  l.Caption := Cap;
  l.Font.Color := ClrText;
  l.SetBounds(S(24), FY + S(5), S(190), S(20));
  Result := TComboBox.Create(Self);
  Result.Parent := FCur;
  Result.Style := csDropDownList;
  for s_ in Items do
    Result.Items.Add(s_);
  Result.SetBounds(S(24) + S(200), FY, S(240), S(28));
  Inc(FY, S(38));
end;

function TSettingsForm.Check(const Cap: string): TCheckBox;
begin
  Result := TCheckBox.Create(Self);
  Result.Parent := FCur;
  Result.Caption := Cap;
  Result.SetBounds(S(24), FY, FW, S(24));
  Inc(FY, S(30));
end;

procedure TSettingsForm.NavClick(Sender: TObject);
begin
  ShowPage(TComponent(Sender).Tag);
end;

procedure TSettingsForm.ShowPage(I: Integer);
var
  k: Integer;
begin
  I := EnsureRange(I, 0, 4);
  for k := 0 to 4 do
  begin
    FPages[k].Visible := k = I;
    if k = I then
      FNavBtn[k].Kind := bkPrimary
    else
      FNavBtn[k].Kind := bkGhost;
  end;
  if I = SP_TOOLS then
    RefreshTools
  else if I = SP_LINK then
    RefreshLinks
  else if I = SP_AI then
    RefreshMcp
  else if I = SP_SEC then
    RefreshLock;
end;

{ đổi ngôn ngữ / cỡ chữ áp dụng ngay: đóng Cài đặt (không dựng lại được cửa sổ chính khi hộp modal còn mở), cửa sổ chính dựng lại
  giao diện rồi mở lại Cài đặt › Chung theo ngôn ngữ / cỡ chữ mới – không hỏi, không mở lại app }
procedure TSettingsForm.AskRelaunch;
begin
  if Assigned(FOnRelaunch) then
  begin
    FOnRelaunch(Self);
    ModalResult := mrOk;
  end;
end;

procedure TSettingsForm.LangChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  case CLang.ItemIndex of
    1: SetCfgLang('vi');
    2: SetCfgLang('en');
  else
    SetCfgLang('auto');
  end;
  AskRelaunch;
end;

procedure TSettingsForm.ZoomChange(Sender: TObject);
begin
  if FLoading or (CZoom.ItemIndex < 0) then
    Exit;
  SetCfgZoom(UI_ZOOMS[CZoom.ItemIndex]);
  AskRelaunch;
end;

procedure TSettingsForm.PromoChange(Sender: TObject);
begin
  if not FLoading then
    SetCfgPromoHidden(not XPromo.Checked);
end;

procedure TSettingsForm.RecChange(Sender: TObject);
const
  MINS: array[0..3] of Integer = (1, 2, 5, 10);
  DAYS: array[0..5] of Integer = (0, 7, 15, 30, 60, 90);
begin
  if FLoading then
    Exit;
  SetCfgRecording(Max(0, CEvRec.ItemIndex), MINS[EnsureRange(CEvMin.ItemIndex, 0, 3)], DAYS[EnsureRange(CKeep.ItemIndex, 0, 5)]);
end;

const
  LOCK_IDLE: array[0..4] of Integer = (0, 5, 10, 30, 60);

procedure TSettingsForm.AddStart(const Key, Cap: string);
begin
  FStartKeys.Add(Key);
  CStart.Items.Add(Cap);
end;

procedure TSettingsForm.StartChange(Sender: TObject);
begin
  if not FLoading and (CStart.ItemIndex >= 0) and (CStart.ItemIndex < FStartKeys.Count) then
    SetCfgStartup(FStartKeys[CStart.ItemIndex]);
end;

procedure TSettingsForm.RefreshLock;
var
  on, pro: Boolean;
begin
  on := LockEnabled;
  pro := ProActive;
  FLoading := True;
  try
    if not on then
      LblLock.Caption := _('Đang tắt – ai mở máy cũng xem, sửa, xoá được mọi thứ trong tCamKit.')
    else if LockLevel = llLive then
      LblLock.Caption := _('Đang bật – vẫn xem trực tiếp; xem lại, sửa camera, cài đặt, thoát app cần mật khẩu.')
    else
      LblLock.Caption := _('Đang bật – mở app phải nhập mật khẩu.');
    if not pro then
      LblLock.Caption := LblLock.Caption + ' ' + _('Bản miễn phí: khoá cả app khi mở; các tuỳ chọn (Pro) cần kích hoạt Pro.');
    BtnLockSet.Caption := IfThen(on, _('Đổi mật khẩu…'), _('Đặt mật khẩu…'));
    BtnLockSet.FitWidth;
    BtnLockOff.Left := BtnLockSet.Left + BtnLockSet.Width + S(10);
    BtnLockOff.Visible := on;
    CLockLevel.ItemIndex := Ord(LockLevelSet);
    CLockIdle.ItemIndex := Max(0, IndexOfInt(LOCK_IDLE, LockIdleMin));
    XLockTray.Checked := LockOnTray;
    XLockKiosk.Checked := LockKiosk;
    CLockLevel.Enabled := on and pro;
    CLockIdle.Enabled := on and pro;
    XLockTray.Enabled := on and pro;
    XLockKiosk.Enabled := on and pro;
  finally
    FLoading := False;
  end;
end;

{ đặt / đổi: đổi phải đúng mật khẩu cũ; mật khẩu mới nhập 2 lần (ít nhất 4 ký tự – mã PIN cũng được) }
procedure TSettingsForm.LockSetClick(Sender: TObject);
var
  cur, p1, p2: string;
begin
  if LockEnabled then
  begin
    cur := '';
    if not InputQuery(AppName, _('Mật khẩu hiện tại:'), True, cur) then
      Exit;
    if not LockVerify(cur) then
    begin
      LogActivity('wrong-pass', 'change');   {noi18n}
      MessageDlg(AppName, _('Sai mật khẩu.'), mtError, [mbOK], 0);
      Exit;
    end;
  end;
  p1 := '';
  if not InputQuery(AppName, _('Mật khẩu mới (ít nhất 4 ký tự, mã PIN cũng được):'), True, p1) then
    Exit;
  if Length(p1) < 4 then
  begin
    MessageDlg(AppName, _('Mật khẩu quá ngắn.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  p2 := '';
  if not InputQuery(AppName, _('Nhập lại mật khẩu mới:'), True, p2) then
    Exit;
  if p1 <> p2 then
  begin
    MessageDlg(AppName, _('Hai lần nhập không khớp.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  LockApply(p1, LockLevelSet, LockIdleMin, LockOnTray, LockKiosk);
  if CamsLocked or not LockEnabled then
    MessageDlg(AppName, _('Không lưu được: danh sách camera chưa mở được trên máy này.'), mtError, [mbOK], 0)
  else
    MessageDlg(AppName, _('Đã đặt khoá app. Ghi nhớ mật khẩu – quên thì phải thêm lại danh sách camera.'), mtInformation, [mbOK], 0);
  RefreshLock;
end;

procedure TSettingsForm.LockOffClick(Sender: TObject);
var
  cur: string;
begin
  cur := '';
  if not InputQuery(AppName, _('Mật khẩu hiện tại:'), True, cur) then
    Exit;
  if not LockVerify(cur) then
  begin
    LogActivity('wrong-pass', 'remove');   {noi18n}
    MessageDlg(AppName, _('Sai mật khẩu.'), mtError, [mbOK], 0);
    Exit;
  end;
  LockApply('', llFull, 0, False, False);
  RefreshLock;
end;

procedure TSettingsForm.LockOptChange(Sender: TObject);
begin
  if FLoading or not LockEnabled then
    Exit;
  LockOptions(TLockLevel(EnsureRange(CLockLevel.ItemIndex, 0, 1)), LOCK_IDLE[EnsureRange(CLockIdle.ItemIndex, 0, 4)],
    XLockTray.Checked, XLockKiosk.Checked);
  LogActivity('lock-options', '');   {noi18n}
  RefreshLock;
end;

procedure TSettingsForm.ActivityClick(Sender: TObject);
begin
  if not FileExists(ActivityFile) then
    LogActivity('open-log', '');   {noi18n}
  OpenInShell(ActivityFile);
end;

procedure TSettingsForm.TrayChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  SetCfgTray(XTray.Checked);
  if XAuto <> nil then
    SetAutostart(XAuto.Checked);
end;

procedure TSettingsForm.LiveChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  SetCfgHwDecode(XHw.Checked);
  SetCfgPauseHidden(XPause.Checked);
  SetCfgCamEvents(XEvents.Checked);
end;

procedure TSettingsForm.RefreshMcp;
var
  i: Integer;
  st: TMcpClientState;
  t: string;
begin
  for i := 0 to High(LblMcp) do
  begin
    st := McpClientState(i);
    if st.Broken then
      t := _('tệp lỗi – bấm Thêm / sửa để sửa')
    else if st.Configured then
      t := _('đã thêm')
    else if st.Installed then
      t := _('có trên máy – chưa thêm')
    else
      t := _('chưa cài');
    LblMcp[i].Caption := MCP_CLIENTS[i].Name + ' – ' + t;
    if st.Configured and not st.Broken then
      LblMcp[i].Font.Color := ClrOk
    else if st.Broken then
      LblMcp[i].Font.Color := ClrWarn
    else
      LblMcp[i].Font.Color := ClrText;
  end;
end;

procedure McpReport(const Lines: string; AnyOk: Boolean);
begin
  if AnyOk then
    MessageDlg(AppName, Lines + LineEnding + LineEnding + _('Bước cuối: thoát hẳn trợ lý AI (Claude Desktop: chuột phải biểu tượng ở khay hệ thống › Quit) rồi mở lại.') +
      LineEnding + LineEnding + _('Thử hỏi: "Camera nào của tôi đang offline?"'), mtInformation, [mbOK], 0)
  else
    MessageDlg(AppName, Lines, mtWarning, [mbOK], 0);
end;

procedure TSettingsForm.RefreshBrowser;
begin
  if LblBrowser <> nil then
    LblBrowser.Caption := KitBrowserSummary('tcc');   {noi18n}
end;

procedure TSettingsForm.BrowserConnectClick(Sender: TObject);
var
  msg: string;
  n: Integer;
begin
  n := KitBrowserInstallAll('tcc', TccCliExe, msg);   {noi18n}
  RefreshBrowser;
  if n > 0 then
    MessageDlg(AppName, Format(_('Đã kết nối %d trình duyệt. Cài extension tKit tinsoftware rồi bấm Làm mới trong extension.'), [n]) +
      LineEnding + LineEnding + Trim(msg), mtInformation, [mbOK], 0)
  else
    MessageDlg(AppName, Trim(msg), mtWarning, [mbOK], 0);
end;

procedure TSettingsForm.BrowserRemoveClick(Sender: TObject);
var
  b: TKitBrowser;
  m, all: string;
begin
  all := '';
  for b := Low(TKitBrowser) to High(TKitBrowser) do
    if KitBrowserState('tcc', b).Registered then   {noi18n}
    begin
      KitBrowserUninstall('tcc', b, m);   {noi18n}
      all := all + m + LineEnding;
    end;
  RefreshBrowser;
  MessageDlg(AppName, IfThen(all <> '', Trim(all), _('Chưa kết nối trình duyệt nào.')), mtInformation, [mbOK], 0);
end;

procedure TSettingsForm.McpAllClick(Sender: TObject);
var
  i: Integer;
  msg, lines: string;
  st: TMcpClientState;
  ok, any, anyOk: Boolean;
begin
  lines := '';
  any := False;
  anyOk := False;
  Screen.Cursor := crHourGlass;
  try
    for i := 0 to High(MCP_CLIENTS) do
    begin
      st := McpClientState(i);
      if not st.Installed then
        Continue;
      any := True;
      ok := McpClientInstall(i, McpCliPath, [], msg);
      anyOk := anyOk or ok;
      lines := lines + IfThen(ok, '✓ ', '✗ ') + MCP_CLIENTS[i].Name + IfThen(ok, '', ': ' + msg) + LineEnding;   {noi18n}
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  RefreshMcp;
  if not any then
    MessageDlg(AppName, _('Không thấy trợ lý AI nào trên máy này. Cài Claude Desktop (claude.ai/download) rồi bấm lại, hoặc bấm Thêm / sửa ở từng dòng.'), mtInformation, [mbOK], 0)
  else
    McpReport(Trim(lines), anyOk);
end;

procedure TSettingsForm.McpOneClick(Sender: TObject);
var
  i: Integer;
  msg: string;
  ok, remove: Boolean;
begin
  i := TComponent(Sender).Tag;
  remove := i >= 100;
  if remove then
    Dec(i, 100);
  if (i < 0) or (i > High(MCP_CLIENTS)) then
    Exit;
  if remove then
    ok := McpClientUninstall(i, msg)
  else
    ok := McpClientInstall(i, McpCliPath, [], msg);
  RefreshMcp;
  if remove then
    MessageDlg(AppName, IfThen(ok, '✓ ', '✗ ') + MCP_CLIENTS[i].Name + ': ' + IfThen(ok, _('đã gỡ'), msg), mtInformation, [mbOK], 0)   {noi18n}
  else
    McpReport(IfThen(ok, '✓ ', '✗ ') + MCP_CLIENTS[i].Name + IfThen(msg <> '', LineEnding + msg, ''), ok);   {noi18n}
end;

procedure TSettingsForm.MenuChange(Sender: TObject);
begin
  if FLoading then
    Exit;
  if XMenu.Checked then
    XMenu.Checked := XMenuInstall
  else
    XMenuRemove;
end;

procedure TSettingsForm.UpdChange(Sender: TObject);
begin
  if not FLoading then
    SetUpdateAutoCheck(XUpd.Checked);
end;

procedure TSettingsForm.DataClick(Sender: TObject);
begin
  ForceDirectories(DataDir);
  OpenInShell(DataDir);
end;

procedure TSettingsForm.ToolsDirClick(Sender: TObject);
begin
  ForceDirectories(ToolsDir);
  OpenInShell(ToolsDir);
end;

procedure TSettingsForm.TempClick(Sender: TObject);
begin
  CleanTemp;
  MessageDlg(AppName, _('Đã dọn file tạm.'), mtInformation, [mbOK], 0);
end;

procedure TSettingsForm.RefreshTools;

  function St(Ok: Boolean; const Path: string): string;
  begin
    if Ok then
      Result := _('có') + IfThen(Path <> '', ' – ' + Path, '')
    else
      Result := _('chưa có');
  end;

begin
  LblTools.Caption :=
    'ffmpeg: ' + St(FFmpegReady, FFmpegExe) + LineEnding +   {noi18n}
    'ffprobe: ' + St(FileExists(FFprobeExe), FFprobeExe) + LineEnding +   {noi18n}
    'ffplay: ' + St(FileExists(FFplayExe), FFplayExe);   {noi18n}
end;

procedure TSettingsForm.RefreshLinks;
var
  i: Integer;
begin
  for i := 0 to High(LblLink) do
    if LblLink[i] <> nil then
    begin
      LblLink[i].Caption := KitStatusText(KIT_APPS[i].Key);
      if (LnkMove[i] <> nil) and (LnkAbout[i] <> nil) then
      begin
        LnkMove[i].Visible := KitInstalledDir(KIT_APPS[i].Key) <> '';
        if LnkMove[i].Visible then
          LnkAbout[i].Left := LnkMove[i].Left + LnkMove[i].Width + S(10)
        else
          LnkAbout[i].Left := LnkMove[i].Left;   // chưa có app: Giới thiệu dồn vào chỗ nút Di chuyển…
      end;
    end;
end;

procedure TSettingsForm.RefreshClean;
var
  L: TStringList;
  n: Int64;
begin
  L := TStringList.Create;
  try
    n := UpdateLeftovers(L);
    if L.Count = 0 then
      LblClean.Caption := _('Không có bản cũ / file tạm của lần cập nhật trước.')
    else
      LblClean.Caption := Format(_('Bản cũ & file tạm của lần cập nhật trước: %d mục · %s MB (tự dọn khi mở app).'),
        [L.Count, FormatFloat('0.0', n / 1048576)]);
  finally
    L.Free;
  end;
end;

procedure TSettingsForm.LinkClick(Sender: TObject);
var
  k, a: Integer;
  f: TKitFound;
begin
  // Tag = chỉ số app × 10 + thao tác (0 mở · 1 cài / cài lại · 2 chọn đường dẫn · 3 trang giới thiệu)
  k := TComponent(Sender).Tag div 10;
  a := TComponent(Sender).Tag mod 10;
  if (k < 0) or (k > High(KIT_APPS)) then
    Exit;
  case TKitAction(a) of
    kaOpen: KitOpenApp(KIT_APPS[k].Key, [], '');
    kaInstall: KitInstallDialog(KIT_APPS[k].Key, '', f);
    kaChoose: KitChooseExe(KIT_APPS[k].Key, f);
    kaMove: KitMoveDialog(KIT_APPS[k].Key);
    kaAbout: OpenURL(KIT_APPS[k].Page);
  end;
  RefreshLinks;
end;

procedure TSettingsForm.InstOpenClick(Sender: TObject);
begin
  OpenInShell(ExtractFilePath(ExpandFileName(ParamStr(0))));
end;

{ Di chuyển… chính tCamKit: chép sang chỗ mới → mở bản ở chỗ mới (--moved-from) → thoát;
  bản mới xoá thư mục cũ & sửa lối tắt (tcc_main MovedTick → KitHandleMoved) }
procedure TSettingsForm.MoveSelfClick(Sender: TObject);
var
  dst, exe, err, old: string;
  p: TProcess;
begin
  old := ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))));
  dst := KitPickDir('tcc', ExtractFilePath(old) + AppName, Format(_('Di chuyển %s'), [AppName]), False);
  if dst = '' then
    Exit;
  if KitDirKind('tcc', dst) <> kdEmpty then
    dst := IncludeTrailingPathDelimiter(dst) + AppName;
  if MessageDlg(Format(_('Di chuyển %s'), [AppName]),
    Format(_('Từ: %s'), [old]) + LineEnding + Format(_('Tới: %s'), [dst]) + LineEnding + LineEnding +
    _('App sẽ chép cả thư mục cài sang chỗ mới, mở lại ở đó rồi xoá chỗ cũ. Lối tắt và dịch vụ tCam Gateway được sửa theo. Đang xem / ghi camera sẽ dừng.'),
    mtConfirmation, [mbOK, mbCancel], 0) <> mrOK then
    Exit;
  Screen.Cursor := crHourGlass;
  try
    if not KitMoveSelfPrepare('tcc', dst, nil, exe, err) then
    begin
      Screen.Cursor := crDefault;
      MessageDlg(Format(_('Không chuyển được %s: %s'), [AppName, err]), mtError, [mbOK], 0);
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  p := TProcess.Create(nil);
  try
    p.Executable := exe;
    p.Parameters.Add('--moved-from');
    p.Parameters.Add(old);
    p.Options := [];
    try
      p.Execute;
    except
      on E: Exception do
      begin
        MessageDlg(Format(_('Đã chép sang %s nhưng không mở được app ở đó: %s'), [dst, E.Message]), mtWarning, [mbOK], 0);
        Exit;
      end;
    end;
  finally
    p.Free;
  end;
  Application.Terminate;
end;

procedure TSettingsForm.ProClick(Sender: TObject);
begin
  ShowProActivate(Self);
  LblPro.Caption := ProSettingsText;
end;

procedure TSettingsForm.BuyClick(Sender: TObject);
begin
  OpenURL(LICENSE_BUY_URL);
end;

procedure TSettingsForm.CheckClick(Sender: TObject);
begin
  if Assigned(FOnCheck) then
    FOnCheck(Self);
end;

procedure TSettingsForm.CleanClick(Sender: TObject);
begin
  CleanUpdateLeftovers;
  RefreshClean;
end;

procedure ShowSettings(AOwner: TComponent; Page: Integer; OnCheckUpdate, OnRelaunch: TNotifyEvent);
var
  f: TSettingsForm;
begin
  f := TSettingsForm.CreateDlg(AOwner, OnCheckUpdate, OnRelaunch);
  try
    f.ShowPage(Page);
    f.ShowModal;
  finally
    f.Free;
  end;
end;

{ ───────── Giới thiệu (tGKIT mục 7 – thứ tự mục cố định) ───────── }

type
  TAboutForm = class(TShellDlg)
  private
    FOnUpdate, FOnGuide: TNotifyEvent;
    LblPro: TLabel;
    procedure UpdClick(Sender: TObject);
    procedure GuideClick(Sender: TObject);
    procedure LinkClick(Sender: TObject);
    procedure MailClick(Sender: TObject);
    procedure ProClick(Sender: TObject);
    procedure DonateClick(Sender: TObject);
    procedure CliGuideClick(Sender: TObject);
    procedure PolicyClick(Sender: TObject);
    procedure TermsClick(Sender: TObject);
  public
    constructor CreateDlg(AOwner: TComponent);
  end;

constructor TAboutForm.CreateDlg(AOwner: TComponent);
var
  sb: TScrollBox;
  x, y, tw, y0: Integer;
  b: TTccButton;
  box, bar: TShape;
  lbl: TLabel;

  function L(const Cap: string; Bold: Boolean; Clr: TColor; H: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := sb;
    Result.AutoSize := False;
    Result.WordWrap := True;
    Result.ShowAccelChar := False;
    Result.Caption := Cap;
    Result.Font.Color := Clr;
    if Bold then
    begin
      Result.Font.Name := UIFontHead;
      Result.Font.Style := [fsBold];
    end;
    H := Max(H, WrapH(Cap, Result.Font, tw));
    Result.SetBounds(S(24), y, tw, H);
    Inc(y, H + S(4));
  end;

  function R(const Cap: string; Bold: Boolean; Clr: TColor; Click: TNotifyEvent): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := sb;
    Result.ShowAccelChar := False;
    Result.Caption := Cap;
    Result.Font.Color := Clr;
    if Bold then
    begin
      Result.Font.Name := UIFontHead;
      Result.Font.Style := [fsBold];
    end;
    if Assigned(Click) then
    begin
      Result.Cursor := crHandPoint;
      Result.Font.Style := Result.Font.Style + [fsUnderline];
      Result.OnClick := Click;
    end;
    Result.AutoSize := False;
    Result.SetBounds(x, y, TextW(Cap, Result.Font) + S(10), S(22));
    Inc(x, Result.Width);
  end;

  procedure Sep;
  begin
    R(' · ', False, ClrMuted, nil);
  end;

  procedure Gap;
  begin
    Inc(y, S(10));
  end;

  { biểu tượng Lucide 16px đầu dòng, chữ bắt đầu sau đó }
  procedure Ico(const Name: string; C: Char);
  var
    im: TImage;
    pg: TPortableNetworkGraphic;
  begin
    im := TImage.Create(Self);
    im.Parent := sb;
    im.SetBounds(x, y + S(3), S(16), S(16));
    im.Stretch := True;
    pg := LoadIcon(Name, C, S(16));
    if pg <> nil then
      im.Picture.Assign(pg);
    Inc(x, S(24));
  end;

begin
  inherited CreateShell(AOwner, _('Giới thiệu ') + AppName, '', S(640));   // tGKIT mục 7: bề rộng chuẩn S(640)
  BorderStyle := bsDialog;
  tw := ClientWidth - S(48) - S(16);
  b := FootBtn(_('Kiểm tra bản mới'), 'refresh-cw', S(24), @UpdClick);
  FootBtn(_('Kích hoạt Pro'), 'key-round', b.Left + b.Width + S(8), @ProClick);

  sb := TScrollBox.Create(Self);
  sb.Parent := Self;
  sb.Align := alClient;
  sb.BorderStyle := bsNone;
  sb.Color := clWhite;
  sb.HorzScrollBar.Visible := False;
  sb.VertScrollBar.Tracking := True;
  sb.VertScrollBar.Increment := S(24);

  y := S(14);
  L(_('Phiên bản ') + AppVersion + ' · ' + OSName, True, ClrInk, S(20));
  LblPro := L(ProStatusText, False, ClrPrimary, S(20));
  L(_('Một app xem camera mọi hãng: tLive xem trực tiếp, tScan tìm camera, tRec ghi hình & xem lại, tTool công cụ camera. Chuẩn RTSP / ONVIF, không cần app của từng hãng.'),
    False, ClrText, S(20));
  // khối tác giả + Ủng hộ (tGKIT mục 7, Chuẩn tKit 12/2026): nền nhạt, viền, vạch màu thương hiệu bên trái – TShape tạo trước để nằm dưới chữ
  Inc(y, S(4));
  box := TShape.Create(Self);
  box.Parent := sb;
  box.Shape := stRoundRect;
  box.Brush.Color := ClrSoft;
  box.Pen.Color := ClrLine;
  bar := TShape.Create(Self);
  bar.Parent := sb;
  bar.Brush.Color := ClrPrimary;
  bar.Pen.Style := psClear;
  y0 := y;
  Inc(y, S(8));
  x := S(40);
  Ico('code-xml', 'B');
  R(_('Phát triển bởi ') + Developer, True, ClrInk, nil);
  Sep;
  R(StringReplace(DeveloperUrl, 'https://', '', []), False, ClrPrimary, @LinkClick);
  Sep;
  R(DeveloperEmail, False, ClrPrimary, @MailClick);
  Inc(y, S(26));
  // Ủng hộ: đúng một dòng – không số tài khoản trong app, không nút / hộp nhắc, không liên quan Pro
  x := S(40);
  Ico('heart', 'R');
  R(_('Thấy app hữu ích?'), False, ClrText, nil);
  R(_('Ủng hộ tinsoftware'), True, ClrPrimary, @DonateClick);
  lbl := R(_('(cà phê giúp code chạy nhanh hơn)'), False, ClrMuted, nil);
  if lbl.Left + lbl.Width > S(24) + tw - S(8) then
  begin
    Inc(y, S(22));
    lbl.SetBounds(S(40) + S(24), y, lbl.Width, lbl.Height);
  end;
  Inc(y, S(22) + S(8));
  box.SetBounds(S(24), y0, tw, y - y0);
  bar.SetBounds(S(24), y0 + S(6), S(3), y - y0 - S(12));
  Inc(y, S(10));
  // hướng dẫn: tiêu đề riêng, mỗi mục một dòng
  L(_('Hướng dẫn'), True, ClrInk, S(20));
  x := S(24);
  Ico('book-open', 'D');
  R(_('Hướng dẫn sử dụng (F1)'), False, ClrPrimary, @GuideClick);
  Inc(x, S(20));   // hai link cùng một dòng (tGKIT mục 7)
  Ico('square-terminal', 'D');
  R(_('Hướng dẫn dòng lệnh'), False, ClrPrimary, @CliGuideClick);
  Inc(y, S(24));
  Gap;
  L(_('Quyền riêng tư'), True, ClrInk, S(20));
  L(_(PrivacyNote), False, ClrText, S(20));
  L(_('Dữ liệu lưu tại: ') + DataDir + IfThen(IsPortable, _('  (portable – cạnh file exe)'), ''), False, ClrMuted, S(20));
  x := S(24);
  R(_('Chính sách quyền riêng tư'), False, ClrPrimary, @PolicyClick);
  Sep;
  R(_('Điều khoản sử dụng'), False, ClrPrimary, @TermsClick);
  Inc(y, S(24));
  Gap;
  L(_('Bản quyền nội dung'), True, ClrInk, S(20));
  L(_(RightsNote), False, ClrWarn, S(20));
  Gap;
  L(_('Phím tắt'), True, ClrInk, S(20));
  L(_('F1 hướng dẫn · Ctrl+, cài đặt · Esc về màn hình chính · Ctrl+1…4 chuyển chế độ · Enter xem toàn màn hình · F5 làm mới'),
    False, ClrText, S(20));
  Gap;
  L(_('Dòng lệnh: tCamKit-cli --help · Công cụ: ffmpeg, ffprobe, ffplay (tự tải khi cần).'), False,
    ClrMuted, S(18));
  L(_('Phông Chakra Petch, Exo 2 (SIL OFL) · biểu tượng Lucide (ISC) · FFmpeg (LGPL / GPL, chạy như chương trình riêng).'), False,
    ClrMuted, S(18));
  Inc(y, S(6));
  ClientHeight := Min(FHd.Height + y + FFoot.Height, Screen.WorkAreaHeight * 85 div 100 - S(40));
end;

procedure TAboutForm.UpdClick(Sender: TObject);
begin
  if Assigned(FOnUpdate) then
    FOnUpdate(Self);
end;

procedure TAboutForm.GuideClick(Sender: TObject);
begin
  if Assigned(FOnGuide) then
    FOnGuide(Self);
end;

{ trang Liên hệ & Ủng hộ chung của tinsoftware – tài khoản soạn ở Quản trị › Giới thiệu, đổi không cần phát hành lại app }
procedure TAboutForm.DonateClick(Sender: TObject);
begin
  OpenURL(IfThen(CurLang = 'en', 'https://tinsoftware.net/en/about#lien-he', 'https://tinsoftware.net/gioi-thieu#lien-he'));  {noi18n}
end;

{ hướng dẫn dòng lệnh: mục 7 của hướng dẫn sử dụng trên kho phát hành }
procedure TAboutForm.CliGuideClick(Sender: TObject);
begin
  OpenURL(IfThen(CurLang = 'en', 'https://github.com/tinsoftware/tCamKit-releases/blob/main/docs/user-guide.md#7-command-line',   {noi18n}
    'https://github.com/tinsoftware/tCamKit-releases/blob/main/docs/huong-dan-su-dung.md#7-d%C3%B2ng-l%E1%BB%87nh'));   {noi18n}
end;

{ chính sách & điều khoản: trang riêng dưới trang sản phẩm (song ngữ – bản tiếng Anh ở #en) }
procedure TAboutForm.PolicyClick(Sender: TObject);
begin
  OpenURL(AppPageUrl + '/privacy' + IfThen(CurLang = 'en', '#en', ''));  {noi18n}
end;

procedure TAboutForm.TermsClick(Sender: TObject);
begin
  OpenURL(AppPageUrl + '/terms' + IfThen(CurLang = 'en', '#en', ''));  {noi18n}
end;

procedure TAboutForm.LinkClick(Sender: TObject);
begin
  OpenURL(DeveloperUrl);
end;

procedure TAboutForm.MailClick(Sender: TObject);
begin
  OpenURL('mailto:' + DeveloperEmail + '?subject=' + AppName + '%20' + AppVersion);
end;

procedure TAboutForm.ProClick(Sender: TObject);
begin
  ShowProActivate(Self);
  LblPro.Caption := ProStatusText;
end;

procedure ShowAbout(AOwner: TComponent; OnUpdate, OnGuide: TNotifyEvent);
var
  f: TAboutForm;
begin
  f := TAboutForm.CreateDlg(AOwner);
  f.FOnUpdate := OnUpdate;
  f.FOnGuide := OnGuide;
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

end.
