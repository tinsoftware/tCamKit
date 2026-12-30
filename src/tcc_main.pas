{ tCamKit – cửa sổ chính: thanh đầu tGKIT (Ngôn ngữ · Cỡ chữ · Hướng dẫn F1 · Giới thiệu · Cài đặt Ctrl+, · Cập nhật) +
  thanh trạng thái (trạng thái trái · ô giới thiệu app tinsoftware phải) + màn hình chính 4 thẻ chế độ; bấm thẻ / kéo thả file → mở chế độ
  (TModeView: tcc_live, tcc_scan, tcc_rec, tcc_tool) – mỗi chế độ tạo một lần, giữ trạng thái khi về Trang chính.
  Kéo thả file (hoặc mở bằng "tCamKit <file>") → nhận chế độ theo đuôi file (tcc_modes).
  Giao diện dựng bằng code, không .lfm; mọi kích thước qua S() / FS() (tGKIT mục 3). }
unit tcc_main;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Dialogs, LCLType, Types, Menus, tcc_quick,
  tcc_ui, tcc_menu, tcc_modes, tcc_view, tcc_update, tcc_recent, tcc_cams;

type
  { TModeCard – thẻ chọn chế độ: biểu tượng, tên (tLive…), tiêu đề, mô tả; rê chuột viền xanh }

  TModeCard = class(TCustomControl)
  private
    FMode: TMode;
    FHot: Boolean;
  protected
    procedure Paint; override;
    procedure MouseEnter; override;
    procedure MouseLeave; override;
  public
    constructor Create(AOwner: TComponent; AMode: TMode); reintroduce;
    { chiều cao đủ hiện hết mô tả khi thẻ rộng W }
    function NeededHeight(W: Integer): Integer;
    property Mode: TMode read FMode;
    property OnClick;
  end;

  TModePick = procedure(M: TMode) of object;

  { TModeSwitch – thanh chuyển chế độ trên thanh đầu (chỉ hiện khi đang ở một chế độ): chế độ đang mở tô xanh, ghi rõ
    "tLive · Xem trực tiếp"; các chế độ khác chỉ biểu tượng + tên ngắn – bấm để chuyển thẳng (Ctrl+1…4) }
  TModeSwitch = class(TCustomControl)
  private
    FActive: TMode;
    FHot: Integer;            // -1 = không
    FCompact: Boolean;        // chật: chế độ đang mở cũng chỉ ghi tên ngắn
    FOnPick: TModePick;
    function SegText(M: TMode): string;
    function SegWidth(M: TMode): Integer;
    function SegAt(X: Integer): Integer;
  protected
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    function NeededWidth(Compact: Boolean): Integer;
    procedure SetActive(M: TMode);
    property Compact: Boolean read FCompact write FCompact;
    property OnPick: TModePick read FOnPick write FOnPick;
  end;

  TRecentPick = procedure(Idx: Integer) of object;

  { TRecentList – file / project mở gần đây ở màn hình chính: biểu tượng chế độ · tên file · thư mục · thời gian }
  TRecentList = class(TCustomControl)
  private
    FItems: TRecentItems;
    FHot: Integer;
    FOnPick: TRecentPick;
    function RowH: Integer;
  protected
    procedure Paint; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseLeave; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetItems(const A: TRecentItems);
    property Items: TRecentItems read FItems;
    property OnPick: TRecentPick read FOnPick write FOnPick;
  end;

  { TMainForm }

  TMainForm = class(TForm)
  private
    Header: TTccHeader;
    Body: TPanel;
    LblAsk: TLabel;
    LblDrop: TLabel;
    Cards: array[TMode] of TModeCard;
    Switch: TModeSwitch;
    LblRecent, LblRecentClear: TLabel;
    Recent: TRecentList;
    Views: array[TMode] of TModeView;
    ActiveView: TModeView;
    // tự cập nhật (quy tắc chung tKit – tcc_update)
    HdrBar: TPanel;
    BtnVer, BtnCheck: TTccButton;   // BtnVer: nút phiên bản cố định (Chuẩn tKit 12/2026 – tGKIT mục 5)
    FVerFull, FVerShort: string;
    FVerCompact: Boolean;
    UpdReady: Boolean;               // đã tải xong bản mới, chờ cài & khởi động lại
    BtnLang, BtnZoom, BtnHelp, BtnAbout, BtnSettings, BtnLock: TTccButton;
    FLastInput: QWord;
    Quick: TQuickStrip;
    LblQuick: TLabel;
    FKiosk: Boolean;
    FKioskState: TWindowState;
    LangMenu, ZoomMenu: TTccPopup;
    StatusBar: TPanel;
    LblStatus: TLabel;
    Promo: TTccPromo;
    FInbox: TTimer;   // hộp thư một cửa sổ (tcc_single)
    FInboxWait: array of TStringArray;   // đã nhận (lần mở sau không phải chờ) nhưng đang có hộp thoại – mở sau khi hộp thoại đóng
    FTray: TTrayIcon;
    FQuitting: Boolean;
    UpdTimer: TTimer;
    UpdThread: TThread;
    UpdSilent: Boolean;
    UpdInfo: TUpdateInfo;
    UpdZip: string;
    procedure BuildUI;
    procedure GoHome(Sender: TObject);
    procedure FormKey(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure LayoutHeader;
    procedure HeaderResize(Sender: TObject);
    procedure SwitchPick(M: TMode);
    procedure RecentPick(Idx: Integer);
    procedure RecentClearClick(Sender: TObject);
    procedure RefreshRecent;
    procedure StartCheck(Silent: Boolean);
    procedure CheckClick(Sender: TObject);
    procedure UpdClick(Sender: TObject);
    procedure RefreshVerBtn;
    procedure MovedCheck;
    procedure LayoutHeaderOnce;
    procedure UpdTick(Sender: TObject);
    procedure OfferUpdate;
    procedure ApplyDownloaded;
    procedure BodyResize(Sender: TObject);
    procedure CardClick(Sender: TObject);
    procedure FormDropFiles(Sender: TObject; const FileNames: array of string);
    procedure HandleArgs(const Args: TStringArray);
    procedure InboxTick(Sender: TObject);
    procedure OpenDropped(Files: TStrings);
    procedure FormShowFirst(Sender: TObject);
    procedure OpenMode(AMode: TMode; const FileName: string);
    function HdrBtn(const Cap, AIcon, AHint: string; Ev: TNotifyEvent): TTccButton;
    procedure LangClick(Sender: TObject);
    procedure LangPick(Sender: TObject);
    procedure ZoomClick(Sender: TObject);
    procedure ZoomPick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure AboutClick(Sender: TObject);
    procedure SettingsClick(Sender: TObject);
    procedure RelaunchApp(Sender: TObject);
    procedure AskRelaunch;
    procedure PromoHide(Sender: TObject);
    procedure LayoutStatus(Sender: TObject);
    procedure AppException(Sender: TObject; E: Exception);
    procedure AddCamera(const C: TCamera);
    procedure OpenRecAt(const Folder: string; T: TDateTime);
    procedure TrayShow(Sender: TObject);
    procedure TrayQuit(Sender: TObject);
    procedure ToTray;
    procedure ToTrayAsync(Data: PtrInt);
    procedure UserInput(Sender: TObject; Msg: Cardinal);
    procedure LockNowClick(Sender: TObject);
    procedure DoLock;
    procedure LockChanged;
    function UnlockFull(AllowQuit: Boolean): Boolean;
    procedure RefreshQuick;
    procedure QuickPickChan(const CamId: string; Ch: Integer);
    procedure QuickPickView(const ViewName: string);
    procedure ApplyStartup;
    procedure EnterKiosk;
    procedure ExitKiosk;
  public
    constructor Create(AOwner: TComponent); override;
  end;

var
  MainForm: TMainForm;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_media, tcc_live, tcc_scan, tcc_rec, tcc_tool, tcc_upddlg, tcc_settings, tcc_guideform, tcc_tools, tcc_lock, tcc_lockdlg, tcc_license, tcc_timeline,
  tkit_link, tcc_single, tcc_xmenu, tkit_browser, tcc_nativehost;

type
  { hỏi máy chủ cập nhật / tải gói cập nhật trong luồng nền – giao diện hỏi Finished theo bộ đếm giờ }
  TUpdCheckThread = class(TThread)
  public
    Info: TUpdateInfo;
    Done: Boolean;
  protected
    procedure Execute; override;
  end;

  TUpdDownloadThread = class(TThread)
  public
    Info: TUpdateInfo;
    Zip, Err: string;
    Ok, Done: Boolean;
  protected
    procedure Execute; override;
  end;

procedure TUpdCheckThread.Execute;
begin
  try
    Info := CheckForUpdate;
  except
    on E: Exception do
      Info.Err := E.Message;
  end;
  Done := True;
end;

procedure TUpdDownloadThread.Execute;
begin
  try
    Ok := DownloadUpdate(Info, Zip, Err);
  except
    on E: Exception do
      Err := E.Message;
  end;
  Done := True;
end;

function ViewClassOf(M: TMode): TModeViewClass;
begin
  case M of
    mdLive: Result := TLiveView;
    mdScan: Result := TScanView;
    mdRec: Result := TRecView;
    mdTool: Result := TToolView;
  else
    Result := TLiveView;
  end;
end;

{ TModeCard }

constructor TModeCard.Create(AOwner: TComponent; AMode: TMode);
begin
  inherited Create(AOwner);
  FMode := AMode;
  DoubleBuffered := True;
  Cursor := crHandPoint;
  Color := clWhite;
end;

procedure TModeCard.MouseEnter;
begin
  inherited MouseEnter;
  FHot := True;
  Invalidate;
end;

procedure TModeCard.MouseLeave;
begin
  inherited MouseLeave;
  FHot := False;
  Invalidate;
end;

procedure TModeCard.Paint;
var
  r: TRect;
  pad, ico, y: Integer;
  ts: TTextStyle;
begin
  // nền trang (góc bo lộ ra) rồi thẻ trắng bo góc
  Canvas.Brush.Color := ClrBg;
  Canvas.FillRect(ClientRect);
  Canvas.Brush.Color := clWhite;
  if FHot then
  begin
    Canvas.Pen.Color := ClrPrimary;
    Canvas.Pen.Width := Max(1, S(2));
  end
  else
  begin
    Canvas.Pen.Color := ClrLine;
    Canvas.Pen.Width := 1;
  end;
  Canvas.RoundRect(0, 0, Width - 1, Height - 1, S(16), S(16));
  Canvas.Pen.Width := 1;

  pad := S(20);
  ico := S(40);
  if FHot then
    DrawIcon(Canvas, MODE_ICONS[FMode], 'B', pad, pad, ico)
  else
    DrawIcon(Canvas, MODE_ICONS[FMode], 'D', pad, pad, ico);

  Canvas.Brush.Style := bsClear;
  // tên chế độ (tLive…) – phông tiêu đề; màu chữ giao diện, không dùng màu logo (tGKIT mục 2)
  y := pad + ico + S(14);
  Canvas.Font.Name := UIFontHead;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Size := FS(16);
  Canvas.Font.Color := ClrInk;
  Canvas.TextOut(pad, y, MODE_NAMES[FMode]);
  y := y + Canvas.TextHeight('Ag') + S(2);
  Canvas.Font.Size := FS(11);
  Canvas.Font.Color := ClrPrimary;
  Canvas.TextOut(pad, y, ModeTitle(FMode));
  y := y + Canvas.TextHeight('Ag') + S(10);

  // mô tả – tự xuống dòng trong khung
  Canvas.Font.Name := UIFontBody;
  Canvas.Font.Style := [];
  Canvas.Font.Size := FS(9);
  Canvas.Font.Color := ClrMuted;
  ts := Canvas.TextStyle;
  ts.Wordbreak := True;
  ts.SingleLine := False;
  ts.Clipping := True;
  r := Types.Rect(pad, y, Width - pad, Height - pad);
  Canvas.TextRect(r, r.Left, r.Top, ModeDesc(FMode), ts);
  Canvas.Brush.Style := bsSolid;
end;

function TModeCard.NeededHeight(W: Integer): Integer;
var
  words: TStringArray;
  i, lines, lw, sp: Integer;
  h1, h2, h3: Integer;
begin
  Canvas.Font.Name := UIFontHead;
  Canvas.Font.Style := [fsBold];
  Canvas.Font.Size := FS(16);
  h1 := Canvas.TextHeight('Ag');
  Canvas.Font.Size := FS(11);
  h2 := Canvas.TextHeight('Ag');
  Canvas.Font.Name := UIFontBody;
  Canvas.Font.Style := [];
  Canvas.Font.Size := FS(9);
  h3 := Canvas.TextHeight('Ag');
  // ngắt dòng như TextRect (Wordbreak) trong khung rộng W - 2 lề
  words := ModeDesc(FMode).Split([' ']);
  sp := Canvas.TextWidth(' ');
  lines := 1;
  lw := 0;
  for i := 0 to High(words) do
  begin
    if (lw > 0) and (lw + sp + Canvas.TextWidth(words[i]) > W - S(40)) then
    begin
      Inc(lines);
      lw := Canvas.TextWidth(words[i]);
    end
    else
      lw := lw + IfThen(lw > 0, sp, 0) + Canvas.TextWidth(words[i]);
  end;
  Result := S(20) + S(40) + S(14) + h1 + S(2) + h2 + S(10) + lines * h3 + S(24);
end;

{ TModeSwitch }

constructor TModeSwitch.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHot := -1;
  DoubleBuffered := True;
  Cursor := crHandPoint;
  Visible := False;
end;

function TModeSwitch.SegText(M: TMode): string;
begin
  if (M = FActive) and not FCompact then
    Result := MODE_NAMES[M] + ' · ' + ModeTitle(M)
  else
    Result := MODE_NAMES[M];
end;

function TModeSwitch.SegWidth(M: TMode): Integer;
begin
  Canvas.Font.Name := UIFontBody;
  Canvas.Font.Size := FS(9);
  Canvas.Font.Style := [fsBold];
  Result := S(12) + S(18) + S(8) + Canvas.TextWidth(SegText(M)) + S(14);
end;

function TModeSwitch.NeededWidth(Compact: Boolean): Integer;
var
  m: TMode;
  old: Boolean;
begin
  old := FCompact;
  FCompact := Compact;
  Result := S(8);
  for m := Low(TMode) to High(TMode) do
    Result := Result + SegWidth(m) + S(4);
  FCompact := old;
end;

function TModeSwitch.SegAt(X: Integer): Integer;
var
  m: TMode;
  x0: Integer;
begin
  Result := -1;
  x0 := S(4);
  for m := Low(TMode) to High(TMode) do
  begin
    if (X >= x0) and (X < x0 + SegWidth(m)) then
      Exit(Ord(m));
    x0 := x0 + SegWidth(m) + S(4);
  end;
end;

procedure TModeSwitch.SetActive(M: TMode);
begin
  FActive := M;
  Invalidate;
end;

procedure TModeSwitch.Paint;
var
  m: TMode;
  x0, w, h, y0: Integer;
  t: string;
begin
  Canvas.Brush.Color := ClrNavy;
  Canvas.FillRect(ClientRect);
  h := Height - S(8);
  y0 := S(4);
  // khung chung bo góc
  Canvas.Brush.Color := ClrNavy2;
  Canvas.Pen.Color := HexToColor('#334155');
  Canvas.RoundRect(0, 0, Width - 1, Height - 1, S(12), S(12));
  x0 := S(4);
  for m := Low(TMode) to High(TMode) do
  begin
    w := SegWidth(m);
    if m = FActive then
    begin
      Canvas.Brush.Color := ClrPrimary;
      Canvas.Pen.Color := ClrPrimary;
      Canvas.RoundRect(x0, y0, x0 + w, y0 + h, S(9), S(9));
    end
    else if FHot = Ord(m) then
    begin
      Canvas.Brush.Color := HexToColor('#334155');
      Canvas.Pen.Color := HexToColor('#334155');
      Canvas.RoundRect(x0, y0, x0 + w, y0 + h, S(9), S(9));
    end;
    DrawIcon(Canvas, MODE_ICONS[m], 'W', x0 + S(12), y0 + (h - S(18)) div 2, S(18));
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Size := FS(9);
    Canvas.Font.Style := [fsBold];
    if m = FActive then
      Canvas.Font.Color := clWhite
    else
      Canvas.Font.Color := HexToColor('#CBD5E1');
    t := SegText(m);
    Canvas.TextOut(x0 + S(12) + S(18) + S(8), y0 + (h - Canvas.TextHeight(t)) div 2, t);
    Canvas.Brush.Style := bsSolid;
    x0 := x0 + w + S(4);
  end;
end;

procedure TModeSwitch.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  k: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  k := SegAt(X);
  if k <> FHot then
  begin
    FHot := k;
    if k >= 0 then
    begin
      Hint := MODE_NAMES[TMode(k)] + ' · ' + ModeTitle(TMode(k)) + ' (Ctrl+' + IntToStr(k + 1) + ')';   {noi18n}
      ShowHint := True;
    end;
    Invalidate;
  end;
end;

procedure TModeSwitch.MouseLeave;
begin
  inherited MouseLeave;
  FHot := -1;
  Invalidate;
end;

procedure TModeSwitch.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  k: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  k := SegAt(X);
  if (Button = mbLeft) and (k >= 0) and (TMode(k) <> FActive) and Assigned(FOnPick) then
    FOnPick(TMode(k));
end;

{ TRecentList }

constructor TRecentList.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FHot := -1;
  DoubleBuffered := True;
  Color := ClrBg;
end;

function TRecentList.RowH: Integer;
begin
  Result := S(36);
end;

procedure TRecentList.SetItems(const A: TRecentItems);
begin
  FItems := A;
  FHot := -1;
  Invalidate;
end;

procedure TRecentList.Paint;
var
  i, y, x, tw, n: Integer;
  nm, dir, tm: string;
  r: TRect;
  ts: TTextStyle;
begin
  Canvas.Brush.Color := ClrBg;
  Canvas.FillRect(ClientRect);
  n := Min(Length(FItems), Height div RowH);
  ts := Canvas.TextStyle;
  ts.Clipping := True;
  ts.EndEllipsis := True;
  ts.SingleLine := True;
  ts.Layout := tlCenter;
  for i := 0 to n - 1 do
  begin
    y := i * RowH;
    Canvas.Pen.Color := ClrLine;
    if i = FHot then
      Canvas.Brush.Color := HexToColor('#EFF6FF')
    else
      Canvas.Brush.Color := clWhite;
    Canvas.RoundRect(0, y, Width - 1, y + RowH - S(4), S(8), S(8));
    DrawIcon(Canvas, MODE_ICONS[FItems[i].Mode], 'D', S(12), y + (RowH - S(4) - S(18)) div 2, S(18));
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Size := FS(9);
    // chế độ · tên file (đậm) · thư mục (mờ) · thời gian bên phải
    x := S(40);
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := ClrPrimary;
    Canvas.TextOut(x, y + (RowH - S(4) - Canvas.TextHeight('Ag')) div 2, MODE_NAMES[FItems[i].Mode]);
    x := x + S(46);
    Canvas.Font.Color := ClrInk;
    nm := ExtractFileName(FItems[i].Path);
    dir := ExtractFileDir(FItems[i].Path);
    tm := FormatDateTime('dd/mm/yyyy hh:nn', FItems[i].When);   {noi18n}
    Canvas.Font.Style := [];
    tw := Canvas.TextWidth(tm);
    Canvas.Font.Style := [fsBold];
    r := Types.Rect(x, y, Min(x + Canvas.TextWidth(nm), Width - tw - S(40)), y + RowH - S(4));
    Canvas.TextRect(r, r.Left, r.Top, nm, ts);
    Canvas.Font.Style := [];
    Canvas.Font.Color := ClrMuted;
    r := Types.Rect(r.Right + S(12), y, Width - tw - S(28), y + RowH - S(4));
    if r.Right > r.Left + S(40) then
      Canvas.TextRect(r, r.Left, r.Top, dir, ts);
    Canvas.TextOut(Width - tw - S(14), y + (RowH - S(4) - Canvas.TextHeight('Ag')) div 2, tm);
    Canvas.Brush.Style := bsSolid;
  end;
end;

procedure TRecentList.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  k: Integer;
begin
  inherited MouseMove(Shift, X, Y);
  k := Y div RowH;
  if (k >= Length(FItems)) or (k >= Height div RowH) then
    k := -1;
  if k <> FHot then
  begin
    FHot := k;
    if k >= 0 then
    begin
      Cursor := crHandPoint;
      Hint := FItems[k].Path;
      ShowHint := True;
    end
    else
      Cursor := crDefault;
    Invalidate;
  end;
end;

procedure TRecentList.MouseLeave;
begin
  inherited MouseLeave;
  FHot := -1;
  Invalidate;
end;

procedure TRecentList.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  k: Integer;
begin
  inherited MouseUp(Button, Shift, X, Y);
  k := Y div RowH;
  if (Button = mbLeft) and (k >= 0) and (k < Length(FItems)) and Assigned(FOnPick) then
    FOnPick(k);
end;

{ TMainForm }

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner, 1);
  ApplyLiveCfg;   // giải mã GPU, tạm dừng xem khi ẩn (Cài đặt › Chung › Xem trực tiếp)
  BuildUI;
