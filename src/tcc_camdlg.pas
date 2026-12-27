{ tCamKit – hộp thoại Thêm / Sửa camera (tGKIT: thanh đầu · nội dung · chân cố định):
  tên, hãng (mẫu đường dẫn theo hãng), địa chỉ IP, cổng, kênh, tài khoản, mật khẩu (ô ẩn), đường dẫn tự nhập / ONVIF,
  ghi chú theo hãng, xem trước đường dẫn (mật khẩu ẩn), Kiểm tra luồng (ffprobe trong luồng nền), Lấy từ ONVIF. }
unit tcc_camdlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Dialogs, LCLType,
  tcc_ui, tcc_field, tcc_combo, tcc_cams;

{ True nếu người dùng bấm Lưu; C đã cập nhật }
{ Sites: địa điểm đã có (gợi ý trong ô Địa điểm) }
function EditCamera(AOwner: TComponent; var C: TCamera; IsNew: Boolean; const Sites: TStrArr = nil): Boolean;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_stream, tcc_onvif;

type
  TProbeThread = class(TThread)
  public
    Url, XAddr, User, Pass: string;
    Info: TStreamInfo;
    Streams: TOnvifStreams;
    OnvifErr: string;
    Done: Boolean;
    // dò kênh (MaxCh > 0)
    Cam: TCamera;
    MaxCh, Prog: Integer;
    Cancel: Boolean;
    Found: TChanFound;
    ApiNames: TStrArr;
    ApiSrc: string;
    function UrlOf(Ch: Integer): string;
  protected
    procedure Execute; override;
  end;

  TCamDlg = class(TForm)
  private
    FCam: TCamera;
    FHd: TTccHeader;
    FFoot, FBody: TPanel;
    EName, EHost, EPort, ECh, EChans, EUser, EPass, EUrl, EUrlSub, EAlt: TEdit;
    CSite: TTccCombo;
    CBrand: TTccCombo;
    LNote, LUrl, LTest, LUrlCap, LUrlSubCap: TLabel;
    BTest, BOnvif, BDetect, BSave, BCancel: TTccButton;
    FThread: TProbeThread;
    FOldPass: string;
    LPassHint: TLabel;
    FTimer: TTimer;
    FY: Integer;
    function Field(const Cap: string; X, W: Integer; AY: Integer): TEdit;
    procedure Changed(Sender: TObject);
    procedure BrandChanged(Sender: TObject);
    procedure TestClick(Sender: TObject);
    procedure OnvifClick(Sender: TObject);
    procedure DetectClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure Tick(Sender: TObject);
    procedure FootResize(Sender: TObject);
    procedure ReadBack;
    function ManualUrl: Boolean;
  public
    constructor CreateDlg(AOwner: TComponent; const C: TCamera; IsNew: Boolean; const Sites: TStrArr);
    destructor Destroy; override;
    property Cam: TCamera read FCam;
  end;

function TProbeThread.UrlOf(Ch: Integer): string;
begin
  Result := StreamUrlCh(Cam, Ch, False);
end;

procedure TProbeThread.Execute;
var
  e: string;
begin
  try
    if MaxCh > 0 then
    begin
      if not ApiChannels(Cam, ApiNames, ApiSrc, e) then
      begin
        ApiNames := nil;
        Found := DetectChannels(@UrlOf, MaxCh, Prog, Cancel);
      end;
    end
    else if XAddr <> '' then
    begin
      if not OnvifStreams(XAddr, User, Pass, Streams, e) then
        OnvifErr := e;
    end
    else
      Info := ProbeStream(Url);
  except
    on Ex: Exception do
    begin
      Info.Err := Ex.Message;
      OnvifErr := Ex.Message;
    end;
  end;
  Done := True;
end;

function MakeLabel(AOwner: TComponent; AParent: TWinControl; const Txt: string; X, Y, W: Integer; Clr: TColor): TLabel;
begin
  Result := TLabel.Create(AOwner);
  Result.Parent := AParent;
  Result.ShowAccelChar := False;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.Caption := Txt;
  Result.Font.Color := Clr;
  Result.SetBounds(X, Y, W, S(20));
