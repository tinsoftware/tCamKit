{ tCamKit – hộp thoại Sự kiện (tLive): cảnh báo do camera / đầu ghi phát hiện (tcc_events) – mới nhất trước, lọc theo loại,
  tình trạng nghe của từng thiết bị (đang nghe / sai mật khẩu / không hỗ trợ). Bấm đúp hoặc "Xem kênh" → chọn ô của kênh đó.
  Đọc nhật ký camera-events.jsonl (tLive ghi), làm mới mỗi 2 giây. Tên thiết bị / kênh là dữ liệu cá nhân – chữ xanh lá. }
unit tcc_evdlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TEvPickEvent = procedure(const CamId: string; Ch: Integer) of object;

{ Status: mỗi dòng "thiết bị: tình trạng nghe" }
procedure ShowEvents(AOwner: TComponent; Status: TStrings; OnPick: TEvPickEvent);

implementation

uses
  Math, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, LCLIntf, Dialogs, StrUtils,
  tcc_ui, tcc_i18n, tcc_sys, tcc_events, tcc_view;

type
  TEvForm = class(TForm)
  private
    FList: TListView;
    FKind, FRange, FDev: TComboBox;
    FShown: array of Integer;   // chỉ số FEv của các dòng đang hiện (xuất CSV)
    FStat: TLabel;
    FTimer: TTimer;
    FEv: TCamEvents;
    FEvPrev: TCamEvents;        // FEv của lần dựng danh sách trước – Data của dòng chỉ vào đây khi dựng lại
    FFilledAt: QWord;
    FSig: string;
    FOnPick: TEvPickEvent;
    procedure Fill;
    procedure TickH(Sender: TObject);
    procedure KindChange(Sender: TObject);
    procedure PickClick(Sender: TObject);
    procedure ExportClick(Sender: TObject);
    procedure ReplayClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
  public
    constructor CreateEv(AOwner: TComponent; Status: TStrings; OnPick: TEvPickEvent);
  end;

constructor TEvForm.CreateEv(AOwner: TComponent; Status: TStrings; OnPick: TEvPickEvent);
var
  bar, hd, row: TPanel;
  b: TTccButton;
  col: TListColumn;
  k: TEvKind;
  lbl: TLabel;
  x: Integer;
