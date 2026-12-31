{ tCamKit – tLive: xem trực tiếp theo bố cục phần mềm CCTV.
  - Trái: cây thiết bị (Tất cả thiết bị › đầu ghi / camera › kênh) + nút Thêm · Sửa · Xóa · Nhập · Xuất; kéo thả thiết bị để sắp xếp
    (hoặc menu Lên / Xuống); chuột phải: xem tất cả kênh, chọn kênh hiển thị, dò kênh, đổi tên / ẩn kênh, ghi hình cả đầu ghi…
  - Giữa: lưới kênh của thiết bị đang chọn (hoặc mọi thiết bị) – Tự động / 1 / 4 / 9 / 16 / 25 / 36 ô, chia trang; bấm đúp (Enter)
    phóng to một ô trong lưới; chuột phải ô: toàn màn hình, luồng chính / phụ, chụp ảnh, ghi hình, xem lại / tải đoạn ghi trên đầu ghi,
    thông tin luồng, kết nối lại, đổi tên / ẩn kênh, sao chép đường dẫn (không mật khẩu), sửa thiết bị, trang quản trị.
  Mỗi ô một TCamStream (ffmpeg → MJPEG); chỉ kênh đang hiện mới kết nối; đổi lưới / trang thì giữ luồng trùng đường dẫn (không nối lại).
  Thiết bị, kênh là dữ liệu cá nhân – chữ xanh lá (tGKIT / TS-SKILL). }
unit tcc_live;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Forms, Dialogs, LCLType, Menus, Types,
  tcc_ui, tcc_menu, tcc_modes, tcc_view, tcc_cams, tcc_stream, tcc_events, tcc_audit;

type
  TSlot = record
    Cam, Ch: Integer;      // chỉ số trong FCams, số kênh thật
  end;
  TRectArr = array of TRect;

  TTile = record
    Slot: Integer;         // chỉ số trong FSlots, -1 = ô trống
    Stream: TCamStream;
    Url: string;
    Seq: Integer;
    Bmp: TBitmap;
    FrameW, FrameH: Integer;
    WCap: Integer;         // trần bề rộng ảnh khi tạo luồng (0 = luồng chính, không đổi theo ô)
  end;

  TLiveView = class;

  { bố cục xem đã lưu (views.json): thiết bị / địa điểm đang xem + số ô + tự xoay trang }
  TSavedView = record
    Name, CamId, Site: string;
    SiteOn: Boolean;
    Cols, Tour: Integer;
  end;
  TSavedViews = array of TSavedView;

  { TLiveGrid – vẽ các ô kênh }
  TLiveGrid = class(TCustomControl)
  private
    FView: TLiveView;
    FDragTile: Integer;
    FDragX, FDragY: Integer;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure DblClick; override;
    { vùng ảnh (toạ độ màn hình) của ô I khi vẽ – giữ tỉ lệ khung hình }
    function ImageRect(I: Integer): TRect;
  public
    function TileRect(I: Integer): TRect;
    function TileAt(X, Y: Integer): Integer;
  end;

  TLiveView = class(TModeView)
  private
    { ===== khối trường giao diện (đổi ngôn ngữ / cỡ chữ – Relive huỷ rồi dựng lại): CHỈ kiểu lớp TComponent. Luồng xem (FTiles),
      ghi hình (FRecs), nghe sự kiện (FListeners), dọn bản ghi (FCleaner)… là trạng thái – để ngoài khối, chạy tiếp khi dựng lại ===== }
    FLvUiFirst: Pointer;
    FGrid: TLiveGrid;
    FTree: TTreeView;
    FLeft: TPanel;
    FIcons: TImageList;
    FSplit: TSplitter;
    FGridMenu, FTileMenu, FTreeMenu: TTccPopup;
    BtnRec, BtnPrev, BtnNext, BtnGrid, BtnEvents: TTccButton;
    FLvUiLast: Pointer;
    // ===== hết khối =====
    FKeepNode: PtrInt;         // nút cây đang chọn (NodeCode) trước khi dựng lại
    FKeepLeftW: Integer;       // bề rộng cây thiết bị (người dùng kéo) trước khi dựng lại
    FKeepEvWarn: Boolean;      // nút Sự kiện đang báo có cảnh báo mới
    FCams: TCameras;
    FSlots: array of TSlot;    // kênh của chế độ xem hiện tại (đã bỏ kênh ẩn)
    FTiles: array of TTile;
    FViewCam: Integer;         // -1 = tất cả thiết bị / cả địa điểm
    FViewSite: string;         // địa điểm đang xem (khi FViewSiteOn)
    FViewSiteOn: Boolean;
    FSiteNames: array of string;   // nút địa điểm trên cây (chỉ số = mã nút); '' = Chưa xếp địa điểm
    FColsSet: Integer;         // bố cục đặt tay = số ô (1, 4, 6, 8, 9, 13, 16, 25, 36); 0 = tự động
    FCols: Integer;            // số ô lưới cơ sở mỗi chiều (bố cục 6 = 3, 8 / 13 = 4…)
    FResizeCheckAt: QWord;
    FCells: array of TRect;    // vị trí từng ô theo đơn vị lưới cơ sở
    FTour: Integer;            // tự xoay trang mỗi N giây (0 = tắt)
    FTourAt: QWord;
    FPage: Integer;
    FSel: Integer;             // ô đang chọn
    FSolo: Integer;            // slot đang phóng to trong lưới, -1 = không
    FMainOn: TStringList;      // "camId#ch" ô được bật luồng chính
    FZoom: TStringList;        // "camId#ch" = "z;cx;cy" phóng to số (z 1–8, tâm 0..1 theo ảnh) – lăn chuột trên ô, kéo để dời
    FKiosk: Boolean;
    FPaused: Boolean;          // tLive bị ẩn / cửa sổ thu nhỏ → đã ngắt luồng xem (LivePauseHidden), ghi hình vẫn chạy
    FListeners: array of TEventListener;   // nghe cảnh báo của từng thiết bị (tcc_events)
    FEvGrave: array of TEventListener;     // đã bảo dừng, chờ luồng tự kết thúc rồi mới giải phóng (không treo giao diện)
    FViewGrave: array of TCamStream;       // luồng xem đã bảo dừng – giải phóng khi luồng kết thúc (Destroy chờ WaitFor,
                                           // có thể tới 2,5 giây khi đang thử TCP tới camera tắt → đổi trang / lưới bị đơ)
    FEvSig: string;            // dấu của danh sách thiết bị lúc tạo luồng nghe – đổi thì tạo lại
    FEvCheckAt: QWord;
    FAlertKeys: TStringList;   // "camId#kênh" = hạn nháy viền (tick) · Objects = loại sự kiện
    FEvCount: Integer;
    FRecs: TStringList;        // "camId#ch" → TCamRecorder
    FRecCheckAt: QWord;
    FRecWarned: TStringList;   // khoá đã báo "ghi bị gián đoạn" (báo một lần mỗi lần rớt)
    FEvRec: TStringList;       // "camId#ch" = tick hết hạn – ghi do cảnh báo của camera tự bật (tự dừng khi hết hạn)
    FCleanAt, FDiskAt: QWord;
    FCleaner: TThread;
    FDiskWarned: Boolean;
    FTimer: TTimer;
    FMenuSlot: Integer;
    FMenuCam, FMenuCh: Integer;
    FMenuSite: string;
    FSnapUrl, FSnapFile, FSnapErr, FInfoUrl, FInfoText: string;
    FCutUrl, FCutFile: string;
    FCutSec: Integer;
    FDetCam: TCamera;
    FDetIdx, FDetProg: Integer;
    FDetFound: TChanFound;
    FDetNames: TStrArr;
    FDetSrc: string;
    FDetCancel, FLoading: Boolean;
    // kiểm tra hệ thống (tcc_audit) – việc nền chỉ ghi các trường FAud*, AuditDone đọc trên luồng giao diện
    FAudCams: TCameras;
    FAudRoot, FAudFile, FAudErr: string;
    FAudRep: TAuditReport;
    FAudState: TAuditState;
    FAuditing: Boolean;
    procedure LoadList;
    procedure FillTree;
    procedure BuildSlots;
    procedure Rebuild;
    procedure StopAll;
    procedure Tick(Sender: TObject);
    procedure SyncListeners;
    procedure StopListeners(Final: Boolean = False);
    procedure ReapListeners;
    procedure BuryStream(var St: TCamStream);
    procedure ReapStreams(Final: Boolean);
    procedure PumpEvents;
    procedure EventsClick(Sender: TObject);
    procedure HealthClick(Sender: TObject);
    procedure AuditClick(Sender: TObject);
    procedure WorkAudit;
    procedure CancelAudit;
    procedure AuditDone(Ok: Boolean; const Err: string);
    procedure MapClick(Sender: TObject);
    function IsAlerting(const ACamId: string; Ch: Integer): Boolean;
    procedure EventPick(const ACamId: string; Ch: Integer);
    procedure StopViewStreams;
    function PageCount: Integer;
    function PerPage: Integer;
    function OutRoot: string;
    function SlotKey(const Sl: TSlot): string;
    procedure PollRecorders;
    procedure NameClash(var C: TCamera);
  public
    { khoá / mở khoá đổi (kênh riêng tư hiện / ẩn) – dựng lại cây và lưới }
    procedure LockChanged;
    { Xem nhanh: kênh theo mã thiết bị · bố cục đã lưu theo tên }
    procedure FocusChannelId(const CamId: string; Ch: Integer);
    procedure ApplyViewByName(const AName: string);
    { trưng bày: chỉ lưới (ẩn cây, thanh nút, trạng thái), menu chuột phải tắt }
    procedure SetKiosk(V: Boolean);
    { số kênh đang ghi (kể cả đang chờ nối lại) – cửa sổ chính hỏi khi đóng (thu xuống khay) }
    function RecordingCount: Integer;
    { ghi tiếp các kênh đang ghi lúc đóng app lần trước (recording.txt) – khởi động cùng máy (--minimized) }
    procedure ResumeRecordings;
  private
    function CurView(const AName: string): TSavedView;
    procedure ApplyView(const V: TSavedView);
    procedure ViewPick(Sender: TObject);
    function ZoomOf(const Key: string; out Z, CX, CY: Double): Boolean;
    procedure SetZoom(const Key: string; Z, CX, CY: Double);
    procedure EventRecord(const E: TCamEvent);
    procedure HousekeepRec;
    function SlotTitle(const Sl: TSlot; WithDevice: Boolean): string;
    function SlotDir(const Sl: TSlot): string;
    function SelSlot(out Sl: TSlot): Boolean;
    function RecOf(const Sl: TSlot): TCamRecorder;
    function TileOfSlot(SlotIdx: Integer): Integer;
    function NodeCam(N: TTreeNode; out Ch: Integer): Integer;
    function NodeSite(N: TTreeNode; out Site: string): Boolean;
    function SlotUrl(const Sl: TSlot; Main: Boolean): string;
    procedure ShowSite(const Site: string);
    procedure RenameSite(const Site: string);
    procedure SaveList;
    procedure ShowDevice(CamIdx: Integer);
    procedure FocusChannel(CamIdx, Ch: Integer; Solo: Boolean);
    // thanh nút trái
    function LeftBtn(const Hint_, AIcon: string; X: Integer; Ev: TNotifyEvent): TTccButton;
    procedure AddClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure ImportClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    // cây
    procedure TreeClick(Sender: TObject);
    procedure TreeDbl(Sender: TObject);
    procedure TreeDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
    procedure TreeDragDrop(Sender, Source: TObject; X, Y: Integer);
    procedure TreeMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure TreeDraw(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; Stage: TCustomDrawStage;
      var PaintImages, DefaultDraw: Boolean);
    procedure MoveDevice(From, ToIdx: Integer);
    // thanh nút trên
    procedure GridClick(Sender: TObject);
    procedure GridPick(Sender: TObject);
    procedure PrevClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure SnapClick(Sender: TObject);
    procedure RecClick(Sender: TObject);
    procedure FullClick(Sender: TObject);
    procedure PlaybackClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    // menu chuột phải
    procedure TileMenuPick(Sender: TObject);
    procedure TreeMenuPick(Sender: TObject);
    procedure DoTileAction(Act: Integer);
    procedure DoDeviceAction(Act: Integer);
    procedure ToggleRec(const Sl: TSlot);
    procedure Playback(const Sl: TSlot; SaveToFile: Boolean);
    procedure RenameChannel(CamIdx, Ch: Integer);
    procedure PickChannels(CamIdx: Integer);
    procedure StartDetect(CamIdx: Integer);
    function DetUrl(Ch: Integer): string;
    procedure WorkDetect;
    procedure DetectDone(Ok: Boolean; const Err: string);
    procedure WorkSnap;
    procedure SnapDone(Ok: Boolean; const Err: string);
    procedure WorkInfo;
    procedure InfoDone(Ok: Boolean; const Err: string);
    procedure CutDone(Ok: Boolean; const Err: string);
    procedure StartLive(Sender: TObject);
    procedure UpdateButtons;
    procedure ViewStatus;
    function TileStreamW(Cap, Cell: Integer): Integer;
    procedure ImportFile(const FN: string);
    procedure RestoreBackup(const FN: string);
  protected
    procedure BuildUi; override;
    function KeepOnRelive(C: TComponent): Boolean; override;
    procedure BeforeRelive; override;
    procedure AfterRelive; override;
    procedure ClearUiRefs(Freed: TFPList); override;
    function CheckUiRefs(Live: TFPList): string; override;
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    destructor Destroy; override;
    procedure OpenFile(const FN: string); override;
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
    function CanLeave: Boolean; override;
    procedure SelectTile(I: Integer);
    procedure ToggleSolo;
    procedure OpenFull;
    procedure TileMenu(I: Integer; X, Y: Integer);
    { thêm camera đã chuẩn bị sẵn (từ tScan / tTool) – mở hộp thoại để người dùng kiểm tra rồi lưu }
    procedure AddPrepared(const C: TCamera);
    { extension trình duyệt (--camera <IP>): xem thiết bị có địa chỉ H (chính / dự phòng) – False nếu chưa có trong danh sách }
    function FocusHost(const H: string): Boolean;
    { kiểm thử (TCC_DLG=cam): Sửa camera đầu tiên, chưa có thì Thêm camera }
    procedure TestEditFirst;
    { kiểm thử / ảnh chụp (TCC_DLG=events): mở hộp thoại Sự kiện }
    procedure TestEvents;
    procedure TestHealth;
    procedure TestAudit;
    procedure TestMap;
    procedure OverviewClick(Sender: TObject);
  end;

implementation

uses
  StrUtils, DateUtils, Clipbrd, CheckLst, tcc_onvif, tcc_ptz, tcc_overview, tcc_brand, tcc_i18n, tcc_sys, tcc_tools, tcc_camdlg, tcc_recent, tcc_media, tcc_evdlg, tcc_healthdlg, tcc_mapdlg, tcc_timeline, tcc_nativehost, fpjson, jsonparser, tcc_lock, tcc_lockdlg, tcc_quick, tcc_license, tcc_forensic, tcc_uistate;

procedure LoadViews(out Last: TSavedView; out List: TSavedViews; out HasLast: Boolean); forward;
procedure SaveViews(const Last: TSavedView; const List: TSavedViews); forward;
function RecListFile: string; forward;

const
  GRID_OPTS: array[0..9] of Integer = (0, 1, 4, 6, 8, 9, 13, 16, 25, 36);   // số ô; 0 = tự động
  AUTO_MAX_COLS = 4;                                            // tự động tối đa 16 ô / trang
  TOUR_OPTS: array[0..4] of Integer = (0, 10, 20, 30, 60);
  // phím 1–9 → bố cục
  KEY_LAYOUTS: array[1..9] of Integer = (1, 4, 6, 8, 9, 13, 16, 25, 36);

{ bố cục N ô → lưới cơ sở Cols × Cols và vị trí từng ô (ô lớn đầu tiên ở bố cục 6 / 8 / 13) }
procedure LayoutCells(Count: Integer; out Cols: Integer; out Cells: TRectArr);

  procedure Add(X, Y, W, H: Integer);
  begin
    SetLength(Cells, Length(Cells) + 1);
    Cells[High(Cells)] := Types.Rect(X, Y, X + W, Y + H);
  end;

var
  i, j: Integer;
begin
  Cells := nil;
  case Count of
    6:
      begin
        Cols := 3;
        Add(0, 0, 2, 2);
        Add(2, 0, 1, 1); Add(2, 1, 1, 1);
        Add(0, 2, 1, 1); Add(1, 2, 1, 1); Add(2, 2, 1, 1);
      end;
    8:
      begin
        Cols := 4;
        Add(0, 0, 3, 3);
        Add(3, 0, 1, 1); Add(3, 1, 1, 1); Add(3, 2, 1, 1);
        Add(0, 3, 1, 1); Add(1, 3, 1, 1); Add(2, 3, 1, 1); Add(3, 3, 1, 1);
      end;
    13:
      begin
        Cols := 4;
        Add(1, 1, 2, 2);
        for i := 0 to 3 do
          Add(i, 0, 1, 1);
        Add(0, 1, 1, 1); Add(3, 1, 1, 1); Add(0, 2, 1, 1); Add(3, 2, 1, 1);
        for i := 0 to 3 do
          Add(i, 3, 1, 1);
      end;
  else
    begin
      Cols := Max(1, Round(Sqrt(Count)));
      for j := 0 to Cols - 1 do
        for i := 0 to Cols - 1 do
          Add(i, j, 1, 1);
    end;
  end;
end;

const
  // hành động menu ô (Tag)
  TA_FULL = 1; TA_SOLO = 2; TA_MAIN = 3; TA_SNAP = 4; TA_REC = 5; TA_PLAY = 6; TA_CUT = 7; TA_DIR = 8; TA_INFO = 9;
  TA_RECON = 10; TA_RENAME = 11; TA_HIDE = 12; TA_COPY = 13; TA_EDIT = 14; TA_WEB = 15; TA_PTZ = 16; TA_PIN = 17; TA_PRIV = 18;
  // hành động menu cây
  DA_VIEW = 1; DA_PICK = 2; DA_DETECT = 3; DA_RENAME = 4; DA_HIDE = 5; DA_EDIT = 6; DA_DEL = 7; DA_RECON = 8;
  DA_WEB = 9; DA_RECALL = 10; DA_STOPALL = 11; DA_UP = 12; DA_DOWN = 13; DA_SHOW = 14; DA_SITEVIEW = 15; DA_SITERENAME = 16; DA_HEALTH = 17;

{ ───────── TLiveGrid ───────── }

function TLiveGrid.TileRect(I: Integer): TRect;
var
  c, gap: Integer;
  u: TRect;
  fw, fh: Double;
