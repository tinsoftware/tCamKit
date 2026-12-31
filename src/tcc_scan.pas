{ tCamKit – tScan: dò camera / đầu ghi trong mạng nội bộ (ONVIF WS-Discovery + quét cổng 554, 80, 8000, 37777, 34567, 9000…
  trên dải /24 của máy này), đoán hãng, rồi Thêm vào lưới xem (mở hộp thoại camera điền sẵn – Lấy từ ONVIF lấy đường dẫn luồng).
  Chỉ đọc – không đăng nhập thử mật khẩu, không đổi cấu hình thiết bị. }
unit tcc_scan;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Forms, Dialogs, LCLType,
  tcc_ui, tcc_field, tcc_modes, tcc_view, tcc_cams, tcc_onvif;

type
  TAddCamEvent = procedure(const C: TCamera) of object;

  TScanView = class(TModeView)
  private
    // khối trường giao diện (đổi ngôn ngữ / cỡ chữ – Relive): chỉ kiểu lớp TComponent
    FScUiFirst: Pointer;
    FList: TListView;
    EPrefix: TEdit;
    LHint: TLabel;
    FScUiLast: Pointer;
    FSelIp: string;            // dòng đang chọn trước khi dựng lại
    FScanned: Boolean;         // đã dò xong ít nhất một lần
    FFound: TFoundDevices;
    FCancel: Boolean;
    FProg: Integer;
    FPrefix: string;
    FTimer: TTimer;
    FOnAdd: TAddCamEvent;
    FPublicNet: Boolean;
    procedure FwClick(Sender: TObject);
    procedure ScanClick(Sender: TObject);
    procedure StopClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure WebClick(Sender: TObject);
    procedure ListDbl(Sender: TObject);
    procedure WorkScan;
    procedure ScanDone(Ok: Boolean; const Err: string);
    procedure ProgTick(Sender: TObject);
    procedure Fill;
    function SelDev: Integer;
    procedure ResultStatus;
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
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
    property OnAddCamera: TAddCamEvent read FOnAdd write FOnAdd;
  end;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_settings, tcc_uistate;

{ cần hướng dẫn tường lửa trước khi dò: Windows (Defender hỏi lần đầu app nghe trả lời UDP / TCP); TCC_FW_HINT=1 để thử nơi khác }
function FwHintApplies: Boolean;
begin
  {$IFDEF WINDOWS}
  Result := True;
  {$ELSE}
  Result := GetEnvironmentVariable('TCC_FW_HINT') = '1';
  {$ENDIF}
end;

type
  TFwDlg = class(TForm)
  private
    procedure NetClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  end;

procedure TFwDlg.NetClick(Sender: TObject);
begin
  OpenInShell('ms-settings:network-status');   {noi18n}
end;

procedure TFwDlg.OkClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TFwDlg.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{ hộp thoại hướng dẫn tường lửa; True = bắt đầu dò. AskOnly = chỉ xem (nút Đóng) }
function ShowFwHint(AOwner: TComponent; AskOnly: Boolean): Boolean;
const
  LINES = 6;
var
  f: TFwDlg;
  lbl: TLabel;
  cb: TCheckBox;
  b: TTccButton;
  i, y, w: Integer;
  txt: array[0..LINES - 1] of string;
  bm: TBitmap;

  { chiều cao nhãn xuống dòng: đếm dòng theo từng từ (đo bằng đúng phông của hộp thoại) }
  function LinesH(const T: string; AW: Integer): Integer;
  var
    k, n: Integer;
    ln, wd: string;
  begin
    n := 1;
    ln := '';
    for k := 1 to WordCount(T, [' ']) do
    begin
      wd := ExtractWord(k, T, [' ']);
      if (ln <> '') and (bm.Canvas.TextWidth(ln + ' ' + wd) > AW - S(6)) then
      begin
        Inc(n);
        ln := wd;
      end
      else if ln = '' then
        ln := wd
      else
        ln := ln + ' ' + wd;
    end;
    Result := n * (bm.Canvas.TextHeight('Ag') + S(2));
  end;

