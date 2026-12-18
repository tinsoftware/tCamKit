{ tCamKit – tLive: xem trực tiếp nhiều camera trên một lưới (1 / 4 / 9 / 16 ô, chia trang).
  Mỗi ô một TCamStream (ffmpeg → MJPEG, luồng phụ khi lưới nhiều ô, luồng chính khi 1 ô); chỉ camera đang hiện mới kết nối.
  Bấm chọn ô · bấm đúp / Enter xem toàn màn hình (ffplay) · Chụp ảnh (luồng chính, độ phân giải gốc) · Ghi hình (MP4 15 phút
  một tệp vào <Video>/tCamKit/<tên camera>). Danh sách camera: DataDir/cameras.json (tcc_cams). }
unit tcc_live;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, Forms, Dialogs, LCLType, Menus, Types,
  tcc_ui, tcc_menu, tcc_modes, tcc_view, tcc_cams, tcc_stream;

type
  TTile = record
    Cam: Integer;          // chỉ số trong FCams, -1 = ô trống
    Stream: TCamStream;
    Seq: Integer;
    Bmp: TBitmap;
    FrameW, FrameH: Integer;
  end;

  TLiveView = class;

  { TLiveGrid – vẽ các ô camera }
  TLiveGrid = class(TCustomControl)
  private
    FView: TLiveView;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure DblClick; override;
  public
    function TileRect(I: Integer): TRect;
    function TileAt(X, Y: Integer): Integer;
  end;

  TLiveView = class(TModeView)
  private
    FCams: TCameras;
    FTiles: array of TTile;
    FGrid: TLiveGrid;
    FCols: Integer;            // 1, 2, 3, 4
    FPage: Integer;
    FSel: Integer;             // ô đang chọn
    FRec: array of TCamRecorder;   // theo chỉ số camera
    FTimer: TTimer;
    FGridMenu: TTccPopup;
    FSnapUrl, FSnapFile, FSnapErr: string;
    BtnRec, BtnPrev, BtnNext: TTccButton;
    procedure LoadList;
    procedure Rebuild;
    procedure StopAll;
    procedure Tick(Sender: TObject);
    function SelCam: Integer;
    function PageCount: Integer;
    function OutRoot: string;
    function CamBlocked(const C: TCamera): string;
    procedure AddClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure GridClick(Sender: TObject);
    procedure GridPick(Sender: TObject);
    procedure PrevClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure SnapClick(Sender: TObject);
    procedure RecClick(Sender: TObject);
    procedure FullClick(Sender: TObject);
    procedure ImportClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    procedure WorkSnap;
    procedure SnapDone(Ok: Boolean; const Err: string);
    procedure StartLive(Sender: TObject);
    procedure UpdateButtons;
    procedure ImportFile(const FN: string);
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    destructor Destroy; override;
    procedure OpenFile(const FN: string); override;
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
    function CanLeave: Boolean; override;
    procedure SelectTile(I: Integer);
    procedure OpenFull;
    { thêm camera đã chuẩn bị sẵn (từ tScan) – mở hộp thoại để người dùng kiểm tra rồi lưu }
    procedure AddPrepared(const C: TCamera);
    { kiểm thử (TCC_DLG=cam): Sửa camera đầu tiên, chưa có thì Thêm camera }
    procedure TestEditFirst;
  end;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_tools, tcc_camdlg, tcc_recent;

const
  GRID_COLS: array[0..3] of Integer = (1, 2, 3, 4);

{ ───────── TLiveGrid ───────── }

function TLiveGrid.TileRect(I: Integer): TRect;
var
  c, w, h, gap: Integer;
begin
  c := FView.FCols;
  gap := S(4);
  w := (ClientWidth - gap * (c + 1)) div c;
  h := (ClientHeight - gap * (c + 1)) div c;
  Result := Types.Rect(gap + (I mod c) * (w + gap), gap + (I div c) * (h + gap), 0, 0);
  Result.Right := Result.Left + w;
  Result.Bottom := Result.Top + h;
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
begin
  inherited MouseDown(Button, Shift, X, Y);
  SetFocus;
  FView.SelectTile(TileAt(X, Y));
end;

procedure TLiveGrid.DblClick;
begin
  inherited DblClick;
  FView.OpenFull;
end;

procedure TLiveGrid.Paint;
var
  i, ci, tw, th, dw, dh: Integer;
  r, d: TRect;
  t: TTile;
  c: TCamera;
  msg, camName: string;
  st: TStreamState;
  ts: TTextStyle;