begin
  c := Max(1, FView.FCols);
  gap := S(3);
  if (I < 0) or (I > High(FView.FCells)) then
    Exit(Types.Rect(0, 0, 0, 0));
  u := FView.FCells[I];
  fw := (ClientWidth - gap) / c;
  fh := (ClientHeight - gap) / c;
  Result := Types.Rect(gap + Round(u.Left * fw), gap + Round(u.Top * fh), Round(u.Right * fw), Round(u.Bottom * fh));
end;

function TLiveGrid.TileAt(X, Y: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FView.FTiles) do
    if PtInRect(TileRect(i), Types.Point(X, Y)) then
      Exit(i);
  Result := -1;
end;

procedure TLiveGrid.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  i: Integer;
  p: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if CanFocus then
    SetFocus;
  i := TileAt(X, Y);
  FView.SelectTile(i);
  FDragTile := -1;
  if Button = mbLeft then
  begin
    FDragTile := i;
    FDragX := X;
    FDragY := Y;
  end;
  if (Button = mbRight) and (i >= 0) then
  begin
    p := ClientToScreen(Types.Point(X, Y));
    FView.TileMenu(i, p.X, p.Y);
  end;
end;

function TLiveGrid.ImageRect(I: Integer): TRect;
var
  r: TRect;
  tw, th, dw, dh: Integer;
  t: TTile;
begin
  r := TileRect(I);
  Result := r;
  t := FView.FTiles[I];
  if (t.FrameW <= 0) or (t.FrameH <= 0) then
    Exit;
  tw := r.Right - r.Left;
  th := r.Bottom - r.Top;
  if tw * t.FrameH > th * t.FrameW then
  begin
    dh := th;
    dw := th * t.FrameW div t.FrameH;
  end
  else
  begin
    dw := tw;
    dh := tw * t.FrameH div t.FrameW;
  end;
  Result := Types.Rect(r.Left + (tw - dw) div 2, r.Top + (th - dh) div 2, r.Left + (tw - dw) div 2 + dw, r.Top + (th - dh) div 2 + dh);
end;

{ lăn chuột trên ô: phóng to số quanh con trỏ (điểm dưới con trỏ đứng yên), lăn ngược về ×1 }
function TLiveGrid.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
var
  i: Integer;
  d: TRect;
  key: string;
  z, cx, cy, nz, fx, fy, px, py: Double;
begin
  Result := True;
  i := TileAt(MousePos.X, MousePos.Y);
  if (i < 0) or (FView.FTiles[i].Slot < 0) or (FView.FTiles[i].Bmp = nil) then
    Exit;
  key := FView.SlotKey(FView.FSlots[FView.FTiles[i].Slot]);
  if not FView.ZoomOf(key, z, cx, cy) then
  begin
    z := 1;
    cx := 0.5;
    cy := 0.5;
  end;
  d := ImageRect(i);
  if (d.Right <= d.Left) or (d.Bottom <= d.Top) then
    Exit;
  fx := EnsureRange((MousePos.X - d.Left) / (d.Right - d.Left), 0, 1);
  fy := EnsureRange((MousePos.Y - d.Top) / (d.Bottom - d.Top), 0, 1);
  // điểm ảnh đang dưới con trỏ (0..1)
  px := cx + (fx - 0.5) / z;
  py := cy + (fy - 0.5) / z;
  if WheelDelta > 0 then
    nz := Min(8, z * 1.25)
  else
    nz := Max(1, z / 1.25);
  if nz < 1.05 then
    nz := 1;
  cx := px - (fx - 0.5) / nz;
  cy := py - (fy - 0.5) / nz;
  FView.SetZoom(key, nz, cx, cy);
  Invalidate;
end;

procedure TLiveGrid.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  key: string;
  z, cx, cy: Double;
  d: TRect;
begin
  inherited MouseMove(Shift, X, Y);
  if (FDragTile < 0) or not (ssLeft in Shift) or (FDragTile > High(FView.FTiles)) or (FView.FTiles[FDragTile].Slot < 0) then
    Exit;
  key := FView.SlotKey(FView.FSlots[FView.FTiles[FDragTile].Slot]);
  if not FView.ZoomOf(key, z, cx, cy) then
    Exit;
  d := ImageRect(FDragTile);
  if (d.Right <= d.Left) or (d.Bottom <= d.Top) then
    Exit;
  cx := cx - (X - FDragX) / (d.Right - d.Left) / z;
  cy := cy - (Y - FDragY) / (d.Bottom - d.Top) / z;
  FDragX := X;
  FDragY := Y;
  FView.SetZoom(key, z, cx, cy);
  Cursor := crSizeAll;
  Invalidate;
end;

procedure TLiveGrid.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FDragTile := -1;
  Cursor := crDefault;
end;

procedure TLiveGrid.DblClick;
begin
  inherited DblClick;
  FView.ToggleSolo;
end;

procedure TLiveGrid.Paint;
var
  i, tw, th, dw, dh, k, sw, sh, sx, sy: Integer;
  zz, zx, zy: Double;
  r, d: TRect;
  t: TTile;
  sl: TSlot;
  c: TCamera;
  msg, title: string;
  st: TStreamState;
  ts: TTextStyle;
  rec: TCamRecorder;
begin
  Canvas.Brush.Color := HexToColor('#0B1220');
  Canvas.FillRect(ClientRect);
  if Length(FView.FSlots) = 0 then
  begin
    ts := Canvas.TextStyle;
    ts.Alignment := taCenter;
    ts.Layout := tlCenter;
    ts.Wordbreak := True;
    ts.SingleLine := False;
    Canvas.Brush.Style := bsClear;
    Canvas.Font.Name := UIFontHead;
    Canvas.Font.Size := FS(14);
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := clWhite;
    r := Types.Rect(S(40), 0, ClientWidth - S(40), ClientHeight div 2);
    if Length(FView.FCams) = 0 then
      Canvas.TextRect(r, r.Left, r.Top, _('Chưa có camera nào'), ts)
    else
      Canvas.TextRect(r, r.Left, r.Top, _('Không có kênh nào để hiện'), ts);
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Style := [];
    Canvas.Font.Size := FS(10);
    Canvas.Font.Color := HexToColor('#94A3B8');
    r := Types.Rect(S(40), ClientHeight div 2 - S(10), ClientWidth - S(40), ClientHeight div 2 + S(90));
    ts.Layout := tlTop;
    if Length(FView.FCams) = 0 then
      Canvas.TextRect(r, r.Left, r.Top, _('Bấm Thêm camera, kéo thả danh sách camera (.tcc, .m3u, .csv, tệp xuất thiết bị Dahua .xml) vào đây, hoặc sang tScan để dò camera trong mạng.'), ts)
    else
      Canvas.TextRect(r, r.Left, r.Top, _('Mọi kênh của thiết bị này đang ẩn – chuột phải thiết bị bên trái › Chọn kênh hiển thị.'), ts);
    Canvas.Brush.Style := bsSolid;
    Exit;
  end;
  for i := 0 to High(FView.FTiles) do
  begin
    r := TileRect(i);
    t := FView.FTiles[i];
    Canvas.Brush.Color := HexToColor('#111827');
    Canvas.FillRect(r);
    if t.Slot < 0 then
      Continue;
    sl := FView.FSlots[t.Slot];
    c := FView.FCams[sl.Cam];
    if (t.Bmp <> nil) and (t.FrameW > 0) and (t.FrameH > 0) then
    begin
      tw := r.Right - r.Left;
      th := r.Bottom - r.Top;
      if tw * t.FrameH > th * t.FrameW then
      begin
        dh := th;
        dw := th * t.FrameW div t.FrameH;
      end
      else
      begin
        dw := tw;
        dh := tw * t.FrameH div t.FrameW;
      end;
      d := Types.Rect(r.Left + (tw - dw) div 2, r.Top + (th - dh) div 2, 0, 0);
      d.Right := d.Left + dw;
      d.Bottom := d.Top + dh;
      if FView.ZoomOf(FView.SlotKey(sl), zz, zx, zy) and (t.Bmp.Width > 0) then
      begin
        // phóng to số: chép phần ảnh quanh tâm (zx, zy) phủ kín vùng ảnh
        sw := Max(1, Round(t.Bmp.Width / zz));
        sh := Max(1, Round(t.Bmp.Height / zz));
        sx := EnsureRange(Round(zx * t.Bmp.Width - sw / 2), 0, t.Bmp.Width - sw);
        sy := EnsureRange(Round(zy * t.Bmp.Height - sh / 2), 0, t.Bmp.Height - sh);
        Canvas.CopyRect(d, t.Bmp.Canvas, Types.Rect(sx, sy, sx + sw, sy + sh));
        Canvas.Brush.Style := bsSolid;
        Canvas.Brush.Color := HexToColor('#0B1220');
        Canvas.Font.Name := UIFontBody;
        Canvas.Font.Size := FS(8);
        Canvas.Font.Style := [fsBold];
        Canvas.Font.Color := HexToColor('#FBBF24');
        Canvas.TextOut(d.Left + S(6), d.Bottom - S(22), Format('×%.1f', [zz], DotFmt));   {noi18n}
      end
      else
        Canvas.StretchDraw(d, t.Bmp);
    end;
    msg := '';
    if (c.Host = '') and (c.Url = '') and (c.Serial <> '') then
      msg := _('Thiết bị P2P – cần địa chỉ IP trong mạng nội bộ để xem bằng RTSP. Bấm Sửa để nhập.')
    else if (c.User <> '') and (c.Pass = '') then
      msg := _('Cần nhập mật khẩu – bấm Sửa.')
    else if t.Url = '' then
      msg := _('Chưa có đường dẫn luồng – bấm Sửa.')
    else if t.Stream <> nil then
    begin
      st := t.Stream.State;
      if (t.Bmp = nil) or (st in [ssRetry, ssAuth, ssError]) then
        case st of
          ssConnecting: msg := _('Đang kết nối…');
          ssRetry: msg := t.Stream.ErrText + ' ' + _('Đang thử lại…');
          ssAuth, ssError: msg := t.Stream.ErrText;
        end;
    end;
    Canvas.Brush.Style := bsClear;
    if msg <> '' then
    begin
      Canvas.Font.Name := UIFontBody;
      Canvas.Font.Size := FS(9);
      Canvas.Font.Style := [];
      Canvas.Font.Color := HexToColor('#CBD5E1');
      ts := Canvas.TextStyle;
      ts.Alignment := taCenter;
      ts.Layout := tlCenter;
      ts.Wordbreak := True;
      ts.SingleLine := False;
      d := r;
      InflateRect(d, -S(12), -S(12));
      Canvas.TextRect(d, d.Left, d.Top, msg, ts);
    end;
    // tên kênh – dữ liệu cá nhân, dải xanh lá
    title := FView.SlotTitle(sl, FView.FViewCam < 0);
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Size := FS(9);
    Canvas.Font.Style := [fsBold];
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := ClrMy;
    d := Types.Rect(r.Left, r.Top, Min(r.Right, r.Left + Canvas.TextWidth(title) + S(18)), r.Top + Canvas.TextHeight('Ag') + S(6));
    Canvas.FillRect(d);
    Canvas.Font.Color := clWhite;
    Canvas.Brush.Style := bsClear;
    Canvas.TextRect(d, d.Left + S(7), d.Top + S(3), title);
    rec := FView.RecOf(sl);
    if (rec <> nil) and rec.Interrupted then
    begin
      // ghi bị gián đoạn (rớt mạng…) – đang chờ tự chạy lại: chấm rỗng + chữ cam
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := HexToColor('#F59E0B');
      Canvas.Ellipse(r.Right - S(52), r.Top + S(8), r.Right - S(42), r.Top + S(18));
      Canvas.Font.Color := HexToColor('#F59E0B');
      Canvas.TextOut(r.Right - S(38), r.Top + S(4), 'REC');   {noi18n}
    end
    else if (rec <> nil) and rec.Running then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := HexToColor(HexLive);
      Canvas.Pen.Color := HexToColor(HexLive);
      Canvas.Ellipse(r.Right - S(52), r.Top + S(8), r.Right - S(42), r.Top + S(18));
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clWhite;
      Canvas.TextOut(r.Right - S(38), r.Top + S(4), 'REC');   {noi18n}
    end;
    // dòng thông tin: đường kết nối · luồng chính / phụ · mã hóa · độ phân giải · FPS (luồng gốc)
    if (t.Stream <> nil) and (t.Bmp <> nil) then
    begin
      title := t.Stream.PathLabel;
      if (FView.PerPage = 1) or (FView.FMainOn.IndexOf(FView.SlotKey(sl)) >= 0) then
        title := Trim(title + ' · ' + _('Chính'))
      else
        title := Trim(title + ' · ' + _('Phụ'));
      if t.Stream.StreamInfo <> '' then
        title := title + ' · ' + t.Stream.StreamInfo;
      if StartsStr(' · ', title) then
        Delete(title, 1, 3);
      Canvas.Font.Name := UIFontBody;
      Canvas.Font.Size := FS(7);
      Canvas.Font.Style := [];
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := HexToColor('#0F172A');
      d := Types.Rect(r.Left, r.Bottom - Canvas.TextHeight('Ag') - S(6), Min(r.Right, r.Left + Canvas.TextWidth(title) + S(14)), r.Bottom);
      Canvas.FillRect(d);
      Canvas.Font.Color := HexToColor('#CBD5E1');
      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(d, d.Left + S(6), d.Top + S(3), title);
    end;
    // cảnh báo từ camera: viền cam nháy + nhãn loại sự kiện ở góc phải dưới (8 giây sau sự kiện cuối)
    k := FView.FAlertKeys.IndexOfName(FView.SlotKey(sl));
    if (k >= 0) and (GetTickCount64 < StrToQWordDef(FView.FAlertKeys.ValueFromIndex[k], 0)) then
    begin
      if (GetTickCount64 div 500) mod 2 = 0 then
      begin
        Canvas.Brush.Style := bsClear;
        Canvas.Pen.Color := ClrWarn;
        Canvas.Pen.Width := Max(3, S(3));
        Canvas.Rectangle(r.Left + 2, r.Top + 2, r.Right - 1, r.Bottom - 1);
        Canvas.Pen.Width := 1;
      end;
      title := EvKindName(TEvKind(PtrInt(FView.FAlertKeys.Objects[k])));
      Canvas.Font.Name := UIFontBody;
      Canvas.Font.Size := FS(8);
      Canvas.Font.Style := [fsBold];
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := ClrWarn;
      d := Types.Rect(Max(r.Left, r.Right - Canvas.TextWidth(title) - S(16)), r.Bottom - Canvas.TextHeight('Ag') - S(6), r.Right, r.Bottom);
      Canvas.FillRect(d);
      Canvas.Font.Color := clWhite;
      Canvas.Brush.Style := bsClear;
      Canvas.TextRect(d, d.Left + S(8), d.Top + S(3), title);
    end;
    if i = FView.FSel then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color := ClrPrimary;
      Canvas.Pen.Width := Max(2, S(2));
      Canvas.Rectangle(r.Left + 1, r.Top + 1, r.Right, r.Bottom);
      Canvas.Pen.Width := 1;
    end;
    Canvas.Brush.Style := bsSolid;
  end;
end;

{ ───────── TLiveView ───────── }

constructor TLiveView.Create(AOwner: TComponent; AMode: TMode);
var
  lastV: TSavedView;
  views: TSavedViews;
  hasLast: Boolean;
begin
  inherited Create(AOwner, AMode);
  FAlertKeys := TStringList.Create;

  FMainOn := TStringList.Create;
  FMainOn.Sorted := True;
  FZoom := TStringList.Create;
  FRecWarned := TStringList.Create;
  FRecWarned.Sorted := True;
  FEvRec := TStringList.Create;
  FCleanAt := GetTickCount64 + 60000;
  FRecs := TStringList.Create;
  FRecs.Sorted := True;
  FRecs.OwnsObjects := True;

  FKeepNode := -1;
  BuildUi;

  FViewCam := -1;
  FColsSet := 0;
  FCols := 1;
  FSel := 0;
  FSolo := -1;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 120;
  FTimer.OnTimer := @Tick;
  LoadList;
  LoadViews(lastV, views, hasLast);
  if hasLast then
    ApplyView(lastV);
  NeedFF(@StartLive);
end;

procedure TLiveView.BuildUi;
var
  hd: TPanel;
  lbl: TLabel;
  sp: TSplitter;
  x: Integer;
