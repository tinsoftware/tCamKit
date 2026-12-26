{ tCamKit – tRec: video đã ghi và ảnh đã chụp (thư mục <Video>/tCamKit/<tên camera>/), mới nhất trước.
  Thanh thời gian (0.4): mỗi camera một hàng, 24 giờ của ngày đã chọn (lăn chuột phóng to tới 1 giờ), bấm = chọn thời điểm,
  bấm đúp / Phát = phát nối tiếp các đoạn từ thời điểm đó (ffplay, tua nhanh ×2…×16), Shift + kéo = chọn khoảng → Xuất đoạn.
  Mở (ffplay), cắt đoạn ra MP4 (ffmpeg chép nguyên hình, không nén lại), mở thư mục, xoá (hỏi lại). Kéo thả / Mở video khác…
  mở cả video xuất từ đầu ghi (.mp4, .dav, .264…). }
unit tcc_rec;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Types, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Forms, Dialogs, LCLType,
  tcc_ui, tcc_field, tcc_combo, tcc_modes, tcc_view, tcc_cams, tcc_timeline, tcc_events;

type
  TIntArr = array of Integer;
  TTlRow = record
    Cam, Dir: string;
    Segs: TSegs;
    Ev: array of TDateTime;   // giờ cảnh báo do camera phát hiện (tcc_events, bắt đầu) – vạch đỏ ở mép trên hàng
  end;

  TRecView = class;

  { thanh thời gian: cột tên camera + trục giờ; vùng ghi = thanh xanh, ảnh chụp = vạch cam, cảnh báo từ camera = vạch đỏ }
  TTimeline = class(TCustomControl)
  private
    FView: TRecView;
    FRows: array of TTlRow;
    FDay: TDateTime;
    FSpan, FStart: Double;      // số giờ đang hiện, giờ bắt đầu (0..24)
    FAt: TDateTime;
    FRow: Integer;
    FSel0, FSel1: TDateTime;
    FSelecting: Boolean;
    FMulti: array of Boolean;   // hàng được chọn để xem / xuất đồng bộ (Ctrl + bấm tên camera)
    function LabelW: Integer;
    function HeadH: Integer;
    function RowH: Integer;
    function XOf(T: TDateTime): Integer;
    function TOf(X: Integer): TDateTime;
    function RowAt(Y: Integer): Integer;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    function DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean; override;
    procedure DblClick; override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure Zoom(Factor: Double; AtX: Integer);
    function PrefH: Integer;
  end;

  TRecItem = record
    Path, Cam: string;
    When: TDateTime;
    Size: Int64;
    IsImage: Boolean;
  end;

  TRecView = class(TModeView)
  private
    FList: TListView;
    FTl: TTimeline;
    FTlBox: TScrollBox;
    FRoot: string;   // thư mục gốc đang xem ('' = thư mục ghi mặc định)
    FTlBar: TPanel;
    CDay, CSpeed: TTccCombo;
    LTl: TLabel;
    FDays: TStringList;
    FPlayList: string;
    FSyncDir: string;
    procedure DayChange(Sender: TObject);
    procedure PrevDay(Sender: TObject);
    procedure NextDay(Sender: TObject);
    procedure TlPlayClick(Sender: TObject);
    procedure SyncPlayClick(Sender: TObject);
    procedure SyncClipClick(Sender: TObject);
    function SyncRows: TIntArr;
    procedure MultiChanged;
    procedure TlClipClick(Sender: TObject);
    procedure LoadDays;
    procedure LoadTimeline;
    procedure TlPlay;
    procedure TlChanged;
  private
    FItems: array of TRecItem;
    FCutSrc, FCutDst: string;
    FCutFrom, FCutLen: Double;
    procedure RefreshClick(Sender: TObject);
    procedure PlayClick(Sender: TObject);
    procedure CutClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    procedure SizeClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure LockClick(Sender: TObject);
    function Root: string;
    procedure OtherClick(Sender: TObject);
    procedure ListDbl(Sender: TObject);
    procedure CutDone(Ok: Boolean; const Err: string);
    procedure Scan;
    function SelItem: Integer;
    procedure PlayPath(const FN: string);
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    procedure OpenFile(const FN: string); override;
    function Accepts(const FN: string): Boolean; override;
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
    { chọn ngày của T, hàng của thư mục ghi Folder và vạch giờ T (từ hộp thoại Sự kiện) }
    procedure GotoTime(const Folder: string; T: TDateTime);
    { mở thư mục ghi bất kỳ (USB, ổ khác – menu Explorer / kéo thả): thư mục gốc có các thư mục camera, hoặc chính thư mục một camera }
    procedure OpenFolder(const Dir: string);
    destructor Destroy; override;
  end;

implementation

uses
  StrUtils, DateUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_media, tcc_tools, tcc_recent, tcc_kitlink, tcc_lock;

const
  SPEEDS: array[0..4] of Integer = (1, 2, 4, 8, 16);

{ ───────── TTimeline ───────── }

constructor TTimeline.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FSpan := 24;
  FStart := 0;
  FRow := -1;
  Color := clWhite;
  DoubleBuffered := True;
end;

function TTimeline.LabelW: Integer;
begin
  Result := S(170);
end;

function TTimeline.HeadH: Integer;
begin
  Result := S(24);
end;

function TTimeline.RowH: Integer;
begin
  Result := S(28);
end;

function TTimeline.PrefH: Integer;
begin
  Result := HeadH + Max(1, Length(FRows)) * RowH + S(6);
end;

function TTimeline.XOf(T: TDateTime): Integer;
var
  h: Double;
begin
  h := (T - FDay) * 24;
  Result := LabelW + Round((h - FStart) / FSpan * (ClientWidth - LabelW - S(8)));
end;

function TTimeline.TOf(X: Integer): TDateTime;
var
  h: Double;