begin
  Canvas.Brush.Color := HexToColor('#0B1220');
  Canvas.FillRect(ClientRect);
  if Length(FView.FCams) = 0 then
  begin
    Canvas.Font.Name := UIFontHead;
    Canvas.Font.Size := FS(14);
    Canvas.Font.Style := [fsBold];
    Canvas.Font.Color := clWhite;
    ts := Canvas.TextStyle;
    ts.Alignment := taCenter;
    ts.Layout := tlCenter;
    ts.Wordbreak := True;
    ts.SingleLine := False;
    r := Types.Rect(S(40), 0, ClientWidth - S(40), ClientHeight div 2);
    Canvas.Brush.Style := bsClear;
    Canvas.TextRect(r, r.Left, r.Top, _('Chưa có camera nào'), ts);
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Style := [];
    Canvas.Font.Size := FS(10);
    Canvas.Font.Color := HexToColor('#94A3B8');
    r := Types.Rect(S(40), ClientHeight div 2 - S(10), ClientWidth - S(40), ClientHeight div 2 + S(80));
    ts.Layout := tlTop;
    Canvas.TextRect(r, r.Left, r.Top, _('Bấm Thêm camera, kéo thả danh sách camera (.tcc, .m3u, .csv, tệp xuất thiết bị Dahua .xml) vào đây, hoặc sang tScan để dò camera trong mạng.'), ts);
    Canvas.Brush.Style := bsSolid;
    Exit;
  end;
  for i := 0 to High(FView.FTiles) do
  begin
    r := TileRect(i);
    t := FView.FTiles[i];
    Canvas.Brush.Color := HexToColor('#111827');
    Canvas.FillRect(r);
    ci := t.Cam;
    if ci < 0 then
      Continue;
    c := FView.FCams[ci];
    // hình – giữ tỉ lệ, căn giữa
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
      Canvas.StretchDraw(d, t.Bmp);
    end;
    // trạng thái
    msg := FView.CamBlocked(c);
    if (msg = '') and (t.Stream <> nil) then
    begin
      st := t.Stream.State;
      if (t.Bmp = nil) or (st in [ssRetry, ssAuth, ssError]) then
        case st of
          ssConnecting: msg := _('Đang kết nối…');
          ssRetry: msg := t.Stream.ErrText + ' ' + _('Đang thử lại…');
          ssAuth: msg := t.Stream.ErrText;
          ssError: msg := t.Stream.ErrText;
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
      InflateRect(d, -S(14), -S(14));
      Canvas.TextRect(d, d.Left, d.Top, msg, ts);
    end;
    // tên camera trên dải tối
    camName := c.Name;
    Canvas.Font.Name := UIFontBody;
    Canvas.Font.Size := FS(9);
    Canvas.Font.Style := [fsBold];
    Canvas.Brush.Style := bsSolid;
    Canvas.Brush.Color := ClrMy;   // tên camera là dữ liệu cá nhân – nền xanh lá
    d := Types.Rect(r.Left, r.Top, Min(r.Right, r.Left + Canvas.TextWidth(camName) + S(20)), r.Top + Canvas.TextHeight('Ag') + S(8));
    Canvas.FillRect(d);
    Canvas.Font.Color := clWhite;
    Canvas.Brush.Style := bsClear;
    Canvas.TextOut(d.Left + S(8), d.Top + S(4), camName);
    // đang ghi hình
    if (ci <= High(FView.FRec)) and (FView.FRec[ci] <> nil) and FView.FRec[ci].Running then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := HexToColor(HexLive);
      Canvas.Pen.Color := HexToColor(HexLive);
      Canvas.Ellipse(r.Right - S(56), r.Top + S(9), r.Right - S(46), r.Top + S(19));
      Canvas.Brush.Style := bsClear;
      Canvas.Font.Color := clWhite;
      Canvas.TextOut(r.Right - S(42), r.Top + S(5), 'REC');   {noi18n}
    end;
    // ô đang chọn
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
  b: TTccButton;