begin
  BtnGrid := AddBtn(_('Lưới'), 'grid-2x2', bkLight, @GridClick);
  BtnGrid.Hint := _('Bố cục lưới: tự động, 1, 4, 6, 8, 9, 13, 16, 25, 36 ô (phím 1–9) · tự xoay trang');
  BtnPrev := AddBtn(_('Trang trước'), 'chevron-left', bkLight, @PrevClick, True);
  BtnNext := AddBtn(_('Trang sau'), 'chevron-right', bkLight, @NextClick, True);
  AddGap;
  AddBtn(_('Chụp ảnh'), 'camera', bkLight, @SnapClick);
  BtnRec := AddBtn(_('Ghi hình'), 'circle-dot', bkLight, @RecClick);
  AddBtn(_('Xem lại'), 'history', bkLight, @PlaybackClick);
  AddBtn(_('Toàn màn hình'), 'maximize', bkLight, @FullClick);
  AddGap;
  AddBtn(_('Thư mục ghi'), 'folder-open', bkLight, @FolderClick);
  AddBtn(_('Tổng quan'), 'gauge', bkLight, @OverviewClick);
  BtnEvents := AddBtn(_('Sự kiện'), 'bell', bkLight, @EventsClick);
  AddBtn(_('Sơ đồ'), 'map-pin', bkLight, @MapClick).Hint :=
    _('Sơ đồ mặt bằng: đặt camera lên ảnh bản vẽ của từng địa điểm, bấm điểm để xem kênh – điểm nháy cam khi có cảnh báo');
  AddBtn(_('Sức khoẻ'), 'activity', bkLight, @HealthClick).Hint :=
    _('Sức khoẻ camera / đầu ghi (ổ cứng, giờ, kênh, firmware) và báo cáo bàn giao lắp đặt – chỉ đọc');
  AddBtn(_('Kiểm tra hệ thống'), 'list-checks', bkLight, @AuditClick).Hint :=
    _('Kiểm tra cấu hình toàn hệ thống: sức khoẻ, luồng phụ, tài khoản / mật khẩu, xem từ xa, dung lượng ghi – chấm điểm và gợi ý sửa (chỉ đọc)');
  BtnEvents.Hint := _('Cảnh báo do camera / đầu ghi phát hiện: chuyển động, vượt hàng rào, xâm nhập, người / xe, che camera, mất tín hiệu');

  // ── trái: cây thiết bị
  FLeft := TPanel.Create(Self);
  FLeft.Parent := Work;
  FLeft.Align := alLeft;
  FLeft.Width := S(290);
  FLeft.BevelOuter := bvNone;
  FLeft.Color := clWhite;
  hd := TPanel.Create(Self);
  hd.Parent := FLeft;
  hd.Align := alTop;
  hd.Height := S(92);
  hd.BevelOuter := bvNone;
  hd.Color := clWhite;
  lbl := TLabel.Create(Self);
  lbl.Parent := hd;
  lbl.ShowAccelChar := False;
  lbl.Caption := _('Thiết bị');
  lbl.Font.Name := UIFontHead;
  lbl.Font.Style := [fsBold];
  lbl.Font.Size := FS(11);
  lbl.Font.Color := ClrInk;
  lbl.SetBounds(S(12), S(10), S(200), S(24));
  x := S(10);
  x := LeftBtn(_('Thêm camera / đầu ghi'), 'plus', x, @AddClick).BoundsRect.Right + S(6);
  x := LeftBtn(_('Sửa'), 'pencil', x, @EditClick).BoundsRect.Right + S(6);
  x := LeftBtn(_('Xóa'), 'trash-2', x, @DelClick).BoundsRect.Right + S(6);
  x := LeftBtn(_('Nhập danh sách'), 'file-down', x, @ImportClick).BoundsRect.Right + S(6);
  LeftBtn(_('Xuất danh sách'), 'file-up', x, @ExportClick);
  FIcons := MakeImageList(Self, S(18));
  AddIconToList(FIcons, 'layout-grid', 'D');   // 0 tất cả
  AddIconToList(FIcons, 'hard-drive', 'D');    // 1 đầu ghi
  AddIconToList(FIcons, 'cctv', 'D');          // 2 camera
  AddIconToList(FIcons, 'video', 'D');         // 3 kênh
  AddIconToList(FIcons, 'eye-off', 'D');       // 4 kênh ẩn
  AddIconToList(FIcons, 'map-pin', 'D');       // 5 địa điểm
  FTree := TTreeView.Create(Self);
  FTree.Parent := FLeft;
  FTree.Align := alClient;
  FTree.BorderSpacing.Left := S(8);
  FTree.BorderSpacing.Bottom := S(8);
  FTree.BorderStyle := bsNone;
  FTree.ReadOnly := True;
  FTree.RowSelect := True;
  FTree.HideSelection := False;
  FTree.ShowRoot := False;
  FTree.Images := FIcons;
  FTree.Font.Name := UIFontBody;
  FTree.Font.Size := FS(9);
  FTree.Font.Color := ClrMy;   // tên thiết bị, kênh – dữ liệu cá nhân
  FTree.DefaultItemHeight := S(26);
  FTree.DragMode := dmAutomatic;
  FTree.OnClick := @TreeClick;
  FTree.OnDblClick := @TreeDbl;
  FTree.OnDragOver := @TreeDragOver;
  FTree.OnDragDrop := @TreeDragDrop;
  FTree.OnMouseUp := @TreeMouseUp;
  FTree.OnAdvancedCustomDrawItem := @TreeDraw;
  sp := TSplitter.Create(Self);
  FSplit := sp;
  sp.Parent := Work;
  sp.Align := alLeft;
  sp.Left := FLeft.Width + 1;
  sp.Width := S(5);
  sp.Color := ClrLine;

  FGrid := TLiveGrid.Create(Self);
  FGrid.FView := Self;
  FGrid.FDragTile := -1;
  FGrid.Parent := Work;
  FGrid.Align := alClient;
  FGrid.DoubleBuffered := True;
  FGrid.TabStop := True;
end;

function TLiveView.KeepOnRelive(C: TComponent): Boolean;
begin
  Result := (C = FTimer) or inherited KeepOnRelive(C);
end;

{ đổi ngôn ngữ / cỡ chữ: chỉ dựng lại nút, cây, lưới. Luồng xem + ảnh mới nhất (FTiles), ghi hình (FRecs – ffmpeg KHÔNG bị dừng),
  nghe sự kiện (FListeners), dọn bản ghi, việc nền (dò kênh, kiểm tra hệ thống…) là trường của chế độ nên chạy tiếp – ô không chớp }
procedure TLiveView.BeforeRelive;
begin
  FKeepNode := -1;
  if (FTree.Selected <> nil) and (FTree.Selected.Data <> nil) then
    FKeepNode := PtrInt(FTree.Selected.Data);
  FKeepLeftW := FLeft.Width;
  FKeepEvWarn := BtnEvents.Kind = bkWarn;
end;

procedure TLiveView.AfterRelive;
var
  i: Integer;
begin
  if (FKeepLeftW > 0) and (GReliveZoomFrom > 0) then
  begin
    FLeft.Width := Max(S(160), MulDiv(FKeepLeftW, UiZoom, GReliveZoomFrom));
    FSplit.Left := FLeft.Width + 1;
  end;
  FillTree;
  if FKeepNode >= 0 then
  begin
    FLoading := True;
    try
      for i := 0 to FTree.Items.Count - 1 do
        if PtrInt(FTree.Items[i].Data) = FKeepNode then
        begin
          FTree.Selected := FTree.Items[i];
          FTree.Items[i].MakeVisible;
          Break;
        end;
    finally
      FLoading := False;
    end;
  end;
  if FKeepEvWarn then
    BtnEvents.Kind := bkWarn;
  if FKiosk then
  begin
    FLeft.Visible := False;
    FSplit.Visible := False;
    SetChromeVisible(False);
  end;
  UpdateButtons;
  if not Busy then
    ViewStatus;   // chữ trạng thái theo ngôn ngữ mới (đang có việc nền thì Tick hiện chữ của việc đó)
  FGrid.Invalidate;
end;

procedure TLiveView.ClearUiRefs(Freed: TFPList);
begin
  inherited ClearUiRefs(Freed);
  UiBlockClear(@FLvUiFirst, @FLvUiLast, Freed);
end;

function TLiveView.CheckUiRefs(Live: TFPList): string;
begin
  Result := inherited CheckUiRefs(Live);
  if Result = '' then
    Result := UiBlockCheck(@FLvUiFirst, @FLvUiLast, Live, 'TLiveView');  {noi18n}
end;

destructor TLiveView.Destroy;
var
  recL: TStringList;
  i: Integer;
  lastV: TSavedView;
  views: TSavedViews;
  hasLast: Boolean;
begin
  // nhớ bố cục đang xem cho lần mở sau
  LoadViews(lastV, views, hasLast);
  SaveViews(CurView(''), views);
  // nhớ kênh đang ghi tay (khởi động cùng máy ghi tiếp) – không gồm bản ghi tự bật theo cảnh báo
  recL := TStringList.Create;
  try
    for i := 0 to FRecs.Count - 1 do
      if (TCamRecorder(FRecs.Objects[i]).Running or TCamRecorder(FRecs.Objects[i]).Interrupted) and (FEvRec.IndexOfName(FRecs[i]) < 0) then
        recL.Add(FRecs[i]);
    try
      if recL.Count > 0 then
        recL.SaveToFile(RecListFile)
      else
        SysUtils.DeleteFile(RecListFile);
    except
    end;
  finally
    recL.Free;
  end;
  FTimer.Enabled := False;
  FDetCancel := True;
  StopListeners(True);
  FAlertKeys.Free;
  StopAll;
  ReapStreams(True);   // đóng app: chờ các luồng xem kết thúc (đã bảo dừng cùng lúc)
  // gửi q cho mọi ffmpeg trước rồi mới giải phóng – chờ song song (16 kênh không thành 16 × 5 giây)
  for i := 0 to FRecs.Count - 1 do
    TCamRecorder(FRecs.Objects[i]).SignalStop;
  FRecs.Free;   // TCamRecorder.Destroy dừng ghi, đóng tệp
  FRecWarned.Free;
  FEvRec.Free;
  FZoom.Free;
  if FCleaner <> nil then
  begin
    FCleaner.WaitFor;
    FCleaner.Free;
  end;
  FMainOn.Free;
  inherited Destroy;
end;

function TLiveView.LeftBtn(const Hint_, AIcon: string; X: Integer; Ev: TNotifyEvent): TTccButton;
begin
  Result := TTccButton.Create(Self);
  Result.Parent := TWinControl(FLeft.Controls[0]);
  Result.Kind := bkLight;
  Result.Icon := AIcon;
  Result.IconOnly := True;
  Result.Caption := Hint_;
  Result.Hint := Hint_;
  Result.ShowHint := True;
  Result.FitWidth;
  Result.SetBounds(X, S(44), Result.Width, S(36));
  Result.OnClick := Ev;
  if AIcon = 'plus' then
    Result.Kind := bkPrimary;
end;

function TLiveView.OutRoot: string;
begin
  Result := DefaultOutputDir;
end;

function TLiveView.SlotKey(const Sl: TSlot): string;
begin
  Result := FCams[Sl.Cam].Id + '#' + IntToStr(Sl.Ch);
end;

function TLiveView.SlotTitle(const Sl: TSlot; WithDevice: Boolean): string;
var
  c: TCamera;
begin
  c := FCams[Sl.Cam];
  if IsNvr(c) then
  begin
    Result := ChanName(c, Sl.Ch);
    if WithDevice then
      Result := c.Name + ' · ' + Result;
  end
  else
    Result := c.Name;
end;

function TLiveView.SlotDir(const Sl: TSlot): string;
begin
  if IsNvr(FCams[Sl.Cam]) then
    Result := CamDir(OutRoot, FCams[Sl.Cam].Name + ' - ' + ChanName(FCams[Sl.Cam], Sl.Ch))
  else
    Result := CamDir(OutRoot, FCams[Sl.Cam].Name);
end;

{ đường dẫn của kênh theo đường kết nối đang chạy được ở ô (LAN / DDNS / VPN) }
function TLiveView.SlotUrl(const Sl: TSlot; Main: Boolean): string;
var
  urls, labels: TStrArr;
  i, idx: Integer;
begin
  urls := StreamUrlsCh(FCams[Sl.Cam], Sl.Ch, Main, labels);
  if Length(urls) = 0 then
    Exit('');
  idx := 0;
  for i := 0 to High(FTiles) do
    if (FTiles[i].Slot >= 0) and (FTiles[i].Stream <> nil) and (FSlots[FTiles[i].Slot].Cam = Sl.Cam) and
      (FSlots[FTiles[i].Slot].Ch = Sl.Ch) then
      idx := FTiles[i].Stream.PathIndex;
  if idx > High(urls) then
    idx := 0;
  Result := urls[idx];
end;

{ camera báo người / xe (hoặc mọi phát hiện): ghi luồng chính kênh đó LiveEventRecMin phút; báo tiếp thì gia hạn. Kênh đang ghi tay
  thì để nguyên (không tự dừng bản ghi của người dùng) }
procedure TLiveView.EventRecord(const E: TCamEvent);
var
  ci, k: Integer;
  sl: TSlot;
  r: TCamRecorder;
  key, err: string;
begin
  ci := CamIndexOf(FCams, E.CamId);
  if ci < 0 then
    Exit;
  sl.Cam := ci;
  if IsNvr(FCams[ci]) then
    sl.Ch := E.Ch
  else
    sl.Ch := ChanNo(FCams[ci], 0);
  key := SlotKey(sl);
  r := RecOf(sl);
  k := FEvRec.IndexOfName(key);
  if (r <> nil) and (r.Running or r.Interrupted) and (k < 0) then
    Exit;   // đang ghi tay (kể cả đang chờ nối lại) – không biến thành bản ghi tự dừng
  if k < 0 then
    k := FEvRec.Add(key + '=0');
  FEvRec.ValueFromIndex[k] := IntToStr(GetTickCount64 + QWord(LiveEventRecMin) * 60000);
  if (r <> nil) and (r.Running or r.Interrupted) then
    Exit;
  if r <> nil then
    FRecs.Delete(FRecs.IndexOf(key));
  r := TCamRecorder.Create;
  if r.Start(SlotUrl(sl, True), SlotDir(sl), err) then
  begin
    FRecs.AddObject(key, r);
    SetStatus(Format(_('Tự ghi %s (%s) trong %d phút'), [SlotTitle(sl, True), EvKindName(E.Kind), LiveEventRecMin]));
    FGrid.Invalidate;
  end
  else
  begin
    r.Free;
    FEvRec.Delete(FEvRec.IndexOfName(key));
  end;
end;

type
  TCleanThread = class(TThread)
  private
    FRoot: string;
    FDays: Integer;
  protected
    procedure Execute; override;
  public
    Deleted: Integer;
    Freed: Int64;
  end;

procedure TCleanThread.Execute;
begin
  Deleted := CleanupOld(FRoot, FDays, 0, Freed);
end;

{ mỗi 2 giây: dừng bản ghi tự bật đã hết hạn; mỗi 30 phút: xoá bản ghi cũ (nền); mỗi phút: ổ ghi sắp đầy thì báo }
procedure TLiveView.HousekeepRec;
var
  i, k: Integer;
  tot, fre: Int64;
  anyRec: Boolean;
  ct: TCleanThread;
begin
  // hết hạn ghi theo cảnh báo: gửi phím q cho MỌI bản ghi hết hạn trước (một sự kiện bật nhiều kênh đầu ghi → hết hạn cùng lúc), rồi mới
  // giải phóng – chờ song song thay vì tối đa 5 giây × số kênh trên luồng giao diện
  for i := 0 to FEvRec.Count - 1 do
    if GetTickCount64 >= StrToQWordDef(FEvRec.ValueFromIndex[i], 0) then
    begin
      k := FRecs.IndexOf(FEvRec.Names[i]);
      if k >= 0 then
        TCamRecorder(FRecs.Objects[k]).SignalStop;
    end;
  for i := FEvRec.Count - 1 downto 0 do
    if GetTickCount64 >= StrToQWordDef(FEvRec.ValueFromIndex[i], 0) then
    begin
      k := FRecs.IndexOf(FEvRec.Names[i]);
      if k >= 0 then
        FRecs.Delete(k);   // TCamRecorder.Destroy dừng bằng phím q, đóng tệp
      FEvRec.Delete(i);
      FGrid.Invalidate;
    end;
  if FCleaner <> nil then
  begin
    if FCleaner.Finished then
    begin
      ct := TCleanThread(FCleaner);
      if ct.Deleted > 0 then
        SetStatus(Format(_('Đã xoá %d đoạn ghi cũ hơn %d ngày (%s)'), [ct.Deleted, ct.FDays, HumanBytes(ct.Freed)]));
      FreeAndNil(FCleaner);
    end;
  end
  else if (LiveKeepDays > 0) and (GetTickCount64 >= FCleanAt) then
  begin
    FCleanAt := GetTickCount64 + 30 * 60000;
    ct := TCleanThread.Create(True);
    ct.FRoot := DefaultOutputDir;
    ct.FDays := LiveKeepDays;
    FCleaner := ct;
    ct.Start;
  end;
  if GetTickCount64 >= FDiskAt then
  begin
    FDiskAt := GetTickCount64 + 60000;
    anyRec := False;
    for i := 0 to FRecs.Count - 1 do
      if TCamRecorder(FRecs.Objects[i]).Running then
        anyRec := True;
    fre := DiskFreeOf(DefaultOutputDir, tot);
    if anyRec and (tot > 0) and (fre >= 0) and (fre * 100 < tot * 5) then
    begin
      if not FDiskWarned then
      begin
        FDiskWarned := True;   // đặt trước: Info là hộp thoại modal, bộ đếm giờ vẫn chạy – không chồng thêm hộp mỗi phút
        Info(Format(_('Ổ ghi sắp đầy: còn %s (%d%%). Bật "Tự xoá bản ghi cũ" trong Cài đặt hoặc dọn bớt – ổ đầy thì ffmpeg dừng ghi.'),
          [HumanBytes(fre), fre * 100 div tot]));
      end;
      SetStatus(Format(_('Ổ ghi sắp đầy: còn %s'), [HumanBytes(fre)]));
    end
    else
      FDiskWarned := False;
  end;
end;

function TLiveView.ZoomOf(const Key: string; out Z, CX, CY: Double): Boolean;
var
  k: Integer;
  a: TStringArray;
begin
  Result := False;
  Z := 1;
  CX := 0.5;
  CY := 0.5;
  k := FZoom.IndexOfName(Key);
  if k < 0 then
    Exit;
  a := FZoom.ValueFromIndex[k].Split(';');
  if Length(a) < 3 then
    Exit;
  Z := StrToFloatDef(a[0], 1, DotFmt);
  CX := StrToFloatDef(a[1], 0.5, DotFmt);
  CY := StrToFloatDef(a[2], 0.5, DotFmt);
  Result := Z > 1.001;
end;

procedure TLiveView.SetZoom(const Key: string; Z, CX, CY: Double);
var
  k: Integer;
  half: Double;
begin
  k := FZoom.IndexOfName(Key);
  if Z <= 1.001 then
  begin
    if k >= 0 then
      FZoom.Delete(k);
    Exit;
  end;
  half := 0.5 / Z;
  CX := EnsureRange(CX, half, 1 - half);
  CY := EnsureRange(CY, half, 1 - half);
  if k < 0 then
    k := FZoom.Add(Key + '=');
  FZoom.ValueFromIndex[k] := FloatToStr(Z, DotFmt) + ';' + FloatToStr(CX, DotFmt) + ';' + FloatToStr(CY, DotFmt);
end;

function RecListFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'recording.txt';
end;

function TLiveView.RecordingCount: Integer;
var
  i: Integer;
begin
  Result := 0;
  for i := 0 to FRecs.Count - 1 do
    if TCamRecorder(FRecs.Objects[i]).Running or TCamRecorder(FRecs.Objects[i]).Interrupted then
      Inc(Result);
end;

procedure TLiveView.ResumeRecordings;
var
  L: TStringList;
  i, ci, p, n: Integer;
  sl: TSlot;
  r: TCamRecorder;
  err: string;
begin
  if not FileExists(RecListFile) then
    Exit;
  L := TStringList.Create;
  try
    L.LoadFromFile(RecListFile);
    n := 0;
    for i := 0 to L.Count - 1 do
    begin
      p := Pos('#', L[i]);
      if p = 0 then
        Continue;
      ci := CamIndexOf(FCams, Copy(L[i], 1, p - 1));
      if ci < 0 then
        Continue;
      sl.Cam := ci;
      sl.Ch := StrToIntDef(Copy(L[i], p + 1, 9), 1);
      if FEvRec.IndexOfName(SlotKey(sl)) >= 0 then
        FEvRec.Delete(FEvRec.IndexOfName(SlotKey(sl)));
      if (RecOf(sl) <> nil) and RecOf(sl).Running then
        Continue;
      r := TCamRecorder.Create;
      if r.Start(SlotUrl(sl, True), SlotDir(sl), err) then
      begin
        FRecs.AddObject(SlotKey(sl), r);
        Inc(n);
      end
      else
        r.Free;
    end;
    if n > 0 then
      SetStatus(Format(_('Đã ghi tiếp %d kênh như lần trước'), [n]));
  finally
    L.Free;
  end;
  FGrid.Invalidate;
end;

procedure TLiveView.LockChanged;
begin
  FillTree;
  Rebuild;