begin
  h := FStart + (X - LabelW) / Max(1, ClientWidth - LabelW - S(8)) * FSpan;
  h := EnsureRange(h, 0, 24);
  Result := FDay + h / 24;
end;

function TTimeline.RowAt(Y: Integer): Integer;
begin
  Result := (Y - HeadH) div RowH;
  if (Y < HeadH) or (Result > High(FRows)) then
    Result := -1;
end;

procedure TTimeline.Zoom(Factor: Double; AtX: Integer);
var
  h, ns: Double;
begin
  h := (TOf(AtX) - FDay) * 24;
  ns := EnsureRange(FSpan * Factor, 1, 24);
  FStart := EnsureRange(h - (h - FStart) * ns / FSpan, 0, 24 - ns);
  FSpan := ns;
  Invalidate;
end;

procedure TTimeline.Paint;
var
  cv: TCanvas;
  i, k, x, x2, y, stepMin: Integer;
  r: TRect;
  t: TDateTime;
  a, b: TDateTime;
begin
  cv := Canvas;
  cv.Brush.Color := clWhite;
  cv.FillRect(ClientRect);
  cv.Font.Name := UIFontBody;
  cv.Font.Size := FS(8);
  // vạch giờ: 24 giờ → mỗi 2 giờ; ≤ 6 giờ → 30 phút; ≤ 2 giờ → 10 phút
  if FSpan > 12 then stepMin := 120
  else if FSpan > 6 then stepMin := 60
  else if FSpan > 2 then stepMin := 30
  else stepMin := 10;
  k := 0;
  while k <= 24 * 60 do
  begin
    t := FDay + k / 1440;
    x := XOf(t);
    if (x >= LabelW) and (x <= ClientWidth - S(4)) then
    begin
      cv.Pen.Color := ClrLine;
      cv.Line(x, HeadH - S(4), x, ClientHeight);
      cv.Font.Color := ClrMuted;
      cv.Brush.Style := bsClear;
      cv.TextOut(x + S(3), S(4), FormatDateTime('hh:nn', t));
      cv.Brush.Style := bsSolid;
    end;
    Inc(k, stepMin);
  end;
  if Length(FRows) = 0 then
  begin
    cv.Font.Color := ClrMuted;
    cv.Brush.Style := bsClear;
    cv.TextOut(S(12), HeadH + S(6), _('Chưa có đoạn ghi nào trong ngày này.'));
    cv.Brush.Style := bsSolid;
  end;
  for i := 0 to High(FRows) do
  begin
    y := HeadH + i * RowH;
    if i = FRow then
    begin
      cv.Brush.Color := HexToColor('#EEF4FF');
      cv.FillRect(Types.Rect(0, y, ClientWidth, y + RowH));
    end;
    // hàng chọn để xem đồng bộ: vạch xanh ở mép trái + số thứ tự
    if (i <= High(FMulti)) and FMulti[i] then
    begin
      cv.Brush.Color := ClrPrimary;
      cv.FillRect(Types.Rect(0, y + S(4), S(5), y + RowH - S(4)));
    end;
    // tên camera – dữ liệu cá nhân
    cv.Font.Color := ClrMy;
    cv.Font.Style := [fsBold];
    cv.Brush.Style := bsClear;
    r := Types.Rect(S(10), y, LabelW - S(8), y + RowH);
    cv.TextRect(r, r.Left, y + (RowH - cv.TextHeight('Ag')) div 2, FRows[i].Cam);
    cv.Font.Style := [];
    cv.Brush.Style := bsSolid;
    cv.Brush.Color := HexToColor('#F1F5F9');
    cv.FillRect(Types.Rect(LabelW, y + S(6), ClientWidth - S(8), y + RowH - S(6)));
    // khoảng đang chọn
    if (i = FRow) and (FSel1 > FSel0) then
    begin
      cv.Brush.Color := HexToColor('#BFDBFE');
      cv.FillRect(Types.Rect(Max(LabelW, XOf(FSel0)), y + S(2), Min(ClientWidth - S(8), XOf(FSel1)), y + RowH - S(2)));
    end;
    for k := 0 to High(FRows[i].Segs) do
    begin
      a := FRows[i].Segs[k].T0;
      b := FRows[i].Segs[k].T1;
      x := Max(LabelW, XOf(a));
      x2 := Min(ClientWidth - S(8), XOf(b));
      if FRows[i].Segs[k].IsImage then
      begin
        if (x >= LabelW) and (x <= ClientWidth - S(8)) then
        begin
          cv.Brush.Color := HexToColor('#F59E0B');
          cv.FillRect(Types.Rect(x - 1, y + S(4), x + Max(2, S(2)), y + RowH - S(4)));
        end;
      end
      else if x2 > x - 1 then
      begin
        cv.Brush.Color := ClrPrimary;
        cv.FillRect(Types.Rect(x, y + S(8), Max(x + 2, x2), y + RowH - S(8)));
      end;
    end;
    // cảnh báo từ camera: vạch đỏ ngắn ở mép trên hàng
    cv.Brush.Color := ClrDanger;
    for k := 0 to High(FRows[i].Ev) do
    begin
      x := XOf(FRows[i].Ev[k]);
      if (x >= LabelW) and (x <= ClientWidth - S(8)) then
        cv.FillRect(Types.Rect(x - 1, y + S(2), x + Max(2, S(2)), y + S(9)));
    end;
  end;
  // thời điểm đang chọn
  if FAt > 0 then
  begin
    x := XOf(FAt);
    if x >= LabelW then
    begin
      cv.Pen.Color := HexToColor(HexLive);
      cv.Pen.Width := Max(2, S(2));
      cv.Line(x, HeadH - S(2), x, ClientHeight);
      cv.Pen.Width := 1;
      cv.Brush.Color := HexToColor(HexLive);
      cv.Font.Color := clWhite;
      cv.TextOut(Min(x + S(3), ClientWidth - cv.TextWidth('00:00:00') - S(6)), S(4), FormatDateTime('hh:nn:ss', FAt));
      cv.Brush.Style := bsSolid;
    end;
  end;
  cv.Brush.Color := clWhite;