begin
  txt[0] := _('Để tìm camera, tCamKit gửi câu hỏi trong mạng nội bộ (ONVIF, SADP, DHIP) và chờ camera trả lời.') + ' ' +
    _('Lần đầu dò, Windows có thể hiện hộp thoại "Windows Defender Firewall has blocked some features of this app".');
  txt[1] := '1. ' + _('Tích ô "Private networks" (mạng riêng: nhà, cơ quan) rồi bấm "Allow access" (Cho phép).');
  txt[2] := '2. ' + _('Chỉ tích "Public networks" (mạng công cộng) nếu bạn tin tưởng mạng đang dùng – không nên ở quán cà phê, sân bay.');
  txt[3] := '3. ' + _('Nếu Windows chỉ tích sẵn ô Public: mạng này đang được đặt là Công cộng. Nên đổi sang Riêng: Cài đặt › Mạng & Internet › Thuộc tính › Mạng riêng (nút bên dưới).');
  txt[4] := '4. ' + _('Lần dò đầu có thể chưa thấy camera vì Windows chặn trong lúc chờ bạn chọn – bấm Dò camera lần nữa.');
  txt[5] := _('tCamKit chỉ nghe trả lời trong mạng nội bộ: không mở cổng ra Internet, không thử mật khẩu, không đổi cấu hình thiết bị.');
  f := TFwDlg.CreateNew(AOwner, 1);
  bm := TBitmap.Create;
  try
    bm.Canvas.Font.Name := UIFontBody;
    bm.Canvas.Font.Size := FS(9);
    f.Caption := _('Trước khi dò camera – tường lửa Windows');
    f.BorderStyle := bsDialog;
    f.Position := poOwnerFormCenter;
    f.Color := clWhite;
    f.Font.Name := UIFontBody;
    f.Font.Size := FS(9);
    f.ClientWidth := S(640);
    w := f.ClientWidth - S(48);
    lbl := TLabel.Create(f);
    lbl.Parent := f;
    lbl.ShowAccelChar := False;
    lbl.Caption := _('Cho phép tCamKit trên tường lửa');
    lbl.Font.Name := UIFontHead;
    lbl.Font.Size := FS(12);
    lbl.Font.Style := [fsBold];
    lbl.Font.Color := ClrInk;
    lbl.SetBounds(S(24), S(18), w, S(28));
    y := S(56);
    for i := 0 to LINES - 1 do
    begin
      lbl := TLabel.Create(f);
      lbl.Parent := f;
      lbl.ShowAccelChar := False;
      lbl.WordWrap := True;
      lbl.AutoSize := False;
      lbl.Caption := txt[i];
      if i = LINES - 1 then
        lbl.Font.Color := ClrMuted
      else
        lbl.Font.Color := ClrInk;
      if (i >= 1) and (i <= 4) then
        lbl.SetBounds(S(36), y, w - S(12), LinesH(txt[i], w - S(12)))
      else
        lbl.SetBounds(S(24), y, w, LinesH(txt[i], w));
      y := y + lbl.Height + S(10);
    end;
    cb := nil;
    if not AskOnly then
    begin
      cb := TCheckBox.Create(f);
      cb.Parent := f;
      cb.Caption := _('Không hiện lại trước mỗi lần dò');
      cb.Checked := True;
      cb.SetBounds(S(24), y + S(2), w, S(24));
      y := y + S(34);
    end;
    {$IFDEF WINDOWS}
    b := TTccButton.Create(f);
    b.Parent := f;
    b.Caption := _('Mở cài đặt mạng');
    b.Icon := 'settings-2';
    b.Kind := bkLight;
    b.FitWidth;
    b.SetBounds(S(24), y + S(6), b.Width, S(34));
    b.OnClick := @f.NetClick;
    {$ENDIF}
    b := TTccButton.Create(f);
    b.Parent := f;
    if AskOnly then
      b.Caption := _('Đóng')
    else
      b.Caption := _('Hủy');
    b.Kind := bkLight;
    b.FitWidth;
    b.SetBounds(f.ClientWidth - S(24) - b.Width, y + S(6), b.Width, S(34));
    b.OnClick := @f.CancelClick;
    if not AskOnly then
    begin
      w := b.Left;
      b := TTccButton.Create(f);
      b.Parent := f;
      b.Caption := _('Đã hiểu, bắt đầu dò');
      b.Icon := 'radar';
      b.Kind := bkPrimary;
      b.FitWidth;
      b.SetBounds(w - S(10) - b.Width, y + S(6), b.Width, S(34));
      b.OnClick := @f.OkClick;
    end;
    f.ClientHeight := y + S(58);
    Result := f.ShowModal = mrOk;
    if Result and (cb <> nil) then
      SetCfgFwHintDone(cb.Checked);
  finally
    bm.Free;
    f.Free;
  end;
