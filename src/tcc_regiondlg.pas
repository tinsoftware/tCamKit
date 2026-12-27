{ tCamKit 1.0 – hộp thoại khoanh vùng trên một khung hình (theo tGKIT): kéo chuột vẽ khung chữ nhật.
  Dùng cho Tìm theo vùng (một vùng) và Vùng che riêng tư (nhiều vùng, tô đen khi xuất). Vùng trả về theo tỉ lệ 0..1. }
unit tcc_regiondlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_forensic;

{ ImageFile = ảnh khung hình (jpg). Multi: nhiều vùng (vùng che); False = một vùng (vẽ lại thay vùng cũ). True nếu bấm Đồng ý }
function PickRegions(const Title, Hint, ImageFile: string; Multi: Boolean; var R: TZones): Boolean;

implementation

uses
  Math, Types, Forms, Controls, Graphics, ExtCtrls, StdCtrls, tcc_ui, tcc_i18n, tcc_brand;

type
  TRegionBox = class(TCustomControl)
  private
    FPic: TPicture;
    FMulti: Boolean;
    FDragging: Boolean;
    FP0, FP1: TPoint;
    function ImgRect: TRect;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    Regions: TZones;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

  TRegionForm = class(TForm)
  private
    FBox: TRegionBox;
    procedure ClearClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  end;

constructor TRegionBox.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPic := TPicture.Create;
  Color := clBlack;
  DoubleBuffered := True;
  Cursor := crCross;
end;

destructor TRegionBox.Destroy;
begin
  FPic.Free;
  inherited Destroy;
end;

function TRegionBox.ImgRect: TRect;
var
  iw, ih: Integer;
  k: Double;
begin
  iw := Max(1, FPic.Width);
  ih := Max(1, FPic.Height);
  if (FPic.Width = 0) or (FPic.Height = 0) then
  begin
    iw := 16;
    ih := 9;
  end;
  k := Min(ClientWidth / iw, ClientHeight / ih);
  Result.Left := (ClientWidth - Round(iw * k)) div 2;
  Result.Top := (ClientHeight - Round(ih * k)) div 2;
  Result.Right := Result.Left + Round(iw * k);
  Result.Bottom := Result.Top + Round(ih * k);
end;

procedure TRegionBox.Paint;
var
  ir, rr: TRect;
  i: Integer;

  procedure DrawR(const Rc: TRect; Clr: TColor);
  begin
    Canvas.Brush.Style := bsClear;
    Canvas.Pen.Color := Clr;
    Canvas.Pen.Width := Max(2, S(2));
    Canvas.Rectangle(Rc);
  end;

begin
  Canvas.Brush.Color := clBlack;
  Canvas.FillRect(ClientRect);
  ir := ImgRect;
  if FPic.Graphic <> nil then
    Canvas.StretchDraw(ir, FPic.Graphic);
  for i := 0 to High(Regions) do
  begin
    rr.Left := ir.Left + Round(Regions[i].X * (ir.Right - ir.Left));
    rr.Top := ir.Top + Round(Regions[i].Y * (ir.Bottom - ir.Top));
    rr.Right := rr.Left + Round(Regions[i].W * (ir.Right - ir.Left));
    rr.Bottom := rr.Top + Round(Regions[i].H * (ir.Bottom - ir.Top));
    if FMulti then
    begin
      Canvas.Brush.Style := bsSolid;
      Canvas.Brush.Color := clBlack;
      Canvas.FillRect(rr);
    end;
    DrawR(rr, ClrWarn);
  end;
  if FDragging then
    DrawR(Types.Rect(Min(FP0.X, FP1.X), Min(FP0.Y, FP1.Y), Max(FP0.X, FP1.X), Max(FP0.Y, FP1.Y)), ClrPrimary);
end;

procedure TRegionBox.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbRight then
  begin
    // chuột phải: bỏ vùng vẽ sau cùng
    if Length(Regions) > 0 then
      SetLength(Regions, Length(Regions) - 1);
    Invalidate;
    Exit;
  end;
  FDragging := True;
  FP0 := Types.Point(X, Y);
  FP1 := FP0;
end;

procedure TRegionBox.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  if FDragging then
  begin
    FP1 := Types.Point(X, Y);
    Invalidate;
  end;
end;

procedure TRegionBox.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  ir: TRect;
  r: TZone;
  w, h: Double;