begin
  inherited Create(AOwner, AMode);
  AddBtn(_('Thêm camera'), 'plus', bkPrimary, @AddClick);
  AddBtn(_('Sửa'), 'pencil', bkLight, @EditClick);
  AddBtn(_('Xóa'), 'trash-2', bkLight, @DelClick);
  AddGap;
  b := AddBtn(_('Lưới'), 'grid-2x2', bkLight, @GridClick);
  b.Hint := _('Số ô trên lưới: 1, 4, 9, 16');
  BtnPrev := AddBtn(_('Trang trước'), 'chevron-left', bkLight, @PrevClick, True);
  BtnNext := AddBtn(_('Trang sau'), 'chevron-right', bkLight, @NextClick, True);
  AddGap;
  AddBtn(_('Chụp ảnh'), 'camera', bkLight, @SnapClick);
  BtnRec := AddBtn(_('Ghi hình'), 'circle-dot', bkLight, @RecClick);
  AddBtn(_('Toàn màn hình'), 'maximize', bkLight, @FullClick);
  AddGap;
  AddBtn(_('Nhập danh sách'), 'file-down', bkLight, @ImportClick);
  AddBtn(_('Xuất danh sách'), 'file-up', bkLight, @ExportClick);
  AddBtn(_('Thư mục ghi'), 'folder-open', bkLight, @FolderClick);

  FGrid := TLiveGrid.Create(Self);
  FGrid.FView := Self;
  FGrid.Parent := Work;
  FGrid.Align := alClient;
  FGrid.DoubleBuffered := True;
  FGrid.TabStop := True;

  FCols := 2;
  FSel := 0;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 120;
  FTimer.OnTimer := @Tick;
  LoadList;
  NeedFF(@StartLive);
end;

destructor TLiveView.Destroy;
var
  i: Integer;
begin
  FTimer.Enabled := False;
  StopAll;
  for i := 0 to High(FRec) do
    FreeAndNil(FRec[i]);
  inherited Destroy;
end;

function TLiveView.OutRoot: string;
begin
  Result := DefaultOutputDir;
end;

function TLiveView.CamBlocked(const C: TCamera): string;
begin
  Result := '';
  if (C.Host = '') and (C.Url = '') and (C.Serial <> '') then
    Result := _('Thiết bị P2P – cần địa chỉ IP trong mạng nội bộ để xem bằng RTSP. Bấm Sửa để nhập.')
  else if (C.User <> '') and (C.Pass = '') then
    Result := _('Cần nhập mật khẩu – bấm Sửa.')
  else if StreamUrl(C, True) = '' then
    Result := _('Chưa có đường dẫn luồng – bấm Sửa.');
end;

procedure TLiveView.LoadList;
begin
  FCams := LoadCams;
  if CamsLocked then
    Info(_('Không mở được danh sách camera đã lưu: tệp được mã hóa trên máy khác hoặc khoá mã hóa (cam.key) đã mất. Tệp cũ được giữ lại; thêm lại camera để dùng tiếp.'));
  SetLength(FRec, Length(FCams));
  FPage := 0;
  Rebuild;
end;

function TLiveView.PageCount: Integer;
var
  n: Integer;
begin
  n := FCols * FCols;
  Result := Max(1, (Length(FCams) + n - 1) div n);
end;

procedure TLiveView.StopAll;
var
  i: Integer;
begin
  for i := 0 to High(FTiles) do
  begin
    if FTiles[i].Stream <> nil then
      FTiles[i].Stream.Stop;
  end;
  for i := 0 to High(FTiles) do
  begin
    FreeAndNil(FTiles[i].Stream);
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
  n, i, ci: Integer;
  url: string;
  c: TCamera;
begin
  StopAll;
  n := FCols * FCols;
  if FPage >= PageCount then
    FPage := PageCount - 1;
  SetLength(FTiles, n);
  for i := 0 to n - 1 do
  begin
    FTiles[i] := Default(TTile);
    ci := FPage * n + i;
    if ci <= High(FCams) then
    begin
      FTiles[i].Cam := ci;
      c := FCams[ci];
      if (CamBlocked(c) = '') and FFmpegReady then
      begin
        // 1 ô: luồng chính, nét; nhiều ô: luồng phụ cho nhẹ máy
        url := StreamUrl(c, FCols = 1);
        if url = '' then
          url := StreamUrl(c, True);
        if FCols = 1 then
          FTiles[i].Stream := TCamStream.Create(url, 10, 1280)
        else
          FTiles[i].Stream := TCamStream.Create(url, IfThen(FCols <= 2, 6, 3), IfThen(FCols <= 2, 960, 640));
      end;
    end
    else
      FTiles[i].Cam := -1;
  end;
  if FSel >= n then
    FSel := 0;
  UpdateButtons;
  FGrid.Invalidate;
  SetStatus(Format(_('%d camera · trang %d/%d · lưới %d ô'), [Length(FCams), FPage + 1, PageCount, n]));
end;

procedure TLiveView.UpdateButtons;
var
  ci: Integer;