end;

constructor TCamDlg.CreateDlg(AOwner: TComponent; const C: TCamera; IsNew: Boolean; const Sites: TStrArr);
var
  i, w, x2, half: Integer;
  ln: TPanel;
begin
  inherited CreateNew(AOwner, 1);
  FCam := C;
  if IsNew then
    Caption := _('Thêm camera') + ' – ' + AppName
  else
    Caption := _('Sửa camera') + ' – ' + AppName;
  BorderStyle := bsSizeable;
  BorderIcons := [biSystemMenu];
  Position := poOwnerFormCenter;
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := clWhite;
  ClientWidth := Min(S(720), Screen.WorkAreaWidth - S(40));
  ClientHeight := Min(S(746), Screen.WorkAreaHeight - S(60));
  KeyPreview := True;

  FHd := TTccHeader.Create(Self);
  FHd.Parent := Self;
  FHd.Align := alTop;
  FHd.Height := S(60);
  if IsNew then
    FHd.SubTitle := _('Thêm camera')
  else
    FHd.SubTitle := _('Sửa camera');

  FFoot := TPanel.Create(Self);
  FFoot.Parent := Self;
  FFoot.Align := alBottom;
  FFoot.Height := S(60);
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

  FBody := TPanel.Create(Self);
  FBody.Parent := Self;
  FBody.Align := alClient;
  FBody.BevelOuter := bvNone;
  FBody.Color := clWhite;
  FBody.ParentColor := False;

  w := ClientWidth - S(48);
  half := (w - S(16)) div 2;
  x2 := S(24) + half + S(16);
  FY := S(16);
  EName := Field(_('Tên gợi nhớ'), S(24), half, FY);
  // hãng
  MakeLabel(Self, FBody, _('Hãng / loại thiết bị'), x2, FY, half, ClrText);
  CBrand := TTccCombo.Create(Self);
  CBrand.Parent := FBody;
  CBrand.SetBounds(x2, FY + S(22), half, S(34));
  for i := 0 to High(BRANDS) do
    CBrand.Items.Add(BrandName(BRANDS[i].Key));
  CBrand.DropDownCount := 18;
  FY := FY + S(66);
  MakeLabel(Self, FBody, _('Địa điểm (cửa hàng, chi nhánh, nhà…)'), S(24), FY, half, ClrText);
  CSite := TTccCombo.Create(Self);
  CSite.Parent := FBody;
  CSite.Style := csDropDown;
  CSite.SetBounds(S(24), FY + S(22), half, S(34));
  for i := 0 to High(Sites) do
    CSite.Items.Add(Sites[i]);
  EAlt := Field(_('Địa chỉ dự phòng: DDNS, IP VPN (cách nhau dấu phẩy)'), x2, half, FY);
  EAlt.Hint := _('VD: cuahang.ddns.net:5541, 100.101.12.7 – app thử địa chỉ chính trước, không được thì tự chuyển sang địa chỉ kế.');
  EAlt.ShowHint := True;
  FY := FY + S(66);
  EHost := Field(_('Địa chỉ IP / tên miền'), S(24), half, FY);
  EPort := Field(_('Cổng RTSP'), x2, (half - S(24)) div 3, FY);
  ECh := Field(_('Kênh'), x2 + (half - S(24)) div 3 + S(12), (half - S(24)) div 3, FY);
  EChans := Field(_('Số kênh'), x2 + 2 * ((half - S(24)) div 3 + S(12)), (half - S(24)) div 3, FY);
  EChans.Hint := _('Đầu ghi: số kênh (4, 8, 16, 32…) – mỗi kênh một ô trên lưới. Camera lẻ: để 1.');
  EChans.ShowHint := True;
  FY := FY + S(66);
  EUser := Field(_('Tài khoản'), S(24), half, FY);
  EPass := Field(_('Mật khẩu'), x2, half, FY);
  EPass.PasswordChar := '*';
  FY := FY + S(66);
  LPassHint := MakeLabel(Self, FBody, '', x2, FY - S(8), half, ClrMuted);
  LPassHint.Height := S(34);
  FY := FY + S(28);
  LUrlCap := MakeLabel(Self, FBody, _('Đường dẫn luồng chính (rtsp://… hoặc http://…)'), S(24), FY, w, ClrText);
  EUrl := Field('', S(24), w, FY);
  FY := FY + S(66);
  LUrlSubCap := MakeLabel(Self, FBody, _('Đường dẫn luồng phụ (không bắt buộc – dùng cho lưới nhiều camera)'), S(24), FY, w, ClrText);
  EUrlSub := Field('', S(24), w, FY);
  FY := FY + S(66);
  LNote := MakeLabel(Self, FBody, '', S(24), FY, w, ClrMuted);
  LNote.Height := S(40);
  FY := FY + S(44);
  LUrl := MakeLabel(Self, FBody, '', S(24), FY, w, ClrPrimary);
  LUrl.Height := S(36);
  FY := FY + S(40);
  LTest := MakeLabel(Self, FBody, '', S(24), FY, w, ClrText);
  LTest.Height := S(40);

  BTest := TTccButton.Create(Self);
  BTest.Parent := FFoot;
  BTest.Caption := _('Kiểm tra luồng');
  BTest.Icon := 'play';
  BTest.Kind := bkLight;
  BTest.FitWidth;
  BTest.SetBounds(S(24), S(12), BTest.Width, S(36));
  BTest.OnClick := @TestClick;
  BOnvif := TTccButton.Create(Self);
  BOnvif.Parent := FFoot;
  BOnvif.Caption := _('Lấy từ ONVIF');
  BOnvif.Icon := 'radar';
  BOnvif.Kind := bkLight;
  BOnvif.FitWidth;
  BOnvif.SetBounds(BTest.Left + BTest.Width + S(10), S(12), BOnvif.Width, S(36));
  BOnvif.OnClick := @OnvifClick;
  BDetect := TTccButton.Create(Self);
  BDetect.Parent := FFoot;
  BDetect.Caption := _('Dò kênh');
  BDetect.Icon := 'scan-search';
  BDetect.Kind := bkLight;
  BDetect.FitWidth;
  BDetect.SetBounds(BOnvif.Left + BOnvif.Width + S(10), S(12), BDetect.Width, S(36));
  BDetect.Hint := _('Thử từng kênh của đầu ghi (tối đa 32) để biết kênh nào có hình');
  BDetect.ShowHint := True;
  BDetect.OnClick := @DetectClick;
  BCancel := TTccButton.Create(Self);
  BCancel.Parent := FFoot;
  BCancel.Caption := _('Hủy');
  BCancel.Kind := bkGhost;
  BCancel.FitWidth;
  BCancel.Height := S(36);
  BCancel.Top := S(12);
  BCancel.OnClick := @CancelClick;
  BSave := TTccButton.Create(Self);
  BSave.Parent := FFoot;
  BSave.Caption := _('Lưu');
  BSave.Icon := 'check';
  BSave.Kind := bkPrimary;
  BSave.Upper := True;
  BSave.FitWidth;
  BSave.Height := S(36);
  BSave.Top := S(12);
  BSave.OnClick := @SaveClick;
  FFoot.OnResize := @FootResize;
  FootResize(nil);

  // giá trị
  EName.Text := C.Name;
  CSite.Text := C.Site;
  EAlt.Text := '';
  for i := 0 to High(C.Alt) do
    EAlt.Text := EAlt.Text + IfThen(i > 0, ', ', '') + C.Alt[i];
  i := BrandIndex(C.Brand);
  if i < 0 then
    i := BrandIndex('custom');
  CBrand.ItemIndex := i;
  EHost.Text := C.Host;
  EPort.Text := IntToStr(C.Port);
  ECh.Text := IntToStr(Max(1, C.Ch));
  EChans.Text := IntToStr(Max(1, C.Chans));
  EUser.Text := C.User;
  // mật khẩu đã lưu không bao giờ hiện lại (kể cả trong app): ô để trống, để trống khi lưu = giữ mật khẩu cũ
  EPass.Text := '';
  FOldPass := C.Pass;
  if (C.Pass <> '') and not IsNew then
    LPassHint.Caption := _('Đã lưu mật khẩu (mã hóa, không hiện lại). Để trống để giữ nguyên, gõ mới để thay.');
  EUrl.Text := C.Url;
  EUrlSub.Text := C.UrlSub;
  if (C.Serial <> '') and (C.Host = '') then
    LTest.Caption := Format(_('Thiết bị P2P (số sê-ri %s): nhập địa chỉ IP trong mạng nội bộ để xem trực tiếp bằng RTSP.'), [C.Serial]);
  if (C.User <> '') and (C.Pass = '') and not IsNew then
    LTest.Caption := Trim(LTest.Caption + ' ' + _('Nhập mật khẩu của camera (danh sách nhập vào không mang mật khẩu).'));
  for i := 0 to FBody.ControlCount - 1 do
    if FBody.Controls[i] is TEdit then
      TEdit(FBody.Controls[i]).OnChange := @Changed;
  // dữ liệu cá nhân (tên gợi nhớ, địa chỉ, tài khoản) chữ xanh lá – quy ước chung tinsoftware
  EName.Font.Color := ClrMy;
  EHost.Font.Color := ClrMy;
  EUser.Font.Color := ClrMy;
  CBrand.OnChange := @BrandChanged;
  BrandChanged(nil);

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 200;
  FTimer.OnTimer := @Tick;