end;

procedure TMainForm.BuildUI;
var
  m: TMode;
  i: Integer;
  mi: TMenuItem;
begin
  Caption := AppName + ' – ' + _(AppTagline);
  Width := Min(S(1180), Screen.WorkAreaWidth - 40);
  Height := Min(S(760), Screen.WorkAreaHeight - 60);
  Position := poScreenCenter;
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := ClrBg;
  AllowDropFiles := True;
  OnDropFiles := @FormDropFiles;
  OnShow := @FormShowFirst;
  Application.OnException := @AppException;
  KeyPreview := True;
  OnKeyDown := @FormKey;
  OnCloseQuery := @FormCloseQuery;

  Header := TTccHeader.Create(Self);
  Header.Parent := Self;
  Header.Align := alTop;
  HdrBar := TPanel.Create(Self);
  HdrBar.Parent := Header;
  HdrBar.Align := alRight;
  HdrBar.BevelOuter := bvNone;
  HdrBar.Color := ClrNavy;
  Switch := TModeSwitch.Create(Self);
  Switch.Parent := Header;
  Switch.OnPick := @SwitchPick;
  Header.OnResize := @HeaderResize;
  // tGKIT mục 5: nút nền tối chỉ có biểu tượng (rê chuột xem tên) – Ngôn ngữ · Cỡ chữ · Hướng dẫn · Giới thiệu · Cài đặt
  BtnLang := HdrBtn(IfThen(IsVi, 'VI', 'EN'), 'languages', 'Ngôn ngữ / Language', @LangClick);   {noi18n}
  BtnLang.IconOnly := False;
  BtnLang.FitWidth;
  BtnZoom := HdrBtn('', 'a-large-small', _('Cỡ chữ & giao diện') + ' (' + IntToStr(UiZoom) + '%)', @ZoomClick);
  BtnHelp := HdrBtn('', 'book-open', _('Hướng dẫn sử dụng (F1)'), @HelpClick);
  BtnAbout := HdrBtn('', 'info', _('Giới thiệu, kiểm tra bản mới, phím tắt'), @AboutClick);
  BtnSettings := HdrBtn('', 'settings-2', _('Cài đặt (Ctrl+,)'), @SettingsClick);
  BtnLock := HdrBtn('', 'lock-keyhole', _('Khoá ngay'), @LockNowClick);
  BtnLock.Visible := False;   // hiện khi đã đặt khoá app (LockChanged)
  FLastInput := GetTickCount64;
  Application.AddOnUserInputHandler(@UserInput);
  BtnCheck := nil;
  LangMenu := TTccPopup.Create(Self);
  for i := 0 to 2 do
  begin
    mi := TMenuItem.Create(LangMenu);
    case i of
      0: mi.Caption := 'Tiếng Việt';   {noi18n}
      1: mi.Caption := 'English';   {noi18n}
    else
      mi.Caption := _('Theo hệ thống');
    end;
    mi.Tag := i;
    mi.OnClick := @LangPick;
    LangMenu.Items.Add(mi);
  end;
  ZoomMenu := TTccPopup.Create(Self);
  for i := 0 to High(UI_ZOOMS) do
  begin
    mi := TMenuItem.Create(ZoomMenu);
    mi.Caption := IntToStr(UI_ZOOMS[i]) + '%';
    mi.Tag := UI_ZOOMS[i];
    mi.Checked := UI_ZOOMS[i] = UiZoom;
    mi.OnClick := @ZoomPick;
    ZoomMenu.Items.Add(mi);
  end;
  // nút phiên bản: luôn hiện, ĐẦU dãy nút bên phải (gần logo) – xanh mới nhất · cam có bản mới · đỏ đã cũ · tối chưa kiểm tra
  BtnVer := TTccButton.Create(Self);
  BtnVer.Parent := HdrBar;
  BtnVer.Kind := bkGhost;
  BtnVer.Upper := False;
  BtnVer.ShowHint := True;
  BtnVer.OnClick := @UpdClick;
  Header.OnLogoClick := @AboutClick;   // bấm logo / tên app = Giới thiệu
  UpdTimer := TTimer.Create(Self);
  UpdTimer.Interval := 300;
  UpdTimer.Enabled := False;
  UpdTimer.OnTimer := @UpdTick;
  RefreshVerBtn;

  // thanh trạng thái (tGKIT mục 9): trái = trạng thái · phải = ô giới thiệu app tinsoftware (chuột phải để ẩn)
  StatusBar := TPanel.Create(Self);
  StatusBar.Parent := Self;
  StatusBar.Align := alBottom;
  StatusBar.Height := S(30);
  StatusBar.BevelOuter := bvNone;
  StatusBar.Color := ClrSoft;
  StatusBar.ParentColor := False;
  StatusBar.OnResize := @LayoutStatus;
  LblStatus := TLabel.Create(Self);
  LblStatus.Parent := StatusBar;
  LblStatus.ShowAccelChar := False;
  LblStatus.Font.Color := ClrMuted;
  LblStatus.Caption := AppName + ' ' + AppVersion + ' · ' + _('Kéo thả danh sách camera hoặc video ghi vào cửa sổ để mở đúng chế độ');
  Promo := TTccPromo.Create(Self);
  Promo.Parent := StatusBar;
  Promo.AddApp('TVA_LOGO_64', 'tVideoAuto', _('Tải, ghi live, xử lý & đăng video tự động'), TvaUrl);
  Promo.AddApp('TFA_LOGO_64', 'tFolderAudit', _('Dung lượng & phân quyền thư mục'), TfaUrl);
  Promo.AddApp('TNK_LOGO_64', 'tNetKit', _('Quét mạng & kiểm kê thiết bị cho IT'), TnkUrl);
  Promo.AddApp('TCK_LOGO_64', 'tCleanKit', _('Dọn rác máy tính, rác AI & ứng dụng an toàn'), TckUrl);
  Promo.AddApp('TMK_LOGO_64', 'tMediaKit', _('Dựng video, karaoke, audio, ảnh'), TmkUrl);
  Promo.AddApp('TDK_LOGO_64', 'tDesKit', _('Điều khiển máy tính từ xa trong LAN / VPN'), TdkUrl);
  Promo.OnHideRequest := @PromoHide;
  Promo.OnChange := @LayoutStatus;
  Promo.Visible := not CfgPromoHidden;

  Body := TPanel.Create(Self);
  Body.Parent := Self;
  Body.Align := alClient;
  Body.BevelOuter := bvNone;
  Body.Color := ClrBg;
  Body.OnResize := @BodyResize;

  LblAsk := TLabel.Create(Self);

  LblAsk.ShowAccelChar := False;
  LblAsk.Parent := Body;
  LblAsk.Caption := _('Bạn muốn làm gì?');
  LblAsk.Font.Name := UIFontHead;
  LblAsk.Font.Style := [fsBold];
  LblAsk.Font.Size := FS(15);
  LblAsk.Font.Color := ClrInk;

  // Xem nhanh (0.9): kênh / bố cục đã ghim
  LblQuick := TLabel.Create(Self);
  LblQuick.ShowAccelChar := False;
  LblQuick.Parent := Body;
  LblQuick.Caption := _('Xem nhanh');
  LblQuick.Font.Name := UIFontHead;
  LblQuick.Font.Style := [fsBold];
  LblQuick.Font.Size := FS(11);
  LblQuick.Font.Color := ClrInk;
  Quick := TQuickStrip.Create(Self);
  Quick.Parent := Body;
  Quick.Color := ClrBg;
  Quick.OnPickChan := @QuickPickChan;
  Quick.OnPickView := @QuickPickView;
  LblQuick.Visible := False;
  Quick.Visible := False;

  for m := Low(TMode) to High(TMode) do
  begin
    Cards[m] := TModeCard.Create(Self, m);
    Cards[m].Parent := Body;
    Cards[m].OnClick := @CardClick;
  end;

  LblDrop := TLabel.Create(Self);

  LblDrop.ShowAccelChar := False;
  LblDrop.Parent := Body;
  LblDrop.Caption := _('Hoặc kéo thả danh sách camera (.tcc, .m3u, .csv, tệp xuất thiết bị Dahua .xml) hay video đã ghi vào cửa sổ – tCamKit tự mở đúng chế độ.');
  LblDrop.Font.Color := ClrMuted;
  LblDrop.Font.Size := FS(9);

  LblRecent := TLabel.Create(Self);
  LblRecent.ShowAccelChar := False;
  LblRecent.Parent := Body;
  LblRecent.Caption := _('Mở gần đây');
  LblRecent.Font.Name := UIFontHead;
  LblRecent.Font.Style := [fsBold];
  LblRecent.Font.Size := FS(11);
  LblRecent.Font.Color := ClrInk;
  LblRecentClear := TLabel.Create(Self);
  LblRecentClear.ShowAccelChar := False;
  LblRecentClear.Parent := Body;
  LblRecentClear.Caption := _('Xóa danh sách');
  LblRecentClear.Font.Color := ClrPrimary;
  LblRecentClear.Font.Size := FS(9);
  LblRecentClear.Cursor := crHandPoint;
  LblRecentClear.OnClick := @RecentClearClick;
  Recent := TRecentList.Create(Self);
  Recent.Parent := Body;
  Recent.OnPick := @RecentPick;
  RefreshRecent;