begin
  inherited CreateNew(AOwner, 1);
  FOnPick := OnPick;
  Caption := _('Sự kiện từ camera');
  Position := poOwnerFormCenter;
  BorderIcons := [biSystemMenu, biMaximize];
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := ClrBg;
  Width := S(920);
  Height := Min(S(620), Screen.WorkAreaHeight - S(60));
  Constraints.MinWidth := S(640);
  Constraints.MinHeight := S(400);

  hd := TPanel.Create(Self);
  hd.Parent := Self;
  hd.Align := alTop;
  hd.BevelOuter := bvNone;
  hd.Color := ClrBg;
  hd.AutoSize := True;
  lbl := TLabel.Create(Self);
  lbl.Parent := hd;
  lbl.Align := alTop;
  lbl.ShowAccelChar := False;
  lbl.WordWrap := True;
  lbl.AutoSize := True;
  lbl.BorderSpacing.Left := S(16);
  lbl.BorderSpacing.Right := S(16);
  lbl.BorderSpacing.Top := S(10);
  lbl.Font.Color := ClrMuted;
  lbl.Caption := _('Cảnh báo do chính camera / đầu ghi phát hiện (chuyển động, vượt hàng rào, xâm nhập, người / xe, che camera, mất tín hiệu).') + ' ' +
    _('Bật và vẽ vùng phát hiện trên thiết bị – tCamKit chỉ nghe, không đổi cấu hình.');
  row := TPanel.Create(Self);
  row.Parent := hd;
  row.Align := alTop;
  row.Top := 1000;
  row.BevelOuter := bvNone;
  row.Color := ClrBg;
  row.Height := S(44);
  FKind := TComboBox.Create(Self);
  FKind.Parent := row;
  FKind.Style := csDropDownList;
  FKind.Items.Add(_('Mọi loại'));
  for k := Low(TEvKind) to High(TEvKind) do
    FKind.Items.Add(EvKindName(k));
  FKind.ItemIndex := 0;
  FKind.Align := alRight;
  FKind.Width := S(220);
  FKind.BorderSpacing.Right := S(16);
  FKind.BorderSpacing.Top := S(8);
  FKind.BorderSpacing.Bottom := S(8);
  FKind.OnChange := @KindChange;
  // khoảng thời gian + thiết bị (tìm lại sự kiện cũ – đọc cả nhật ký đã xoay vòng)
  FRange := TComboBox.Create(Self);
  FRange.Parent := row;
  FRange.Style := csDropDownList;
  FRange.Items.Add(_('500 sự kiện mới nhất'));
  FRange.Items.Add(_('Hôm nay'));
  FRange.Items.Add(_('Hôm qua'));
  FRange.Items.Add(_('7 ngày qua'));
  FRange.Items.Add(_('30 ngày qua'));
  FRange.ItemIndex := 0;
  FRange.Align := alRight;
  FRange.Width := S(170);
  FRange.BorderSpacing.Right := S(8);
  FRange.BorderSpacing.Top := S(8);
  FRange.BorderSpacing.Bottom := S(8);
  FRange.OnChange := @KindChange;
  FDev := TComboBox.Create(Self);
  FDev.Parent := row;
  FDev.Style := csDropDownList;
  FDev.Items.Add(_('Mọi thiết bị'));
  FDev.ItemIndex := 0;
  FDev.Align := alRight;
  FDev.Width := S(180);
  FDev.BorderSpacing.Right := S(8);
  FDev.BorderSpacing.Top := S(8);
  FDev.BorderSpacing.Bottom := S(8);
  FDev.OnChange := @KindChange;
  FStat := TLabel.Create(Self);
  FStat.Parent := row;
  FStat.Align := alClient;
  FStat.Layout := tlCenter;
  FStat.ShowAccelChar := False;
  FStat.BorderSpacing.Left := S(16);
  FStat.Font.Color := ClrText;
  if (Status <> nil) and (Status.Count > 0) then
    FStat.Caption := StringReplace(Trim(Status.Text), LineEnding, ' · ', [rfReplaceAll])
  else
    FStat.Caption := _('Chưa nghe thiết bị nào – bật ở Cài đặt › Chung › Xem trực tiếp.');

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
  b := TTccButton.Create(Self);
  b.Parent := bar;
  b.Caption := _('Xem kênh');
  b.Icon := 'monitor-play';
  b.Kind := bkPrimary;
  b.FitWidth;
  b.SetBounds(S(16), S(10), b.Width, S(32));
  b.OnClick := @PickClick;
  b := TTccButton.Create(Self);
  b.Parent := bar;
  b.Caption := _('Mở thư mục nhật ký');
  b.Icon := 'folder-open';
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(S(16) + S(150), S(10), b.Width, S(32));
  b.OnClick := @FolderClick;
  x := b.Left + b.Width + S(8);
  b := TTccButton.Create(Self);
  b.Parent := bar;
  b.Caption := _('Xem lại bản ghi');
  b.Icon := 'history';
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(x, S(10), b.Width, S(32));
  b.OnClick := @ReplayClick;
  x := b.Left + b.Width + S(8);
  b := TTccButton.Create(Self);
  b.Parent := bar;
  b.Caption := _('Xuất CSV');
  b.Icon := 'file-down';
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(x, S(10), b.Width, S(32));
  b.OnClick := @ExportClick;

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.BorderSpacing.Left := S(16);
  FList.BorderSpacing.Right := S(16);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.Font.Color := ClrMy;   // tên thiết bị / kênh – dữ liệu cá nhân
  FList.OnDblClick := @PickClick;
  col := FList.Columns.Add; col.Caption := _('Thời gian'); col.Width := S(150);
  col := FList.Columns.Add; col.Caption := _('Thiết bị'); col.Width := S(200);
  col := FList.Columns.Add; col.Caption := _('Kênh'); col.Width := S(170);
  col := FList.Columns.Add; col.Caption := _('Loại'); col.Width := S(180);
  col := FList.Columns.Add; col.Caption := _('Trạng thái'); col.Width := S(90);
  col := FList.Columns.Add; col.Caption := _('Nguồn'); col.Width := S(80);
  bar.Top := 30000;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 2000;
  FTimer.OnTimer := @TickH;
  Fill;