end;

procedure TTimeline.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  rw: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  SetFocus;
  if (Button <> mbLeft) or (X < LabelW) then
  begin
    rw := RowAt(Y);
    if rw >= 0 then
    begin
      FRow := rw;
      // Ctrl + bấm tên camera: chọn / bỏ chọn để xem đồng bộ nhiều kênh
      if (Button = mbLeft) and (ssCtrl in Shift) then
      begin
        if Length(FMulti) <> Length(FRows) then
          SetLength(FMulti, Length(FRows));
        FMulti[rw] := not FMulti[rw];
        if FView <> nil then
          FView.MultiChanged;
      end;
    end;
    Invalidate;
    Exit;
  end;
  rw := RowAt(Y);
  if rw >= 0 then
    FRow := rw;
  FAt := TOf(X);
  if ssShift in Shift then
  begin
    FSelecting := True;
    FSel0 := FAt;
    FSel1 := FAt;
  end;
  Invalidate;
  if FView <> nil then
    FView.TlChanged;
end;

procedure TTimeline.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if FSelecting then
  begin
    FAt := TOf(X);
    if FAt >= FSel0 then
      FSel1 := FAt
    else
    begin
      FSel1 := FSel0;
      FSel0 := FAt;
    end;
    Invalidate;
  end;
end;

procedure TTimeline.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  if FSelecting then
  begin
    FSelecting := False;
    if FView <> nil then
      FView.TlChanged;
  end;
end;

function TTimeline.DoMouseWheel(Shift: TShiftState; WheelDelta: Integer; MousePos: TPoint): Boolean;
begin
  Result := True;
  // Shift + lăn chuột: cuộn danh sách camera (nhiều hơn ~10 hàng); lăn thường: phóng to / thu nhỏ giờ
  if (ssShift in Shift) and (Parent is TScrollBox) then
  begin
    with TScrollBox(Parent).VertScrollBar do
      Position := Position - Sign(WheelDelta) * S(66);
    Exit;
  end;
  if WheelDelta > 0 then
    Zoom(0.5, MousePos.X)
  else
    Zoom(2, MousePos.X);
end;

procedure TTimeline.DblClick;
begin
  inherited DblClick;
  if FView <> nil then
    FView.TlPlay;
end;

constructor TRecView.Create(AOwner: TComponent; AMode: TMode);
var
  col: TListColumn;
begin
  inherited Create(AOwner, AMode);
  AddBtn(_('Xem'), 'play', bkPrimary, @PlayClick);
  AddBtn(_('Cắt đoạn'), 'scissors', bkLight, @CutClick);
  AddBtn(_('Làm mới'), 'refresh-cw', bkLight, @RefreshClick);
  AddGap;
  AddBtn(_('Mở thư mục'), 'folder-open', bkLight, @FolderClick);
  AddBtn(_('Dung lượng (tFolderAudit)'), 'hard-drive', bkLight, @SizeClick).Hint :=
    _('Phân tích dung lượng thư mục ghi theo camera / ngày bằng tFolderAudit (tKit) – chưa có thì cài từ bản phát hành chính thức');
  AddBtn(_('Mở video khác…'), 'file-down', bkLight, @OtherClick);
  AddBtn(_('Khoá / mở khoá'), 'lock-keyhole', bkLight, @LockClick).Hint :=
    _('Khoá đoạn ghi (giữ làm bằng chứng): không bị tự xoá khi dọn bản ghi cũ, xoá tay phải xác nhận thêm');
  AddBtn(_('Xóa'), 'trash-2', bkLight, @DelClick);
  AddGap;
  AddBtn(_('Phát từ thời điểm chọn'), 'square-play', bkLight, @TlPlayClick);
  AddBtn(_('Xuất đoạn đã chọn'), 'film', bkLight, @TlClipClick);
  AddBtn(_('Xem đồng bộ'), 'layout-grid', bkLight, @SyncPlayClick).Hint :=
    _('Xem lại 2–9 camera cùng một lúc trên lưới ghép: Ctrl + bấm tên camera để chọn, bấm thời điểm trên thanh thời gian rồi bấm nút này');
  AddBtn(_('Xuất đoạn ghép'), 'clapperboard', bkLight, @SyncClipClick).Hint :=
    _('Xuất đoạn đã chọn (Shift + kéo) của các camera đã chọn thành một video lưới ghép');

  // ── thanh thời gian
  FDays := TStringList.Create;
  FTlBar := TPanel.Create(Self);
  FTlBar.Parent := Work;
  FTlBar.Align := alTop;
  FTlBar.Height := S(52);
  FTlBar.BevelOuter := bvNone;
  FTlBar.Color := ClrBg;
  with TTccButton.Create(Self) do
  begin
    Parent := FTlBar;
    Icon := 'chevron-left';
    IconOnly := True;
    Kind := bkLight;
    Hint := _('Ngày trước');
    ShowHint := True;
    SetBounds(S(12), S(10), S(34), S(34));
    OnClick := @PrevDay;
  end;
  CDay := TTccCombo.Create(Self);
  CDay.Parent := FTlBar;
  CDay.SetBounds(S(52), S(10), S(170), S(34));
  CDay.OnChange := @DayChange;
  with TTccButton.Create(Self) do
  begin
    Parent := FTlBar;
    Icon := 'chevron-right';
    IconOnly := True;
    Kind := bkLight;
    Hint := _('Ngày sau');
    ShowHint := True;
    SetBounds(S(228), S(10), S(34), S(34));
    OnClick := @NextDay;
  end;
  CSpeed := TTccCombo.Create(Self);
  CSpeed.Parent := FTlBar;
  CSpeed.SetBounds(S(276), S(10), S(110), S(34));
  CSpeed.Items.Add(_('Tốc độ ×1'));
  CSpeed.Items.Add('×2');    {noi18n}
  CSpeed.Items.Add('×4');    {noi18n}
  CSpeed.Items.Add('×8');    {noi18n}
  CSpeed.Items.Add('×16');   {noi18n}
  CSpeed.ItemIndex := 0;
  LTl := TLabel.Create(Self);
  LTl.Parent := FTlBar;
  LTl.ShowAccelChar := False;
  LTl.Font.Color := ClrMuted;
  LTl.Caption := _('Bấm chọn thời điểm · bấm đúp để phát · Shift + kéo để chọn đoạn · lăn chuột để phóng to · Shift + lăn để cuộn');
  LTl.SetBounds(S(400), S(18), S(800), S(20));
  // khung cuộn: đầu ghi 16 – 64 kênh vẫn xem / chọn được mọi hàng (thanh cuộn hoặc Shift + lăn chuột)
  FTlBox := TScrollBox.Create(Self);
  FTlBox.Parent := Work;
  FTlBox.Align := alTop;
  FTlBox.Top := FTlBar.Top + FTlBar.Height;
  FTlBox.BorderStyle := bsNone;
  FTlBox.HorzScrollBar.Visible := False;
  FTlBox.VertScrollBar.Tracking := True;
  FTlBox.BorderSpacing.Left := S(12);
  FTlBox.BorderSpacing.Right := S(12);
  FTl := TTimeline.Create(Self);
  FTl.FView := Self;
  FTl.Parent := FTlBox;
  FTl.Align := alTop;
  FTl.TabStop := True;
  FTl.ShowHint := True;
  FTl.Hint := _('Thanh xanh = đoạn đã ghi · vạch cam = ảnh chụp · vạch đỏ = cảnh báo do camera phát hiện. Bấm chọn giờ, bấm đúp để phát, lăn chuột phóng to, Shift + kéo chọn đoạn.');
  FTl.Height := FTl.PrefH;
  FTlBox.Height := Min(FTl.PrefH, S(330));

  FList := TListView.Create(Self);
  FList.Parent := Work;
  FList.Align := alClient;
  FList.BorderSpacing.Around := S(12);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.MultiSelect := False;
  FList.HideSelection := False;
  FList.OnDblClick := @ListDbl;
  col := FList.Columns.Add; col.Caption := _('Camera'); col.Width := S(220);
  col := FList.Columns.Add; col.Caption := _('Thời gian'); col.Width := S(180);
  col := FList.Columns.Add; col.Caption := _('Loại'); col.Width := S(90);
  col := FList.Columns.Add; col.Caption := _('Dung lượng'); col.Width := S(110);
  col := FList.Columns.Add; col.Caption := _('Tệp'); col.Width := S(420);
  WrapBox(FList);
  Scan;
  LoadDays;