end;

procedure TMainForm.RefreshRecent;
var
  a: TRecentItems;
begin
  if Recent = nil then
    Exit;
  a := RecentList;
  Recent.SetItems(a);
  LblRecent.Visible := Length(a) > 0;
  LblRecentClear.Visible := Length(a) > 0;
  Recent.Visible := Length(a) > 0;
  BodyResize(nil);
end;

procedure TMainForm.RecentPick(Idx: Integer);
var
  it: TRecentItem;
begin
  if (Idx < 0) or (Idx > High(Recent.Items)) then
    Exit;
  it := Recent.Items[Idx];
  if not (FileExists(it.Path) or DirectoryExists(it.Path)) then
  begin
    RefreshRecent;
    Exit;
  end;
  OpenMode(it.Mode, it.Path);
end;

procedure TMainForm.RecentClearClick(Sender: TObject);
begin
  RecentClear;
  RefreshRecent;
end;

procedure TMainForm.SwitchPick(M: TMode);
begin
  OpenMode(M, '');
end;

procedure TMainForm.HeaderResize(Sender: TObject);
begin
  LayoutHeader;
end;

{ 4 thẻ một hàng (thẻ hẹp tới S(190) vẫn 4 cột), không thì 2 × 2; nội dung canh giữa, rộng tối đa S(1120);
  bên dưới: Mở gần đây (file / project) tới hết chiều cao }