begin
  BtnPrev.Enabled := FPage > 0;
  BtnNext.Enabled := FPage < PageCount - 1;
  ci := SelCam;
  if (ci >= 0) and (ci <= High(FRec)) and (FRec[ci] <> nil) and FRec[ci].Running then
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

procedure TLiveView.Tick(Sender: TObject);
var
  i, seq: Integer;
  f: TBytes;
  ms: TBytesStream;
  jp: TJPEGImage;
  dirty: Boolean;
begin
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
  // trạng thái kết nối đổi cũng vẽ lại (thưa – 1 lần / giây)
  if dirty or (GetTickCount64 mod 1000 < FTimer.Interval) then
    FGrid.Invalidate;
end;

function TLiveView.SelCam: Integer;
begin
  if (FSel >= 0) and (FSel <= High(FTiles)) then
    Result := FTiles[FSel].Cam
  else
    Result := -1;
end;

procedure TLiveView.SelectTile(I: Integer);
begin
  if I < 0 then
    Exit;
  FSel := I;
  UpdateButtons;
  FGrid.Invalidate;
  if SelCam >= 0 then
    SetStatus(FCams[SelCam].Name + ' · ' + BrandName(FCams[SelCam].Brand) + ' · ' + MaskUrl(StreamUrl(FCams[SelCam], True)));
end;

procedure TLiveView.AddPrepared(const C: TCamera);
var
  cam: TCamera;
begin
  cam := C;
  if cam.Id = '' then
    cam.Id := NewCamId;
  if EditCamera(GetParentForm(Self), cam, True) then
  begin
    SetLength(FCams, Length(FCams) + 1);
    FCams[High(FCams)] := cam;
    SetLength(FRec, Length(FCams));
    SaveCams(FCams);
    FPage := (Length(FCams) - 1) div (FCols * FCols);
    FSel := (Length(FCams) - 1) mod (FCols * FCols);
    Rebuild;
  end;
end;

procedure TLiveView.TestEditFirst;
begin
  if Length(FCams) = 0 then
    AddClick(nil)
  else
  begin
    FSel := 0;
    EditClick(nil);
  end;
end;

procedure TLiveView.AddClick(Sender: TObject);
var
  c: TCamera;
begin
  c := Default(TCamera);
  c.Id := NewCamId;
  c.Brand := 'hikvision';
  c.User := 'admin';
  c.Ch := 1;
  AddPrepared(c);
end;

procedure TLiveView.EditClick(Sender: TObject);
var
  ci: Integer;
  c: TCamera;
begin
  ci := SelCam;
  if ci < 0 then
  begin
    Info(_('Chọn một ô camera trước.'));
    Exit;
  end;
  c := FCams[ci];
  if EditCamera(GetParentForm(Self), c, False) then
  begin
    FCams[ci] := c;
    SaveCams(FCams);
    Rebuild;
  end;
end;

procedure TLiveView.DelClick(Sender: TObject);
var
  ci, j: Integer;
begin
  ci := SelCam;
  if ci < 0 then
    Exit;
  if MessageDlg(AppName, Format(_('Xóa camera "%s" khỏi danh sách? (Video đã ghi vẫn giữ.)'), [FCams[ci].Name]),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  StopAll;
  FreeAndNil(FRec[ci]);
  for j := ci to High(FCams) - 1 do
  begin
    FCams[j] := FCams[j + 1];
    FRec[j] := FRec[j + 1];
  end;
  SetLength(FCams, Length(FCams) - 1);
  SetLength(FRec, Length(FCams));
  SaveCams(FCams);
  Rebuild;
end;

procedure TLiveView.GridClick(Sender: TObject);
var
  i: Integer;
  mi: TMenuItem;
  b: TControl;
  p: TPoint;
begin
  if FGridMenu = nil then
  begin
    FGridMenu := TTccPopup.Create(Self);
    for i := 0 to High(GRID_COLS) do
    begin
      mi := TMenuItem.Create(FGridMenu);
      mi.Caption := Format(_('%d ô'), [GRID_COLS[i] * GRID_COLS[i]]);
      mi.Tag := GRID_COLS[i];
      mi.OnClick := @GridPick;
      FGridMenu.Items.Add(mi);
    end;
  end;
  b := Sender as TControl;
  p := b.ClientToScreen(Types.Point(0, b.Height));
  FGridMenu.PopUp(p.X, p.Y);
end;

procedure TLiveView.GridPick(Sender: TObject);
var
  first: Integer;
begin
  first := SelCam;
  FCols := (Sender as TMenuItem).Tag;
  if first >= 0 then
  begin
    FPage := first div (FCols * FCols);
    FSel := first mod (FCols * FCols);
  end
  else
    FPage := 0;
  Rebuild;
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
  ci: Integer;
begin
  ci := SelCam;
  if (ci < 0) or (CamBlocked(FCams[ci]) <> '') then
  begin
    Info(_('Chọn một ô camera đang xem được trước.'));
    Exit;
  end;
  FSnapUrl := StreamUrl(FCams[ci], True);
  FSnapFile := IncludeTrailingPathDelimiter(CamDir(OutRoot, FCams[ci].Name)) + 'snap_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', Now) + '.jpg';
  RunWork(@WorkSnap, Format(_('Đang chụp ảnh %s'), [FCams[ci].Name]), @SnapDone);