end;


constructor TScanView.Create(AOwner: TComponent; AMode: TMode);
begin
  inherited Create(AOwner, AMode);
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 300;
  FTimer.Enabled := False;
  FTimer.OnTimer := @ProgTick;
  BuildUi;
  SetStatus(_('Bấm Dò camera để tìm camera và đầu ghi trong mạng nội bộ.'));
end;

procedure TScanView.BuildUi;
var
  pnlTop: TPanel;
  lbl: TLabel;
  col: TListColumn;
  ip: string;
begin
  AddBtn(_('Dò camera'), 'radar', bkPrimary, @ScanClick);
  AddBtn(_('Dừng'), 'square', bkLight, @StopClick);
  AddGap;
  AddBtn(_('Thêm vào lưới xem'), 'plus', bkLight, @AddClick);
  AddBtn(_('Mở trang quản trị'), 'external-link', bkLight, @WebClick);
  if FwHintApplies then
    AddBtn(_('Tường lửa…'), 'info', bkLight, @FwClick);

  pnlTop := TPanel.Create(Self);
  pnlTop.Parent := Work;
  pnlTop.Align := alTop;
  pnlTop.Height := S(64);
  pnlTop.BevelOuter := bvNone;
  pnlTop.Color := ClrBg;
  lbl := TLabel.Create(Self);
  lbl.Parent := pnlTop;
  lbl.ShowAccelChar := False;
  lbl.Caption := _('Dải mạng (3 số đầu của địa chỉ IP):');
  lbl.SetBounds(S(16), S(22), S(260), S(20));
  lbl.AutoSize := True;
  EPrefix := TEdit.Create(Self);
  EPrefix.Parent := pnlTop;
  EPrefix.SetBounds(lbl.Left + lbl.Width + S(20), S(18), S(160), S(22));
  // để trống = mọi card mạng (dải /24 của từng card, tối đa 4 dải)
  EPrefix.TextHint := _('Tất cả card mạng');
  ip := LocalIPv4;
  if ip <> '' then
    EPrefix.Hint := Copy(ip, 1, RPos('.', ip) - 1);
  EPrefix.ShowHint := EPrefix.Hint <> '';
  LHint := TLabel.Create(Self);
  LHint.Parent := pnlTop;
  LHint.ShowAccelChar := False;
  LHint.Font.Color := ClrMuted;
  LHint.Caption := _('Để trống: dò mọi card mạng (ONVIF, SADP, DHIP, quét cổng). Máy tính phải cùng mạng với camera.');
  LHint.WordWrap := True;
  LHint.AutoSize := False;
  LHint.SetBounds(EPrefix.Left + EPrefix.Width + S(24), S(12), pnlTop.ClientWidth - EPrefix.Left - EPrefix.Width - S(40), S(42));
  LHint.Anchors := [akLeft, akTop, akRight];
  LHint.Layout := tlCenter;

  FList := TListView.Create(Self);
  FList.Parent := Work;
  FList.Align := alClient;
  FList.BorderSpacing.Around := S(12);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.HideSelection := False;
  FList.OnDblClick := @ListDbl;
  col := FList.Columns.Add; col.Caption := _('Địa chỉ IP'); col.Width := S(140);
  col := FList.Columns.Add; col.Caption := _('Hãng (đoán)'); col.Width := S(200);
  col := FList.Columns.Add; col.Caption := _('Tên / model'); col.Width := S(260);
  col := FList.Columns.Add; col.Caption := _('Cổng đang mở'); col.Width := S(200);
  col := FList.Columns.Add; col.Caption := _('Địa chỉ MAC'); col.Width := S(150);
  col := FList.Columns.Add; col.Caption := _('Số sê-ri'); col.Width := S(200);
  col := FList.Columns.Add; col.Caption := _('Tìm thấy qua'); col.Width := S(130);
  col := FList.Columns.Add; col.Caption := 'ONVIF'; col.Width := S(300);   {noi18n}
  WrapBox(FList);