procedure TMainForm.BodyResize(Sender: TObject);
var
  cols, gap, cw, ch, x0, y0, wide, i, rows, need, minH: Integer;
  m: TMode;
begin
  if (LblDrop = nil) or (Recent = nil) then   // BuildUI chưa xong
    Exit;
  gap := S(16);
  wide := Min(Body.ClientWidth - S(48), S(1120));
  x0 := (Body.ClientWidth - wide) div 2;
  if (wide - 3 * gap) div 4 >= S(190) then
    cols := 4
  else
    cols := 2;
  cw := (wide - (cols - 1) * gap) div cols;
  ch := S(150);
  for m := Low(TMode) to High(TMode) do
    ch := Max(ch, Cards[m].NeededHeight(cw));
  y0 := S(24);
  LblAsk.SetBounds(x0, y0, wide, LblAsk.Height);
  y0 := y0 + LblAsk.Height + S(16);
  if (Quick <> nil) and Quick.Visible then
  begin
    LblQuick.SetBounds(x0, y0, wide, LblQuick.Height);
    y0 := y0 + LblQuick.Height + S(8);
    Quick.SetBounds(x0, y0, wide, S(130));
    y0 := y0 + S(130) + S(16);
  end;
  // cửa sổ thấp: thẻ thấp lại (mô tả bị cắt bớt) để Mở gần đây còn ít nhất 3 dòng
  rows := (4 + cols - 1) div cols;
  minH := S(150);
  need := LblDrop.Height + S(24);
  if Recent.Visible then
    need := need + S(22) + LblRecent.Height + S(8) + Min(3, Length(Recent.Items)) * S(36) + S(12);
  if y0 + rows * (ch + gap) + need > Body.ClientHeight then
    ch := Max(minH, (Body.ClientHeight - y0 - need) div rows - gap);
  i := 0;
  for m := Low(TMode) to High(TMode) do
  begin
    Cards[m].SetBounds(x0 + (i mod cols) * (cw + gap), y0 + (i div cols) * (ch + gap), cw, ch);
    Inc(i);
  end;
  y0 := y0 + ((4 + cols - 1) div cols) * (ch + gap) + S(2);
  LblDrop.SetBounds(x0, y0, wide, LblDrop.Height);
  y0 := y0 + LblDrop.Height + S(22);
  LblRecent.SetBounds(x0, y0, LblRecent.Width, LblRecent.Height);
  LblRecentClear.SetBounds(x0 + wide - LblRecentClear.Width, y0 + (LblRecent.Height - LblRecentClear.Height) div 2,
    LblRecentClear.Width, LblRecentClear.Height);
  y0 := y0 + LblRecent.Height + S(8);
  Recent.SetBounds(x0, y0, wide, Max(0, Body.ClientHeight - y0 - S(12)));
end;

procedure TMainForm.CardClick(Sender: TObject);
begin
  OpenMode((Sender as TModeCard).Mode, '');
end;

{ kéo thả (cả thư mục, nhiều file): đang ở một chế độ dùng được hết các file → đưa vào chế độ đó; không thì chọn chế độ
  hợp với đa số file (danh sách camera → tLive, video / ảnh → tRec), đuôi lạ thì hỏi ffprobe (có hình → tRec) }
procedure TMainForm.FormDropFiles(Sender: TObject; const FileNames: array of string);
var
  L: TStringList;
  i: Integer;
begin
  L := TStringList.Create;
  try
    for i := 0 to High(FileNames) do
      L.Add(FileNames[i]);
    OpenDropped(L);
  finally
    L.Free;
  end;
end;

procedure TMainForm.OpenDropped(Files: TStrings);
var
  L, use: TStringList;
  i, best: Integer;
  m, pick: TMode;
  score: array[TMode] of Integer;
  sr: TSearchRec;
  d, skipped: string;
  all: Boolean;
  v: TModeView;
  minf: TMediaInfo;

  function GuessMode(const FN: string; out AMode: TMode): Boolean;
  begin
    Result := ModeOfFile(FN, AMode);
    if Result or not FFmpegReady then
      Exit;
    minf := Probe(FN);
    if minf.HasVideo then
    begin
      AMode := mdRec;
      Result := True;
    end;
  end;

begin
  // một thư mục bản ghi (menu Explorer "Xem lại bản ghi trong thư mục", kéo thả thư mục ghi / USB): mở trong tRec theo thanh thời gian
  if (Files.Count = 1) and DirectoryExists(Files[0]) and
    ((Length(CamFolders(Files[0])) > 0) or (Length(ListSegs(Files[0], 0)) > 0)) then
  begin
    OpenMode(mdRec, '');
    if ActiveView is TRecView then
      TRecView(ActiveView).OpenFolder(Files[0]);
    Exit;
  end;
  L := TStringList.Create;
  use := TStringList.Create;
  try
    // thư mục → các file trong đó (không đi sâu), theo tên
    for i := 0 to Files.Count - 1 do
      if DirectoryExists(Files[i]) then
      begin
        d := IncludeTrailingPathDelimiter(Files[i]);
        if FindFirst(d + '*', faAnyFile, sr) = 0 then
        try
          repeat
            if (sr.Attr and faDirectory) = 0 then
              L.Add(d + sr.Name);
          until FindNext(sr) <> 0;
        finally
          FindClose(sr);
        end;
      end
      else if FileExists(Files[i]) then
        L.Add(Files[i]);
    if L.Count = 0 then
      Exit;
    L.Sort;
    // 1. chế độ đang mở dùng được hết → không chuyển chế độ
    if ActiveView <> nil then
    begin
      all := True;
      for i := 0 to L.Count - 1 do
        if not ActiveView.Accepts(L[i]) then
          all := False;
      if all then
      begin
        ActiveView.OpenFiles(L);
        Exit;
      end;
    end;
    // 2. chế độ hợp với đa số file; project quyết định luôn
    for m := Low(TMode) to High(TMode) do
      score[m] := 0;
    for i := 0 to L.Count - 1 do
      if GuessMode(L[i], m) then
      begin
        if FileKindOf(L[i]) = fkCamList then
          Inc(score[m], 1000)
        else
          Inc(score[m]);
      end;
    best := 0;
    pick := mdRec;
    for m := Low(TMode) to High(TMode) do
      if score[m] > best then
      begin
        best := score[m];
        pick := m;
      end;
    if best = 0 then
    begin
      MessageDlg(AppName, Format(_('Chưa nhận ra loại file: %s'), [ExtractFileName(L[0])]), mtWarning, [mbOK], 0);
      Exit;
    end;
    OpenMode(pick, '');
    v := ActiveView;
    if v = nil then
      Exit;
    skipped := '';
    for i := 0 to L.Count - 1 do
      if v.Accepts(L[i]) or (GuessMode(L[i], m) and (m = pick)) then
        use.Add(L[i])
      else
        skipped := skipped + ExtractFileName(L[i]) + LineEnding;
    if use.Count > 0 then
      v.OpenFiles(use);
    if skipped <> '' then
      MessageDlg(AppName, Format(_('Đã mở bằng %s. Các file không hợp chế độ này được bỏ qua:'), [MODE_NAMES[pick]]) +
        LineEnding + skipped, mtInformation, [mbOK], 0);
  finally
    use.Free;
    L.Free;
  end;
end;

{ mở bằng "tCamKit <file>" (Explorer › Mở bằng) → vào đúng chế độ sau khi cửa sổ hiện }
procedure TMainForm.FormShowFirst(Sender: TObject);
var
  a: TStringArray;
  i: Integer;
  m: TMode;