end;

procedure TEvForm.Fill;
var
  i, sel, nShown: Integer;
  it: TListItem;
  sig, dev, selCam: string;
  want: Integer;
  selT: TDateTime;
begin
  want := FKind.ItemIndex - 1;   // -1 = mọi loại
  // nhật ký chưa đổi (kích thước, giờ sửa) và bộ lọc như cũ → khỏi đọc lại tệp (có thể tới 5 MB) mỗi 2 giây
  sig := EventLogStamp + '|' + IntToStr(want) + '|' + IntToStr(FRange.ItemIndex) + '|' + IntToStr(FDev.ItemIndex);
  if sig = FSig then
    Exit;
  // chỉ có sự kiện mới (bộ lọc như cũ) ở khoảng 7 / 30 ngày: đọc + dựng lại hàng chục nghìn dòng mỗi 2 giây làm hộp thoại ì → 15 giây / lần
  if (FSig <> '') and (FRange.ItemIndex >= 3) and (Copy(sig, Pos('|', sig), MaxInt) = Copy(FSig, Pos('|', FSig), MaxInt)) and
    (GetTickCount64 - FFilledAt < 15000) then
    Exit;
  FFilledAt := GetTickCount64;
  case FRange.ItemIndex of
    1: FEv := ReadEventLogRange(Date, 0, 20000);
    2: FEv := ReadEventLogRange(Date - 1, Date, 20000);
    3: FEv := ReadEventLogRange(Date - 6, 0, 20000);
    4: FEv := ReadEventLogRange(Date - 29, 0, 20000);
  else
    FEv := ReadEventLog(0, 500);
  end;
  // danh sách thiết bị cho bộ lọc (giữ lựa chọn)
  dev := '';
  if FDev.ItemIndex > 0 then
    dev := FDev.Items[FDev.ItemIndex];
  for i := 0 to High(FEv) do
    if (FEv[i].CamName <> '') and (FDev.Items.IndexOf(FEv[i].CamName) < 0) then
      FDev.Items.Add(FEv[i].CamName);
  if dev <> '' then
    FDev.ItemIndex := Max(0, FDev.Items.IndexOf(dev));
  FSig := sig;
  // giữ dòng đang chọn theo sự kiện (giờ + thiết bị), không theo số thứ tự – sự kiện mới chèn lên đầu làm lựa chọn nhảy
  selT := 0;
  selCam := '';
  if (FList.Selected <> nil) and (PtrInt(FList.Selected.Data) <= High(FEvPrev)) then
  begin
    selT := FEvPrev[PtrInt(FList.Selected.Data)].T;
    selCam := FEvPrev[PtrInt(FList.Selected.Data)].CamName;
  end;
  sel := -1;
  FEvPrev := FEv;
  SetLength(FShown, Length(FEv));
  nShown := 0;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to High(FEv) do
    begin
      if (want >= 0) and (Ord(FEv[i].Kind) <> want) then
        Continue;
      if (dev <> '') and not SameText(FEv[i].CamName, dev) then
        Continue;
      if nShown >= 3000 then
        Break;
      FShown[nShown] := i;
      Inc(nShown);
      if (selT > 0) and (FEv[i].T = selT) and (FEv[i].CamName = selCam) then
        sel := FList.Items.Count;
      it := FList.Items.Add;
      it.Caption := FormatDateTime('dd"/"mm hh:nn:ss', FEv[i].T);
      it.SubItems.Add(FEv[i].CamName);
      it.SubItems.Add(FEv[i].ChName);
      it.SubItems.Add(EvKindName(FEv[i].Kind));
      if FEv[i].Active then
        it.SubItems.Add(_('bắt đầu'))
      else
        it.SubItems.Add(_('kết thúc'));
      it.SubItems.Add(UpperCase(FEv[i].Src));
      it.Data := Pointer(PtrInt(i));
    end;
  finally
    FList.Items.EndUpdate;
  end;
  SetLength(FShown, nShown);
  if (sel >= 0) and (sel < FList.Items.Count) then
    FList.ItemIndex := sel;
  if FList.Items.Count = 0 then
    Caption := _('Sự kiện từ camera')
  else
    Caption := _('Sự kiện từ camera') + Format(' (%d)', [FList.Items.Count]);