end;

procedure SortItemsDesc(var A: array of TRecItem);

  procedure QS(L, R: Integer);
  var
    i, j: Integer;
    pv: TDateTime;
    t: TRecItem;
  begin
    while L < R do
    begin
      i := L;
      j := R;
      pv := A[(L + R) shr 1].When;
      repeat
        while A[i].When > pv do
          Inc(i);
        while A[j].When < pv do
          Dec(j);
        if i <= j then
        begin
          t := A[i];
          A[i] := A[j];
          A[j] := t;
          Inc(i);
          Dec(j);
        end;
      until i > j;
      if j - L < R - i then
      begin
        QS(L, j);
        L := i;
      end
      else
      begin
        QS(i, R);
        R := j;
      end;
    end;
  end;

begin
  if Length(A) > 1 then
    QS(0, High(A));
end;

procedure TRecView.Scan;
var
  rdir: string;
  dirs: TSearchRec;
  files: TSearchRec;
  it: TListItem;
  r: TRecItem;
  i, j: Integer;
  ext: string;
  tmp: TRecItem;
begin
  FItems := nil;
  rdir := IncludeTrailingPathDelimiter(Root);
  if FindFirst(rdir + '*', faDirectory, dirs) = 0 then
  try
    repeat
      if ((dirs.Attr and faDirectory) = 0) or (dirs.Name = '.') or (dirs.Name = '..') then
        Continue;
      if FindFirst(rdir + dirs.Name + PathDelim + '*', faAnyFile, files) = 0 then
      try
        repeat
          if (files.Attr and faDirectory) <> 0 then
            Continue;
          ext := LowerCase(ExtractFileExt(files.Name));
          if (ext <> '.mp4') and (ext <> '.jpg') and (ext <> '.mkv') then
            Continue;
          r.Path := rdir + dirs.Name + PathDelim + files.Name;
          r.Cam := dirs.Name;
          if not ParseSegName(files.Name, r.When) then   // giờ bắt đầu ghi theo tên tệp; tệp khác: giờ sửa tệp
            r.When := FileDateToDateTime(files.Time);
          r.Size := files.Size;
          r.IsImage := ext = '.jpg';
          SetLength(FItems, Length(FItems) + 1);
          FItems[High(FItems)] := r;
        until FindNext(files) <> 0;
      finally
        FindClose(files);
      end;
    until FindNext(dirs) <> 0;
  finally
    FindClose(dirs);
  end;
  // mới nhất trước (sắp xếp nhanh – hàng chục nghìn tệp đến theo thứ tự cũ → mới là trường hợp xấu nhất của sắp xếp chèn)
  SortItemsDesc(FItems);
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to High(FItems) do
    begin
      it := FList.Items.Add;
      it.Caption := FItems[i].Cam;
      it.SubItems.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss', FItems[i].When));
      it.SubItems.Add(IfThen(FItems[i].IsImage, _('Ảnh'), _('Video')));
      it.SubItems.Add(HumanBytes(FItems[i].Size));
      it.SubItems.Add(ExtractFileName(FItems[i].Path) + IfThen(SegLocked(FItems[i].Path), '  [' + _('đã khoá') + ']', ''));
      it.Data := Pointer(PtrInt(i));
    end;
  finally
    FList.Items.EndUpdate;
  end;
  SetStatus(Format(_('%d tệp trong %s'), [Length(FItems), Root]));