begin
  inherited MouseUp(Button, Shift, X, Y);
  if not FDragging then
    Exit;
  FDragging := False;
  ir := ImgRect;
  w := Max(1, ir.Right - ir.Left);
  h := Max(1, ir.Bottom - ir.Top);
  r.X := EnsureRange((Min(FP0.X, X) - ir.Left) / w, 0, 1);
  r.Y := EnsureRange((Min(FP0.Y, Y) - ir.Top) / h, 0, 1);
  r.W := EnsureRange((Max(FP0.X, X) - ir.Left) / w, 0, 1) - r.X;
  r.H := EnsureRange((Max(FP0.Y, Y) - ir.Top) / h, 0, 1) - r.Y;
  if (r.W >= 0.02) and (r.H >= 0.02) then
  begin
    if not FMulti then
      SetLength(Regions, 0);
    SetLength(Regions, Length(Regions) + 1);
    Regions[High(Regions)] := r;
  end;
  Invalidate;
end;

procedure TRegionForm.ClearClick(Sender: TObject);
begin
  SetLength(FBox.Regions, 0);
  FBox.Invalidate;
end;

procedure TRegionForm.OkClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TRegionForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function PickRegions(const Title, Hint, ImageFile: string; Multi: Boolean; var R: TZones): Boolean;
var
  f: TRegionForm;
  hd: TTccHeader;
  lbl: TLabel;
  ft: TPanel;
  b: TTccButton;
  w, h: Integer;

  function Btn(const Cap, Ic: string; K: TBtnKind; Ev: TNotifyEvent): TTccButton;
  begin
    Result := TTccButton.Create(f);
    Result.Parent := ft;
    Result.Kind := K;
    Result.Caption := Cap;
    Result.Icon := Ic;
    Result.FitWidth;
    Result.OnClick := Ev;
  end;

begin
  Result := False;
  f := TRegionForm.CreateNew(nil, 1);
  try
    f.Caption := AppName + ' – ' + Title;
    f.BorderStyle := bsSizeable;
    f.Position := poScreenCenter;
    f.Font.Name := UIFontBody;
    f.Font.Size := FS(9);
    f.Color := clWhite;
    w := Min(S(960), Screen.WorkAreaWidth - S(40));
    h := Min(S(700), Screen.WorkAreaHeight - S(60));
    f.SetBounds(0, 0, w, h);
    f.Constraints.MinWidth := S(560);
    f.Constraints.MinHeight := S(420);
    hd := TTccHeader.Create(f);
    hd.Parent := f;
    hd.Align := alTop;
    hd.Height := S(60);
    hd.SubTitle := Title;
    lbl := TLabel.Create(f);
    lbl.Parent := f;
    lbl.Align := alTop;
    lbl.BorderSpacing.Around := S(12);
    lbl.WordWrap := True;
    lbl.ShowAccelChar := False;
    lbl.Font.Color := ClrMuted;
    lbl.Caption := Hint;
    lbl.Top := hd.Top + hd.Height + 1;   // alTop: dưới thanh đầu
    ft := TPanel.Create(f);
    ft.Parent := f;
    ft.Align := alBottom;
    ft.Height := S(60);
    ft.BevelOuter := bvNone;
    ft.Color := ClrSoft;
    ft.ParentColor := False;
    f.FBox := TRegionBox.Create(f);
    f.FBox.Parent := f;
    f.FBox.Align := alClient;
    f.FBox.BorderSpacing.Left := S(12);
    f.FBox.BorderSpacing.Right := S(12);
    f.FBox.FMulti := Multi;
    f.FBox.Regions := Copy(R);
    try
      if FileExists(ImageFile) then
        f.FBox.FPic.LoadFromFile(ImageFile);
    except
    end;
    // chân hộp: [Xoá hết] … [Huỷ] [Đồng ý]
    b := Btn(_('Xoá hết'), 'eraser', bkLight, @f.ClearClick);
    b.SetBounds(S(12), S(12), b.Width, S(36));
    // alRight: nút tạo trước nằm ngoài cùng bên phải
    b := Btn(_('Đồng ý'), 'check', bkPrimary, @f.OkClick);
    b.Align := alRight;
    b.BorderSpacing.Around := S(12);
    b := Btn(_('Huỷ'), '', bkLight, @f.CancelClick);
    b.Align := alRight;
    b.BorderSpacing.Top := S(12);
    b.BorderSpacing.Bottom := S(12);
    if f.ShowModal = mrOk then
    begin
      R := Copy(f.FBox.Regions);
      Result := True;
    end;
  finally
    f.Free;
  end;
end;

end.