end;

procedure TLiveView.FocusChannelId(const CamId: string; Ch: Integer);
var
  ci: Integer;
begin
  ci := CamIndexOf(FCams, CamId);
  if ci >= 0 then
    FocusChannel(ci, Ch, True);
end;

procedure TLiveView.ApplyViewByName(const AName: string);
var
  last: TSavedView;
  list: TSavedViews;
  has: Boolean;
  i: Integer;
begin
  LoadViews(last, list, has);
  for i := 0 to High(list) do
    if SameText(list[i].Name, AName) then
    begin
      ApplyView(list[i]);
      Exit;
    end;
end;

procedure TLiveView.SetKiosk(V: Boolean);
begin
  FKiosk := V;
  FLeft.Visible := not V;
  FSplit.Visible := not V;
  SetChromeVisible(not V);
  if V then
    FSolo := -1;
  Rebuild;
end;

procedure TLiveView.PollRecorders;
var
  i, w: Integer;
  r: TCamRecorder;
  dirtyRec: Boolean;
begin
  dirtyRec := False;
  for i := 0 to FRecs.Count - 1 do
  begin
    r := TCamRecorder(FRecs.Objects[i]);
    if r = nil then
      Continue;
    w := FRecWarned.IndexOf(FRecs[i]);
    if r.Poll then
    begin
      if w >= 0 then
        FRecWarned.Delete(w);
      SetStatus(Format(_('Đã ghi lại %s sau khi mất kết nối.'), [r.Dir]));
      dirtyRec := True;
    end
    else if r.Interrupted and (w < 0) then
    begin
      FRecWarned.Add(FRecs[i]);
      SetStatus(Format(_('Ghi hình bị gián đoạn (%s) – đang tự thử lại…'), [r.Dir]));
      dirtyRec := True;
    end;
  end;
  if dirtyRec then
    FGrid.Invalidate;
end;

function TLiveView.RecOf(const Sl: TSlot): TCamRecorder;
var
  k: Integer;
begin
  Result := nil;
  k := FRecs.IndexOf(SlotKey(Sl));
  if k >= 0 then
    Result := TCamRecorder(FRecs.Objects[k]);
end;

function TLiveView.SelSlot(out Sl: TSlot): Boolean;
begin
  Result := (FSel >= 0) and (FSel <= High(FTiles)) and (FTiles[FSel].Slot >= 0);
  if Result then
    Sl := FSlots[FTiles[FSel].Slot];
end;

function TLiveView.TileOfSlot(SlotIdx: Integer): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FTiles) do
    if FTiles[i].Slot = SlotIdx then
      Exit(i);
  Result := -1;
end;

procedure TLiveView.SaveList;
begin
  SaveCams(FCams);
  // lần lưu vừa gộp thay đổi từ dòng lệnh / MCP (camera thêm / xoá, khoá app) → danh sách trong bộ nhớ đã cũ
  if CamsMergedTake then
    LoadList;
end;

procedure TLiveView.LoadList;
begin
  FCams := LoadCams;
  if CamsLocked then
    Info(_('Không mở được danh sách camera đã lưu: tệp được mã hóa trên máy khác hoặc khoá mã hóa (cam.key) đã mất. Tệp cũ được giữ lại; thêm lại camera để dùng tiếp.'));
  if FViewCam > High(FCams) then
    FViewCam := -1;
  FPage := 0;
  FillTree;
  Rebuild;
end;

{ ───────── cây thiết bị ───────── }

function NodeCode(Cam, Ch: Integer): Pointer;
begin
  Result := Pointer(PtrInt((Cam + 1) * 1000 + Ch));
end;

function TLiveView.NodeCam(N: TTreeNode; out Ch: Integer): Integer;
var
  code: PtrInt;
begin
  Ch := 0;
  Result := -1;
  if (N = nil) or (N.Data = nil) then
    Exit;
  code := PtrInt(N.Data);
  Result := code div 1000 - 1;
  Ch := code mod 1000;
  if Result > High(FCams) then
    Result := -1;
end;

const
  SITE_BASE = 100000000;

function TLiveView.NodeSite(N: TTreeNode; out Site: string): Boolean;
var
  code: PtrInt;
begin
  Site := '';
  Result := False;
  if (N = nil) or (N.Data = nil) then
    Exit;
  code := PtrInt(N.Data);
  if (code >= SITE_BASE) and (code - SITE_BASE <= High(FSiteNames)) then
  begin
    Site := FSiteNames[code - SITE_BASE];
    Result := True;
  end;
end;

procedure TLiveView.FillTree;
var
  root, pnode, sn: TTreeNode;
  i, k, si: Integer;
  sel: TTreeNode;
  sites: TStrArr;
  anyNoSite: Boolean;

  function AddDevice(Par: TTreeNode; Ci: Integer): TTreeNode;
  var
    j, ch: Integer;
    c: TCamera;
    cn: TTreeNode;
  begin
    c := FCams[Ci];
    if IsNvr(c) then
      Result := FTree.Items.AddChildObject(Par, Format('%s  (%d)', [c.Name, c.Chans]), NodeCode(Ci, 0))
    else if PrivateHidden(ChanPrivate(c, ChanNo(c, 0))) then
      Result := FTree.Items.AddChildObject(Par, _('(kênh riêng tư)'), NodeCode(Ci, 0))
    else
      Result := FTree.Items.AddChildObject(Par, c.Name, NodeCode(Ci, 0));
    Result.ImageIndex := IfThen(IsNvr(c), 1, 2);
    Result.SelectedIndex := Result.ImageIndex;
    if Ci = FViewCam then
      sel := Result;
    if IsNvr(c) then
    begin
      for j := 0 to ChanCount(c) - 1 do
      begin
        ch := ChanNo(c, j);
        if PrivateHidden(ChanPrivate(c, ch)) then
          Continue;   // kênh riêng tư: không hiện cả tên khi chưa mở khoá
        cn := FTree.Items.AddChildObject(Result, ChanName(c, ch), NodeCode(Ci, ch));
        cn.ImageIndex := IfThen(ChanHidden(c, ch), 4, 3);
        cn.SelectedIndex := cn.ImageIndex;
      end;
      if Ci = FViewCam then
        Result.Expanded := True;
    end;
  end;

begin
  FLoading := True;
  FTree.Items.BeginUpdate;
  try
    FTree.Items.Clear;
    root := FTree.Items.Add(nil, Format(_('Tất cả thiết bị (%d)'), [Length(FCams)]));
    root.ImageIndex := 0;
    root.SelectedIndex := 0;
    sel := root;
    sites := SiteList(FCams);
    FSiteNames := nil;
    if Length(sites) = 0 then
    begin
      for i := 0 to High(FCams) do
        AddDevice(root, i);
    end
    else
    begin
      // Địa điểm › thiết bị (theo thứ tự danh sách); thiết bị chưa xếp ở nhóm cuối
      anyNoSite := False;
      for i := 0 to High(FCams) do
        if Trim(FCams[i].Site) = '' then
          anyNoSite := True;
      SetLength(FSiteNames, Length(sites) + Ord(anyNoSite));
      for si := 0 to High(FSiteNames) do
      begin
        if si <= High(sites) then
          FSiteNames[si] := sites[si]
        else
          FSiteNames[si] := '';
        k := 0;
        for i := 0 to High(FCams) do
          if SameText(Trim(FCams[i].Site), FSiteNames[si]) then
            Inc(k);
        if FSiteNames[si] = '' then
          sn := FTree.Items.AddChildObject(root, Format(_('Chưa xếp địa điểm (%d)'), [k]), Pointer(PtrInt(SITE_BASE + si)))
        else
          sn := FTree.Items.AddChildObject(root, Format('%s  (%d)', [FSiteNames[si], k]), Pointer(PtrInt(SITE_BASE + si)));
        sn.ImageIndex := 5;
        sn.SelectedIndex := 5;
        if FViewSiteOn and (FViewCam < 0) and SameText(FViewSite, FSiteNames[si]) then
          sel := sn;
        pnode := sn;
        for i := 0 to High(FCams) do
          if SameText(Trim(FCams[i].Site), FSiteNames[si]) then
            AddDevice(pnode, i);
        sn.Expanded := True;
      end;
    end;
    root.Expanded := True;
    FTree.Selected := sel;
  finally
    FTree.Items.EndUpdate;
    FLoading := False;
  end;
end;

procedure TLiveView.ShowSite(const Site: string);
begin
  FViewCam := -1;
  FViewSite := Site;
  FViewSiteOn := True;
  FPage := 0;
  FSel := 0;
  FSolo := -1;
  Rebuild;
end;

procedure TLiveView.RenameSite(const Site: string);
var
  v: string;
  i: Integer;
begin
  v := Site;
  if not AskText(AppName, _('Tên địa điểm (cửa hàng, chi nhánh, nhà…):'), v) then
    Exit;
  v := Trim(v);
  for i := 0 to High(FCams) do
    if SameText(Trim(FCams[i].Site), Site) then
      FCams[i].Site := v;
  SaveList;
  if FViewSiteOn and SameText(FViewSite, Site) then
    FViewSite := v;
  FillTree;
  Rebuild;
end;

procedure TLiveView.TreeDraw(Sender: TCustomTreeView; Node: TTreeNode; State: TCustomDrawState; Stage: TCustomDrawStage;
  var PaintImages, DefaultDraw: Boolean);
var
  ci, ch, ti, i: Integer;
  r: TRect;
  st: TStreamState;
  clr: TColor;
begin
  DefaultDraw := True;
  if Stage <> cdPostPaint then
    Exit;
  ci := NodeCam(Node, ch);
  if (ci < 0) or ((ch = 0) and IsNvr(FCams[ci])) then
    Exit;
  if ch = 0 then
    ch := ChanNo(FCams[ci], 0);
  // chấm trạng thái: xanh = đang có hình, cam = đang kết nối, đỏ = lỗi; không vẽ nếu kênh không đang hiện
  ti := -1;
  for i := 0 to High(FTiles) do
    if (FTiles[i].Slot >= 0) and (FSlots[FTiles[i].Slot].Cam = ci) and (FSlots[FTiles[i].Slot].Ch = ch) then
      ti := i;
  if (ti < 0) or (FTiles[ti].Stream = nil) then
    Exit;
  st := FTiles[ti].Stream.State;
  case st of
    ssLive: clr := ClrOk;
    ssConnecting: clr := ClrWarn;
  else
    clr := ClrDanger;
  end;
  r := Node.DisplayRect(False);
  Sender.Canvas.Brush.Color := clr;
  Sender.Canvas.Pen.Color := clr;
  Sender.Canvas.Ellipse(r.Right - S(16), (r.Top + r.Bottom) div 2 - S(4), r.Right - S(8), (r.Top + r.Bottom) div 2 + S(4));
end;

procedure TLiveView.ShowDevice(CamIdx: Integer);
begin
  if CamIdx > High(FCams) then
    CamIdx := -1;
  FViewCam := CamIdx;
  if CamIdx < 0 then
    FViewSiteOn := False;
  FPage := 0;
  FSel := 0;
  FSolo := -1;
  Rebuild;
end;

procedure TLiveView.FocusChannel(CamIdx, Ch: Integer; Solo: Boolean);
var
  i, si: Integer;
begin
  si := -1;
  for i := 0 to High(FSlots) do
    if (FSlots[i].Cam = CamIdx) and (FSlots[i].Ch = Ch) then
      si := i;
  if si < 0 then
  begin
    // kênh không nằm trong chế độ xem hiện tại → xem thiết bị đó
    FViewCam := CamIdx;
    FSolo := -1;
    BuildSlots;
    for i := 0 to High(FSlots) do
      if (FSlots[i].Cam = CamIdx) and (FSlots[i].Ch = Ch) then
        si := i;
    if si < 0 then
      Exit;   // kênh đang ẩn
  end;
  if Solo then
    FSolo := si
  else
  begin
    FSolo := -1;
    FPage := si div PerPage;
  end;
  Rebuild;
  i := TileOfSlot(si);
  if i >= 0 then
    SelectTile(i);
end;

procedure TLiveView.TreeClick(Sender: TObject);
var
  ci, ch: Integer;
  site: string;
begin
  if FLoading or (FTree.Selected = nil) then
    Exit;
  if NodeSite(FTree.Selected, site) then
  begin
    ShowSite(site);
    Exit;
  end;
  ci := NodeCam(FTree.Selected, ch);
  if (ci >= 0) and (ch > 0) then
    FocusChannel(ci, ch, False)
  else if (ci <> FViewCam) or (FViewSiteOn and (ci < 0)) then
    ShowDevice(ci);
end;

procedure TLiveView.TreeDbl(Sender: TObject);
var
  ci, ch: Integer;
begin
  if FTree.Selected = nil then
    Exit;
  ci := NodeCam(FTree.Selected, ch);
  if ci < 0 then
    Exit;
  if ch = 0 then
  begin
    if IsNvr(FCams[ci]) then
      Exit;   // mở / đóng nhánh
    ch := ChanNo(FCams[ci], 0);
  end;
  FocusChannel(ci, ch, True);
end;