end;

function TRecView.SelItem: Integer;
begin
  if FList.Selected = nil then
    Exit(-1);
  Result := PtrInt(FList.Selected.Data);
end;

procedure TRecView.PlayPath(const FN: string);
var
  err: string;
begin
  if LowerCase(ExtractFileExt(FN)) = '.jpg' then
  begin
    OpenInShell(FN);
    Exit;
  end;
  if not PlayFile(FN, 0, 0, False, err) then
    Fail(err)
  else
    RecentAdd(mdRec, FN);
end;

procedure TRecView.PlayClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i < 0 then
  begin
    Info(_('Chọn một tệp trong danh sách trước.'));
    Exit;
  end;
  PlayPath(FItems[i].Path);
end;

procedure TRecView.ListDbl(Sender: TObject);
begin
  PlayClick(Sender);
end;

procedure TRecView.CutDone(Ok: Boolean; const Err: string);
begin
  // danh sách ffconcat tạm của Xuất đoạn đã chọn
  if SameText(ExtractFileExt(FCutSrc), '.ffconcat') then
    SysUtils.DeleteFile(FCutSrc);
  if Ok then
  begin
    SetStatus(_('Đã cắt: ') + FCutDst);
    Scan;
  end
  else
    Fail(Err);
end;

procedure TRecView.CutClick(Sender: TObject);
var
  i: Integer;
  v: string;
  inf: TMediaInfo;
begin
  i := SelItem;
  if (i < 0) or FItems[i].IsImage then
  begin
    Info(_('Chọn một video trong danh sách trước.'));
    Exit;
  end;
  inf := Probe(FItems[i].Path);
  v := '0:00';
  if not AskText(AppName, Format(_('Cắt từ (phút:giây) – video dài %s:'), [TimeStr(inf.Duration)]), v) then
    Exit;
  FCutFrom := ParseTime(v);
  v := '1:00';
  if not AskText(AppName, _('Độ dài đoạn cắt (phút:giây):'), v) then
    Exit;
  FCutLen := ParseTime(v);
  if (FCutFrom < 0) or (FCutLen <= 0) then
  begin
    Fail(_('Thời gian không hợp lệ.'));
    Exit;
  end;
  FCutSrc := FItems[i].Path;
  FCutDst := ChangeFileExt(FCutSrc, '') + '_cut_' + FormatDateTime('hhnnss', Now) + '.mp4';
  if not FFmpegReady then
  begin
    Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
    Exit;
  end;
  RunFF(['-ss', FNum(FCutFrom), '-i', FCutSrc, '-t', FNum(FCutLen), '-c', 'copy', '-movflags', '+faststart', FCutDst],
    FCutLen, _('Đang cắt đoạn'), @CutDone);
end;

procedure TRecView.RefreshClick(Sender: TObject);
begin
  Scan;
  LoadDays;
end;

destructor TRecView.Destroy;
begin
  if FPlayList <> '' then
    SysUtils.DeleteFile(FPlayList);
  FDays.Free;
  inherited Destroy;
end;

{ các ngày có đoạn ghi (mọi camera), mới nhất chọn sẵn }
procedure TRecView.LoadDays;
var
  cams, days: TStrArr;
  i, k: Integer;
  keep: string;
begin
  keep := '';
  if CDay.ItemIndex >= 0 then
    keep := CDay.Items[CDay.ItemIndex];
  FDays.Clear;
  FDays.Sorted := True;
  FDays.Duplicates := dupIgnore;
  cams := CamFolders(Root);
  for i := 0 to High(cams) do
  begin
    days := SegDays(IncludeTrailingPathDelimiter(Root) + cams[i]);
    for k := 0 to High(days) do
      FDays.Add(days[k]);
  end;
  CDay.Items.BeginUpdate;
  try
    CDay.Items.Clear;
    for i := FDays.Count - 1 downto 0 do
      CDay.Items.Add(FDays[i]);
  finally
    CDay.Items.EndUpdate;
  end;
  if CDay.Items.Count = 0 then
    CDay.Items.Add(FormatDateTime('yyyy-mm-dd', Date));
  i := CDay.Items.IndexOf(keep);
  if i < 0 then
    i := 0;
  CDay.ItemIndex := i;
  LoadTimeline;
end;

procedure TRecView.LoadTimeline;
var
  cams: TStrArr;
  i, k: Integer;
  evs: TCamEvents;
  segs: TSegs;
  y, mo, d: Integer;
  day: TDateTime;
  v: string;
