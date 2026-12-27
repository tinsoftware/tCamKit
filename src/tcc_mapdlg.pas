{ tCamKit – sơ đồ mặt bằng (tLive): mỗi địa điểm một ảnh bản vẽ (PNG / JPG – chép vào DataDir/maps/), đặt điểm camera (thiết bị + kênh,
  toạ độ 0..1 theo ảnh) lên ảnh. Xem: bấm điểm → xem kênh đó trên lưới; điểm nháy cam khi kênh đang có cảnh báo từ camera (tcc_events).
  Sửa: bật "Đặt camera", chọn kênh rồi bấm vào ảnh; kéo điểm để dời; chuột phải điểm → Bỏ khỏi sơ đồ. Lưu DataDir/maps.json.
  Ảnh sơ đồ và vị trí camera là dữ liệu của người dùng – chỉ lưu trên máy. }
unit tcc_mapdlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams;

type
  TMapPickEvent = procedure(const CamId: string; Ch: Integer) of object;
  TMapAlertQuery = function(const CamId: string; Ch: Integer): Boolean of object;

procedure ShowFloorMap(AOwner: TComponent; const Cams: TCameras; const Site: string; OnPick: TMapPickEvent; OnAlert: TMapAlertQuery);

implementation

uses
  Math, Types, StrUtils, FileUtil, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Dialogs, Menus, fpjson, jsonparser,
  tcc_ui, tcc_i18n, tcc_sys, tcc_lock;