end;

procedure TEvForm.TickH(Sender: TObject);
begin
  Fill;
end;

procedure TEvForm.KindChange(Sender: TObject);
begin
  FSig := '';
  Fill;
end;

procedure TEvForm.PickClick(Sender: TObject);
var
  i: Integer;
begin
  if (FList.Selected = nil) or not Assigned(FOnPick) then
    Exit;
  i := PtrInt(FList.Selected.Data);
  if (i < 0) or (i > High(FEv)) then
    Exit;
  FOnPick(FEv[i].CamId, FEv[i].Ch);
  ModalResult := mrOk;
end;

procedure TEvForm.ReplayClick(Sender: TObject);
var
  i: Integer;
begin
  if FList.Selected = nil then
    Exit;
  i := PtrInt(FList.Selected.Data);
  if (i < 0) or (i > High(FEv)) then
    Exit;
  if (FEv[i].Folder = '') or not Assigned(GOpenRecAt) then
  begin
    MessageDlg(Caption, _('Sự kiện này không gắn với thư mục ghi nào.'), mtInformation, [mbOK], 0);
    Exit;
  end;
  ModalResult := mrOk;
  GOpenRecAt(FEv[i].Folder, FEv[i].T);
end;

{ xuất các dòng đang hiện (theo bộ lọc) ra CSV UTF-8 – Excel mở được; tên thiết bị / kênh là dữ liệu cá nhân của người dùng }
procedure TEvForm.ExportClick(Sender: TObject);
var
  sd: TSaveDialog;
  L: TStringList;
  i, k: Integer;

  function Q(const V: string): string;
  begin
    Result := '"' + StringReplace(V, '"', '""', [rfReplaceAll]) + '"';
  end;

begin
  if Length(FShown) = 0 then
    Exit;
  sd := TSaveDialog.Create(Self);
  L := TStringList.Create;
  try
    sd.Title := _('Xuất danh sách sự kiện');
    sd.Filter := 'CSV (*.csv)|*.csv';   {noi18n}
    sd.DefaultExt := 'csv';   {noi18n}
    sd.FileName := 'su-kien-camera_' + FormatDateTime('yyyy-mm-dd', Now) + '.csv';   {noi18n}
    if not sd.Execute then
      Exit;
    L.Add(Q(_('Thời gian')) + ',' + Q(_('Thiết bị')) + ',' + Q(_('Kênh')) + ',' + Q(_('Loại')) + ',' + Q(_('Trạng thái')) + ',' + Q(_('Nguồn')));
    for k := 0 to High(FShown) do
    begin
      i := FShown[k];
      L.Add(Q(FormatDateTime('yyyy-mm-dd hh:nn:ss', FEv[i].T)) + ',' + Q(FEv[i].CamName) + ',' + Q(FEv[i].ChName) + ',' +
        Q(EvKindName(FEv[i].Kind)) + ',' + Q(StrUtils.IfThen(FEv[i].Active, _('bắt đầu'), _('kết thúc'))) + ',' + Q(UpperCase(FEv[i].Src)));
    end;
    L.WriteBOM := True;   // Excel nhận UTF-8
    try
      L.SaveToFile(sd.FileName);
    except
      on E: Exception do
      begin
        MessageDlg(Caption, E.Message, mtError, [mbOK], 0);
        Exit;
      end;
    end;
    FStat.Caption := Format(_('Đã xuất %d sự kiện: %s'), [Length(FShown), sd.FileName]);
  finally
    L.Free;
    sd.Free;
  end;
end;

procedure TEvForm.FolderClick(Sender: TObject);
begin
  OpenInShell(ExtractFilePath(EventLogFile));
end;

procedure TEvForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure ShowEvents(AOwner: TComponent; Status: TStrings; OnPick: TEvPickEvent);
var
  f: TEvForm;
begin
  f := TEvForm.CreateEv(AOwner, Status, OnPick);
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

end.