begin
  OnShow := nil;
  GOpenRecAt := @OpenRecAt;   // hộp thoại Sự kiện › Xem lại bản ghi
  CleanTemp;
  // khoá app: đọc cấu hình (nằm trong danh sách camera); mức "khoá cả app" hỏi mật khẩu trước khi hiện gì –
  // khởi động cùng máy (--minimized) không hỏi: xuống khay / thu nhỏ, hỏi khi mở lại
  LoadCams;
  if not ((ArgCount >= 1) and (Arg(1) = '--minimized')) and not UnlockFull(True) then
    Exit;
  // vừa được Di chuyển… tới đây (--moved-from): xoá thư mục cũ, sửa lối tắt & dịch vụ Gateway (skill tkit-link mục 6c)
  MovedCheck;
  // menu chuột phải Explorer đã bật: exe dời chỗ / đổi ngôn ngữ → ghi lại (skill tkit-link mục 7c)
  XMenuRefresh;
  // tự kiểm tra bản mới khi mở app – tối đa 1 lần / ngày, im lặng nếu lỗi mạng
  // TCC_DATA (kiểm thử / ảnh chụp / CI) tắt tự kiểm tra – không bật hộp "Có bản mới" giữa lúc chụp (CLAUDE.md)
  if UpdateCheckDue and (GetEnvironmentVariable('TCC_DATA') = '') and (GetEnvironmentVariable('TCC_OPEN') = '') and
    (GetEnvironmentVariable('TCC_DLG') = '') then
    StartCheck(True);
  // kiểm thử / ảnh chụp: TCC_OPEN=tlive|tscan|trec|ttool mở sẵn chế độ đó
  if ModeOfKey(GetEnvironmentVariable('TCC_OPEN'), m) then
    OpenMode(m, '')
  else if (ArgCount = 0) and (GetEnvironmentVariable('TCC_DLG') = '') then
    ApplyStartup;
  if (ActiveView = nil) or (GetEnvironmentVariable('TCC_STARTUP') <> '') then
    RefreshQuick;
  // kiểm thử / ảnh chụp: TCC_DLG=cam mở hộp thoại Sửa camera đầu tiên (hoặc Thêm camera nếu chưa có), TCC_DLG=overview mở Tổng quan
  if GetEnvironmentVariable('TCC_DLG') = 'cam' then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).TestEditFirst;
  end;
  // TCC_DLG=settings:N mở Cài đặt ở trang N (0 Chung · 1 Công cụ · 2 Ứng dụng liên kết · 3 Trợ lý AI · 4 Bản quyền)
  if StartsStr('settings:', GetEnvironmentVariable('TCC_DLG')) then   {noi18n}
    ShowSettings(Self, StrToIntDef(Copy(GetEnvironmentVariable('TCC_DLG'), 10, 2), 0), @CheckClick, @RelaunchApp);
  if GetEnvironmentVariable('TCC_DLG') = 'about' then
    AboutClick(nil);
  if GetEnvironmentVariable('TCC_DLG') = 'map' then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).TestMap;
  end;
  if GetEnvironmentVariable('TCC_DLG') = 'health' then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).TestHealth;
  end;
  if GetEnvironmentVariable('TCC_DLG') = 'audit' then   // kiểm tra hệ thống chạy ngay (ảnh chụp / thử)
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).TestAudit;
  end;
  if GetEnvironmentVariable('TCC_DLG') = 'events' then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).TestEvents;
  end;
  if GetEnvironmentVariable('TCC_DLG') = 'overview' then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
      TLiveView(ActiveView).OverviewClick(nil);
  end;
  SetLength(a, ArgCount);
  for i := 1 to ArgCount do
    a[i - 1] := Arg(i);
  // khởi động cùng máy: mở tLive, ghi tiếp kênh đang ghi lần trước, xuống khay nếu có ghi
  if (ArgCount >= 1) and (Arg(1) = '--minimized') then
  begin
    OpenMode(mdLive, '');
    if ActiveView is TLiveView then
    begin
      TLiveView(ActiveView).ResumeRecordings;
      if (TLiveView(ActiveView).RecordingCount > 0) and CfgTray then
        Application.QueueAsyncCall(@ToTrayAsync, 0)   // sau khi LCL hiện xong cửa sổ (Hide trong OnShow bị gtk2 bỏ qua)
      else
        WindowState := wsMinimized;
    end;
    a := nil;
  end;
  HandleArgs(a);
  // một cửa sổ: lần mở sau gửi tham số qua hộp thư (tcc_single) – hỏi mỗi 0,4 giây
  FInbox := TTimer.Create(Self);
  FInbox.Interval := 400;
  FInbox.OnTimer := @InboxTick;
end;

{ tham số lúc mở app hoặc do lần mở sau chuyển sang: "--mode tlive|tscan|trec|ttool" (tKit Link, cap "mode"),
  "--page live|scan|rec|tool|health|overview|events" (cap "page" – extension tKit tinsoftware / tkit.open),
  "--camera <IP | tên máy>" (cap "camera" – extension tcc.open: chọn thiết bị trong danh sách; chưa có thì mở hộp Thêm camera
  điền sẵn địa chỉ, KHÔNG tự lưu tài khoản / mật khẩu), tệp / thư mục (Explorer, kéo thả lên lối tắt) – mở đúng chế độ như kéo thả vào cửa sổ }
procedure TMainForm.HandleArgs(const Args: TStringArray);
var
  L: TStringList;
  i, k: Integer;
  m: TMode;
  cam: TCamera;
  pg, h: string;
  A: TStringArray;
begin
  // menu Explorer trên nền gốc ổ đĩa: "%V" = "E:\" → Windows tách thành E:" (dấu \ thoát dấu nháy) – sửa lại thành E:\
  A := Copy(Args);
  for i := 0 to High(A) do
  begin
    if (Length(A[i]) > 1) and (A[i][Length(A[i])] = '"') then
      A[i] := Copy(A[i], 1, Length(A[i]) - 1);
    if (Length(A[i]) = 2) and (A[i][2] = ':') then
      A[i] := A[i] + PathDelim;
  end;
  for i := 0 to High(A) - 1 do
    if (A[i] = '--mode') and ModeOfKey(A[i + 1], m) then
      OpenMode(m, '');
  for i := 0 to High(A) - 1 do
    if A[i] = '--camera' then
    begin
      h := HostOfValue(A[i + 1]);
      if h = '' then
        Continue;
      OpenMode(mdLive, '');
      if (ActiveView is TLiveView) and not TLiveView(ActiveView).FocusHost(h) then
      begin
        cam := Default(TCamera);
        cam.Host := h;
        cam.Name := h;
        cam.Ch := 1;
        cam.Brand := 'onvif';   {noi18n}
        AddCamera(cam);
      end;
    end;
  for i := 0 to High(A) - 1 do
    if A[i] = '--page' then
    begin
      pg := LowerCase(A[i + 1]);
      if ModeOfKey('t' + pg, m) then
        OpenMode(m, '')
      else if (pg = 'health') or (pg = 'overview') or (pg = 'events') then   {noi18n}
      begin
        OpenMode(mdLive, '');
        if ActiveView is TLiveView then
          case pg of
            'health':   // khoá mức "chỉ xem": Sức khoẻ cần mật khẩu như chuột phải thiết bị › Sức khoẻ (DA_HEALTH)
              if RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
                TLiveView(ActiveView).TestHealth;
            'overview': TLiveView(ActiveView).OverviewClick(nil);
            'events': TLiveView(ActiveView).TestEvents;
          end;
      end;
    end;
  // tKit Link (cap "add-camera" – VD tNetKit: thiết bị là camera › Thêm vào tCamKit): mở hộp thoại Thêm camera điền sẵn IP / hãng
  for i := 0 to High(A) - 1 do
    if A[i] = '--add-camera' then
    begin
      cam := Default(TCamera);
      cam.Host := Trim(A[i + 1]);
      cam.Name := cam.Host;
      cam.Ch := 1;
      cam.Brand := 'onvif';   {noi18n}
      for k := 0 to High(A) - 1 do
        if (A[k] = '--brand') and (BrandIndex(LowerCase(A[k + 1])) >= 0) then
          cam.Brand := LowerCase(A[k + 1]);
      if cam.Host <> '' then
        AddCamera(cam);
    end;
  L := TStringList.Create;
  try
    for i := 0 to High(A) do
      if (i > 0) and ((A[i - 1] = '--moved-from') or (A[i - 1] = '--mode') or (A[i - 1] = '--add-camera') or (A[i - 1] = '--brand') or
        (A[i - 1] = '--page') or (A[i - 1] = '--camera')) then   // giá trị của tham số – không phải tệp cần mở
        Continue
      else if (A[i] <> '') and (FileExists(A[i]) or DirectoryExists(A[i])) then
        L.Add(A[i]);
    if L.Count > 0 then
      OpenDropped(L);
  finally
    L.Free;
  end;
end;

procedure TMainForm.InboxTick(Sender: TObject);
var
  a: TStringArray;
begin
  // tự khoá sau N phút không thao tác (Pro) – ghi hình vẫn chạy
  if LockEnabled and LockUnlocked and ProActive and (LockIdleMin > 0) and
    (GetTickCount64 - FLastInput >= QWord(LockIdleMin) * 60000) then
    DoLock;
  // nhận ngay (lần mở sau không phải chờ 4 giây rồi báo nhầm "đang chạy") rồi xếp hàng
  if SingleTake(a) then
  begin
    SetLength(FInboxWait, Length(FInboxWait) + 1);
    FInboxWait[High(FInboxWait)] := a;
  end;
  if FInboxWait = nil then
    Exit;
  // đồng hồ vẫn chạy trong vòng lặp của hộp thoại modal (Cài đặt, Sửa camera, hỏi mật khẩu…) → không mở hộp thoại Thêm camera /
  // Sức khoẻ chồng lên hộp đang mở; giữ lại, mở khi hộp thoại đã đóng
  if Application.ModalLevel > 0 then
  begin
    Application.BringToFront;
    Exit;
  end;
  a := FInboxWait[0];
  Delete(FInboxWait, 0, 1);
  // khoá cả app: hỏi mật khẩu trước khi hiện cửa sổ (sai / huỷ: bỏ lệnh này)
  if not UnlockFull(False) then
    Exit;
  // đưa cửa sổ lên trước (đang thu nhỏ thì mở lại)
  if WindowState = wsMinimized then
    WindowState := wsNormal;
  Show;
  BringToFront;
  Application.BringToFront;
  FInbox.Enabled := False;   // --page health / events mở hộp thoại – không nhận tham số mới khi hộp thoại đang mở
  try
    HandleArgs(a);
  finally
    FInbox.Enabled := True;
  end;
end;

procedure TMainForm.OpenMode(AMode: TMode; const FileName: string);
var
  v: TModeView;