end;

function TScanView.KeepOnRelive(C: TComponent): Boolean;
begin
  Result := (C = FTimer) or inherited KeepOnRelive(C);
end;

procedure TScanView.BeforeRelive;
var
  i: Integer;
begin
  FSelIp := '';
  i := SelDev;
  if i >= 0 then
    FSelIp := FFound[i].Ip;
end;

{ dò đang chạy: luồng nền ghi FFound / FProg của chính đối tượng này → chạy tiếp; xong thì ScanDone điền bảng mới }
procedure TScanView.AfterRelive;
var
  i: Integer;
begin
  if Busy then
    Exit;
  Fill;
  // chữ trạng thái theo ngôn ngữ mới
  if not FScanned then
    SetStatus(_('Bấm Dò camera để tìm camera và đầu ghi trong mạng nội bộ.'))
  else
    ResultStatus;
  if FSelIp <> '' then
    for i := 0 to FList.Items.Count - 1 do
      if FList.Items[i].Caption = FSelIp then
      begin
        FList.Items[i].Selected := True;
        FList.Items[i].MakeVisible(False);
        Break;
      end;
end;

procedure TScanView.ClearUiRefs(Freed: TFPList);
begin
  inherited ClearUiRefs(Freed);
  UiBlockClear(@FScUiFirst, @FScUiLast, Freed);
end;

function TScanView.CheckUiRefs(Live: TFPList): string;
begin
  Result := inherited CheckUiRefs(Live);
  if Result = '' then
    Result := UiBlockCheck(@FScUiFirst, @FScUiLast, Live, 'TScanView');  {noi18n}
end;

{ đóng app giữa lúc dò: báo dừng trước khi TModeView.Destroy chờ luồng (không thì giao diện treo tới khi quét hết mọi dải mạng) }
destructor TScanView.Destroy;
begin
  FCancel := True;
  inherited Destroy;
end;

procedure TScanView.WorkScan;
begin
  FFound := DiscoverAll(FPrefix, FCancel, FProg);
  if not FCancel then
    FPublicNet := WinPublicNetwork;   // PowerShell tới 8 giây – bỏ khi đã bấm Dừng / đóng app
end;

procedure TScanView.ScanClick(Sender: TObject);
begin
  if Busy then
    Exit;
  FCancel := False;
  FProg := 0;
  // Windows: hướng dẫn tường lửa trước lần dò đầu (hộp thoại Defender hiện ra giữa lúc dò và chặn trả lời của camera)
  if FwHintApplies and not CfgFwHintDone then
    if not ShowFwHint(GetParentForm(Self), False) then
      Exit;
  FPrefix := Trim(EPrefix.Text);
  if (FPrefix <> '') and (NormalizePrefix(FPrefix) = '') then
  begin
    Info(_('Dải mạng không hợp lệ – nhập dạng 192.168.1 (hoặc 192.168.1.0/24).'));
    Exit;
  end;
  FList.Items.Clear;
  RunWork(@WorkScan, _('Đang dò camera'), @ScanDone);
  FTimer.Enabled := True;
end;

procedure TScanView.FwClick(Sender: TObject);
begin
  ShowFwHint(GetParentForm(Self), True);
end;

procedure TScanView.StopClick(Sender: TObject);
begin
  FCancel := True;
end;

procedure TScanView.ProgTick(Sender: TObject);
begin
  if FReliving then
    Exit;
  if Busy then
    SetStatus(Format(_('Đang dò camera… %d%%'), [FProg]))
  else
    FTimer.Enabled := False;
end;

procedure TScanView.ScanDone(Ok: Boolean; const Err: string);
begin
  FTimer.Enabled := False;
  FScanned := Ok;
  if not Ok then
  begin
    Fail(Err);
    Exit;
  end;
  Fill;
  ResultStatus;
end;

{ dòng trạng thái theo kết quả dò (ScanDone và sau khi dựng lại giao diện – ngôn ngữ mới) }
procedure TScanView.ResultStatus;
var
  i: Integer;