procedure TLiveView.TreeDragOver(Sender, Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
var
  n: TTreeNode;
  ci, ch: Integer;
  site: string;
begin
  Accept := False;
  if (Source <> FTree) or (FTree.Selected = nil) then
    Exit;
  if (NodeCam(FTree.Selected, ch) < 0) or (ch > 0) then
    Exit;
  n := FTree.GetNodeAt(X, Y);
  ci := NodeCam(n, ch);
  Accept := (n <> nil) and ((ci >= 0) or (n.Level = 0) or NodeSite(n, site));
end;

procedure TLiveView.TreeDragDrop(Sender, Source: TObject; X, Y: Integer);
var
  n: TTreeNode;
  src, dst, ch: Integer;
  site: string;
begin
  src := NodeCam(FTree.Selected, ch);
  n := FTree.GetNodeAt(X, Y);
  if (src < 0) or (n = nil) then
    Exit;
  // thả lên địa điểm → chuyển thiết bị sang địa điểm đó (cuối nhóm)
  if NodeSite(n, site) then
  begin
    FCams[src].Site := site;
    SaveList;
    FillTree;
    Rebuild;
    Exit;
  end;
  dst := NodeCam(n, ch);
  if dst < 0 then
    dst := 0   // thả lên "Tất cả thiết bị" → lên đầu
  else
    FCams[src].Site := FCams[dst].Site;   // thả lên thiết bị khác → cùng địa điểm, đứng trước nó
  MoveDevice(src, dst);
end;

procedure TLiveView.MoveDevice(From, ToIdx: Integer);
var
  c: TCamera;
  i: Integer;
begin
  if (From < 0) or (From > High(FCams)) or (ToIdx < 0) or (ToIdx > High(FCams)) or (From = ToIdx) then
    Exit;
  StopAll;
  c := FCams[From];
  if From < ToIdx then
    for i := From to ToIdx - 1 do
      FCams[i] := FCams[i + 1]
  else
    for i := From downto ToIdx + 1 do
      FCams[i] := FCams[i - 1];
  FCams[ToIdx] := c;
  if FViewCam = From then
    FViewCam := ToIdx
  else if FViewCam >= 0 then
    FViewCam := -1;
  SaveList;
  FillTree;
  Rebuild;
end;

procedure TLiveView.TreeMouseUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  n: TTreeNode;
  ci, ch: Integer;
  p: TPoint;
  c: TCamera;

  procedure It(const Cap, AIcon: string; Act: Integer; En: Boolean = True; Chk: Boolean = False);
  var
    mi: TMenuItem;
  begin
    mi := TMenuItem.Create(FTreeMenu);
    mi.Caption := Cap;
    mi.Tag := Act;
    mi.Enabled := En;
    mi.Checked := Chk;
    mi.OnClick := @TreeMenuPick;
    FTreeMenu.Items.Add(mi);
  end;

  procedure Sep;
  begin
    It('-', '', 0);
  end;

begin
  if Button <> mbRight then
    Exit;
  n := FTree.GetNodeAt(X, Y);
  if n = nil then
    Exit;
  FTree.Selected := n;
  if NodeSite(n, FMenuSite) then
  begin
    FreeAndNil(FTreeMenu);
    FTreeMenu := TTccPopup.Create(Self);
    It(_('Xem tất cả kênh của địa điểm'), 'layout-grid', DA_SITEVIEW);
    It(_('Đổi tên địa điểm…'), 'text-cursor-input', DA_SITERENAME, FMenuSite <> '');
    FTreeMenu.SetIcons(['layout-grid', 'text-cursor-input']);
    p := FTree.ClientToScreen(Types.Point(X, Y));
    FTreeMenu.PopUp(p.X, p.Y);
    Exit;
  end;
  ci := NodeCam(n, ch);
  if ci < 0 then
    Exit;
  c := FCams[ci];
  FMenuCam := ci;
  FMenuCh := ch;
  FreeAndNil(FTreeMenu);
  FTreeMenu := TTccPopup.Create(Self);
  if ch > 0 then
  begin
    It(_('Xem kênh này'), 'maximize', DA_SHOW);
    It(_('Đổi tên kênh…'), 'text-cursor-input', DA_RENAME);
    It(IfThen(ChanHidden(c, ch), _('Hiện kênh trên lưới'), _('Ẩn kênh khỏi lưới')), IfThen(ChanHidden(c, ch), 'eye', 'eye-off'), DA_HIDE);
    FTreeMenu.SetIcons(['maximize', 'text-cursor-input', IfThen(ChanHidden(c, ch), 'eye', 'eye-off')]);
  end
  else
  begin
    It(_('Xem tất cả kênh'), 'layout-grid', DA_VIEW);
    It(_('Chọn kênh hiển thị…'), 'list-checks', DA_PICK, IsNvr(c));
    It(_('Dò kênh…'), 'scan-search', DA_DETECT, (c.Host <> '') and (c.Brand <> 'custom') and (c.Brand <> 'onvif'));
    Sep;
    It(_('Ghi hình tất cả kênh'), 'circle-dot', DA_RECALL);
    It(_('Dừng ghi tất cả kênh'), 'square', DA_STOPALL);
    It(_('Kết nối lại'), 'refresh-cw', DA_RECON);
    Sep;
    It(_('Sửa…'), 'pencil', DA_EDIT);
    It(_('Mở trang quản trị'), 'external-link', DA_WEB, c.Host <> '');
    It(_('Kiểm tra sức khoẻ…'), 'activity', DA_HEALTH, c.Host <> '');
    It(_('Lên trên'), 'arrow-up', DA_UP, ci > 0);
    It(_('Xuống dưới'), 'arrow-down', DA_DOWN, ci < High(FCams));
    Sep;
    It(_('Xóa…'), 'trash-2', DA_DEL);
    FTreeMenu.SetIcons(['layout-grid', 'list-checks', 'scan-search', '', 'circle-dot', 'square', 'refresh-cw', '', 'pencil',
      'external-link', 'activity', 'arrow-up', 'arrow-down', '', 'trash-2']);
  end;
  p := FTree.ClientToScreen(Types.Point(X, Y));
  FTreeMenu.PopUp(p.X, p.Y);
end;

procedure TLiveView.TreeMenuPick(Sender: TObject);
begin
  DoDeviceAction((Sender as TMenuItem).Tag);
end;

procedure TLiveView.DoDeviceAction(Act: Integer);
var
  ci, ch, k: Integer;
  c: TCamera;
  sl: TSlot;
  err: string;
  r: TCamRecorder;
begin
  if (Act in [DA_PICK, DA_DETECT, DA_RENAME, DA_HIDE, DA_EDIT, DA_DEL, DA_WEB, DA_STOPALL, DA_UP, DA_DOWN, DA_SITERENAME, DA_HEALTH]) and
    not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  if Act = DA_SITEVIEW then
  begin
    ShowSite(FMenuSite);
    Exit;
  end;
  if Act = DA_SITERENAME then
  begin
    RenameSite(FMenuSite);
    Exit;
  end;
  ci := FMenuCam;
  ch := FMenuCh;
  if (ci < 0) or (ci > High(FCams)) then
    Exit;
  c := FCams[ci];
  case Act of
    DA_SHOW: FocusChannel(ci, ch, True);
    DA_VIEW: ShowDevice(ci);
    DA_PICK: PickChannels(ci);
    DA_DETECT: StartDetect(ci);
    DA_RENAME: RenameChannel(ci, ch);
    DA_HIDE:
      begin
        SetChanHidden(FCams[ci], ch, not ChanHidden(c, ch));
        SaveList;
        FillTree;
        Rebuild;
      end;
    DA_EDIT:
      begin
        FViewCam := ci;
        FSel := 0;
        EditClick(nil);
      end;
    DA_DEL:
      begin
        FViewCam := ci;
        DelClick(nil);
      end;
    DA_RECON:
      begin
        StopAll;
        Rebuild;
      end;
    DA_WEB: OpenInShell('http://' + c.Host + '/');
    DA_HEALTH: ShowHealth(Self, [c]);
    DA_UP: MoveDevice(ci, ci - 1);
    DA_DOWN: MoveDevice(ci, ci + 1);
    DA_RECALL, DA_STOPALL:
      begin
        // dừng cả đầu ghi: gửi q cho mọi kênh trước (chờ song song)
        if Act = DA_STOPALL then
          for k := 0 to ChanCount(c) - 1 do
          begin
            sl.Cam := ci;
            sl.Ch := ChanNo(c, k);
            if RecOf(sl) <> nil then
              RecOf(sl).SignalStop;
          end;
        for k := 0 to ChanCount(c) - 1 do
        begin
          sl.Cam := ci;
          sl.Ch := ChanNo(c, k);
          if ChanHidden(c, sl.Ch) then
            Continue;
          r := RecOf(sl);
          // ghi / dừng cả đầu ghi là thao tác tay → bỏ hạn tự dừng của bản ghi theo cảnh báo
          if FEvRec.IndexOfName(SlotKey(sl)) >= 0 then
            FEvRec.Delete(FEvRec.IndexOfName(SlotKey(sl)));
          if (Act = DA_STOPALL) and (r <> nil) then
            FRecs.Delete(FRecs.IndexOf(SlotKey(sl)))
          else if (Act = DA_RECALL) and ((r = nil) or not r.Running) then
          begin
            if r <> nil then
              FRecs.Delete(FRecs.IndexOf(SlotKey(sl)));
            r := TCamRecorder.Create;
            if r.Start(SlotUrl(sl, True), SlotDir(sl), err) then
              FRecs.AddObject(SlotKey(sl), r)
            else
              r.Free;
          end;
        end;
        UpdateButtons;
        FGrid.Invalidate;
      end;
  end;
end;

{ ───────── danh sách kênh & lưới ───────── }

procedure TLiveView.BuildSlots;
var
  i, n: Integer;

  procedure AddCam(Ci: Integer);
  var
    k, ch: Integer;
  begin
    for k := 0 to ChanCount(FCams[Ci]) - 1 do
    begin
      ch := ChanNo(FCams[Ci], k);
      if ChanHidden(FCams[Ci], ch) or PrivateHidden(ChanPrivate(FCams[Ci], ch)) then
        Continue;
      SetLength(FSlots, n + 1);
      FSlots[n].Cam := Ci;
      FSlots[n].Ch := ch;
      Inc(n);
    end;
  end;

begin
  FSlots := nil;
  n := 0;
  if (FViewCam >= 0) and (FViewCam <= High(FCams)) then
    AddCam(FViewCam)
  else
  begin
    FViewCam := -1;
    for i := 0 to High(FCams) do
      if not FViewSiteOn or SameText(Trim(FCams[i].Site), FViewSite) then
        AddCam(i);
  end;
end;

function TLiveView.PerPage: Integer;
begin
  Result := Max(1, Length(FCells));
end;

function TLiveView.PageCount: Integer;
begin
  if FSolo >= 0 then
    Exit(1);
  Result := Max(1, (Length(FSlots) + PerPage - 1) div PerPage);
end;

procedure TLiveView.StopAll;
var
  i: Integer;
begin
  for i := 0 to High(FTiles) do
  begin
    BuryStream(FTiles[i].Stream);
    FreeAndNil(FTiles[i].Bmp);
  end;
  FTiles := nil;
end;

procedure TLiveView.StartLive(Sender: TObject);
begin
  Rebuild;
  FTimer.Enabled := True;
end;

procedure TLiveView.Rebuild;
var
  old: array of TTile;
  i, j, n, si: Integer;
  sl: TSlot;
  c: TCamera;
  main, big: Boolean;
  url: string;
  urls, labels: TStrArr;
begin
  BuildSlots;
  if FSolo > High(FSlots) then
    FSolo := -1;
  // số cột: đặt tay, hoặc tự động theo số kênh (tối đa 4 × 4 mỗi trang)
  if FSolo >= 0 then
    LayoutCells(1, FCols, FCells)
  else if FColsSet > 0 then
    LayoutCells(FColsSet, FCols, FCells)
  else
  begin
    n := 1;
    while (n < AUTO_MAX_COLS) and (n * n < Length(FSlots)) do
      Inc(n);
    LayoutCells(n * n, FCols, FCells);
  end;
  if FPage >= PageCount then
    FPage := PageCount - 1;
  if FPage < 0 then
    FPage := 0;
  old := FTiles;
  FTiles := nil;
  n := PerPage;
  SetLength(FTiles, n);
  for i := 0 to n - 1 do
  begin
    FTiles[i] := Default(TTile);
    FTiles[i].Slot := -1;
    if FSolo >= 0 then
      si := IfThen(i = 0, FSolo, -1)
    else
      si := FPage * n + i;
    if (si < 0) or (si > High(FSlots)) then
      Continue;
    FTiles[i].Slot := si;
    sl := FSlots[si];
    c := FCams[sl.Cam];
    if ((c.User <> '') and (c.Pass = '')) or ((c.Host = '') and (c.Url = '')) then
      Continue;
    // 1 ô / phóng to / bật HD: luồng chính; nhiều ô: luồng phụ cho nhẹ máy
    main := (PerPage = 1) or (FMainOn.IndexOf(SlotKey(sl)) >= 0);
    big := (FCells[i].Right - FCells[i].Left) * 2 >= FCols;   // ô lớn (≥ nửa chiều rộng)
    urls := StreamUrlsCh(c, sl.Ch, main, labels);
    if Length(urls) = 0 then
      urls := StreamUrlsCh(c, sl.Ch, True, labels);
    if Length(urls) > 0 then
      url := urls[0]
    else
      url := '';
    FTiles[i].Url := url;
    if (url = '') or not FFmpegReady or FPaused then
      Continue;
    // giữ luồng cũ cùng đường dẫn (đổi lưới / trang không nối lại)
    for j := 0 to High(old) do
      if (old[j].Stream <> nil) and (old[j].Url = url) then
      begin
        FTiles[i].Stream := old[j].Stream;
        FTiles[i].Bmp := old[j].Bmp;
        FTiles[i].FrameW := old[j].FrameW;
        FTiles[i].FrameH := old[j].FrameH;
        FTiles[i].WCap := old[j].WCap;   // đổi lưới giữ luồng – Tick so lại bề rộng theo ô mới
        FTiles[i].Seq := old[j].Seq;
        old[j].Stream := nil;
        old[j].Bmp := nil;
        Break;
      end;
    if FTiles[i].Stream = nil then
    begin
      if main then
        FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 10, 1280)
      else if big then
      begin
        FTiles[i].WCap := 960;
        FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 6, TileStreamW(960, i));
      end
      else
        // lưới càng nhiều ô thì ô càng nhỏ → ít hình / giây và ảnh nhỏ hơn cho nhẹ CPU
        // bề rộng ảnh = bề rộng thật của ô (làm tròn lên 16, trần theo số ô như trước): co ảnh trên luồng giao diện (StretchDraw) là phần
        // tốn CPU nhất – lưới 16 ô ở 1400×1000 từ ~38% một nhân xuống ~12%, ffmpeg cũng nhẹ hơn
      begin
        case PerPage of
          0..4: FTiles[i].WCap := 800;
          5..9: FTiles[i].WCap := 640;
          10..16: FTiles[i].WCap := 480;
        else
          FTiles[i].WCap := 400;
        end;
        case PerPage of
          0..4: FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 5, TileStreamW(800, i));
          5..9: FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 4, TileStreamW(640, i));
          10..16: FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 3, TileStreamW(480, i));
        else
          FTiles[i].Stream := TCamStream.CreateMulti(urls, labels, 2, TileStreamW(400, i));
        end;
      end;
    end;
  end;
  for j := 0 to High(old) do
  begin
    BuryStream(old[j].Stream);
    FreeAndNil(old[j].Bmp);
  end;
  if FSel > High(FTiles) then
    FSel := 0;
  UpdateButtons;
  FGrid.Invalidate;
  FTree.Invalidate;
  ViewStatus;
end;

{ dòng trạng thái: đang xem gì · số kênh · trang · lưới }
procedure TLiveView.ViewStatus;
begin
  if FViewCam >= 0 then
    SetStatus(Format(_('%s · %d kênh · trang %d/%d · lưới %d ô'), [FCams[FViewCam].Name, Length(FSlots), FPage + 1, PageCount, PerPage]))
  else if FViewSiteOn then
    SetStatus(Format(_('%s · %d kênh · trang %d/%d · lưới %d ô'), [IfThen(FViewSite = '', _('Chưa xếp địa điểm'), FViewSite),
      Length(FSlots), FPage + 1, PageCount, PerPage]))
  else
    SetStatus(Format(_('%d thiết bị · %d kênh · trang %d/%d · lưới %d ô'), [Length(FCams), Length(FSlots), FPage + 1, PageCount, PerPage]));
end;

function TLiveView.TileStreamW(Cap, Cell: Integer): Integer;
var
  span: Integer;
begin
  // bề rộng điểm ảnh của ô = số cột ô chiếm × bề rộng một cột lưới
  if (Cell >= 0) and (Cell <= High(FCells)) and (FCols > 0) then
    span := Max(1, FCells[Cell].Right - FCells[Cell].Left)
  else
    span := 1;
  // lưới chưa xếp kích thước (Rebuild lúc mở app / trước khi hiện) → mức trần như trước, không xin ảnh 192 px rồi mờ mãi
  if FGrid.ClientWidth < S(320) then
    Exit(Cap);
  Result := Ceil(FGrid.ClientWidth * span / Max(1, FCols) / 16) * 16;
  Result := EnsureRange(Result, 192, Cap);
end;

procedure TLiveView.UpdateButtons;
var
  sl: TSlot;
  r: TCamRecorder;
begin
  BtnPrev.Enabled := FPage > 0;
  BtnNext.Enabled := FPage < PageCount - 1;
  r := nil;
  if SelSlot(sl) then
    r := RecOf(sl);
  if (r <> nil) and r.Running then
  begin
    BtnRec.Caption := _('Dừng ghi');
    BtnRec.Icon := 'square';
    BtnRec.Kind := bkWarn;
  end
  else
  begin
    BtnRec.Caption := _('Ghi hình');
    BtnRec.Icon := 'circle-dot';
    BtnRec.Kind := bkLight;
  end;
  BtnRec.FitWidth;
  FitButtonBar(Bar, S(10));
end;

{ ───────── cảnh báo từ camera (tcc_events) ───────── }

{ Final (đóng app): chờ mọi luồng dừng hẳn. Không Final (danh sách đổi): bảo dừng rồi để ReapListeners giải phóng khi luồng
  tự kết thúc – luồng ONVIF có thể đang chờ PullMessages / Unsubscribe vài giây, không bắt giao diện chờ }
{ dấu của mật khẩu chỉ để biết "đã đổi" (chỉ trong bộ nhớ, không ghi ra đâu) – độ dài không đủ: sửa mật khẩu sai thành đúng
  cùng độ dài thì luồng nghe vẫn dùng mật khẩu cũ }
function PassTag(const P: string): string;
var
  i: Integer;
  h: Cardinal;
begin
  h := 2166136261;
  for i := 1 to Length(P) do
    h := (h xor Ord(P[i])) * 16777619;
  Result := IntToHex(h, 8);
end;

procedure TLiveView.StopListeners(Final: Boolean);
var
  i: Integer;
begin
  for i := 0 to High(FListeners) do
  begin
    FListeners[i].Stop;
    SetLength(FEvGrave, Length(FEvGrave) + 1);
    FEvGrave[High(FEvGrave)] := FListeners[i];
  end;
  FListeners := nil;
  FEvSig := '';
  if Final then
  begin
    for i := 0 to High(FEvGrave) do
      FEvGrave[i].Free;
    FEvGrave := nil;
  end;
end;

{ dừng luồng xem và để nó tự kết thúc ở nền – Tick giải phóng khi Finished (không WaitFor trên giao diện) }
procedure TLiveView.BuryStream(var St: TCamStream);
begin
  if St = nil then
    Exit;
  St.Stop;
  SetLength(FViewGrave, Length(FViewGrave) + 1);
  FViewGrave[High(FViewGrave)] := St;
  St := nil;
end;

procedure TLiveView.ReapStreams(Final: Boolean);
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to High(FViewGrave) do
    if Final or FViewGrave[i].Finished then
      FViewGrave[i].Free
    else
    begin
      FViewGrave[n] := FViewGrave[i];
      Inc(n);
    end;
  SetLength(FViewGrave, n);
end;

procedure TLiveView.ReapListeners;
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to High(FEvGrave) do
    if FEvGrave[i].Finished then
      FEvGrave[i].Free
    else
    begin
      FEvGrave[n] := FEvGrave[i];
      Inc(n);
    end;
  SetLength(FEvGrave, n);
end;

{ một luồng nghe cho mỗi thiết bị có địa chỉ IP và mật khẩu; danh sách đổi (thêm / sửa / xoá) → tạo lại }
procedure TLiveView.SyncListeners;
var
  sig: string;
  i: Integer;
begin
  sig := '';
  if LiveCamEvents then
    for i := 0 to High(FCams) do
      if (FCams[i].Host <> '') and ((FCams[i].User = '') or (FCams[i].Pass <> '')) then
        sig := sig + FCams[i].Id + '|' + FCams[i].Host + '|' + FCams[i].Brand + '|' + FCams[i].Onvif + '|' + FCams[i].User + '|' +
          PassTag(FCams[i].Pass) + '|' + IntToStr(FCams[i].Chans) + '|' + FCams[i].Name + ';';
  if sig = FEvSig then
    Exit;
  StopListeners;
  FEvSig := sig;
  if sig = '' then
    Exit;
  for i := 0 to High(FCams) do
    if (FCams[i].Host <> '') and ((FCams[i].User = '') or (FCams[i].Pass <> '')) then
    begin
      SetLength(FListeners, Length(FListeners) + 1);
      FListeners[High(FListeners)] := TEventListener.Create(FCams[i]);
    end;
end;

procedure TLiveView.PumpEvents;
var
  i, k, n: Integer;
  ev: TCamEvents;
  key, last: string;
begin
  n := 0;
  last := '';
  for i := 0 to High(FListeners) do
  begin
    ev := FListeners[i].Take;
    for k := 0 to High(ev) do
    begin
      AppendEventLog(ev[k]);
      Inc(FEvCount);
      if not ev[k].Active then
        Continue;
      key := ev[k].CamId + '#' + IntToStr(ev[k].Ch);
      if FAlertKeys.IndexOfName(key) < 0 then
        FAlertKeys.AddObject(key + '=0', TObject(PtrInt(Ord(ev[k].Kind))));
      FAlertKeys.Values[key] := IntToStr(GetTickCount64 + 8000);
      FAlertKeys.Objects[FAlertKeys.IndexOfName(key)] := TObject(PtrInt(Ord(ev[k].Kind)));
      Inc(n);
      last := Format(_('%s – %s · %s lúc %s'), [EvKindName(ev[k].Kind), ev[k].CamName, ev[k].ChName, FormatDateTime('hh:nn:ss', ev[k].T)]);
      if (LiveEventRec = 2) and (ev[k].Kind in [ekMotion, ekLine, ekIntrusion, ekHuman, ekVehicle]) or
        (LiveEventRec = 1) and (ev[k].Kind in [ekHuman, ekVehicle]) then
        EventRecord(ev[k]);
    end;
  end;
  if n > 0 then
  begin
    SetStatus(last);
    BtnEvents.Kind := bkWarn;
    FGrid.Invalidate;
  end
  else if (BtnEvents.Kind = bkWarn) and (FAlertKeys.Count > 0) then
  begin
    // hết hạn nháy mọi ô → nút về bình thường
    for i := FAlertKeys.Count - 1 downto 0 do
      if GetTickCount64 >= StrToQWordDef(FAlertKeys.ValueFromIndex[i], 0) then
        FAlertKeys.Delete(i);
    if FAlertKeys.Count = 0 then
    begin
      BtnEvents.Kind := bkLight;
      FGrid.Invalidate;
    end;
  end;
end;

procedure TLiveView.TestMap;
begin
  MapClick(nil);
end;

procedure TLiveView.TestAudit;
begin
  AuditClick(nil);
end;

procedure TLiveView.TestHealth;
begin
  HealthClick(nil);
end;

procedure TLiveView.TestEvents;
begin
  SyncListeners;
  EventsClick(nil);
end;

function TLiveView.IsAlerting(const ACamId: string; Ch: Integer): Boolean;
var
  k: Integer;
begin
  k := FAlertKeys.IndexOfName(ACamId + '#' + IntToStr(Ch));
  Result := (k >= 0) and (GetTickCount64 < StrToQWordDef(FAlertKeys.ValueFromIndex[k], 0));
end;