type
  TMark = record
    CamId: string;
    Ch: Integer;
    X, Y: Double;
  end;

  TMapForm = class(TForm)
  private
    FCams: TCameras;
    FSites: TStrArr;
    FSite: string;
    FImgFile: string;
    FMarks: array of TMark;
    FPic: TPicture;
    FBox: TPaintBox;
    FSiteBox, FChanBox: TComboBox;
    FEdit: TCheckBox;
    FHint: TLabel;
    FTimer: TTimer;
    FDrag, FHot, FMenuMark: Integer;
    FOnPick: TMapPickEvent;
    FOnAlert: TMapAlertQuery;
    FChanKeys: TStringList;   // mục của FChanBox → "camId#kênh"
    FMenu: TPopupMenu;
    procedure LoadSite(const Site: string);
    procedure SaveSite;
    function ImgRect: TRect;
    function MarkAt(X, Y: Integer): Integer;
    function CamIdx(const Id: string): Integer;
    function MarkTitle(const M: TMark): string;
    function MarkPrivate(const M: TMark): Boolean;
    procedure BoxPaint(Sender: TObject);
    procedure BoxDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure BoxMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure BoxUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure SiteChange(Sender: TObject);
    procedure ImageClick(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure RemoveClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure TickH(Sender: TObject);
  private
    FWasAlert: Boolean;
  public
    constructor CreateMap(AOwner: TComponent; const Cams: TCameras; const Site: string; OnPick: TMapPickEvent; OnAlert: TMapAlertQuery);
    destructor Destroy; override;
  end;

function MapsDir: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'maps' + PathDelim;   {noi18n}
end;

function MapsFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'maps.json';   {noi18n}
end;

function LoadAll: TJSONArray;
var
  d: TJSONData;
  L: TStringList;
begin
  Result := nil;
  if FileExists(MapsFile) then
  begin
    L := TStringList.Create;
    try
      try
        L.LoadFromFile(MapsFile);
        d := GetJSON(L.Text);
        if d is TJSONArray then
          Result := TJSONArray(d)
        else
          d.Free;
      except
      end;
    finally
      L.Free;
    end;
  end;
  if Result = nil then
    Result := TJSONArray.Create;
end;

constructor TMapForm.CreateMap(AOwner: TComponent; const Cams: TCameras; const Site: string; OnPick: TMapPickEvent; OnAlert: TMapAlertQuery);
var
  hd, bar: TPanel;
  b: TTccButton;
  i, k, idx: Integer;
  x: Integer;
begin
  inherited CreateNew(AOwner, 1);
  FCams := Copy(Cams);
  FOnPick := OnPick;
  FOnAlert := OnAlert;
  FPic := TPicture.Create;
  FChanKeys := TStringList.Create;
  FDrag := -1;
  FHot := -1;
  Caption := _('Sơ đồ mặt bằng');
  Position := poOwnerFormCenter;
  BorderIcons := [biSystemMenu, biMaximize];
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := ClrBg;
  Width := Min(S(1100), Screen.WorkAreaWidth - S(40));
  Height := Min(S(760), Screen.WorkAreaHeight - S(60));
  Constraints.MinWidth := S(700);
  Constraints.MinHeight := S(480);

  hd := TPanel.Create(Self);
  hd.Parent := Self;
  hd.Align := alTop;
  hd.Height := S(54);
  hd.BevelOuter := bvNone;
  hd.Color := ClrBg;
  FSiteBox := TComboBox.Create(Self);
  FSiteBox.Parent := hd;
  FSiteBox.Style := csDropDownList;
  FSiteBox.SetBounds(S(16), S(13), S(200), S(28));
  FSites := SiteList(FCams);
  FSiteBox.Items.Add(_('Chưa xếp địa điểm'));
  for i := 0 to High(FSites) do
    FSiteBox.Items.Add(FSites[i]);
  idx := 0;
  for i := 0 to High(FSites) do
    if SameText(FSites[i], Site) then
      idx := i + 1;
  FSiteBox.ItemIndex := idx;
  FSiteBox.OnChange := @SiteChange;
  b := TTccButton.Create(Self);
  b.Parent := hd;
  b.Caption := _('Chọn ảnh sơ đồ…');
  b.Icon := 'image-plus';
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(S(228), S(10), b.Width, S(34));
  b.OnClick := @ImageClick;
  x := b.Left + b.Width + S(16);
  FEdit := TCheckBox.Create(Self);
  FEdit.Parent := hd;
  FEdit.Caption := _('Đặt camera');
  FEdit.SetBounds(x, S(16), S(120), S(24));
  FEdit.OnChange := @EditChange;
  FChanBox := TComboBox.Create(Self);
  FChanBox.Parent := hd;
  FChanBox.Style := csDropDownList;
  FChanBox.SetBounds(x + S(126), S(13), S(300), S(28));
  FChanBox.Font.Color := ClrMy;   // tên camera – dữ liệu cá nhân
  for i := 0 to High(FCams) do
    for k := 0 to ChanCount(FCams[i]) - 1 do
    begin
      if PrivateHidden(ChanPrivate(FCams[i], ChanNo(FCams[i], k))) then
        Continue;
      FChanBox.Items.Add(IfThen(IsNvr(FCams[i]), FCams[i].Name + ' · ' + ChanName(FCams[i], ChanNo(FCams[i], k)), FCams[i].Name));
      FChanKeys.Add(FCams[i].Id + '#' + IntToStr(ChanNo(FCams[i], k)));
    end;
  if FChanBox.Items.Count > 0 then
    FChanBox.ItemIndex := 0;
  FChanBox.Enabled := False;

  bar := TPanel.Create(Self);
  bar.Parent := Self;
  bar.Align := alBottom;
  bar.Height := S(52);
  bar.BevelOuter := bvNone;
  bar.Color := ClrBg;
  b := TTccButton.Create(Self);
  b.Parent := bar;
  b.Caption := _('Đóng');
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(bar.ClientWidth - b.Width - S(16), S(10), b.Width, S(32));
  b.Anchors := [akTop, akRight];
  b.OnClick := @CloseClick;
  FHint := TLabel.Create(Self);
  FHint.Parent := bar;
  FHint.ShowAccelChar := False;
  FHint.Font.Color := ClrMuted;
  FHint.SetBounds(S(16), S(17), S(800), S(20));

  FBox := TPaintBox.Create(Self);
  FBox.Parent := Self;
  FBox.Align := alClient;
  FBox.BorderSpacing.Around := S(12);
  FBox.OnPaint := @BoxPaint;
  FBox.OnMouseDown := @BoxDown;
  FBox.OnMouseMove := @BoxMove;
  FBox.OnMouseUp := @BoxUp;
  bar.Top := 30000;

  FMenu := TPopupMenu.Create(Self);
  with FMenu.Items do
  begin
    Add(TMenuItem.Create(FMenu));
    Items[0].Caption := _('Bỏ khỏi sơ đồ');
    Items[0].OnClick := @RemoveClick;
  end;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 500;
  FTimer.OnTimer := @TickH;
  LoadSite(IfThen(idx = 0, '', FSites[Max(0, idx - 1)]));
end;

destructor TMapForm.Destroy;
begin
  FPic.Free;
  FChanKeys.Free;
  inherited Destroy;
end;

procedure TMapForm.LoadSite(const Site: string);
var
  all: TJSONArray;
  o, m: TJSONObject;
  marks: TJSONArray;
  i, k: Integer;
begin
  FSite := Site;
  FImgFile := '';
  FMarks := nil;
  FPic.Clear;
  all := LoadAll;
  try
    for i := 0 to all.Count - 1 do
      if (all.Items[i] is TJSONObject) and SameText(TJSONObject(all.Items[i]).Get('site', ''), Site) then
      begin
        o := TJSONObject(all.Items[i]);
        FImgFile := o.Get('image', '');
        marks := o.Get('marks', TJSONArray(nil));
        if marks <> nil then
          for k := 0 to marks.Count - 1 do
            if marks.Items[k] is TJSONObject then
            begin
              m := TJSONObject(marks.Items[k]);
              SetLength(FMarks, Length(FMarks) + 1);
              FMarks[High(FMarks)].CamId := m.Get('cam', '');
              FMarks[High(FMarks)].Ch := m.Get('ch', 1);
              FMarks[High(FMarks)].X := EnsureRange(m.Get('x', 0.5), 0, 1);
              FMarks[High(FMarks)].Y := EnsureRange(m.Get('y', 0.5), 0, 1);
            end;
      end;
  finally
    all.Free;
  end;
  if (FImgFile <> '') and FileExists(MapsDir + FImgFile) then
    try
      FPic.LoadFromFile(MapsDir + FImgFile);
    except
      FPic.Clear;
    end;
  if FPic.Graphic = nil then
    FHint.Caption := _('Chưa có ảnh sơ đồ cho địa điểm này – bấm Chọn ảnh sơ đồ… (ảnh chụp bản vẽ, ảnh màn hình Google Maps, sơ đồ vẽ tay…).')
  else if FEdit.Checked then
    FHint.Caption := _('Chọn kênh rồi bấm vào ảnh để đặt · kéo điểm để dời · chuột phải điểm để bỏ.')
  else
    FHint.Caption := _('Bấm điểm camera để xem kênh đó · điểm nháy cam = đang có cảnh báo từ camera.');
  FBox.Invalidate;
end;

procedure TMapForm.SaveSite;
var
  all, marks: TJSONArray;
  o: TJSONObject;
  i: Integer;
begin
  all := LoadAll;
  try
    for i := all.Count - 1 downto 0 do
      if (all.Items[i] is TJSONObject) and SameText(TJSONObject(all.Items[i]).Get('site', ''), FSite) then
        all.Delete(i);
    marks := TJSONArray.Create;
    for i := 0 to High(FMarks) do
      marks.Add(TJSONObject.Create(['cam', FMarks[i].CamId, 'ch', FMarks[i].Ch, 'x', RoundTo(FMarks[i].X, -4), 'y', RoundTo(FMarks[i].Y, -4)]));
    o := TJSONObject.Create(['site', FSite, 'image', FImgFile]);
    o.Add('marks', marks);
    all.Add(o);
    SaveTextFileSafe(MapsFile, all.FormatJSON);   // ghi tạm rồi đổi tên – không mất điểm đã đặt khi ghi dở
  finally
    all.Free;
  end;
end;

{ vùng vẽ ảnh: vừa khung, giữ tỉ lệ }
function TMapForm.ImgRect: TRect;
var
  w, h, bw, bh: Integer;
begin
  bw := FBox.Width;
  bh := FBox.Height;
  if (FPic.Graphic = nil) or (FPic.Width = 0) or (FPic.Height = 0) then
    Exit(Types.Rect(0, 0, bw, bh));
  if bw * FPic.Height > bh * FPic.Width then
  begin
    h := bh;
    w := bh * FPic.Width div FPic.Height;
  end
  else
  begin
    w := bw;
    h := bw * FPic.Height div FPic.Width;
  end;
  Result := Types.Rect((bw - w) div 2, (bh - h) div 2, (bw - w) div 2 + w, (bh - h) div 2 + h);
end;

function TMapForm.CamIdx(const Id: string): Integer;
var
  i: Integer;
begin
  for i := 0 to High(FCams) do
    if FCams[i].Id = Id then
      Exit(i);
  Result := -1;
end;

function TMapForm.MarkPrivate(const M: TMark): Boolean;
var
  ci: Integer;
begin
  ci := CamIdx(M.CamId);
  Result := (ci >= 0) and PrivateHidden(ChanPrivate(FCams[ci], M.Ch));
end;

function TMapForm.MarkTitle(const M: TMark): string;
var
  ci: Integer;
begin
  ci := CamIdx(M.CamId);
  if ci < 0 then
    Exit('?');
  if IsNvr(FCams[ci]) then
    Result := FCams[ci].Name + ' · ' + ChanName(FCams[ci], M.Ch)
  else
    Result := FCams[ci].Name;
end;

function TMapForm.MarkAt(X, Y: Integer): Integer;
var
  r: TRect;
  i, mx, my: Integer;
begin
  r := ImgRect;
  for i := High(FMarks) downto 0 do
  begin
    if MarkPrivate(FMarks[i]) then
      Continue;
    mx := r.Left + Round(FMarks[i].X * (r.Right - r.Left));
    my := r.Top + Round(FMarks[i].Y * (r.Bottom - r.Top));
    if Sqr(X - mx) + Sqr(Y - my) <= Sqr(S(14)) then
      Exit(i);
  end;
  Result := -1;
end;

procedure TMapForm.BoxPaint(Sender: TObject);
var
  cv: TCanvas;
  r: TRect;
  i, mx, my, rad: Integer;
  t: string;
  alert: Boolean;
begin
  cv := FBox.Canvas;
  cv.Brush.Color := HexToColor('#E2E8F0');
  cv.FillRect(Types.Rect(0, 0, FBox.Width, FBox.Height));
  r := ImgRect;
  if FPic.Graphic <> nil then
    cv.StretchDraw(r, FPic.Graphic)
  else
  begin
    cv.Font.Color := ClrMuted;
    cv.Font.Size := FS(11);
    t := _('Chưa có ảnh sơ đồ');
    cv.Brush.Style := bsClear;
    cv.TextOut((FBox.Width - cv.TextWidth(t)) div 2, FBox.Height div 2 - S(10), t);
    cv.Brush.Style := bsSolid;
    Exit;
  end;
  rad := S(11);
  cv.Font.Name := UIFontBody;
  cv.Font.Size := FS(8);
  cv.Font.Style := [fsBold];
  for i := 0 to High(FMarks) do
  begin
    if MarkPrivate(FMarks[i]) then
      Continue;   // kênh riêng tư chưa mở khoá – không hiện điểm
    mx := r.Left + Round(FMarks[i].X * (r.Right - r.Left));
    my := r.Top + Round(FMarks[i].Y * (r.Bottom - r.Top));
    alert := Assigned(FOnAlert) and FOnAlert(FMarks[i].CamId, FMarks[i].Ch);
    cv.Pen.Color := clWhite;
    cv.Pen.Width := Max(2, S(2));
    if alert and ((GetTickCount64 div 500) mod 2 = 0) then
      cv.Brush.Color := ClrWarn
    else if i = FHot then
      cv.Brush.Color := ClrPrimary
    else
      cv.Brush.Color := ClrMy;
    cv.Ellipse(mx - rad, my - rad, mx + rad, my + rad);
    cv.Pen.Width := 1;
    // nhãn tên kênh – dữ liệu cá nhân
    t := MarkTitle(FMarks[i]);
    cv.Brush.Color := HexToColor('#0F172A');
    cv.FillRect(Types.Rect(mx + rad + S(2), my - S(9), mx + rad + S(10) + cv.TextWidth(t), my + S(9)));
    cv.Font.Color := clWhite;
    cv.Brush.Style := bsClear;
    cv.TextOut(mx + rad + S(6), my - cv.TextHeight('Ag') div 2, t);
    cv.Brush.Style := bsSolid;
  end;
end;

procedure TMapForm.BoxDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  m, k: Integer;
  r: TRect;
  key: string;
begin
  m := MarkAt(X, Y);
  if Button = mbRight then
  begin
    if m >= 0 then
    begin
      FMenuMark := m;
      FMenu.PopUp;
    end;
    Exit;
  end;
  if Button <> mbLeft then
    Exit;
  if FEdit.Checked then
  begin
    if m >= 0 then
    begin
      FDrag := m;
      Exit;
    end;
    // đặt kênh đang chọn vào chỗ bấm (đã có trên sơ đồ thì dời tới đây)
    r := ImgRect;
    if (FPic.Graphic = nil) or (FChanBox.ItemIndex < 0) or not PtInRect(r, Types.Point(X, Y)) then
      Exit;
    key := FChanKeys[FChanBox.ItemIndex];
    m := -1;
    for k := 0 to High(FMarks) do
      if FMarks[k].CamId + '#' + IntToStr(FMarks[k].Ch) = key then
        m := k;
    if m < 0 then
    begin
      SetLength(FMarks, Length(FMarks) + 1);
      m := High(FMarks);
      FMarks[m].CamId := Copy(key, 1, Pos('#', key) - 1);
      FMarks[m].Ch := StrToIntDef(Copy(key, Pos('#', key) + 1, 9), 1);
    end;
    FMarks[m].X := (X - r.Left) / Max(1, r.Right - r.Left);
    FMarks[m].Y := (Y - r.Top) / Max(1, r.Bottom - r.Top);
    SaveSite;
    if FChanBox.ItemIndex < FChanBox.Items.Count - 1 then
      FChanBox.ItemIndex := FChanBox.ItemIndex + 1;   // đặt liên tiếp nhanh
    FBox.Invalidate;
    Exit;
  end;
  if (m >= 0) and Assigned(FOnPick) then
  begin
    FOnPick(FMarks[m].CamId, FMarks[m].Ch);
    ModalResult := mrOk;
  end;
end;

procedure TMapForm.BoxMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  r: TRect;
  h: Integer;
begin
  if FDrag >= 0 then
  begin
    r := ImgRect;
    FMarks[FDrag].X := EnsureRange((X - r.Left) / Max(1, r.Right - r.Left), 0, 1);
    FMarks[FDrag].Y := EnsureRange((Y - r.Top) / Max(1, r.Bottom - r.Top), 0, 1);
    FBox.Invalidate;
    Exit;
  end;
  h := MarkAt(X, Y);
  if h <> FHot then
  begin
    FHot := h;
    if h >= 0 then
      FBox.Cursor := crHandPoint
    else
      FBox.Cursor := crDefault;
    FBox.Invalidate;
  end;
end;

procedure TMapForm.BoxUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FDrag >= 0 then
  begin
    FDrag := -1;
    SaveSite;
  end;
end;

procedure TMapForm.RemoveClick(Sender: TObject);
var
  i: Integer;
begin
  if (FMenuMark < 0) or (FMenuMark > High(FMarks)) then
    Exit;
  for i := FMenuMark to High(FMarks) - 1 do
    FMarks[i] := FMarks[i + 1];
  SetLength(FMarks, Length(FMarks) - 1);
  SaveSite;
  FBox.Invalidate;
end;

procedure TMapForm.SiteChange(Sender: TObject);
begin
  if FSiteBox.ItemIndex <= 0 then
    LoadSite('')
  else
    LoadSite(FSites[FSiteBox.ItemIndex - 1]);
end;

procedure TMapForm.ImageClick(Sender: TObject);
var
  od: TOpenDialog;
  dst: string;
begin
  od := TOpenDialog.Create(Self);
  try
    od.Title := _('Chọn ảnh sơ đồ mặt bằng');
    od.Filter := _('Ảnh') + ' (*.png;*.jpg;*.jpeg;*.bmp)|*.png;*.jpg;*.jpeg;*.bmp';   {noi18n}
    if not od.Execute then
      Exit;
    ForceDirectories(MapsDir);
    // tên theo địa điểm + thời gian (không giữ tên gốc – có thể chứa thông tin riêng)
    dst := 'map_' + FormatDateTime('yyyymmdd_hhnnss', Now) + LowerCase(ExtractFileExt(od.FileName));   {noi18n}
    if not FileUtil.CopyFile(od.FileName, MapsDir + dst) then
    begin
      MessageDlg(Caption, _('Không chép được ảnh.'), mtError, [mbOK], 0);
      Exit;
    end;
    if (FImgFile <> '') and FileExists(MapsDir + FImgFile) then
      SysUtils.DeleteFile(MapsDir + FImgFile);
    FImgFile := dst;
    SaveSite;
    LoadSite(FSite);
    FEdit.Checked := True;
  finally
    od.Free;
  end;
end;

procedure TMapForm.EditChange(Sender: TObject);
begin
  FChanBox.Enabled := FEdit.Checked;
  LoadSite(FSite);
end;

procedure TMapForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{ chỉ vẽ lại khi có điểm đang nháy (hoặc vừa hết nháy) – vẽ cả ảnh mặt bằng gốc (ảnh điện thoại 12 MP) 2 lần / giây tốn CPU vô ích }
procedure TMapForm.TickH(Sender: TObject);
var
  i: Integer;
  any: Boolean;
begin
  if not Assigned(FOnAlert) or (Length(FMarks) = 0) then
    Exit;
  any := False;
  for i := 0 to High(FMarks) do
    if FOnAlert(FMarks[i].CamId, FMarks[i].Ch) then
    begin
      any := True;
      Break;
    end;
  if any or FWasAlert then
    FBox.Invalidate;
  FWasAlert := any;
end;

procedure ShowFloorMap(AOwner: TComponent; const Cams: TCameras; const Site: string; OnPick: TMapPickEvent; OnAlert: TMapAlertQuery);
var
  f: TMapForm;
begin
  f := TMapForm.CreateMap(AOwner, Cams, Site, OnPick, OnAlert);
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

end.