begin
  // khoá mức "chỉ xem": chế độ khác tLive cần mật khẩu
  if (AMode <> mdLive) and not RequireAdmin(Format(_('Mở %s.'), [MODE_NAMES[AMode]])) then
    Exit;
  // chuyển chế độ không mất việc đang làm (mỗi chế độ giữ nguyên tới khi đóng app) → không hỏi lưu
  if (ActiveView <> nil) and (ActiveView.Mode <> AMode) then
  begin
    StopPlay;
    ActiveView.Visible := False;
    ActiveView := nil;
  end;
  v := Views[AMode];
  if v = nil then
  begin
    v := ViewClassOf(AMode).Create(Self, AMode);
    v.Parent := Self;
    v.Align := alClient;
    v.OnHome := @GoHome;
    if v is TScanView then
      TScanView(v).OnAddCamera := @AddCamera;
    if v is TToolView then
      TToolView(v).OnAddCamera := @AddCamera;
    Views[AMode] := v;
  end;
  Body.Visible := False;
  if Quick <> nil then
    Quick.Active := False;
  v.Visible := True;
  v.BringToFront;
  ActiveView := v;
  Caption := AppName + ' – ' + MODE_NAMES[AMode] + ' · ' + ModeTitle(AMode);
  Switch.SetActive(AMode);
  Switch.Visible := True;
  LayoutHeader;
  if FileName <> '' then
    v.OpenFile(FileName);
end;

{ tScan / tTool › Thêm vào lưới xem → sang tLive, hộp thoại camera điền sẵn }
{ ---- khoá app (0.9) ---- }

procedure TMainForm.UserInput(Sender: TObject; Msg: Cardinal);
begin
  FLastInput := GetTickCount64;
end;

{ khoá cả app (mức full): hỏi mật khẩu ngay; AllowQuit = có nút Thoát app. True khi được dùng tiếp }
function TMainForm.UnlockFull(AllowQuit: Boolean): Boolean;
begin
  Result := True;
  if not LockEnabled or LockUnlocked or (LockLevel <> llFull) then
    Exit;
  case AskUnlock(Self, _('tCamKit đang khoá. Nhập mật khẩu để mở – ghi hình vẫn chạy trong lúc khoá.'), AllowQuit) of
    urOk: Result := True;
    urQuit:
      begin
        Result := False;
        FQuitting := True;
        Close;
      end;
  else
    Result := False;
  end;
  LockChanged;
end;

procedure TMainForm.LockChanged;
begin
  BtnLock.Visible := LockEnabled;
  LayoutHeader;
  if Views[mdLive] is TLiveView then
    TLiveView(Views[mdLive]).LockChanged;
  if Body.Visible then
    RefreshQuick;
end;

{ khoá ngay / tự khoá: mức full → hỏi mật khẩu luôn (cửa sổ đang hiện); mức live → về xem trực tiếp, việc khác hỏi mật khẩu }
procedure TMainForm.DoLock;
begin
  if not LockEnabled then
    Exit;
  LockSetUnlocked(False);
  if (ActiveView <> nil) and (ActiveView.Mode <> mdLive) then
  begin
    StopPlay;
    OpenMode(mdLive, '');
  end;
  LockChanged;
  if Visible and (WindowState <> wsMinimized) and (LockLevel = llFull) then
    UnlockFull(True);
end;

procedure TMainForm.RefreshQuick;
begin
  if Quick = nil then
    Exit;
  Quick.Reload;
  Quick.Visible := Quick.Count > 0;
  LblQuick.Visible := Quick.Visible;
  Quick.Active := Quick.Visible and Body.Visible and (ActiveView = nil);
  BodyResize(nil);
end;

procedure TMainForm.QuickPickChan(const CamId: string; Ch: Integer);
begin
  OpenMode(mdLive, '');
  if ActiveView is TLiveView then
    TLiveView(ActiveView).FocusChannelId(CamId, Ch);
end;

procedure TMainForm.QuickPickView(const ViewName: string);
begin
  OpenMode(mdLive, '');
  if ActiveView is TLiveView then
    TLiveView(ActiveView).ApplyViewByName(ViewName);
end;

{ Cài đặt › Chung › Khi mở app (TCC_STARTUP để thử) }
procedure TMainForm.ApplyStartup;
var
  st: string;
begin
  st := GetEnvironmentVariable('TCC_STARTUP');
  if st = '' then
    st := CfgStartup;
  if (st = '') or (st = 'home') then   {noi18n}
    Exit;
  OpenMode(mdLive, '');
  if not (ActiveView is TLiveView) then
    Exit;
  if StartsStr('view:', st) then   {noi18n}
    TLiveView(ActiveView).ApplyViewByName(Copy(st, 6, MaxInt))
  else if StartsStr('kiosk:', st) then   {noi18n}
  begin
    if Length(st) > 6 then
      TLiveView(ActiveView).ApplyViewByName(Copy(st, 7, MaxInt));
    EnterKiosk;
  end;
end;

{ trưng bày: toàn màn hình, chỉ lưới camera (không thanh đầu / nút / cây / trạng thái), menu chuột phải tắt }
procedure TMainForm.EnterKiosk;
begin
  if FKiosk or not (ActiveView is TLiveView) then
    Exit;
  FKiosk := True;
  FKioskState := WindowState;
  Header.Visible := False;
  StatusBar.Visible := False;
  TLiveView(ActiveView).SetKiosk(True);
  WindowState := wsFullScreen;
  LogActivity('kiosk-on', '');   {noi18n}
end;

procedure TMainForm.ExitKiosk;
begin
  if not FKiosk then
    Exit;
  // Pro: thoát kiosk cần mật khẩu (kể cả đang mở khoá – người đứng quầy không tự thoát được)
  if LockEnabled and ProActive and LockKiosk and
    (AskUnlock(Self, _('Thoát chế độ trưng bày.') + LineEnding + _('Nhập mật khẩu khoá app để tiếp tục.'), False) <> urOk) then
    Exit;
  FKiosk := False;
  WindowState := FKioskState;
  if WindowState = wsFullScreen then
    WindowState := wsNormal;
  Header.Visible := True;
  StatusBar.Visible := True;
  if Views[mdLive] is TLiveView then
    TLiveView(Views[mdLive]).SetKiosk(False);
  LayoutHeader;
  LogActivity('kiosk-off', '');   {noi18n}
end;

procedure TMainForm.LockNowClick(Sender: TObject);
begin
  DoLock;
end;

procedure TMainForm.ToTray;
var
  m: TPopupMenu;
  mi: TMenuItem;
begin
  // khoá khi mở lại từ khay (Pro)
  if LockEnabled and ProActive and LockOnTray then
  begin
    LockSetUnlocked(False);
    LockChanged;
  end;
  if FTray = nil then
  begin
    FTray := TTrayIcon.Create(Self);
    FTray.Icon.Assign(Application.Icon);
    FTray.Hint := AppName;
    m := TPopupMenu.Create(Self);
    mi := TMenuItem.Create(m);
    mi.Caption := _('Mở tCamKit');
    mi.OnClick := @TrayShow;
    m.Items.Add(mi);
    mi := TMenuItem.Create(m);
    mi.Caption := _('Thoát hẳn (dừng ghi)');
    mi.OnClick := @TrayQuit;
    m.Items.Add(mi);
    FTray.PopUpMenu := m;
    FTray.OnClick := @TrayShow;
    FTray.OnDblClick := @TrayShow;
  end;
  FTray.Visible := True;
  {$IFDEF WINDOWS}
  Hide;
  {$ELSE}
  // Linux: GNOME gốc có thể không có khay hệ thống – thu nhỏ (vẫn mở lại được từ thanh tác vụ / Activities) thay vì ẩn hẳn
  WindowState := wsMinimized;
  {$ENDIF}
  if Views[mdLive] is TLiveView then
    FTray.BalloonHint := Format(_('tCamKit vẫn đang ghi %d kênh. Bấm biểu tượng này để mở lại.'), [TLiveView(Views[mdLive]).RecordingCount]);
  FTray.BalloonTitle := AppName;
  try
    FTray.ShowBalloonHint;
  except
  end;
end;

procedure TMainForm.TrayShow(Sender: TObject);
begin
  if not UnlockFull(False) then
    Exit;   // sai / huỷ: vẫn ở khay
  Show;
  WindowState := wsNormal;
  BringToFront;
  if FTray <> nil then
    FTray.Visible := False;
end;

procedure TMainForm.TrayQuit(Sender: TObject);
begin
  if not RequireAdmin(_('Thoát tCamKit (dừng ghi hình).')) then
    Exit;
  FQuitting := True;
  if FTray <> nil then
    FTray.Visible := False;
  // hiện lại trước khi đóng: nếu người dùng từ chối (đang có việc chạy) cửa sổ không bị ẩn mất mà không còn biểu tượng khay
  TrayShow(nil);
  Close;
  if not Application.Terminated then
    FQuitting := False;
end;

procedure TMainForm.ToTrayAsync(Data: PtrInt);
begin
  ToTray;
end;

procedure TMainForm.OpenRecAt(const Folder: string; T: TDateTime);
begin
  OpenMode(mdRec, '');
  if ActiveView is TRecView then
    TRecView(ActiveView).GotoTime(Folder, T);
end;

procedure TMainForm.AddCamera(const C: TCamera);
begin
  OpenMode(mdLive, '');
  if ActiveView is TLiveView then
    TLiveView(ActiveView).AddPrepared(C);
end;

procedure TMainForm.GoHome(Sender: TObject);
begin
  if ActiveView = nil then
    Exit;
  StopPlay;
  ActiveView.Visible := False;
  ActiveView := nil;
  Body.Visible := True;
  Caption := AppName + ' – ' + _(AppTagline);
  Switch.Visible := False;
  RefreshRecent;
  RefreshQuick;
end;