procedure TLiveView.MapClick(Sender: TObject);
begin
  if Length(FCams) = 0 then
  begin
    SetStatus(_('Chưa có camera nào – thêm camera trước khi đặt lên sơ đồ.'));
    Exit;
  end;
  ShowFloorMap(Self, FCams, IfThen(FViewSiteOn, FViewSite, IfThen(FViewCam >= 0, FCams[Max(0, FViewCam)].Site, '')), @EventPick, @IsAlerting);
end;

procedure TLiveView.HealthClick(Sender: TObject);
var
  a: TCameras;
  i: Integer;
begin
  // thiết bị đang xem / địa điểm đang xem, không thì mọi thiết bị có địa chỉ IP
  a := nil;
  for i := 0 to High(FCams) do
    if (FCams[i].Host <> '') and ((FViewCam < 0) or (i = FViewCam)) and (not FViewSiteOn or SameText(FCams[i].Site, FViewSite)) then
    begin
      SetLength(a, Length(a) + 1);
      a[High(a)] := FCams[i];
    end;
  if Length(a) = 0 then
  begin
    SetStatus(_('Chưa có thiết bị nào có địa chỉ IP để kiểm tra.'));
    Exit;
  end;
  ShowHealth(Self, a);
end;

{ ───────── kiểm tra cấu hình toàn hệ thống (chỉ đọc) ───────── }

procedure TLiveView.AuditClick(Sender: TObject);
begin
  if Length(FCams) = 0 then
  begin
    SetStatus(_('Chưa có camera nào – thêm camera trước khi kiểm tra.'));
    Exit;
  end;
  if Busy then
  begin
    Info(_('Đang có việc chạy – chờ xong rồi thử lại.'));
    Exit;
  end;
  // báo cáo nêu điểm yếu của hệ thống (tài khoản, mở cổng…) – việc của người quản trị
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  FAudCams := System.Copy(FCams);
  FAudRoot := OutRoot;
  FAudFile := '';
  FAudErr := '';
  FAudState := Default(TAuditState);
  FAuditing := RunWork(@WorkAudit, _('Đang kiểm tra hệ thống'), @AuditDone, @CancelAudit);
end;

procedure TLiveView.WorkAudit;
var
  o: TAuditOptions;
  L: TStringList;
  fn: string;
begin
  o := DefaultAuditOptions;
  o.StreamTest := FFmpegExe <> '';
  o.RecRoot := FAudRoot;
  FAudRep := AuditSystem(FAudCams, o, FAudState);
  if FAudRep.Cancelled then
    Exit;
  fn := IncludeTrailingPathDelimiter(FAudRoot) + 'kiem-tra-he-thong_' + FormatDateTime('yyyy-mm-dd_hh-nn', Now) + '.html';   {noi18n}
  L := TStringList.Create;
  try
    try
      ForceDirectories(FAudRoot);
      L.Text := AuditHtml(FAudRep);
      L.WriteBOM := False;
      L.SaveToFile(fn);
      FAudFile := fn;
    except
      on E: Exception do
        FAudErr := E.Message;
    end;
  finally
    L.Free;
  end;
end;

procedure TLiveView.CancelAudit;
begin
  FAudState.Cancel := True;
end;

procedure TLiveView.AuditDone(Ok: Boolean; const Err: string);
begin
  FAuditing := False;
  FAudCams := nil;
  if not Ok then
  begin
    Fail(Err);
    Exit;
  end;
  if FAudRep.Cancelled then
  begin
    SetStatus(_('Đã dừng kiểm tra hệ thống.'));
    Exit;
  end;
  SetStatus(Format(_('Kiểm tra hệ thống: %d / 100 điểm'), [FAudRep.Score]));
  if FAudFile <> '' then
    OpenInShell(FAudFile)
  else if FAudErr <> '' then
    Fail(_('Không ghi được báo cáo: ') + FAudErr);
  Info(AuditSummary(FAudRep, 3) + IfThen(FAudFile <> '', LineEnding + LineEnding + Format(_('Báo cáo đầy đủ: %s'), [FAudFile]), ''));
end;

procedure TLiveView.EventPick(const ACamId: string; Ch: Integer);
var
  i: Integer;
begin
  for i := 0 to High(FCams) do
    if FCams[i].Id = ACamId then
    begin
      FocusChannel(i, Ch, False);
      Exit;
    end;
end;

procedure TLiveView.EventsClick(Sender: TObject);
var
  st: TStringList;
  i, nOk, nAuth, nNo, nErr: Integer;
begin
  st := TStringList.Create;
  try
    nOk := 0; nAuth := 0; nNo := 0; nErr := 0;
    for i := 0 to High(FListeners) do
      case FListeners[i].State of
        esListening: Inc(nOk);
        esAuth: Inc(nAuth);
        esUnsupported: Inc(nNo);
        esError: Inc(nErr);
      end;
    if Length(FListeners) > 0 then
    begin
      st.Add(Format(_('Đang nghe %d / %d thiết bị'), [nOk, Length(FListeners)]));
      if nAuth > 0 then st.Add(Format(_('%d sai mật khẩu'), [nAuth]));
      if nNo > 0 then st.Add(Format(_('%d không có luồng sự kiện'), [nNo]));
      if nErr > 0 then st.Add(Format(_('%d mất kết nối'), [nErr]));
    end;
    ShowEvents(Self, st, @EventPick);
  finally
    st.Free;
  end;
  BtnEvents.Kind := bkLight;
end;

{ ngắt mọi luồng xem (giữ ảnh cuối trên ô) }
procedure TLiveView.StopViewStreams;
var
  i: Integer;
begin
  for i := 0 to High(FTiles) do
    BuryStream(FTiles[i].Stream);
end;

procedure TLiveView.Tick(Sender: TObject);
var
  i, seq: Integer;
  f: TBytes;
  ms: TBytesStream;
  jp: TJPEGImage;
  dirty, hidden: Boolean;
begin
  if FReliving or (FGrid = nil) then
    Exit;   // đang dựng lại giao diện (đổi ngôn ngữ / cỡ chữ) – lượt sau làm tiếp
  if FAuditing and Busy and (FAudState.Total > 0) then
    SetJobMsg(Format(_('Đang kiểm tra hệ thống %d / %d'), [FAudState.Done, FAudState.Total]));
  // cảnh báo từ camera: vẫn nghe khi tLive ẩn (nhật ký, tRec, MCP dùng) – nhẹ, mỗi thiết bị một kết nối
  if GetTickCount64 >= FEvCheckAt then
  begin
    FEvCheckAt := GetTickCount64 + 3000;
    // cameras.json bị tiến trình khác đổi (tCamKit-cli --add / --remove / --import / --lock…): nạp lại – không thì lần lưu sau của app
    // phải gộp, và lưới / cây đang hiện danh sách cũ. Chờ khi không có hộp thoại (đang sửa camera)
    if CamsDiskChanged and (Application.ModalLevel = 0) and not Busy then
    begin
      LoadList;
      LockChanged;
    end;
    ReapListeners;
    SyncListeners;
  end;
  if FViewGrave <> nil then
    ReapStreams(False);
  // bề rộng ảnh theo ô: lúc mở app lưới chưa có kích thước (luồng xin mức trần), đổi lưới / kéo giãn cửa sổ → luồng lệch > 25 % so với
  // ô thì tạo lại đúng cỡ (Rebuild giữ luồng cùng đường dẫn nên phải chủ động)
  if (GetTickCount64 >= FResizeCheckAt) and (FGrid.ClientWidth >= S(320)) then
  begin
    FResizeCheckAt := GetTickCount64 + 3000;
    dirty := False;
    for i := 0 to High(FTiles) do
      if (FTiles[i].Stream <> nil) and (FTiles[i].WCap > 0) and (FTiles[i].Stream.Width > 0) and
        (Abs(TileStreamW(FTiles[i].WCap, i) - FTiles[i].Stream.Width) * 4 > FTiles[i].Stream.Width) then
      begin
        BuryStream(FTiles[i].Stream);
        FTiles[i].Url := '';
        dirty := True;
      end;
    if dirty then
      Rebuild;
  end;
  PumpEvents;
  // ghi hình: ffmpeg thoát vì rớt mạng / camera khởi động lại → tự chạy lại (kể cả khi tLive đang ẩn)
  if GetTickCount64 >= FRecCheckAt then
  begin
    FRecCheckAt := GetTickCount64 + 2000;
    PollRecorders;
    HousekeepRec;
  end;
  // tạm dừng xem khi tLive bị ẩn (chuyển chế độ) hoặc cửa sổ thu nhỏ – nhẹ CPU / mạng; ghi hình (FRecs) không bị ảnh hưởng
  hidden := LivePauseHidden and (not IsVisible or (Application.MainForm = nil) or (Application.MainForm.WindowState = wsMinimized));
  if hidden <> FPaused then
  begin
    FPaused := hidden;
    if FPaused then
      StopViewStreams
    else
      Rebuild;
  end;
  if FPaused then
    Exit;
  dirty := False;
  for i := 0 to High(FTiles) do
    if FTiles[i].Stream <> nil then
    begin
      f := FTiles[i].Stream.Frame(seq);
      if (seq <> FTiles[i].Seq) and (Length(f) > 0) then
      begin
        FTiles[i].Seq := seq;
        ms := TBytesStream.Create(f);
        jp := TJPEGImage.Create;
        try
          try
            jp.LoadFromStream(ms);
            if FTiles[i].Bmp = nil then
              FTiles[i].Bmp := TBitmap.Create;
            FTiles[i].Bmp.Assign(jp);
            FTiles[i].FrameW := jp.Width;
            FTiles[i].FrameH := jp.Height;
          except
            // ảnh hỏng (hiếm) – giữ ảnh cũ
          end;
        finally
          jp.Free;
          ms.Free;
        end;
        dirty := True;
      end;
    end;
  if dirty or (GetTickCount64 mod 1000 < FTimer.Interval) then
    FGrid.Invalidate;
  if GetTickCount64 mod 1000 < FTimer.Interval then
    FTree.Invalidate;   // chấm trạng thái kênh
  // tự xoay trang (Auto-Tour): hết trang cuối thì quay về trang đầu
  if (FTour > 0) and (FSolo < 0) and (PageCount > 1) and (GetTickCount64 - FTourAt >= QWord(FTour) * 1000) then
  begin
    FTourAt := GetTickCount64;
    if FPage < PageCount - 1 then
      Inc(FPage)
    else
      FPage := 0;
    Rebuild;
  end;
end;

procedure TLiveView.SelectTile(I: Integer);
var
  sl: TSlot;
begin
  if I < 0 then
    Exit;
  FSel := I;
  UpdateButtons;
  FGrid.Invalidate;
  if SelSlot(sl) then
    SetStatus(SlotTitle(sl, True) + ' · ' + BrandName(FCams[sl.Cam].Brand) + ' · ' + MaskUrl(FTiles[FSel].Url));
end;

procedure TLiveView.ToggleSolo;
var
  sl: TSlot;
  si: Integer;
begin
  if FSolo >= 0 then
  begin
    si := FSolo;
    FSolo := -1;
    FPage := si div PerPage;
    Rebuild;
    SelectTile(TileOfSlot(si));
  end
  else if SelSlot(sl) then
  begin
    FSolo := FTiles[FSel].Slot;
    Rebuild;
    SelectTile(0);
  end;
end;

{ ───────── thêm / sửa / xoá / nhập / xuất ───────── }

{ hai thiết bị cùng tên sẽ ghi chung một thư mục và trộn lẫn trên thanh thời gian / nhật ký → đổi thành "Tên (2)" và báo }
procedure TLiveView.NameClash(var C: TCamera);
var
  nm: string;
begin
  nm := UniqueCamName(FCams, C.Name, C.Id);
  if nm <> C.Name then
  begin
    Info(Format(_('Đã có thiết bị tên "%s" – đổi thành "%s" để bản ghi không lẫn vào nhau.'), [C.Name, nm]));
    C.Name := nm;
  end;
end;

procedure TLiveView.AddPrepared(const C: TCamera);
var
  cam: TCamera;
begin
  // tScan › Thêm, tKit Link --add-camera, extension --camera: khoá mức "chỉ xem" thì thêm camera cần mật khẩu như nút Thêm
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  cam := C;
  if cam.Id = '' then
    cam.Id := NewCamId;
  if EditCamera(GetParentForm(Self), cam, True, SiteList(FCams)) then
  begin
    NameClash(cam);
    SetLength(FCams, Length(FCams) + 1);
    FCams[High(FCams)] := cam;
    SaveList;
    FViewCam := High(FCams);
    FPage := 0;
    FSel := 0;
    FSolo := -1;
    FillTree;
    Rebuild;
  end;
end;

function TLiveView.FocusHost(const H: string): Boolean;
var
  ci: Integer;
begin
  ci := CamIndexByHost(FCams, H);
  Result := ci >= 0;
  if not Result then
    Exit;
  FViewSiteOn := False;
  FViewCam := ci;
  FillTree;   // chọn thiết bị trên cây
  ShowDevice(ci);
end;

procedure TLiveView.TestEditFirst;
begin
  if Length(FCams) = 0 then
    AddClick(nil)
  else
  begin
    FViewCam := 0;
    EditClick(nil);
  end;
end;

procedure TLiveView.AddClick(Sender: TObject);
var
  c: TCamera;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  c := Default(TCamera);
  c.Id := NewCamId;
  c.Brand := 'hikvision';
  c.User := 'admin';
  c.Ch := 1;
  AddPrepared(c);
end;

{ thiết bị đang chọn: ô đang chọn, không thì thiết bị đang xem, không thì nút trên cây }
function CurDevice(V: TLiveView): Integer;
var
  sl: TSlot;
  ch: Integer;
begin
  if V.SelSlot(sl) then
    Exit(sl.Cam);
  if V.FViewCam >= 0 then
    Exit(V.FViewCam);
  Result := V.NodeCam(V.FTree.Selected, ch);
end;

procedure TLiveView.EditClick(Sender: TObject);
var
  ci, ch: Integer;
  c: TCamera;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  // nút trên cây được ưu tiên khi bấm từ thanh nút trái
  ci := NodeCam(FTree.Selected, ch);
  if (Sender = nil) or (ci < 0) then
    ci := CurDevice(Self);
  if ci < 0 then
  begin
    Info(_('Chọn một thiết bị bên trái (hoặc một ô camera) trước.'));
    Exit;
  end;
  c := FCams[ci];
  if EditCamera(GetParentForm(Self), c, False, SiteList(FCams)) then
  begin
    NameClash(c);
    StopAll;
    FCams[ci] := c;
    SaveList;
    FillTree;
    Rebuild;
  end;
end;