begin
  v := CDay.Items[Max(0, CDay.ItemIndex)];
  if not (TryStrToInt(Copy(v, 1, 4), y) and TryStrToInt(Copy(v, 6, 2), mo) and TryStrToInt(Copy(v, 9, 2), d) and
    TryEncodeDate(y, mo, d, day)) then
    day := Date;
  FTl.FDay := day;
  FTl.FRows := nil;
  FTl.FMulti := nil;
  FTl.FRow := -1;
  FTl.FAt := 0;
  FTl.FSel0 := 0;
  FTl.FSel1 := 0;
  cams := CamFolders(Root);
  // cảnh báo từ camera trong ngày (nhật ký tcc_events) – khớp hàng theo thư mục ghi của kênh
  evs := ReadEventLogRange(day, day + 1, 20000);
  for i := 0 to High(cams) do
  begin
    segs := ListSegs(IncludeTrailingPathDelimiter(Root) + cams[i], day);
    if Length(segs) = 0 then
      Continue;
    SetLength(FTl.FRows, Length(FTl.FRows) + 1);
    FTl.FRows[High(FTl.FRows)].Cam := cams[i];
    FTl.FRows[High(FTl.FRows)].Dir := IncludeTrailingPathDelimiter(Root) + cams[i];
    FTl.FRows[High(FTl.FRows)].Segs := segs;
    for k := 0 to High(evs) do
      if evs[k].Active and SameText(evs[k].Folder, cams[i]) and (evs[k].T >= day) and (evs[k].T < day + 1) then
        with FTl.FRows[High(FTl.FRows)] do
        begin
          SetLength(Ev, Length(Ev) + 1);
          Ev[High(Ev)] := evs[k].T;
        end;
  end;
  if Length(FTl.FRows) > 0 then
    FTl.FRow := 0;
  FTl.Height := FTl.PrefH;
  FTlBox.Height := Min(FTl.PrefH, S(330));
  FTlBox.VertScrollBar.Position := 0;
  FTl.Invalidate;
end;

procedure TRecView.DayChange(Sender: TObject);
begin
  LoadTimeline;
end;

procedure TRecView.PrevDay(Sender: TObject);
begin
  // danh sách mới nhất trước → ngày trước = mục sau
  if CDay.ItemIndex < CDay.Items.Count - 1 then
  begin
    CDay.ItemIndex := CDay.ItemIndex + 1;
    LoadTimeline;
  end;
end;

procedure TRecView.NextDay(Sender: TObject);
begin
  if CDay.ItemIndex > 0 then
  begin
    CDay.ItemIndex := CDay.ItemIndex - 1;
    LoadTimeline;
  end;
end;

procedure TRecView.TlChanged;
var
  off: Double;
  i: Integer;
begin
  if (FTl.FRow < 0) or (FTl.FRow > High(FTl.FRows)) then
    Exit;
  if FTl.FSel1 > FTl.FSel0 then
    SetStatus(Format(_('%s · đã chọn %s – %s (%s) · bấm Xuất đoạn đã chọn'), [FTl.FRows[FTl.FRow].Cam,
      FormatDateTime('hh:nn:ss', FTl.FSel0), FormatDateTime('hh:nn:ss', FTl.FSel1), TimeStr((FTl.FSel1 - FTl.FSel0) * SecsPerDay)]))
  else
  begin
    i := SegAt(FTl.FRows[FTl.FRow].Segs, FTl.FAt, off);
    if i >= 0 then
      SetStatus(Format(_('%s · %s · %s (giây %d) · bấm đúp để phát'), [FTl.FRows[FTl.FRow].Cam, FormatDateTime('hh:nn:ss', FTl.FAt),
        ExtractFileName(FTl.FRows[FTl.FRow].Segs[i].Path), Round(off)]))
    else
      SetStatus(Format(_('%s · %s · không có hình lúc này – phát sẽ bắt đầu từ đoạn ghi kế tiếp'),
        [FTl.FRows[FTl.FRow].Cam, FormatDateTime('hh:nn:ss', FTl.FAt)]));
  end;
end;

procedure TRecView.TlPlay;
var
  rw: TTlRow;
  t: TDateTime;
  i, k, n: Integer;
  err: string;
  off: Double;
  sp: TStrArr;
  args: array of string;
begin
  if (FTl.FRow < 0) or (FTl.FRow > High(FTl.FRows)) then
  begin
    Info(_('Chọn một camera và thời điểm trên thanh thời gian trước.'));
    Exit;
  end;
  rw := FTl.FRows[FTl.FRow];
  t := FTl.FAt;
  if t = 0 then
    t := FTl.FDay;
  // thời điểm rơi vào khoảng trống → đoạn ghi kế tiếp
  if SegAt(rw.Segs, t, off) < 0 then
    for i := 0 to High(rw.Segs) do
      if not rw.Segs[i].IsImage and (rw.Segs[i].T0 >= t) then
      begin
        t := rw.Segs[i].T0;
        Break;
      end;
  if FPlayList <> '' then
    SysUtils.DeleteFile(FPlayList);
  FPlayList := GetTempFileName(GetTempDir(False), 'tcc') + '.ffconcat';
  n := WriteConcat(rw.Segs, t, FTl.FDay + 2, FPlayList);
  if n = 0 then
  begin
    Info(_('Không có đoạn ghi nào từ thời điểm này.'));
    Exit;
  end;
  sp := SpeedArgs(SPEEDS[Max(0, CSpeed.ItemIndex)]);
  SetLength(args, 4 + Length(sp) + 1);
  args[0] := '-f';
  args[1] := 'concat';
  args[2] := '-safe';
  args[3] := '0';
  k := 4;
  for i := 0 to High(sp) do
  begin
    args[k] := sp[i];
    Inc(k);
  end;
  args[k] := FPlayList;
  if not PlayArgs(args, rw.Cam + ' – ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', t), err) then
    Fail(err)
  else
    SetStatus(_('Trong cửa sổ phát: Space tạm dừng · S từng khung hình · ← / → tua 10 giây · ↑ / ↓ tua 1 phút · Esc đóng'));
end;

{ hàng chọn để xem đồng bộ (tối đa 9) }
function TRecView.SyncRows: TIntArr;
var
  i: Integer;
begin
  Result := nil;
  for i := 0 to Min(High(FTl.FMulti), High(FTl.FRows)) do
    if FTl.FMulti[i] and (Length(Result) < 9) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := i;
    end;
end;

procedure TRecView.MultiChanged;
var
  n: Integer;
begin
  n := Length(SyncRows);
  if n > 0 then
    SetStatus(Format(_('Đã chọn %d camera để xem đồng bộ (Ctrl + bấm tên camera để thêm / bỏ, tối đa 9).'), [n]));