{ phím tắt của chế độ – trừ khi đang gõ chữ trong ô nhập (chỉ Esc và Ctrl+… đi tiếp) }
procedure TMainForm.FormKey(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  typing: Boolean;
begin
  // trưng bày (kiosk): chỉ Esc (thoát – có thể cần mật khẩu); mọi phím tắt khác bị bỏ qua
  if FKiosk then
  begin
    if Key = VK_ESCAPE then
      ExitKiosk;
    Key := 0;
    Exit;
  end;
  if (Key = VK_F1) and (Shift = []) then
  begin
    Key := 0;
    HelpClick(nil);
    Exit;
  end;
  if (Key = VK_OEM_COMMA) and (Shift = [ssCtrl]) then
  begin
    Key := 0;
    SettingsClick(nil);
    Exit;
  end;
  // Ctrl+1…4: chuyển thẳng sang tLive / tScan / tRec / tTool
  if (Key >= VK_1) and (Key <= VK_4) and (Shift = [ssCtrl]) then
  begin
    OpenMode(TMode(Key - VK_1), '');
    Key := 0;
    Exit;
  end;
  if ActiveView = nil then
    Exit;
  typing := (ActiveControl is TCustomEdit) or (ActiveControl is TCustomComboBox);
  // cây thiết bị / danh sách tệp đang có tiêu điểm: phím di chuyển + gõ tìm thuộc về nó (trước: ↑↓ dời ô đang chọn, "3" đổi lưới).
  // Enter / Delete / F3 / F5 vẫn tới chế độ (tRec: Enter = phát, Delete = xoá)
  if ((ActiveControl is TCustomTreeView) or (ActiveControl is TCustomListView)) and not (ssCtrl in Shift) and
    (Key in [VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT, VK_PRIOR, VK_NEXT, VK_HOME, VK_END, VK_0..VK_9, VK_A..VK_Z, VK_ADD, VK_SUBTRACT]) then
    Exit;
  if typing and (Key <> VK_ESCAPE) and not (ssCtrl in Shift) then
    Exit;
  if ActiveView.HandleKey(Key, Shift) then
    Key := 0;
end;

{ ───────── tự cập nhật ───────── }

procedure TMainForm.LayoutHeader;
begin
  // nút phiên bản đủ chữ; thiếu chỗ (khối nút bên phải lấn vào logo) → chỉ còn biểu tượng + số phiên bản
  FVerCompact := False;
  LayoutHeaderOnce;
  if (Header.LogoWidth > 0) and (Header.ClientWidth - HdrBar.Width < Header.LogoWidth + S(12)) then
  begin
    FVerCompact := True;
    LayoutHeaderOnce;
  end;
end;

procedure TMainForm.LayoutHeaderOnce;
var
  x, k: Integer;
  b: TTccButton;
  bs: array[0..5] of TTccButton;
begin
  x := S(12);
  BtnVer.Upper := False;
  if FVerCompact then
    BtnVer.Caption := FVerShort
  else
    BtnVer.Caption := FVerFull;
  BtnVer.FitWidth;
  BtnVer.SetBounds(x, (Header.Height - BtnVer.Height) div 2, BtnVer.Width, BtnVer.Height);
  x := x + BtnVer.Width + S(8);
  bs[0] := BtnLang;
  bs[1] := BtnZoom;
  bs[2] := BtnHelp;
  bs[3] := BtnAbout;
  bs[4] := BtnLock;       // Khoá ngay (chỉ khi đã đặt khoá app)
  bs[5] := BtnSettings;   // Cài đặt ngoài cùng bên phải
  for k := 0 to 5 do
  begin
    b := bs[k];
    if not b.Visible then
      Continue;
    b.SetBounds(x, (Header.Height - b.Height) div 2, b.Width, b.Height);
    x := x + b.Width + S(4);
  end;
  HdrBar.Width := x + S(8);
  // thanh chuyển chế độ: giữa phần logo (tên + khẩu hiệu) và nhóm nút bên phải; chật thì chỉ ghi tên ngắn
  if (Switch <> nil) and Switch.Visible then
  begin
    Header.Canvas.Font.Name := UIFontBody;
    Header.Canvas.Font.Size := FS(8);
    x := S(66) + Max(S(130), Header.Canvas.TextWidth(Header.SubTitle)) + S(24);
    k := Header.ClientWidth - HdrBar.Width - S(16) - x;
    // chật (1280×620 ở 175 %): bỏ chỗ dành cho khẩu hiệu dưới logo trước khi bóp thanh chuyển chế độ – trước đây k ≤ 0 → thanh biến mất
    if Switch.NeededWidth(True) > k then
    begin
      x := S(66) + S(130);
      k := Header.ClientWidth - HdrBar.Width - S(16) - x;
    end;
    Switch.Compact := Switch.NeededWidth(False) > k;
    Switch.SetBounds(x + Max(0, (k - Switch.NeededWidth(Switch.Compact)) div 2), (Header.Height - S(44)) div 2,
      Min(k, Switch.NeededWidth(Switch.Compact)), S(44));
  end;
end;

{ thư mục cài vừa đổi chỗ: dịch vụ tCam Gateway (systemd, Linux) đang trỏ exe cũ → sửa đường dẫn trong tệp dịch vụ }
procedure TccAfterMove(const OldDir, NewDir: string);
var
  fn: string;
  sl: TStringList;
begin
  {$IFDEF UNIX}
  fn := IncludeTrailingPathDelimiter(GetEnvironmentVariable('HOME')) + '.config/systemd/user/tcamkit-gateway.service';   {noi18n}
  if not FileExists(fn) then
    Exit;
  sl := TStringList.Create;
  try
    sl.LoadFromFile(fn);
    sl.Text := StringReplace(sl.Text, IncludeTrailingPathDelimiter(OldDir), IncludeTrailingPathDelimiter(NewDir), [rfReplaceAll]);
    sl.SaveToFile(fn);
  finally
    sl.Free;
  end;
  {$ENDIF}
end;

{ sau Di chuyển… chính tCamKit: dịch vụ Gateway (Linux) + extension trình duyệt (ghi lại đường dẫn bản dòng lệnh mới) }
procedure TccAfterMoveAll(const OldDir, NewDir: string);
begin
  TccAfterMove(OldDir, NewDir);
  KitBrowserRefresh('tcc', TccCliExe);   {noi18n}
end;

procedure TMainForm.MovedCheck;
var
  old: string;
begin
  KitOnMoved := @TccAfterMoveAll;
  Screen.Cursor := crHourGlass;
  try
    old := KitHandleMoved('tcc');
  finally
    Screen.Cursor := crDefault;
  end;
  if old <> '' then
    MessageDlg(AppName, Format(_('Đã chuyển %s từ %s tới %s.'), [AppName, old,
      ExcludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))))]) + LineEnding + LineEnding +
      _('Đã sửa lối tắt Desktop / Start menu. Dịch vụ tCam Gateway (nếu đã cài) trỏ sang chỗ mới – trên Linux chạy: systemctl --user daemon-reload && systemctl --user restart tcamkit-gateway'),
      mtInformation, [mbOK], 0);
end;

{ nút phiên bản (Chuẩn tKit 12/2026 – tGKIT mục 5): chữ = phiên bản đang dùng, màu = tình trạng cập nhật }
procedure TMainForm.RefreshVerBtn;
var
  lv: string;
  st: TUpdState;
begin
  if BtnVer = nil then
    Exit;
  lv := UpdLatestKnown;
  st := UpdState;
  FVerShort := AppVersion;
  if UpdReady then
  begin
    BtnVer.Kind := bkWarn;
    BtnVer.Icon := 'rotate-cw';
    FVerFull := _('Khởi động lại để cập nhật');
    BtnVer.Hint := Format(_('Đã tải bản %s – bấm để cài và mở lại app (đang dùng %s).'), [UpdInfo.Version, AppVersion]);
  end
  else if UpdThread is TUpdDownloadThread then
  begin
    BtnVer.Kind := bkWarn;
    BtnVer.Icon := 'cloud-download';
    FVerFull := Format(_('Đang tải %s…'), [UpdInfo.Version]);
    BtnVer.Hint := Format(_('Đang tải bản %s ở nền (đang dùng %s).'), [UpdInfo.Version, AppVersion]);
  end
  else
    case st of
      usLatest:
        begin
          BtnVer.Kind := bkOk;
          BtnVer.Icon := 'check';
          FVerFull := AppVersion;
          BtnVer.Hint := Format(_('Đang dùng bản mới nhất (%s) · kiểm tra lúc %s – bấm để xem Giới thiệu.'), [AppVersion, UpdLastCheckText]);
        end;
      usNew:
        begin
          BtnVer.Kind := bkWarn;
          BtnVer.Icon := 'cloud-download';
          FVerFull := Format(_('Có bản %s'), [lv]);
          FVerShort := lv;
          BtnVer.Hint := Format(_('Có bản mới %s (đang dùng %s) – bấm để xem có gì mới và cập nhật.'), [lv, AppVersion]);
        end;
      usOld:
        begin
          BtnVer.Kind := bkErr;
          BtnVer.Icon := 'triangle-alert';
          FVerFull := Format(_('%s · đã cũ'), [AppVersion]);
          BtnVer.Hint := UpdOldReason + ' ' + _('Bấm để cập nhật.');
        end;
    else
      begin
        BtnVer.Kind := bkGhost;
        BtnVer.Icon := 'refresh-cw';
        FVerFull := AppVersion;
        BtnVer.Hint := Format(_('Phiên bản %s · chưa kiểm tra bản mới – bấm để kiểm tra ngay.'), [AppVersion]);
      end;
    end;
  LayoutHeader;
  BtnVer.Invalidate;
end;

function TMainForm.HdrBtn(const Cap, AIcon, AHint: string; Ev: TNotifyEvent): TTccButton;
begin
  Result := TTccButton.Create(Self);
  Result.Parent := HdrBar;
  Result.Kind := bkGhost;
  Result.Icon := AIcon;
  Result.Caption := Cap;
  Result.IconOnly := Cap = '';
  Result.Hint := AHint;
  Result.ShowHint := True;
  Result.OnClick := Ev;
  Result.FitWidth;
end;

procedure TMainForm.LangClick(Sender: TObject);
var
  p: TPoint;
  i: Integer;
begin
  for i := 0 to LangMenu.Items.Count - 1 do
    LangMenu.Items[i].Checked := False;
  case CfgLang of
    'vi': LangMenu.Items[0].Checked := True;
    'en': LangMenu.Items[1].Checked := True;
  else
    LangMenu.Items[2].Checked := True;
  end;
  p := BtnLang.ClientToScreen(Point(0, BtnLang.Height));
  LangMenu.PopUp(p.X, p.Y);
end;

procedure TMainForm.LangPick(Sender: TObject);
var
  v: string;
begin
  case (Sender as TMenuItem).Tag of
    0: v := 'vi';
    1: v := 'en';
  else
    v := 'auto';
  end;
  if v = CfgLang then
    Exit;
  SetCfgLang(v);
  AskRelaunch;
end;

procedure TMainForm.ZoomClick(Sender: TObject);
var
  p: TPoint;
begin
  p := BtnZoom.ClientToScreen(Point(0, BtnZoom.Height));
  ZoomMenu.PopUp(p.X, p.Y);