procedure TLiveView.DelClick(Sender: TObject);
var
  ci, ch, j, k: Integer;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  ci := NodeCam(FTree.Selected, ch);
  if (Sender = nil) or (ci < 0) then
    ci := CurDevice(Self);
  if ci < 0 then
    Exit;
  LogActivity('camera-delete-ask', FCams[ci].Name);   {noi18n}
  if MessageDlg(AppName, Format(_('Xóa "%s" khỏi danh sách? (Video đã ghi vẫn giữ.)'), [FCams[ci].Name]),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  StopAll;
  for k := FRecs.Count - 1 downto 0 do
    if StartsStr(FCams[ci].Id + '#', FRecs[k]) then
      FRecs.Delete(k);
  for j := ci to High(FCams) - 1 do
    FCams[j] := FCams[j + 1];
  SetLength(FCams, Length(FCams) - 1);
  SaveList;
  FViewCam := -1;
  FSolo := -1;
  FillTree;
  Rebuild;
end;

procedure TLiveView.ImportFile(const FN: string);
var
  n, np: Integer;
begin
  // mở / kéo thả / menu Explorer / lần mở thứ hai với tệp danh sách: thêm camera vào danh sách đã lưu → cần quyền như nút Nhập
  if not RequireAdmin(_('Nhập danh sách camera cần mật khẩu khoá app.')) then
    Exit;
  if SameText(ExtractFileExt(FN), '.tccbak') then
  begin
    RestoreBackup(FN);
    Exit;
  end;
  n := ImportCamsEx(FN, FCams, np);
  if n = 0 then
  begin
    Fail(_('Không đọc được camera nào trong tệp.'));
    Exit;
  end;
  SaveList;
  FillTree;
  Rebuild;
  if np > 0 then
    Info(Format(_('Đã thêm %d camera. %d camera cần nhập lại mật khẩu: chọn ô rồi bấm Sửa. Mật khẩu chỉ lưu trên máy này, đã mã hóa.'), [n, np]))
  else
    SetStatus(Format(_('Đã thêm %d camera.'), [n]));
end;

procedure TLiveView.ImportClick(Sender: TObject);
var
  fn: string;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  if AskOpen(_('Danh sách camera') + ' (*.tcc;*.tccbak;*.m3u;*.m3u8;*.csv;*.xml)|*.tcc;*.tccbak;*.m3u;*.m3u8;*.csv;*.xml|' +
    _('Mọi tệp') + '|*', fn) then
    ImportFile(fn);
end;

{ khôi phục bản sao lưu .tccbak (mật khẩu sao lưu) – thêm thiết bị chưa có (cùng mã thì giữ bản trên máy) }
procedure TLiveView.RestoreBackup(const FN: string);
var
  pw, err: string;
  b: TCameras;
  i, n: Integer;
begin
  pw := '';
  if not InputQuery(AppName, _('Mật khẩu của bản sao lưu:'), True, pw) then
    Exit;
  if not ImportBackup(FN, pw, b, err) then
  begin
    Fail(err);
    Exit;
  end;
  n := 0;
  for i := 0 to High(b) do
    if CamIndexOf(FCams, b[i].Id) < 0 then
    begin
      SetLength(FCams, Length(FCams) + 1);
      FCams[High(FCams)] := b[i];
      Inc(n);
    end;
  SaveList;
  FillTree;
  Rebuild;
  Info(Format(_('Đã khôi phục %d thiết bị (kèm mật khẩu, đã mã hóa lại cho máy này).'), [n]));
end;

procedure TLiveView.ExportClick(Sender: TObject);
var
  fn, pw, pw2: string;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  if Length(FCams) = 0 then
    Exit;
  if not AskSave('cameras.tccbak', _('Sao lưu có mật khẩu (chuyển sang máy khác)') + ' (*.tccbak)|*.tccbak|' +
    _('Danh sách không kèm mật khẩu') + ' (*.tcc)|*.tcc|M3U (*.m3u)|*.m3u', fn) then
    Exit;
  if SameText(ExtractFileExt(fn), '.tccbak') then
  begin
    pw := '';
    if not InputQuery(AppName, _('Đặt mật khẩu cho bản sao lưu (ít nhất 8 ký tự) – cần khi khôi phục, không lấy lại được nếu quên:'), True, pw) then
      Exit;
    pw2 := '';
    if not InputQuery(AppName, _('Nhập lại mật khẩu sao lưu:'), True, pw2) then
      Exit;
    if pw <> pw2 then
    begin
      Fail(_('Hai lần nhập mật khẩu không khớp.'));
      Exit;
    end;
    try
      ExportBackup(FCams, fn, pw);
    except
      on E: Exception do
      begin
        Fail(E.Message);
        Exit;
      end;
    end;
    Info(_('Đã tạo bản sao lưu (mã hóa bằng mật khẩu bạn đặt). Mở bằng Nhập danh sách trên máy khác.'));
  end
  else
  begin
    ExportCams(FCams, fn);
    Info(_('Đã xuất danh sách (không kèm mật khẩu).'));
  end;
end;

{ ───────── lưới, trang ───────── }

procedure TLiveView.GridClick(Sender: TObject);
var
  i: Integer;
  mi, sub: TMenuItem;
  lastV: TSavedView;
  views: TSavedViews;
  hasLast: Boolean;
  b: TControl;
  p: TPoint;
begin
  FreeAndNil(FGridMenu);
  FGridMenu := TTccPopup.Create(Self);
  for i := 0 to High(GRID_OPTS) do
  begin
    mi := TMenuItem.Create(FGridMenu);
    if GRID_OPTS[i] = 0 then
      mi.Caption := _('Tự động')
    else
      mi.Caption := Format(_('%d ô'), [GRID_OPTS[i]]) + IfThen(i in [1..9], '   (' + IntToStr(i) + ')', '');
    mi.Tag := GRID_OPTS[i];
    mi.Checked := GRID_OPTS[i] = FColsSet;
    mi.OnClick := @GridPick;
    FGridMenu.Items.Add(mi);
  end;
  mi := TMenuItem.Create(FGridMenu);
  mi.Caption := '-';
  FGridMenu.Items.Add(mi);
  for i := 0 to High(TOUR_OPTS) do
  begin
    mi := TMenuItem.Create(FGridMenu);
    if TOUR_OPTS[i] = 0 then
      mi.Caption := _('Tự xoay trang: tắt')
    else
      mi.Caption := Format(_('Tự xoay trang mỗi %d giây'), [TOUR_OPTS[i]]);
    mi.Tag := -1 - TOUR_OPTS[i];
    mi.Checked := TOUR_OPTS[i] = FTour;
    mi.OnClick := @GridPick;
    FGridMenu.Items.Add(mi);
  end;
  // bố cục đã lưu
  LoadViews(lastV, views, hasLast);
  mi := TMenuItem.Create(FGridMenu);
  mi.Caption := '-';
  FGridMenu.Items.Add(mi);
  for i := 0 to High(views) do
  begin
    mi := TMenuItem.Create(FGridMenu);
    mi.Caption := views[i].Name;
    mi.Tag := 2000 + i;
    mi.OnClick := @ViewPick;
    FGridMenu.Items.Add(mi);
  end;
  mi := TMenuItem.Create(FGridMenu);
  mi.Caption := _('Lưu bố cục hiện tại…');
  mi.Tag := 1000;
  mi.OnClick := @ViewPick;
  FGridMenu.Items.Add(mi);
  if Length(views) > 0 then
  begin
    sub := TMenuItem.Create(FGridMenu);
    sub.Caption := _('Ghim lên trang chủ');
    FGridMenu.Items.Add(sub);
    for i := 0 to High(views) do
    begin
      mi := TMenuItem.Create(FGridMenu);
      mi.Caption := views[i].Name;
      mi.Tag := 4000 + i;
      mi.Checked := PinIndexView(LoadPins, views[i].Name) >= 0;
      mi.OnClick := @ViewPick;
      sub.Add(mi);
    end;
    sub := TMenuItem.Create(FGridMenu);
    sub.Caption := _('Xoá bố cục');
    FGridMenu.Items.Add(sub);
    for i := 0 to High(views) do
    begin
      mi := TMenuItem.Create(FGridMenu);
      mi.Caption := views[i].Name;
      mi.Tag := 3000 + i;
      mi.OnClick := @ViewPick;
      sub.Add(mi);
    end;
  end;
  b := Sender as TControl;
  p := b.ClientToScreen(Types.Point(0, b.Height));
  FGridMenu.PopUp(p.X, p.Y);
end;

function ViewsFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'views.json';
end;

function ViewToJson(const V: TSavedView): TJSONObject;
begin
  Result := TJSONObject.Create(['name', V.Name, 'cam', V.CamId, 'site', V.Site, 'siteOn', V.SiteOn, 'grid', V.Cols, 'tour', V.Tour]);
end;

function ViewFromJson(O: TJSONObject): TSavedView;
begin
  Result := Default(TSavedView);
  Result.Name := O.Get('name', '');
  Result.CamId := O.Get('cam', '');
  Result.Site := O.Get('site', '');
  Result.SiteOn := O.Get('siteOn', False);
  Result.Cols := O.Get('grid', 0);
  Result.Tour := O.Get('tour', 0);
end;

{ views.json: { "last": {…}, "views": [ {…}, … ] } – không chứa tài khoản / địa chỉ, chỉ mã thiết bị }
procedure LoadViews(out Last: TSavedView; out List: TSavedViews; out HasLast: Boolean);
var
  sl: TStringList;
  d: TJSONData;
  a: TJSONArray;
  i: Integer;
begin
  Last := Default(TSavedView);
  List := nil;
  HasLast := False;
  if not FileExists(ViewsFile) then
    Exit;
  try
    sl := TStringList.Create;
    try
      sl.LoadFromFile(ViewsFile);
      d := GetJSON(sl.Text);
    finally
      sl.Free;
    end;
  except
    Exit;
  end;
  try
    if not (d is TJSONObject) then
      Exit;
    if TJSONObject(d).Find('last') is TJSONObject then
    begin
      Last := ViewFromJson(TJSONObject(TJSONObject(d).Find('last')));
      HasLast := True;
    end;
    a := TJSONObject(d).Get('views', TJSONArray(nil));
    if a <> nil then
      for i := 0 to a.Count - 1 do
        if a[i] is TJSONObject then
        begin
          SetLength(List, Length(List) + 1);
          List[High(List)] := ViewFromJson(TJSONObject(a[i]));
        end;
  finally
    d.Free;
  end;
end;

procedure SaveViews(const Last: TSavedView; const List: TSavedViews);
var
  o: TJSONObject;
  a: TJSONArray;
  i: Integer;
begin
  o := TJSONObject.Create;
  try
    o.Add('last', ViewToJson(Last));
    a := TJSONArray.Create;
    for i := 0 to High(List) do
      a.Add(ViewToJson(List[i]));
    o.Add('views', a);
    try
      SaveTextFileSafe(ViewsFile, o.FormatJSON);   // ghi tạm rồi đổi tên – đóng app lúc mất điện không mất bố cục đã lưu
    except
    end;
  finally
    o.Free;
  end;
end;

function TLiveView.CurView(const AName: string): TSavedView;
begin
  Result := Default(TSavedView);
  Result.Name := AName;
  if (FViewCam >= 0) and (FViewCam <= High(FCams)) then
    Result.CamId := FCams[FViewCam].Id;
  Result.Site := FViewSite;
  Result.SiteOn := FViewSiteOn;
  Result.Cols := FColsSet;
  Result.Tour := FTour;
end;

procedure TLiveView.ApplyView(const V: TSavedView);
var
  ci: Integer;
begin
  ci := -1;
  if V.CamId <> '' then
  begin
    ci := CamIndexOf(FCams, V.CamId);
    if ci < 0 then
      Exit;   // thiết bị đã xoá – giữ nguyên
  end;
  FViewCam := ci;
  FViewSite := V.Site;
  FViewSiteOn := V.SiteOn and (ci < 0);
  FColsSet := V.Cols;
  FTour := V.Tour;
  FTourAt := GetTickCount64;
  FPage := 0;
  FSel := 0;
  FSolo := -1;
  Rebuild;
end;

{ menu Lưới › Bố cục: Tag 1000 = lưu bố cục hiện tại, 2000 + i = mở, 3000 + i = xoá }
procedure TLiveView.ViewPick(Sender: TObject);
var
  last: TSavedView;
  list: TSavedViews;
  has: Boolean;
  vt, i: Integer;
  nm: string;
begin
  LoadViews(last, list, has);
  vt := (Sender as TMenuItem).Tag;
  if vt = 1000 then
  begin
    nm := Format(_('Bố cục %d'), [Length(list) + 1]);
    if not InputQuery(AppName, _('Tên bố cục (VD: Cửa hàng – 9 ô):'), nm) or (Trim(nm) = '') then
      Exit;
    nm := Trim(nm);
    for i := 0 to High(list) do
      if SameText(list[i].Name, nm) then
      begin
        list[i] := CurView(nm);
        SaveViews(CurView(''), list);
        SetStatus(Format(_('Đã lưu bố cục "%s"'), [nm]));
        Exit;
      end;
    SetLength(list, Length(list) + 1);
    list[High(list)] := CurView(nm);
    SaveViews(CurView(''), list);
    SetStatus(Format(_('Đã lưu bố cục "%s"'), [nm]));
  end
  else if (vt >= 2000) and (vt - 2000 <= High(list)) then
  begin
    ApplyView(list[vt - 2000]);
    SetStatus(Format(_('Bố cục: %s'), [list[vt - 2000].Name]));
  end
  else if (vt >= 4000) and (vt - 4000 <= High(list)) then
  begin
    if not TogglePinView(list[vt - 4000].Name) then
      Info(Format(_('Trang chủ ghim tối đa %d mục – bỏ bớt ghim trước.'), [MAX_PINS]))
    else
      SetStatus(_('Đã cập nhật Xem nhanh trên trang chủ'));
  end
  else if (vt >= 3000) and (vt - 3000 <= High(list)) then
  begin
    nm := list[vt - 3000].Name;
    Delete(list, vt - 3000, 1);
    SaveViews(CurView(''), list);
    SetStatus(Format(_('Đã xoá bố cục "%s"'), [nm]));
  end;
end;

procedure TLiveView.GridPick(Sender: TObject);
var
  si: Integer;
begin
  if (Sender as TMenuItem).Tag < 0 then
  begin
    FTour := -1 - (Sender as TMenuItem).Tag;
    FTourAt := GetTickCount64;
    SetStatus(IfThen(FTour > 0, Format(_('Tự xoay trang mỗi %d giây'), [FTour]), _('Tự xoay trang: tắt')));
    Exit;
  end;
  si := -1;
  if (FSel >= 0) and (FSel <= High(FTiles)) then
    si := FTiles[FSel].Slot;
  FColsSet := (Sender as TMenuItem).Tag;
  FSolo := -1;
  Rebuild;
  if si >= 0 then
  begin
    FPage := si div PerPage;
    Rebuild;
    SelectTile(TileOfSlot(si));
  end;
end;

procedure TLiveView.PrevClick(Sender: TObject);
begin
  if FPage > 0 then
  begin
    Dec(FPage);
    Rebuild;
  end;
end;

procedure TLiveView.NextClick(Sender: TObject);
begin
  if FPage < PageCount - 1 then
  begin
    Inc(FPage);
    Rebuild;
  end;
end;

{ ───────── chụp ảnh / ghi hình / xem lại ───────── }

procedure TLiveView.WorkSnap;
begin
  if not Snapshot(FSnapUrl, FSnapFile, FSnapErr) then
    raise Exception.Create(FSnapErr);
end;

procedure TLiveView.SnapDone(Ok: Boolean; const Err: string);
begin
  if Ok then
  begin
    SetStatus(_('Đã chụp: ') + FSnapFile);
    RecentAdd(mdRec, FSnapFile);
  end
  else
    Fail(Err);
end;

procedure TLiveView.SnapClick(Sender: TObject);
var
  sl: TSlot;
begin
  if not SelSlot(sl) or (FTiles[FSel].Url = '') then
  begin
    Info(_('Chọn một ô camera đang xem được trước.'));
    Exit;
  end;
  FSnapUrl := SlotUrl(sl, True);
  FSnapFile := IncludeTrailingPathDelimiter(SlotDir(sl)) + 'snap_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', Now) + '.jpg';
  RunWork(@WorkSnap, Format(_('Đang chụp ảnh %s'), [SlotTitle(sl, True)]), @SnapDone);
end;

procedure TLiveView.ToggleRec(const Sl: TSlot);
var
  r: TCamRecorder;
  err: string;
begin
  r := RecOf(Sl);
  if (r <> nil) and r.Running then
  begin
    // dừng ghi khi đang khoá mức "chỉ xem" cần mật khẩu (nhân viên không tắt được ghi hình)
    if not RequireAdmin(_('Dừng ghi hình.')) then
      Exit;
    LogActivity('rec-stop', SlotTitle(Sl, True));   {noi18n}
    FRecs.Delete(FRecs.IndexOf(SlotKey(Sl)));
    SetStatus(Format(_('Đã dừng ghi %s'), [SlotTitle(Sl, True)]));
  end
  else
  begin
    if r <> nil then
      FRecs.Delete(FRecs.IndexOf(SlotKey(Sl)));
    if FEvRec.IndexOfName(SlotKey(Sl)) >= 0 then
      FEvRec.Delete(FEvRec.IndexOfName(SlotKey(Sl)));
    r := TCamRecorder.Create;
    if not r.Start(SlotUrl(Sl, True), SlotDir(Sl), err) then
    begin
      r.Free;
      Fail(err);
      Exit;
    end;
    FRecs.AddObject(SlotKey(Sl), r);
    SetStatus(Format(_('Đang ghi %s → %s'), [SlotTitle(Sl, True), SlotDir(Sl)]));
  end;
  UpdateButtons;
  FGrid.Invalidate;
end;

procedure TLiveView.RecClick(Sender: TObject);
var
  sl: TSlot;
begin
  if not SelSlot(sl) or (FTiles[FSel].Url = '') then
  begin
    Info(_('Chọn một ô camera đang xem được trước.'));
    Exit;
  end;
  ToggleRec(sl);
end;

procedure TLiveView.OpenFull;
var
  sl: TSlot;
  err: string;
begin
  if not SelSlot(sl) or (FTiles[FSel].Url = '') then
    Exit;
  if not OpenFullView(SlotUrl(sl, True), SlotTitle(sl, True) + ' – ' + AppName, err) then
    Fail(err);
end;

procedure TLiveView.FullClick(Sender: TObject);
begin
  OpenFull;
end;

function AskStart(var T0: TDateTime; var Mins: Integer): Boolean;
var
  v: string;
  fs: TFormatSettings;
begin
  Result := False;
  v := FormatDateTime('yyyy-mm-dd hh:nn', T0);
  if not AskText(AppName, _('Xem lại từ thời điểm (năm-tháng-ngày giờ:phút, theo giờ của đầu ghi):'), v) then
    Exit;
  fs := DefaultFormatSettings;
  fs.DateSeparator := '-';
  fs.ShortDateFormat := 'yyyy-mm-dd';
  fs.TimeSeparator := ':';
  if not TryStrToDateTime(Trim(v), T0, fs) then
  begin
    MessageDlg(AppName, _('Thời gian không hợp lệ.'), mtError, [mbOK], 0);
    Exit;
  end;
  v := IntToStr(Mins);
  if not AskText(AppName, _('Độ dài (phút):'), v) then
    Exit;
  Mins := Max(1, Min(24 * 60, StrToIntDef(Trim(v), Mins)));
  Result := True;
end;

procedure TLiveView.CutDone(Ok: Boolean; const Err: string);
begin
  if Ok then
  begin
    SetStatus(_('Đã tải đoạn ghi: ') + FCutFile);
    RecentAdd(mdRec, FCutFile);
  end
  else
  begin
    SysUtils.DeleteFile(FCutFile);   // tệp dở (đã dừng / lỗi)
    Fail(FriendlyErr(Err));
  end;
end;

procedure TLiveView.Playback(const Sl: TSlot; SaveToFile: Boolean);
var
  t0: TDateTime;
  mins: Integer;
  url, err: string;
  c: TCamera;
begin
  c := FCams[Sl.Cam];
  if not CanPlayback(c) then
  begin
    Info(_('Xem lại qua RTSP hiện hỗ trợ đầu ghi / camera Hikvision, Ezviz, Dahua, Imou, KBVision, Uniview có địa chỉ IP. Hãng khác: dùng phần mềm của hãng hoặc thẻ nhớ.'));
    Exit;
  end;
  t0 := IncHour(Now, -1);
  mins := IfThen(SaveToFile, 5, 60);
  if not AskStart(t0, mins) then
    Exit;
  url := PlaybackUrl(c, Sl.Ch, t0, IncMinute(t0, mins));
  if SaveToFile then
  begin
    if not FFmpegReady then
    begin
      Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
      Exit;
    end;
    FCutUrl := url;
    FCutSec := mins * 60;
    FCutFile := IncludeTrailingPathDelimiter(SlotDir(Sl)) + 'playback_' + FormatDateTime('yyyy-mm-dd_hh-nn', t0) + '.mp4';
    ForceDirectories(SlotDir(Sl));
    // TFFTask: có tiến độ % và dừng được (bấm dòng trạng thái) – đoạn dài tới 24 giờ không bắt đóng app phải chờ
    RunFF(['-hide_banner', '-y', '-rtsp_transport', 'tcp', '-timeout', '15000000', '-i', FCutUrl,
      '-t', IntToStr(FCutSec), '-map', '0:v:0', '-map', '0:a:0?', '-c:v', 'copy', '-c:a', 'aac', '-movflags', '+faststart', FCutFile],
      FCutSec, Format(_('Đang tải đoạn ghi %s'), [SlotTitle(Sl, True)]), @CutDone);
  end
  else if not OpenFullView(url, SlotTitle(Sl, True) + ' · ' + FormatDateTime('yyyy-mm-dd hh:nn', t0) + ' – ' + AppName, err) then
    Fail(err);
end;

procedure TLiveView.PlaybackClick(Sender: TObject);
var
  sl: TSlot;
begin
  if not SelSlot(sl) then
  begin
    Info(_('Chọn một ô camera trước.'));
    Exit;
  end;
  Playback(sl, False);
end;

procedure TLiveView.OverviewClick(Sender: TObject);
var
  errs: TStringList;
  i, n: Integer;
begin
  errs := TStringList.Create;
  try
    for i := 0 to High(FTiles) do
      if (FTiles[i].Slot >= 0) and (FTiles[i].Stream <> nil) and
        (FTiles[i].Stream.State in [ssRetry, ssAuth, ssError]) and (FTiles[i].Stream.ErrText <> '') then
        errs.Add(SlotTitle(FSlots[FTiles[i].Slot], True) + ': ' + FTiles[i].Stream.ErrText);
    n := 0;
    for i := 0 to FRecs.Count - 1 do
      if (FRecs.Objects[i] <> nil) and TCamRecorder(FRecs.Objects[i]).Running then
        Inc(n);
    ShowOverview(GetParentForm(Self), FCams, n, OutRoot, errs);
  finally
    errs.Free;
  end;
end;

procedure TLiveView.FolderClick(Sender: TObject);
var
  sl: TSlot;
  d: string;