end;

procedure TLiveView.RecClick(Sender: TObject);
var
  ci: Integer;
  err: string;
begin
  ci := SelCam;
  if (ci < 0) or (CamBlocked(FCams[ci]) <> '') then
  begin
    Info(_('Chọn một ô camera đang xem được trước.'));
    Exit;
  end;
  if (FRec[ci] <> nil) and FRec[ci].Running then
  begin
    FRec[ci].Stop;
    FreeAndNil(FRec[ci]);
    SetStatus(Format(_('Đã dừng ghi %s'), [FCams[ci].Name]));
  end
  else
  begin
    FreeAndNil(FRec[ci]);
    FRec[ci] := TCamRecorder.Create;
    if not FRec[ci].Start(StreamUrl(FCams[ci], True), CamDir(OutRoot, FCams[ci].Name), err) then
    begin
      FreeAndNil(FRec[ci]);
      Fail(err);
      Exit;
    end;
    SetStatus(Format(_('Đang ghi %s → %s'), [FCams[ci].Name, CamDir(OutRoot, FCams[ci].Name)]));
  end;
  UpdateButtons;
  FGrid.Invalidate;
end;

procedure TLiveView.OpenFull;
var
  ci: Integer;
  err: string;
begin
  ci := SelCam;
  if (ci < 0) or (CamBlocked(FCams[ci]) <> '') then
    Exit;
  if not OpenFullView(StreamUrl(FCams[ci], True), FCams[ci].Name + ' – ' + AppName, err) then
    Fail(err);
end;

procedure TLiveView.FullClick(Sender: TObject);
begin
  OpenFull;
end;

procedure TLiveView.ImportFile(const FN: string);
var
  n, np: Integer;
begin
  n := ImportCamsEx(FN, FCams, np);
  if n = 0 then
  begin
    Fail(_('Không đọc được camera nào trong tệp.'));
    Exit;
  end;
  SetLength(FRec, Length(FCams));
  SaveCams(FCams);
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
  if AskOpen(_('Danh sách camera') + ' (*.tcc;*.m3u;*.m3u8;*.csv;*.xml)|*.tcc;*.m3u;*.m3u8;*.csv;*.xml|' + _('Mọi tệp') + '|*', fn) then
    ImportFile(fn);
end;

procedure TLiveView.ExportClick(Sender: TObject);
var
  fn: string;
begin
  if Length(FCams) = 0 then
    Exit;
  if AskSave('cameras.tcc', 'tCamKit (*.tcc)|*.tcc|M3U (*.m3u)|*.m3u', fn) then
  begin
    ExportCams(FCams, fn);
    Info(_('Đã xuất danh sách (không kèm mật khẩu).'));
  end;
end;

procedure TLiveView.FolderClick(Sender: TObject);
begin
  ForceDirectories(OutRoot);
  OpenInShell(OutRoot);
end;

procedure TLiveView.OpenFile(const FN: string);
begin
  if FileKindOf(FN) = fkCamList then
    ImportFile(FN);
end;

function TLiveView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
begin
  Result := True;
  case Key of
    VK_RETURN: OpenFull;
    VK_F5: Rebuild;
    VK_PRIOR: PrevClick(nil);
    VK_NEXT: NextClick(nil);
    VK_DELETE: DelClick(nil);
  else
    Result := inherited HandleKey(Key, Shift);
  end;
end;

function TLiveView.CanLeave: Boolean;
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to High(FRec) do
    if (FRec[i] <> nil) and FRec[i].Running then
      Inc(n);
  Result := (n = 0) or (MessageDlg(AppName, Format(_('Đang ghi hình %d camera – vẫn ghi tiếp khi rời màn hình này. Tiếp tục?'), [n]),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes);
  Result := Result and inherited CanLeave;
end;

end.