end;

procedure TMainForm.ZoomPick(Sender: TObject);
var
  z, i: Integer;
begin
  z := (Sender as TMenuItem).Tag;
  for i := 0 to ZoomMenu.Items.Count - 1 do
    ZoomMenu.Items[i].Checked := ZoomMenu.Items[i].Tag = z;
  if z = CfgZoom then
    Exit;
  SetCfgZoom(z);
  AskRelaunch;
end;

procedure TMainForm.AskRelaunch;
begin
  if MessageDlg(AppName, _('Mở lại tCamKit ngay để áp dụng?'), mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    RelaunchApp(Self);
end;

procedure TMainForm.RelaunchApp(Sender: TObject);
begin
  if (ActiveView <> nil) and not ActiveView.CanLeave then
    Exit;
  StopPlay;
  RelaunchSelf;
  Application.Terminate;
end;

procedure TMainForm.HelpClick(Sender: TObject);
begin
  ShowGuide(gkUser);
end;

procedure TMainForm.AboutClick(Sender: TObject);
begin
  ShowAbout(Self, @CheckClick, @HelpClick);
end;

procedure TMainForm.SettingsClick(Sender: TObject);
begin
  if not RequireAdmin(_('Mở Cài đặt.')) then
    Exit;
  ShowSettings(Self, SP_GENERAL, @CheckClick, @RelaunchApp);
  LockChanged;
  Promo.Visible := not CfgPromoHidden;
  LayoutStatus(nil);
end;

{ lỗi chưa bắt: ghi DataDir/crash.log (lớp lỗi, nội dung, vị trí – có số dòng) rồi báo người dùng; không thoát app }
procedure TMainForm.AppException(Sender: TObject; E: Exception);
var
  sl: TStringList;
  fn, txt: string;
  i: Integer;
  fr: PCodePointer;
begin
  txt := FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ' ' + AppName + ' ' + AppVersion + LineEnding +
    E.ClassName + ': ' + E.Message + LineEnding + BackTraceStrFunc(ExceptAddr) + LineEnding;
  fr := ExceptFrames;
  for i := 0 to ExceptFrameCount - 1 do
    txt := txt + BackTraceStrFunc(fr[i]) + LineEnding;
  fn := IncludeTrailingPathDelimiter(DataDir) + 'crash.log';
  sl := TStringList.Create;
  try
    try
      ForceDirectories(DataDir);
      if FileExists(fn) then
        sl.LoadFromFile(fn);
      sl.Add(txt);
      while sl.Count > 400 do
        sl.Delete(0);
      sl.SaveToFile(fn);
    except
    end;
  finally
    sl.Free;
  end;
  MessageDlg(AppName, _('Có lỗi xảy ra: ') + E.Message + LineEnding + LineEnding +
    _('Chi tiết đã ghi vào: ') + fn + LineEnding + _('Gửi file này cho tinsoftware để sửa nhanh.'), mtError, [mbOK], 0);
end;

procedure TMainForm.PromoHide(Sender: TObject);
begin
  SetCfgPromoHidden(True);
  Promo.Visible := False;
  LayoutStatus(nil);
end;

procedure TMainForm.LayoutStatus(Sender: TObject);
var
  pw: Integer;
begin
  if (StatusBar = nil) or (LblStatus = nil) or (Promo = nil) then
    Exit;
  pw := 0;
  if Promo.Visible then
  begin
    pw := Promo.PreferredWidth(StatusBar.ClientWidth div 2);
    Promo.SetBounds(StatusBar.ClientWidth - pw, 0, pw, StatusBar.ClientHeight);
  end;
  LblStatus.SetBounds(S(12), (StatusBar.ClientHeight - LblStatus.Height) div 2, StatusBar.ClientWidth - pw - S(24),
    LblStatus.Height);
end;

procedure TMainForm.StartCheck(Silent: Boolean);
begin
  if UpdThread <> nil then
    Exit;
  UpdSilent := Silent;
  UpdThread := TUpdCheckThread.Create(False);
  UpdTimer.Enabled := True;
  if not Silent then
    Screen.Cursor := crAppStart;
end;

procedure TMainForm.CheckClick(Sender: TObject);
begin
  StartCheck(False);
end;

procedure TMainForm.UpdClick(Sender: TObject);
begin
  if UpdReady then
  begin
    ApplyDownloaded;
    Exit;
  end;
  if UpdThread <> nil then
  begin
    LblStatus.Caption := Format(_('Đang tải bản mới %s ở nền…'), [UpdInfo.Version]);
    Exit;
  end;
  case UpdState of
    usLatest:
      AboutClick(Sender);
    usNew, usOld:
      if UpdInfo.Ok and UpdInfo.Newer then
        OfferUpdate
      else
        StartCheck(False);
  else
    StartCheck(False);
  end;
end;

procedure TMainForm.UpdTick(Sender: TObject);
var
  ok: Boolean;
begin
  if UpdThread = nil then
  begin
    UpdTimer.Enabled := False;
    Exit;
  end;
  if UpdThread is TUpdCheckThread then
  begin
    if not TUpdCheckThread(UpdThread).Done then
      Exit;
    UpdThread.WaitFor;
    UpdInfo := TUpdCheckThread(UpdThread).Info;
    FreeAndNil(UpdThread);
    UpdTimer.Enabled := False;
    Screen.Cursor := crDefault;
    if UpdInfo.Ok then
    begin
      MarkUpdateChecked;
      RememberLatest(UpdInfo);
    end;
    RefreshVerBtn;
    if not UpdInfo.Ok then
    begin
      if not UpdSilent then
        MessageDlg(AppName, _('Không kiểm tra được bản mới: ') + UpdInfo.Err, mtWarning, [mbOK], 0);
      Exit;
    end;
    if not UpdInfo.Newer then
    begin
      if not UpdSilent then
        MessageDlg(AppName, Format(_('Bạn đang dùng bản mới nhất (%s).'), [AppVersion]), mtInformation, [mbOK], 0);
      Exit;
    end;
    // tự kiểm tra: bản người dùng đã chọn "Bỏ qua" thì chỉ hiện nút, không bật hộp thoại
    if UpdSilent and (UpdInfo.Version = UpdateSkipped) then
      Exit;
    OfferUpdate;
  end
  else if UpdThread is TUpdDownloadThread then
  begin
    if not TUpdDownloadThread(UpdThread).Done then
      Exit;
    UpdThread.WaitFor;
    ok := TUpdDownloadThread(UpdThread).Ok;
    UpdZip := TUpdDownloadThread(UpdThread).Zip;
    if not ok then
      MessageDlg(AppName, _('Không tải được bản cập nhật: ') + TUpdDownloadThread(UpdThread).Err, mtError, [mbOK], 0);
    FreeAndNil(UpdThread);
    UpdTimer.Enabled := False;
    Screen.Cursor := crDefault;
    Caption := AppName + ' – ' + _(AppTagline);
    RefreshVerBtn;
    if ok then
      ApplyDownloaded;
  end;
end;

procedure TMainForm.OfferUpdate;
var
  c: TUpdChoice;
  can: Boolean;
  th: TUpdDownloadThread;
begin
  if (UpdThread <> nil) or not UpdInfo.Newer then
    Exit;
  can := CanSelfUpdate and (UpdInfo.AssetUrl <> '');
  c := UpdateDialog(UpdInfo, can);
  case c of
    ucSkip:
      begin
        SkipUpdateVersion(UpdInfo.Version);
        Exit;
      end;
    ucLater:
      Exit;
  end;
  if not can then
  begin
    if UpdInfo.PageUrl <> '' then
      OpenInShell(UpdInfo.PageUrl)
    else
      OpenInShell(ReleasesUrl);
    Exit;
  end;
  th := TUpdDownloadThread.Create(True);
  th.Info := UpdInfo;
  UpdThread := th;
  th.Start;
  UpdTimer.Enabled := True;
  RefreshVerBtn;
  Screen.Cursor := crAppStart;
  Caption := AppName + ' – ' + _('Đang tải bản mới…');   // tiêu đề cửa sổ không ghi phiên bản (Chuẩn tKit 12/2026)
end;

{ đã tải xong: hỏi lưu việc đang làm, thay file app, mở lại }
procedure TMainForm.ApplyDownloaded;
var
  err: string;
begin
  if (ActiveView <> nil) and not ActiveView.CanLeave then
  begin
    UpdReady := True;
    RefreshVerBtn;
    MessageDlg(AppName, _('Đã tải bản mới – bấm nút Khởi động lại để cập nhật trên thanh đầu khi xong việc đang làm.'), mtInformation, [mbOK], 0);
    Exit;
  end;
  StopPlay;
  if not ApplyUpdate(UpdZip, err) then
  begin
    MessageDlg(AppName, _('Không cài được bản cập nhật: ') + err, mtError, [mbOK], 0);
    Exit;
  end;
  RelaunchSelf;
  Application.Terminate;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
var
  lv: TLiveView;
begin
  // trưng bày có khoá: Alt+F4 cũng phải qua mật khẩu
  if FKiosk and not FQuitting and LockEnabled and ProActive and LockKiosk and
    (AskUnlock(Self, _('Thoát tCamKit.') + LineEnding + _('Nhập mật khẩu khoá app để tiếp tục.'), False) <> urOk) then
  begin
    CanClose := False;
    Exit;
  end;
  // đang khoá mức "chỉ xem": thoát app cần mật khẩu (nhân viên không tắt được ghi hình)
  if not FQuitting and not LockUnlocked and (LockLevel = llLive) and not RequireAdmin(_('Thoát tCamKit.')) then
  begin
    CanClose := False;
    Exit;
  end;
  // đang ghi hình + bật "thu xuống khay": ẩn cửa sổ, vẫn ghi (Thoát hẳn ở menu biểu tượng khay)
  lv := nil;
  if Views[mdLive] is TLiveView then
    lv := TLiveView(Views[mdLive]);
  if not FQuitting and CfgTray and (lv <> nil) and (lv.RecordingCount > 0) then
  begin
    CanClose := False;
    ToTray;
    Exit;
  end;
  CanClose := (ActiveView = nil) or ActiveView.CanLeave;
  if CanClose then
  begin
    StopPlay;
    CleanTemp;
  end;
end;

end.