end;

destructor TCamDlg.Destroy;
begin
  if FThread <> nil then
  begin
    // ffprobe / ONVIF / API kênh không dừng giữa chừng được (tới 15 giây) – không chờ: luồng chỉ ghi vào trường của chính nó,
    // để nó tự giải phóng khi xong (Huỷ hộp thoại lúc đang Kiểm tra luồng trên IP sai trước đây đơ cả app)
    FThread.Cancel := True;
    if FThread.Finished then
      FThread.Free
    else
      FThread.FreeOnTerminate := True;
    FThread := nil;
  end;
  inherited Destroy;
end;

function TCamDlg.Field(const Cap: string; X, W: Integer; AY: Integer): TEdit;
begin
  if Cap <> '' then
    MakeLabel(Self, FBody, Cap, X, AY, W, ClrText);
  Result := TEdit.Create(Self);
  Result.Parent := FBody;
  Result.SetBounds(X + S(8), AY + S(28), W - S(16), S(22));
end;

procedure TCamDlg.FootResize(Sender: TObject);
begin
  BSave.Left := FFoot.ClientWidth - BSave.Width - S(24);
  BCancel.Left := BSave.Left - BCancel.Width - S(10);
end;

function TCamDlg.ManualUrl: Boolean;
var
  i: Integer;