end;

{ danh sách ffconcat của từng hàng chọn bắt đầu cùng thời điểm T (kênh không có đoạn ghi lúc T → '' = ô đen, giữ đồng bộ giờ) }
function BuildSyncLists(const Rows: array of TTlRow; const Idx: TIntArr; T0, T1: TDateTime; const Dir: string; Relative: Boolean): TStrArr;
var
  i: Integer;
  off: Double;
  fn: string;
begin
  SetLength(Result, Length(Idx));
  for i := 0 to High(Idx) do
  begin
    Result[i] := '';
    if SegAt(Rows[Idx[i]].Segs, T0, off) < 0 then
      Continue;
    fn := 'k' + IntToStr(i + 1) + '.ffconcat';   {noi18n}
    if WriteConcat(Rows[Idx[i]].Segs, T0, T1, Dir + fn) > 0 then
      Result[i] := IfThen(Relative, fn, Dir + fn);
  end;
end;

procedure TRecView.SyncPlayClick(Sender: TObject);
var
  idx: TIntArr;
  lists: TStrArr;
  t: TDateTime;
  i, n: Integer;
  err, names: string;
begin
  idx := SyncRows;
  if Length(idx) < 2 then
  begin
    Info(_('Ctrl + bấm tên 2–9 camera bên trái thanh thời gian để chọn, bấm thời điểm cần xem rồi bấm Xem đồng bộ.'));
    Exit;
  end;
  t := FTl.FAt;
  if t = 0 then
    t := FTl.FDay;
  FSyncDir := IncludeTrailingPathDelimiter(DataDir) + 'tmp' + PathDelim + 'sync' + PathDelim;   {noi18n}
  ForceDirectories(FSyncDir);
  lists := BuildSyncLists(FTl.FRows, idx, t, FTl.FDay + 2, FSyncDir, True);
  n := 0;
  names := '';
  for i := 0 to High(lists) do
  begin
    if lists[i] <> '' then
      Inc(n);
    names := names + IfThen(names <> '', ' · ', '') + FTl.FRows[idx[i]].Cam;
  end;
  if n = 0 then
  begin
    Info(_('Các camera đã chọn không có đoạn ghi lúc này – bấm vào chỗ có thanh xanh.'));
    Exit;
  end;
  // ffplay chạy trong thư mục chứa danh sách – đường dẫn tương đối, không phải thoát ký tự C:\ trong đồ thị lọc
  if not PlayArgs(['-f', 'lavfi', '-i', MosaicPlayGraph(lists, 640, 360, SPEEDS[Max(0, CSpeed.ItemIndex)])],   {noi18n}
    names + ' – ' + FormatDateTime('yyyy-mm-dd hh:nn:ss', t), err, FSyncDir) then
    Fail(err)
  else
    SetStatus(Format(_('Đang xem đồng bộ %d camera từ %s (ô đen = không có đoạn ghi lúc đó). Space tạm dừng · Esc đóng.'),
      [Length(idx), FormatDateTime('hh:nn:ss', t)]));
end;

procedure TRecView.SyncClipClick(Sender: TObject);
var
  idx: TIntArr;
  lists: TStrArr;
  i, n: Integer;
begin
  idx := SyncRows;
  if (Length(idx) < 2) or (FTl.FSel1 <= FTl.FSel0) then
  begin
    Info(_('Ctrl + bấm tên 2–9 camera để chọn, giữ Shift rồi kéo trên thanh thời gian để chọn đoạn, rồi bấm Xuất đoạn ghép.'));
    Exit;
  end;
  if not FFmpegReady then
  begin
    Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
    Exit;
  end;
  FSyncDir := IncludeTrailingPathDelimiter(DataDir) + 'tmp' + PathDelim + 'syncx' + PathDelim;   {noi18n}
  ForceDirectories(FSyncDir);
  lists := BuildSyncLists(FTl.FRows, idx, FTl.FSel0, FTl.FSel1, FSyncDir, False);
  n := 0;
  for i := 0 to High(lists) do
    if lists[i] <> '' then
      Inc(n);
  if n = 0 then
  begin
    Info(_('Không có đoạn ghi nào trong khoảng đã chọn.'));
    Exit;
  end;
  FCutSrc := '';
  FCutDst := IncludeTrailingPathDelimiter(DefaultOutputDir) + 'ghep_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', FTl.FSel0) + '_' +
    FormatDateTime('hh-nn-ss', FTl.FSel1) + '.mp4';   {noi18n}
  RunFF(MosaicExportArgs(lists, FCutDst, (FTl.FSel1 - FTl.FSel0) * SecsPerDay, 640, 360), (FTl.FSel1 - FTl.FSel0) * SecsPerDay,
    _('Đang xuất đoạn ghép'), @CutDone);
end;

procedure TRecView.TlPlayClick(Sender: TObject);
begin
  TlPlay;
end;

procedure TRecView.TlClipClick(Sender: TObject);
var
  rw: TTlRow;
  lst: string;
begin
  if (FTl.FRow < 0) or (FTl.FRow > High(FTl.FRows)) or (FTl.FSel1 <= FTl.FSel0) then
  begin
    Info(_('Giữ Shift rồi kéo trên thanh thời gian để chọn đoạn cần xuất.'));
    Exit;
  end;
  if not FFmpegReady then
  begin
    Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
    Exit;
  end;
  rw := FTl.FRows[FTl.FRow];
  lst := GetTempFileName(GetTempDir(False), 'tcc') + '.ffconcat';
  if WriteConcat(rw.Segs, FTl.FSel0, FTl.FSel1, lst) = 0 then
  begin
    Info(_('Không có đoạn ghi nào trong khoảng đã chọn.'));
    Exit;
  end;
  FCutSrc := lst;
  FCutDst := IncludeTrailingPathDelimiter(rw.Dir) + 'clip_' + FormatDateTime('yyyy-mm-dd_hh-nn-ss', FTl.FSel0) + '_' +
    FormatDateTime('hh-nn-ss', FTl.FSel1) + '.mp4';
  RunFF(ClipArgs(lst, FCutDst), (FTl.FSel1 - FTl.FSel0) * SecsPerDay, _('Đang xuất đoạn'), @CutDone);
