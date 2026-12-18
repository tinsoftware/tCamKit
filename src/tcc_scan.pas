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
    FList: TListView;
    EPrefix: TEdit;
    LHint: TLabel;
    FFound: TFoundDevices;
    FCancel: Boolean;
    FProg: Integer;
    FPrefix: string;
    FTimer: TTimer;
    FOnAdd: TAddCamEvent;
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
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
    property OnAddCamera: TAddCamEvent read FOnAdd write FOnAdd;
  end;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys;

constructor TScanView.Create(AOwner: TComponent; AMode: TMode);
var
  pnlTop: TPanel;
  lbl: TLabel;
  col: TListColumn;
  ip: string;
begin
  inherited Create(AOwner, AMode);
  AddBtn(_('Dò camera'), 'radar', bkPrimary, @ScanClick);
  AddBtn(_('Dừng'), 'square', bkLight, @StopClick);
  AddGap;
  AddBtn(_('Thêm vào lưới xem'), 'plus', bkLight, @AddClick);
  AddBtn(_('Mở trang quản trị'), 'external-link', bkLight, @WebClick);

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
  LHint.SetBounds(EPrefix.Left + EPrefix.Width + S(24), S(22), S(700), S(20));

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

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 300;
  FTimer.Enabled := False;
  FTimer.OnTimer := @ProgTick;
  SetStatus(_('Bấm Dò camera để tìm camera và đầu ghi trong mạng nội bộ.'));
end;

procedure TScanView.WorkScan;
begin
  FFound := DiscoverAll(FPrefix, FCancel, FProg);
end;

procedure TScanView.ScanClick(Sender: TObject);
begin
  if Busy then
    Exit;
  FCancel := False;
  FProg := 0;
  FPrefix := Trim(EPrefix.Text);
  FList.Items.Clear;
  RunWork(@WorkScan, _('Đang dò camera'), @ScanDone);
  FTimer.Enabled := True;
end;

procedure TScanView.StopClick(Sender: TObject);
begin
  FCancel := True;
end;

procedure TScanView.ProgTick(Sender: TObject);
begin
  if Busy then
    SetStatus(Format(_('Đang dò camera… %d%%'), [FProg]))
  else
    FTimer.Enabled := False;
end;

procedure TScanView.ScanDone(Ok: Boolean; const Err: string);
var
  i: Integer;
begin
  FTimer.Enabled := False;
  if not Ok then
  begin
    Fail(Err);
    Exit;
  end;
  Fill;
  if Length(FFound) = 0 then
    SetStatus(_('Không thấy camera nào. Kiểm tra máy tính cùng mạng với camera, hoặc nhập đúng dải mạng rồi dò lại.'))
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