begin
  i := CBrand.ItemIndex;
  Result := (i < 0) or (BRANDS[i].Main = '');
end;

procedure TCamDlg.ReadBack;
var
  i: Integer;
begin
  FCam.Name := Trim(EName.Text);
  FCam.Site := Trim(CSite.Text);
  FCam.Alt := nil;
  for i := 1 to WordCount(EAlt.Text, [',', ';', ' ']) do
  begin
    SetLength(FCam.Alt, Length(FCam.Alt) + 1);
    FCam.Alt[High(FCam.Alt)] := ExtractWord(i, EAlt.Text, [',', ';', ' ']);
  end;
  if CBrand.ItemIndex >= 0 then
    FCam.Brand := BRANDS[CBrand.ItemIndex].Key;
  FCam.Host := Trim(EHost.Text);
  FCam.Port := StrToIntDef(Trim(EPort.Text), 0);
  FCam.Ch := Max(1, StrToIntDef(Trim(ECh.Text), 1));
  FCam.Chans := Max(0, Min(MAX_CHANS, StrToIntDef(Trim(EChans.Text), 1)));
  if FCam.Chans <= 1 then
    FCam.Chans := 0;
  ECh.Enabled := FCam.Chans <= 1;
  FCam.User := Trim(EUser.Text);
  if EPass.Text <> '' then
    FCam.Pass := EPass.Text
  else
    FCam.Pass := FOldPass;
  FCam.Url := Trim(EUrl.Text);
  FCam.UrlSub := Trim(EUrlSub.Text);
  // tài khoản / mật khẩu dán kèm đường dẫn → tách sang ô tài khoản / mật khẩu (mật khẩu không bao giờ nằm trong đường dẫn đã lưu)
  MoveUrlAuth(FCam);
  if FCam.Name = '' then
    FCam.Name := FCam.Host;