end;

{ tKit Link → tFolderAudit: quét thư mục ghi (cây dung lượng theo camera / ngày, file lớn nhất, tăng trưởng) }
procedure TRecView.SizeClick(Sender: TObject);
begin
  ForceDirectories(DefaultOutputDir);
  KitOpenApp('tfa', [DefaultOutputDir], _('phân tích dung lượng thư mục ghi hình'));   {noi18n}
end;

procedure TRecView.FolderClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i >= 0 then
    OpenInShell(ExtractFileDir(FItems[i].Path))
  else
  begin
    ForceDirectories(DefaultOutputDir);
    OpenInShell(DefaultOutputDir);
  end;
end;

procedure TRecView.DelClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i < 0 then
    Exit;
  if MessageDlg(AppName, Format(_('Xóa hẳn tệp "%s"?'), [ExtractFileName(FItems[i].Path)]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  if SegLocked(FItems[i].Path) and (MessageDlg(AppName, _('Đoạn này đã được khoá (giữ làm bằng chứng). Vẫn xoá?'), mtWarning, [mbYes, mbNo], 0) <> mrYes) then
    Exit;
  if not SysUtils.DeleteFile(FItems[i].Path) then
    Fail(_('Không xóa được (tệp đang mở?).'))
  else
  begin
    SetSegLocked(FItems[i].Path, False);
    LogActivity('recording-delete', FItems[i].Cam + ' / ' + ExtractFileName(FItems[i].Path));   {noi18n}
  end;
  Scan;
end;

procedure TRecView.LockClick(Sender: TObject);
var
  i: Integer;
  v: Boolean;
begin
  i := SelItem;
  if i < 0 then
  begin
    Info(_('Chọn một tệp trong danh sách trước.'));
    Exit;
  end;
  v := not SegLocked(FItems[i].Path);
  SetSegLocked(FItems[i].Path, v);
  LogActivity(IfThen(v, 'recording-lock', 'recording-unlock'), FItems[i].Cam + ' / ' + ExtractFileName(FItems[i].Path));   {noi18n}
  if v then
    SetStatus(Format(_('Đã khoá %s – không bị tự xoá'), [ExtractFileName(FItems[i].Path)]))
  else
    SetStatus(Format(_('Đã mở khoá %s'), [ExtractFileName(FItems[i].Path)]));
  Scan;
end;

procedure TRecView.OtherClick(Sender: TObject);
var
  fn: string;
begin
  if AskOpen(_('Video') + '|*.mp4;*.mkv;*.mov;*.avi;*.ts;*.dav;*.264;*.h264;*.265;*.h265;*.asf|' + _('Mọi tệp') + '|*', fn) then
    PlayPath(fn);
end;

function TRecView.Root: string;
begin
  if FRoot <> '' then
    Result := FRoot
  else
    Result := DefaultOutputDir;
end;

procedure TRecView.OpenFolder(const Dir: string);
var
  d, cam: string;
begin
  d := ExcludeTrailingPathDelimiter(ExpandFileName(Dir));
  cam := '';
  if Length(CamFolders(d)) = 0 then
  begin
    // chính thư mục một camera → gốc là thư mục cha, chọn hàng camera đó
    cam := ExtractFileName(d);
    d := ExtractFileDir(d);
  end;
  if SameFileName(IncludeTrailingPathDelimiter(d), IncludeTrailingPathDelimiter(DefaultOutputDir)) then
    FRoot := ''
  else
    FRoot := d;
  Scan;
  LoadDays;
  if cam <> '' then
    GotoTime(cam, Now);
  SetStatus(Format(_('Đang xem bản ghi trong %s'), [Root]));
end;

procedure TRecView.GotoTime(const Folder: string; T: TDateTime);
var
  d: string;
  i: Integer;
begin
  d := FormatDateTime('yyyy-mm-dd', T);
  i := CDay.Items.IndexOf(d);
  if i < 0 then
  begin
    LoadDays;
    i := CDay.Items.IndexOf(d);
  end;
  if i < 0 then
  begin
    SetStatus(Format(_('Không có bản ghi ngày %s trên máy này.'), [d]));
    Exit;
  end;
  CDay.ItemIndex := i;
  LoadTimeline;
  for i := 0 to High(FTl.FRows) do
    if SameText(FTl.FRows[i].Cam, Folder) then
    begin
      FTl.FRow := i;
      FTl.FAt := T;
      FTl.Invalidate;
      if Length(FTl.FRows) > 0 then
        FTlBox.VertScrollBar.Position := Max(0, i * FTl.PrefH div Length(FTl.FRows) - S(40));
      SetStatus(Format(_('%s · %s – bấm đúp thanh thời gian để phát'), [Folder, FormatDateTime('hh:nn:ss', T)]));
      Exit;
    end;
  SetStatus(Format(_('Kênh %s không có bản ghi ngày %s.'), [Folder, d]));
end;

procedure TRecView.OpenFile(const FN: string);
begin
  PlayPath(FN);
end;

function TRecView.Accepts(const FN: string): Boolean;
begin
  Result := FileKindOf(FN) in [fkVideo, fkImage];
end;

function TRecView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
begin
  Result := True;
  case Key of
    VK_F5: Scan;
    VK_RETURN: PlayClick(nil);
    VK_DELETE: DelClick(nil);
  else
    Result := inherited HandleKey(Key, Shift);
  end;
end;

end.