begin
  if not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  if SelSlot(sl) and DirectoryExists(SlotDir(sl)) then
    d := SlotDir(sl)
  else
    d := OutRoot;
  ForceDirectories(d);
  OpenInShell(d);
end;

{ ───────── menu chuột phải ô ───────── }

procedure TLiveView.TileMenu(I: Integer; X, Y: Integer);
var
  sl: TSlot;
  c: TCamera;
  r: TCamRecorder;
  icons: array of string;


  procedure It(const Cap, AIcon: string; Act: Integer; En: Boolean = True; Chk: Boolean = False);
  var
    mi: TMenuItem;
  begin
    mi := TMenuItem.Create(FTileMenu);
    mi.Caption := Cap;
    mi.Tag := Act;
    mi.Enabled := En;
    mi.Checked := Chk;
    mi.OnClick := @TileMenuPick;
    FTileMenu.Items.Add(mi);
    SetLength(icons, Length(icons) + 1);
    icons[High(icons)] := AIcon;
  end;

begin
  if FKiosk then
    Exit;
  if (I < 0) or (FTiles[I].Slot < 0) then
    Exit;
  sl := FSlots[FTiles[I].Slot];
  c := FCams[sl.Cam];
  r := RecOf(sl);
  FMenuSlot := FTiles[I].Slot;
  FreeAndNil(FTileMenu);
  FTileMenu := TTccPopup.Create(Self);
  icons := nil;
  It(_('Toàn màn hình (cửa sổ riêng)'), 'maximize', TA_FULL, FTiles[I].Url <> '');
  It(IfThen(FSolo >= 0, _('Thu về lưới'), _('Phóng to trong lưới')), 'grid-2x2', TA_SOLO);
  It(_('Điều khiển PTZ…'), 'move', TA_PTZ, c.Host <> '');
  It(_('Luồng chính (nét)'), 'monitor-play', TA_MAIN, PerPage > 1, (PerPage = 1) or (FMainOn.IndexOf(SlotKey(sl)) >= 0));
  It('-', '', 0);
  It(_('Chụp ảnh'), 'camera', TA_SNAP, FTiles[I].Url <> '');
  It(IfThen((r <> nil) and r.Running, _('Dừng ghi'), _('Ghi hình')), IfThen((r <> nil) and r.Running, 'square', 'circle-dot'), TA_REC, FTiles[I].Url <> '');
  It(_('Xem lại trên đầu ghi…'), 'history', TA_PLAY, CanPlayback(c));
  It(_('Tải đoạn ghi về máy…'), 'download', TA_CUT, CanPlayback(c));
  It(_('Mở thư mục ghi'), 'folder-open', TA_DIR);
  It('-', '', 0);
  It(_('Thông tin & chất lượng luồng'), 'gauge', TA_INFO, FTiles[I].Url <> '');
  It(_('Kết nối lại'), 'refresh-cw', TA_RECON, FTiles[I].Url <> '');
  It(_('Đổi tên kênh…'), 'text-cursor-input', TA_RENAME, IsNvr(c));
  It(_('Ẩn kênh khỏi lưới'), 'eye-off', TA_HIDE, IsNvr(c));
  It(_('Sao chép đường dẫn (không mật khẩu)'), 'copy', TA_COPY, FTiles[I].Url <> '');
  It('-', '', 0);
  It(IfThen(PinIndexChan(LoadPins, c.Id, sl.Ch) >= 0, _('Bỏ ghim khỏi trang chủ'), _('Ghim lên trang chủ')), 'pin', TA_PIN);
  It(_('Kênh riêng tư (Pro)'), 'eye-off', TA_PRIV, True, ChanPrivate(c, sl.Ch));
  It('-', '', 0);
  It(_('Sửa thiết bị…'), 'pencil', TA_EDIT);
  It(_('Mở trang quản trị'), 'external-link', TA_WEB, c.Host <> '');
  FTileMenu.SetIcons(icons);
  FTileMenu.PopUp(X, Y);
end;

procedure TLiveView.TileMenuPick(Sender: TObject);
begin
  DoTileAction((Sender as TMenuItem).Tag);
end;

{ 1.0 – cố vấn chất lượng luồng: ffprobe + chạy thử 10 giây (chép nguyên, không giải mã) → FPS thật, bitrate, lỗi, nhận xét. Chỉ đọc. }
procedure TLiveView.WorkInfo;
var
  q: TQualityReport;
  i: Integer;
begin
  q := CheckQuality(FInfoUrl, 10);
  if not q.Ok then
    raise Exception.Create(q.Err);
  FInfoText := Format(_('Mã hóa: %s · %d×%d · %s khung hình/giây'), [q.Codec, q.Width, q.Height, FormatFloat('0.#', q.NominalFps)]);
  if q.Audio <> '' then
    FInfoText := FInfoText + ' · ' + _('có tiếng') + ' (' + q.Audio + ')';
  FInfoText := FInfoText + LineEnding + Format(_('Đo trong %.0f giây: %.1f khung hình/giây · %.0f kbps · %d lỗi luồng'),
    [q.Seconds, q.MeasuredFps, q.Kbps, q.Errors], DotFmt) + LineEnding;
  for i := 0 to High(q.Findings) do
    FInfoText := FInfoText + LineEnding + '• ' + q.Findings[i];
end;

procedure TLiveView.InfoDone(Ok: Boolean; const Err: string);
begin
  if Ok then
    Info(FInfoText + LineEnding + MaskUrl(FInfoUrl))
  else
    Fail(Err);
end;

procedure TLiveView.DoTileAction(Act: Integer);
var
  sl: TSlot;
  key: string;
  k, ti: Integer;
begin
  if (FMenuSlot < 0) or (FMenuSlot > High(FSlots)) then
    Exit;
  sl := FSlots[FMenuSlot];
  ti := TileOfSlot(FMenuSlot);
  if ti >= 0 then
    FSel := ti;
  key := SlotKey(sl);
  // khoá mức "chỉ xem": xem lại / tải đoạn ghi, thư mục ghi, đổi tên / ẩn / riêng tư, sửa thiết bị, trang quản trị cần mật khẩu
  if (Act in [TA_PLAY, TA_CUT, TA_DIR, TA_RENAME, TA_HIDE, TA_COPY, TA_EDIT, TA_WEB, TA_PRIV]) and
    not RequireAdmin(_('Việc này cần quyền quản trị tCamKit.')) then
    Exit;
  case Act of
    TA_PIN:
      begin
        if not TogglePinChan(FCams[sl.Cam].Id, sl.Ch) then
          Info(Format(_('Trang chủ ghim tối đa %d mục – bỏ bớt ghim trước.'), [MAX_PINS]))
        else
          SetStatus(_('Đã cập nhật Xem nhanh trên trang chủ'));
        Exit;
      end;
    TA_PRIV:
      begin
        if not ProActive then
        begin
          Info(_('Kênh riêng tư là tính năng Pro.'));
          Exit;
        end;
        if not LockEnabled then
        begin
          Info(_('Đặt khoá app trước (Cài đặt › Bảo mật) – kênh riêng tư chỉ hiện khi đã mở khoá.'));
          Exit;
        end;
        SetChanPrivate(FCams[sl.Cam], sl.Ch, not ChanPrivate(FCams[sl.Cam], sl.Ch));
        LogActivity(IfThen(ChanPrivate(FCams[sl.Cam], sl.Ch), 'private-on', 'private-off'), SlotTitle(sl, True));   {noi18n}
        SaveList;
        Exit;
      end;
    TA_FULL: OpenFull;
    TA_SOLO: ToggleSolo;
    TA_PTZ: ShowPtz(GetParentForm(Self), FCams[sl.Cam], sl.Ch, SlotTitle(sl, True));
    TA_MAIN:
      begin
        k := FMainOn.IndexOf(key);
        if k >= 0 then
          FMainOn.Delete(k)
        else
          FMainOn.Add(key);
        Rebuild;
      end;
    TA_SNAP: SnapClick(nil);
    TA_REC: ToggleRec(sl);
    TA_PLAY: Playback(sl, False);
    TA_CUT: Playback(sl, True);
    TA_DIR: FolderClick(nil);
    TA_INFO:
      begin
        FInfoUrl := SlotUrl(sl, (PerPage = 1) or (FMainOn.IndexOf(key) >= 0));
        RunWork(@WorkInfo, _('Đang đo chất lượng luồng (10 giây)…'), @InfoDone);
      end;
    TA_RECON:
      if ti >= 0 then
      begin
        BuryStream(FTiles[ti].Stream);
        FTiles[ti].Url := '';   // Rebuild tạo luồng mới
        Rebuild;
      end;
    TA_RENAME: RenameChannel(sl.Cam, sl.Ch);
    TA_HIDE:
      begin
        SetChanHidden(FCams[sl.Cam], sl.Ch, True);
        SaveList;
        FSolo := -1;
        FillTree;
        Rebuild;
      end;
    TA_COPY:
      begin
        Clipboard.AsText := MaskUrl(StreamUrlCh(FCams[sl.Cam], sl.Ch, True));
        SetStatus(_('Đã sao chép đường dẫn (mật khẩu đã ẩn).'));
      end;
    TA_EDIT:
      begin
        FMenuCam := sl.Cam;
        FMenuCh := 0;
        DoDeviceAction(DA_EDIT);
      end;
    TA_WEB: OpenInShell('http://' + FCams[sl.Cam].Host + '/');
  end;
end;

procedure TLiveView.RenameChannel(CamIdx, Ch: Integer);
var
  v: string;
begin
  if (CamIdx < 0) or not IsNvr(FCams[CamIdx]) then
    Exit;
  v := ChanName(FCams[CamIdx], Ch);
  if not AskText(AppName, Format(_('Tên kênh %d (VD: Cổng trước, Kho, Quầy thu ngân):'), [Ch]), v) then
    Exit;
  SetChanName(FCams[CamIdx], Ch, v);
  SaveList;
  FillTree;
  FGrid.Invalidate;
end;

{ chọn kênh hiển thị – danh sách tích (kênh bỏ tích = ẩn khỏi lưới) }
type
  TPickHelper = class
    Form: TForm;
    List: TCheckListBox;
    procedure AllClick(Sender: TObject);
    procedure NoneClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  end;

procedure TPickHelper.AllClick(Sender: TObject);
begin
  List.CheckAll(cbChecked, False, False);
end;

procedure TPickHelper.NoneClick(Sender: TObject);
begin
  List.CheckAll(cbUnchecked, False, False);
end;

procedure TPickHelper.OkClick(Sender: TObject);
begin
  Form.ModalResult := mrOk;
end;

procedure TPickHelper.CancelClick(Sender: TObject);
begin
  Form.ModalResult := mrCancel;
end;

procedure TLiveView.PickChannels(CamIdx: Integer);
var
  f: TForm;
  lb: TCheckListBox;
  ft: TPanel;
  h: TPickHelper;
  k, ch: Integer;
  c: TCamera;

  function FootBtn(const Cap: string; K_: TBtnKind; Ev: TNotifyEvent): TTccButton;
  begin
    Result := TTccButton.Create(f);
    Result.Parent := ft;
    Result.Kind := K_;
    Result.Caption := Cap;
    Result.FitWidth;
    Result.Height := S(36);
    Result.Top := S(12);
    Result.OnClick := Ev;
  end;

var
  bAll, bNone, bOk, bCancel: TTccButton;
begin
  if (CamIdx < 0) or not IsNvr(FCams[CamIdx]) then
    Exit;
  c := FCams[CamIdx];
  f := TForm.CreateNew(nil);
  h := TPickHelper.Create;
  try
    f.Caption := _('Chọn kênh hiển thị') + ' – ' + c.Name;
    f.Position := poOwnerFormCenter;
    f.BorderStyle := bsSizeable;
    f.Font.Name := UIFontBody;
    f.Font.Size := FS(9);
    f.Color := clWhite;
    f.ClientWidth := S(440);
    f.ClientHeight := Min(S(560), Screen.WorkAreaHeight - S(80));
    ft := TPanel.Create(f);
    ft.Parent := f;
    ft.Align := alBottom;
    ft.Height := S(60);
    ft.BevelOuter := bvNone;
    ft.Color := ClrSoft;
    lb := TCheckListBox.Create(f);
    lb.Parent := f;
    lb.Align := alClient;
    lb.BorderSpacing.Around := S(12);
    lb.Font.Color := ClrMy;
    for k := 0 to ChanCount(c) - 1 do
    begin
      ch := ChanNo(c, k);
      lb.Items.Add(Format('%d · %s', [ch, ChanName(c, ch)]));
      lb.Checked[k] := not ChanHidden(c, ch);
    end;
    h.Form := f;
    h.List := lb;
    bAll := FootBtn(_('Chọn hết'), bkLight, @h.AllClick);
    bAll.Left := S(12);
    bNone := FootBtn(_('Bỏ hết'), bkLight, @h.NoneClick);
    bNone.Left := bAll.Left + bAll.Width + S(8);
    bOk := FootBtn(_('Lưu'), bkPrimary, @h.OkClick);
    bOk.Upper := True;
    bOk.Left := ft.ClientWidth - bOk.Width - S(12);
    bCancel := FootBtn(_('Hủy'), bkGhost, @h.CancelClick);
    bCancel.Left := bOk.Left - bCancel.Width - S(8);
    if f.ShowModal = mrOk then
    begin
      for k := 0 to ChanCount(c) - 1 do
        SetChanHidden(FCams[CamIdx], ChanNo(c, k), not lb.Checked[k]);
      SaveList;
      FillTree;
      FSolo := -1;
      Rebuild;
    end;
  finally
    h.Free;
    f.Free;
  end;
end;

{ ───────── dò kênh ───────── }

function TLiveView.DetUrl(Ch: Integer): string;
begin
  Result := StreamUrlCh(FDetCam, Ch, False);
end;

procedure TLiveView.WorkDetect;
var
  e: string;
begin
  FDetNames := nil;
  FDetFound := nil;
  if not ApiChannels(FDetCam, FDetNames, FDetSrc, e) then
  begin
    FDetNames := nil;
    FDetFound := DetectChannels(@DetUrl, FDetCam.Chans, FDetProg, FDetCancel);
  end;
end;

procedure TLiveView.DetectDone(Ok: Boolean; const Err: string);
var
  i, last, n: Integer;
  c: TCamera;
begin
  if not Ok then
  begin
    Fail(Err);
    Exit;
  end;
  if (FDetIdx < 0) or (FDetIdx > High(FCams)) or (FCams[FDetIdx].Id <> FDetCam.Id) then
    Exit;
  if Length(FDetNames) > 0 then
  begin
    c := FCams[FDetIdx];
    if Length(FDetNames) > 1 then
      c.Chans := Length(FDetNames)
    else
      c.Chans := 0;
    for i := 0 to High(FDetNames) do
      if (FDetNames[i] <> '') and (ChanName(c, i + 1) = Format(_('Kênh %d'), [i + 1])) then
        SetChanName(c, i + 1, FDetNames[i]);
    StopAll;
    FCams[FDetIdx] := c;
    SaveList;
    FViewCam := FDetIdx;
    FillTree;
    Rebuild;
    Info(Format(_('Đầu ghi có %d kênh (đọc qua %s), đã lấy tên kênh.'), [Length(FDetNames), FDetSrc]));
    Exit;
  end;
  last := 0;
  n := 0;
  for i := 0 to High(FDetFound) do
    if FDetFound[i] then
    begin
      last := i + 1;
      Inc(n);
    end;
  if last = 0 then
  begin
    Fail(_('Không kênh nào trả về hình (kiểm tra tài khoản, mật khẩu, RTSP).'));
    Exit;
  end;
  c := FCams[FDetIdx];
  if last > 1 then
    c.Chans := last
  else
    c.Chans := 0;
  // kênh trống (chưa gắn camera) giữa chừng → ẩn khỏi lưới; hiện lại bằng Chọn kênh hiển thị
  c.ChHide := nil;
  for i := 0 to last - 1 do
    if not FDetFound[i] then
      SetChanHidden(c, i + 1, True);
  StopAll;
  FCams[FDetIdx] := c;
  SaveList;
  FViewCam := FDetIdx;
  FillTree;
  Rebuild;
  Info(Format(_('Tìm thấy %d kênh có hình (kênh cao nhất: %d). Kênh không có hình được ẩn khỏi lưới.'), [n, last]));
end;

procedure TLiveView.StartDetect(CamIdx: Integer);
var
  v: string;
begin
  if Busy or (CamIdx < 0) then
    Exit;
  v := IntToStr(Max(16, FCams[CamIdx].Chans));
  if not AskText(AppName, _('Dò tối đa bao nhiêu kênh? (đầu ghi 4 / 8 / 16 / 32 kênh)'), v) then
    Exit;
  FDetCam := FCams[CamIdx];
  FDetCam.Chans := Max(1, Min(MAX_CHANS, StrToIntDef(Trim(v), 16)));
  FDetIdx := CamIdx;
  FDetCancel := False;
  FDetProg := 0;
  RunWork(@WorkDetect, Format(_('Đang dò kênh %s'), [FCams[CamIdx].Name]), @DetectDone);
end;

{ ───────── khác ───────── }

procedure TLiveView.OpenFile(const FN: string);
begin
  if FileKindOf(FN) = fkCamList then
    ImportFile(FN);
end;

function TLiveView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
var
  n: Integer;
begin
  Result := True;
  if (Key = VK_ESCAPE) and (FSolo >= 0) then
  begin
    ToggleSolo;
    Exit;
  end;
  n := Max(1, FCols);
  if (Shift = []) and (Key >= Ord('1')) and (Key <= Ord('9')) then
  begin
    FColsSet := KEY_LAYOUTS[Key - Ord('0')];
    FSolo := -1;
    FPage := 0;
    Rebuild;
    Exit;
  end;
  case Key of
    VK_RETURN: if ssCtrl in Shift then OpenFull else ToggleSolo;
    VK_F11: OpenFull;
    VK_F5: begin StopAll; Rebuild; end;
    VK_PRIOR: PrevClick(nil);
    VK_NEXT: NextClick(nil);
    VK_LEFT: if FSel > 0 then SelectTile(FSel - 1);
    VK_RIGHT: if FSel < High(FTiles) then SelectTile(FSel + 1);
    VK_UP: if FSel - n >= 0 then SelectTile(FSel - n);
    VK_DOWN: if FSel + n <= High(FTiles) then SelectTile(FSel + n);
  else
    Result := inherited HandleKey(Key, Shift);
  end;
end;

function TLiveView.CanLeave: Boolean;
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to FRecs.Count - 1 do
    if TCamRecorder(FRecs.Objects[i]).Running then
      Inc(n);
  Result := (n = 0) or (MessageDlg(AppName, Format(_('Đang ghi hình %d camera – vẫn ghi tiếp khi rời màn hình này. Tiếp tục?'), [n]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes);
  Result := Result and inherited CanLeave;
end;

end.