end;

procedure TCamDlg.BrandChanged(Sender: TObject);
var
  man: Boolean;
  i: Integer;
begin
  man := ManualUrl;
  EUrl.Visible := man;
  EUrlSub.Visible := man;
  LUrlCap.Visible := man;
  LUrlSubCap.Visible := man;
  i := CBrand.ItemIndex;
  if (Sender <> nil) and (i >= 0) and (Trim(EUser.Text) = '') then
    EUser.Text := BRANDS[i].User;
  if i >= 0 then
    LNote.Caption := BrandNote(BRANDS[i].Key);
  BOnvif.Visible := (Trim(EHost.Text) <> '') or (FCam.Onvif <> '');
  Changed(nil);
end;

procedure TCamDlg.Changed(Sender: TObject);
var
  c: TCamera;
begin
  ReadBack;
  c := FCam;
  LUrl.Caption := MaskUrl(StreamUrl(c, True));
  BOnvif.Visible := (Trim(EHost.Text) <> '') or (FCam.Onvif <> '');
end;

procedure TCamDlg.TestClick(Sender: TObject);
begin
  if FThread <> nil then
    Exit;
  ReadBack;
  if StreamUrl(FCam, True) = '' then
  begin
    LTest.Caption := _('Chưa đủ thông tin để tạo đường dẫn luồng.');
    Exit;
  end;
  FThread := TProbeThread.Create(True);
  FThread.Url := StreamUrl(FCam, True);
  FThread.Start;
  LTest.Font.Color := ClrText;
  LTest.Caption := _('Đang kết nối camera…');
  FTimer.Enabled := True;
end;

procedure TCamDlg.OnvifClick(Sender: TObject);
begin
  if FThread <> nil then
    Exit;
  ReadBack;
  FThread := TProbeThread.Create(True);
  if FCam.Onvif <> '' then
    FThread.XAddr := FCam.Onvif
  else
    FThread.XAddr := OnvifDefaultXAddr(FCam.Host);
  FThread.User := FCam.User;
  FThread.Pass := FCam.Pass;
  FThread.Start;
  LTest.Font.Color := ClrText;
  LTest.Caption := _('Đang hỏi camera qua ONVIF…');
  FTimer.Enabled := True;
end;

procedure TCamDlg.DetectClick(Sender: TObject);
begin
  if FThread <> nil then
    Exit;
  ReadBack;
  if (FCam.Host = '') or (BrandIndex(FCam.Brand) < 0) or (BRANDS[BrandIndex(FCam.Brand)].Main = '') then
  begin
    LTest.Font.Color := ClrDanger;
    LTest.Caption := _('Dò kênh cần hãng có mẫu đường dẫn (Hikvision, Dahua, KBVision, Uniview…) và địa chỉ IP.');
    Exit;
  end;
  FThread := TProbeThread.Create(True);
  FThread.Cam := FCam;
  FThread.MaxCh := Max(4, Min(32, Max(FCam.Chans, StrToIntDef(Trim(EChans.Text), 16))));
  if FThread.MaxCh < 16 then
    FThread.MaxCh := 16;
  FThread.Start;
  LTest.Font.Color := ClrText;
  LTest.Caption := Format(_('Đang dò %d kênh…'), [FThread.MaxCh]);
  FTimer.Enabled := True;
end;

procedure TCamDlg.Tick(Sender: TObject);
var
  t: TProbeThread;
  sch, u, p, h, path: string;
  port, i, last, n: Integer;