begin
  if Length(FFound) = 0 then
  begin
    if FPublicNet then
      SetStatus(_('Không thấy camera nào. Windows đang đặt mạng này là Công cộng – tường lửa chặn trả lời của camera: đổi sang Mạng riêng hoặc bấm Tường lửa… để xem cách cho phép, rồi dò lại.'))
    else if FwHintApplies then
      SetStatus(_('Không thấy camera nào. Kiểm tra máy tính cùng mạng với camera; nếu vừa bấm Cho phép trên hộp thoại tường lửa, bấm Dò camera lần nữa (xem Tường lửa…).'))
    else
      SetStatus(_('Không thấy camera nào. Kiểm tra máy tính cùng mạng với camera, hoặc nhập đúng dải mạng rồi dò lại.'));
  end
  else
  begin
    SetStatus(Format(_('Tìm thấy %d thiết bị. Chọn một dòng rồi bấm Thêm vào lưới xem.'), [Length(FFound)]));
    for i := 0 to High(FFound) do
      if FFound[i].NotActivated then
      begin
        SetStatus(Format(_('Tìm thấy %d thiết bị. Có thiết bị chưa kích hoạt: đặt mật khẩu lần đầu bằng trang quản trị hoặc công cụ của hãng rồi mới xem được.'),
          [Length(FFound)]));
        Break;
      end;
  end;
end;

procedure TScanView.Fill;
var
  i: Integer;
  it: TListItem;
  d: TFoundDevice;
begin
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to High(FFound) do
    begin
      d := FFound[i];
      it := FList.Items.Add;
      it.Caption := d.Ip;
      if d.Brand <> '' then
        it.SubItems.Add(BrandName(d.Brand))
      else if d.Maker <> '' then
        it.SubItems.Add(d.Maker)
      else
        it.SubItems.Add('?');
      it.SubItems.Add(Trim(d.Name + IfThen((d.Name <> '') and (d.Model <> ''), ' · ', '') + d.Model));
      it.SubItems.Add(PortsText(d));
      it.SubItems.Add(d.Mac);
      it.SubItems.Add(d.Serial);
      it.SubItems.Add(StringReplace(d.Via, 'Port', _('Cổng'), []) + IfThen(d.NotActivated, ' · ' + _('chưa kích hoạt'), ''));
      it.SubItems.Add(d.Onvif);
      it.Data := Pointer(PtrInt(i));
    end;
  finally
    FList.Items.EndUpdate;
  end;
end;

function TScanView.SelDev: Integer;
begin
  if FList.Selected = nil then
    Exit(-1);
  Result := PtrInt(FList.Selected.Data);
  if (Result < 0) or (Result > High(FFound)) then
    Result := -1;
end;

procedure TScanView.AddClick(Sender: TObject);
var
  i: Integer;
  d: TFoundDevice;
  c: TCamera;
begin
  i := SelDev;
  if i < 0 then
  begin
    Info(_('Chọn một thiết bị trong danh sách trước.'));
    Exit;
  end;
  d := FFound[i];
  c := Default(TCamera);
  c.Id := NewCamId;
  c.Host := d.Ip;
  c.Ch := 1;
  c.Onvif := d.Onvif;
  c.Serial := d.Serial;
  c.Brand := d.Brand;
  if BrandIndex(c.Brand) < 0 then
  begin
    if d.Onvif <> '' then
      c.Brand := 'onvif'
    else
      c.Brand := 'custom';
  end;
  c.User := BRANDS[BrandIndex(c.Brand)].User;
  c.Name := Trim(IfThen(d.Name <> '', d.Name, BrandName(c.Brand)) + ' ' + d.Ip);
  if Assigned(FOnAdd) then
    FOnAdd(c);
end;

procedure TScanView.ListDbl(Sender: TObject);
begin
  AddClick(Sender);
end;

procedure TScanView.WebClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelDev;
  if i < 0 then
    Exit;
  if HasPort(FFound[i], 80) or not HasPort(FFound[i], 443) then
    OpenInShell('http://' + FFound[i].Ip + '/')
  else
    OpenInShell('https://' + FFound[i].Ip + '/');
end;

function TScanView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
begin
  if Key = VK_F5 then
  begin
    ScanClick(nil);
    Exit(True);
  end;
  Result := inherited HandleKey(Key, Shift);
end;

end.