begin
  if FThread = nil then
    Exit;
  if not FThread.Done then
  begin
    if FThread.MaxCh > 0 then
      LTest.Caption := Format(_('Đang dò %d kênh… %d%%'), [FThread.MaxCh, FThread.Prog]);
    Exit;
  end;
  FTimer.Enabled := False;
  t := FThread;
  t.WaitFor;
  FThread := nil;
  try
    if (t.MaxCh > 0) and (Length(t.ApiNames) > 0) then
    begin
      EChans.Text := IntToStr(Length(t.ApiNames));
      for i := 0 to High(t.ApiNames) do
        if (t.ApiNames[i] <> '') and (ChanName(FCam, i + 1) = Format(_('Kênh %d'), [i + 1])) then
          SetChanName(FCam, i + 1, t.ApiNames[i]);
      LTest.Font.Color := ClrOk;
      LTest.Caption := Format(_('Đầu ghi có %d kênh (đọc qua %s), đã lấy tên kênh.'), [Length(t.ApiNames), t.ApiSrc]);
      Changed(nil);
    end
    else if t.MaxCh > 0 then
    begin
      last := 0;
      n := 0;
      for i := 0 to High(t.Found) do
        if t.Found[i] then
        begin
          last := i + 1;
          Inc(n);
        end;
      if last = 0 then
      begin
        LTest.Font.Color := ClrDanger;
        LTest.Caption := _('Không kênh nào trả về hình (kiểm tra tài khoản, mật khẩu, RTSP).');
      end
      else
      begin
        EChans.Text := IntToStr(last);
        FCam.ChHide := nil;
        for i := 0 to last - 1 do
          if not t.Found[i] then
            SetChanHidden(FCam, i + 1, True);
        LTest.Font.Color := ClrOk;
        LTest.Caption := Format(_('Tìm thấy %d kênh có hình (kênh cao nhất: %d). Kênh không có hình được ẩn khỏi lưới.'), [n, last]);
        Changed(nil);
      end;
    end
    else if t.XAddr <> '' then
    begin
      if Length(t.Streams) = 0 then
      begin
        LTest.Font.Color := ClrDanger;
        LTest.Caption := t.OnvifErr;
      end
      else
      begin
        // ONVIF trả về đường dẫn không kèm tài khoản – giữ nguyên, app tự ghép khi xem
        CBrand.ItemIndex := BrandIndex('onvif');
        if SplitUrl(t.Streams[0].Uri, sch, u, p, h, port, path) and (h <> '') then
          EHost.Text := h;
        EUrl.Text := t.Streams[0].Uri;
        if Length(t.Streams) > 1 then
          EUrlSub.Text := t.Streams[1].Uri;
        FCam.Onvif := t.XAddr;
        BrandChanged(nil);
        LTest.Font.Color := ClrOk;
        LTest.Caption := Format(_('Đã lấy %d luồng từ ONVIF.'), [Length(t.Streams)]);
      end;
    end
    else if t.Info.Ok then
    begin
      LTest.Font.Color := ClrOk;
      LTest.Caption := Format(_('Kết nối được: %s %d×%d, %s khung hình/giây.'), [t.Info.Codec, t.Info.Width, t.Info.Height,
        FormatFloat('0.#', t.Info.Fps)]);
    end
    else
    begin
      LTest.Font.Color := ClrDanger;
      LTest.Caption := t.Info.Err;
    end;
  finally
    t.Free;
  end;
end;

procedure TCamDlg.SaveClick(Sender: TObject);
begin
  ReadBack;
  if (FCam.Host = '') and (FCam.Url = '') and (FCam.Serial = '') then
  begin
    MessageDlg(AppName, _('Nhập địa chỉ IP hoặc đường dẫn luồng của camera.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  ModalResult := mrOk;
end;

procedure TCamDlg.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function EditCamera(AOwner: TComponent; var C: TCamera; IsNew: Boolean; const Sites: TStrArr): Boolean;
var
  d: TCamDlg;
begin
  d := TCamDlg.CreateDlg(AOwner, C, IsNew, Sites);
  try
    Result := d.ShowModal = mrOk;
    if Result then
      C := d.Cam;
  finally
    d.Free;
  end;
end;

end.
