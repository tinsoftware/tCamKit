{ tCamKit – tTool: công cụ camera.
  Trái – Tạo đường dẫn RTSP: hãng, IP, cổng, kênh, tài khoản, luồng chính / phụ → đường dẫn (sao chép), Kiểm tra luồng (ffprobe
  trong luồng nền: mã hóa, độ phân giải, FPS), Xem (ffplay), Thêm vào lưới xem.
  Phải – Tính dung lượng ổ ghi: độ phân giải, chuẩn nén, FPS, số camera, giờ ghi / ngày, % thời gian có chuyển động, số ngày lưu
  → dung lượng cần + cỡ ổ gợi ý; hoặc cỡ ổ → số ngày lưu được. Cùng công thức với bản web (cam-core.js). }
unit tcc_tool;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, Forms, Dialogs, LCLType, Clipbrd,
  tcc_ui, tcc_field, tcc_combo, tcc_modes, tcc_view, tcc_cams, tcc_stream, tcc_scan;

type
  TToolView = class(TModeView)
  private
    // khối trường giao diện (đổi ngôn ngữ / cỡ chữ – Relive): chỉ kiểu lớp TComponent
    FTlUiFirst: Pointer;
    PL, PR: TPanel;
    CBrand, CRes, CCodec: TTccCombo;
    EHost, EUser, EPass, EUrl: TEdit;
    SPort, SCh, SFps, SCams, SHours, SDays, SMotion, SHdd: TTccSpin;
    XSub: TCheckBox;
    LNote, LProbe, LCalc, LDays: TLabel;
    FTlUiLast: Pointer;
    FProbeUrl: string;
    FProbe: TStreamInfo;
    FOnAdd: TAddCamEvent;
    function Lbl(P: TWinControl; const T: string; X, Y, W: Integer; Clr: TColor): TLabel;
    function Spin(P: TWinControl; const Cap: string; X, Y, W, Mn, Mx, V: Integer): TTccSpin;
    procedure UrlChanged(Sender: TObject);
    procedure CalcChanged(Sender: TObject);
    procedure CopyClick(Sender: TObject);
    procedure ProbeClick(Sender: TObject);
    procedure ViewClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure WorkProbe;
    procedure ProbeDone(Ok: Boolean; const Err: string);
    procedure WorkResize(Sender: TObject);
  protected
    procedure BuildUi; override;
    procedure AfterRelive; override;
    procedure ClearUiRefs(Freed: TFPList); override;
    function CheckUiRefs(Live: TFPList): string; override;
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    procedure OpenFile(const FN: string); override;
    function Accepts(const FN: string): Boolean; override;
    property OnAddCamera: TAddCamEvent read FOnAdd write FOnAdd;
  end;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_tools, tcc_uistate;

function TToolView.Lbl(P: TWinControl; const T: string; X, Y, W: Integer; Clr: TColor): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := P;
  Result.ShowAccelChar := False;
  Result.AutoSize := False;
  Result.WordWrap := True;
  Result.Caption := T;
  Result.Font.Color := Clr;
  Result.SetBounds(X, Y, W, S(20));
end;

function TToolView.Spin(P: TWinControl; const Cap: string; X, Y, W, Mn, Mx, V: Integer): TTccSpin;
begin
  Lbl(P, Cap, X, Y, W, ClrText);
  Result := TTccSpin.Create(Self);
  Result.Parent := P;
  Result.SetBounds(X, Y + S(22), W, S(34));
  Result.MinValue := Mn;
  Result.MaxValue := Mx;
  Result.Value := V;
end;

function Sec(AOwner: TComponent; P: TWinControl; const T: string; Y: Integer): TLabel;
begin
  Result := TLabel.Create(AOwner);
  Result.Parent := P;
  Result.ShowAccelChar := False;
  Result.Caption := T;
  Result.Font.Name := UIFontHead;
  Result.Font.Style := [fsBold];
  Result.Font.Size := FS(12);
  Result.Font.Color := ClrPrimary;
  Result.SetBounds(S(20), Y, S(400), S(26));
end;

constructor TToolView.Create(AOwner: TComponent; AMode: TMode);
begin
  inherited Create(AOwner, AMode);
  BuildUi;
end;

procedure TToolView.BuildUi;
var
  i, w, half, y: Integer;
begin
  AddBtn(_('Sao chép đường dẫn'), 'copy', bkLight, @CopyClick);
  AddBtn(_('Kiểm tra luồng'), 'play', bkPrimary, @ProbeClick);
  AddBtn(_('Xem'), 'maximize', bkLight, @ViewClick);
  AddBtn(_('Thêm vào lưới xem'), 'plus', bkLight, @AddClick);

  PL := TPanel.Create(Self);
  PL.Parent := Work;
  PL.Align := alLeft;
  PL.BevelOuter := bvNone;
  PL.Color := clWhite;
  PL.BorderSpacing.Around := S(12);
  PR := TPanel.Create(Self);
  PR.Parent := Work;
  PR.Align := alClient;
  PR.BevelOuter := bvNone;
  PR.Color := clWhite;
  PR.BorderSpacing.Around := S(12);
  Work.OnResize := @WorkResize;
  PL.Width := S(560);

  // ── Tạo đường dẫn RTSP
  w := S(520);
  half := (w - S(16)) div 2;
  Sec(Self, PL, _('Tạo đường dẫn RTSP'), S(16));
  y := S(52);
  Lbl(PL, _('Hãng'), S(20), y, half, ClrText);
  CBrand := TTccCombo.Create(Self);
  CBrand.Parent := PL;
  CBrand.SetBounds(S(20), y + S(22), half, S(34));
  for i := 0 to High(BRANDS) - 2 do   // bỏ ONVIF / tự nhập – không có mẫu
    CBrand.Items.Add(BrandName(BRANDS[i].Key));
  CBrand.DropDownCount := 16;
  CBrand.ItemIndex := 0;
  Lbl(PL, _('Địa chỉ IP / tên miền'), S(36) + half, y, half, ClrText);
  EHost := TEdit.Create(Self);
  EHost.Parent := PL;
  EHost.SetBounds(S(44) + half, y + S(28), half - S(16), S(22));
  EHost.Text := '192.168.1.64';
  y := y + S(66);
  SPort := Spin(PL, _('Cổng'), S(20), y, (half - S(12)) div 2, 0, 65535, 0);
  SCh := Spin(PL, _('Kênh'), S(32) + (half - S(12)) div 2, y, (half - S(12)) div 2, 1, 256, 1);
  XSub := TCheckBox.Create(Self);
  XSub.Parent := PL;
  XSub.Caption := _('Luồng phụ (nhẹ, cho lưới nhiều ô)');
  XSub.SetBounds(S(36) + half, y + S(28), half, S(24));
  y := y + S(66);
  Lbl(PL, _('Tài khoản'), S(20), y, half, ClrText);
  EUser := TEdit.Create(Self);
  EUser.Parent := PL;
  EUser.SetBounds(S(28), y + S(28), half - S(16), S(22));
  EUser.Text := 'admin';
  Lbl(PL, _('Mật khẩu'), S(36) + half, y, half, ClrText);
  EPass := TEdit.Create(Self);
  EPass.Parent := PL;
  EPass.PasswordChar := '*';
  EPass.SetBounds(S(44) + half, y + S(28), half - S(16), S(22));
  y := y + S(66);
  Lbl(PL, _('Đường dẫn'), S(20), y, w, ClrText);
  EUrl := TEdit.Create(Self);
  EUrl.Parent := PL;
  EUrl.ReadOnly := True;
  EUrl.SetBounds(S(28), y + S(28), w - S(16), S(22));
  y := y + S(66);
  LNote := Lbl(PL, '', S(20), y, w, ClrMuted);
  LNote.Height := S(48);
  y := y + S(52);
  LProbe := Lbl(PL, '', S(20), y, w, ClrText);
  LProbe.Height := S(48);
  CBrand.OnChange := @UrlChanged;
  EHost.OnChange := @UrlChanged;
  EUser.OnChange := @UrlChanged;
  EPass.OnChange := @UrlChanged;
  SPort.OnChange := @UrlChanged;
  SCh.OnChange := @UrlChanged;
  XSub.OnChange := @UrlChanged;

  // ── Tính dung lượng ổ ghi
  Sec(Self, PR, _('Tính dung lượng ổ ghi'), S(16));
  y := S(52);
  Lbl(PR, _('Độ phân giải'), S(20), y, S(200), ClrText);
  CRes := TTccCombo.Create(Self);
  CRes.Parent := PR;
  CRes.SetBounds(S(20), y + S(22), S(200), S(34));
  for i := 0 to High(RES_PRESETS) do
    CRes.Items.Add(RES_PRESETS[i].Name);
  CRes.ItemIndex := 1;
  Lbl(PR, _('Chuẩn nén'), S(236), y, S(160), ClrText);
  CCodec := TTccCombo.Create(Self);
  CCodec.Parent := PR;
  CCodec.SetBounds(S(236), y + S(22), S(160), S(34));
  for i := 0 to High(CODEC_NAMES) do
    CCodec.Items.Add(CODEC_NAMES[i]);
  CCodec.ItemIndex := 2;
  y := y + S(66);
  SFps := Spin(PR, _('Khung hình / giây'), S(20), y, S(120), 1, 60, 15);
  SCams := Spin(PR, _('Số camera'), S(156), y, S(120), 1, 256, 8);
  SHours := Spin(PR, _('Giờ ghi / ngày'), S(292), y, S(120), 1, 24, 24);
  y := y + S(66);
  SMotion := Spin(PR, _('% thời gian có ghi'), S(20), y, S(120), 1, 100, 100);
  SDays := Spin(PR, _('Số ngày lưu'), S(156), y, S(120), 1, 3650, 30);
  y := y + S(66);
  LCalc := Lbl(PR, '', S(20), y, S(460), ClrInk);
  LCalc.Font.Size := FS(11);
  LCalc.Height := S(72);
  y := y + S(84);
  SHdd := Spin(PR, _('Ổ cứng có sẵn (TB)'), S(20), y, S(120), 1, 200, 4);
  LDays := Lbl(PR, '', S(156), y + S(28), S(320), ClrInk);
  LDays.Height := S(44);
  y := y + S(72);
  Lbl(PR, _('Ước lượng theo bitrate trung bình; cảnh nhiều chuyển động, ban đêm có nhiễu cần nhiều hơn. Đầu ghi giữ lại khoảng 7% ổ cho hệ thống.'),
    S(20), y, S(460), ClrMuted).Height := S(48);
  CRes.OnChange := @CalcChanged;
  CCodec.OnChange := @CalcChanged;
  SFps.OnChange := @CalcChanged;
  SCams.OnChange := @CalcChanged;
  SHours.OnChange := @CalcChanged;
  SMotion.OnChange := @CalcChanged;
  SDays.OnChange := @CalcChanged;
  SHdd.OnChange := @CalcChanged;
  UrlChanged(nil);
  CalcChanged(nil);
end;

{ ô nhập / chọn đã được TUiSnap khôi phục (đường dẫn dán tay giữ nguyên vì ô Đường dẫn khôi phục sau cùng); kết quả kiểm tra luồng
  dựng lại theo ngôn ngữ mới, kiểm tra đang chạy thì ProbeDone điền khi xong }
procedure TToolView.AfterRelive;
begin
  CalcChanged(nil);
  if Busy then
    LProbe.Caption := _('Đang kết nối camera…')
  else if FProbe.Ok or (FProbe.Err <> '') then
    ProbeDone(FProbe.Ok, FProbe.Err);
end;

procedure TToolView.ClearUiRefs(Freed: TFPList);
begin
  inherited ClearUiRefs(Freed);
  UiBlockClear(@FTlUiFirst, @FTlUiLast, Freed);
end;

function TToolView.CheckUiRefs(Live: TFPList): string;
begin
  Result := inherited CheckUiRefs(Live);
  if Result = '' then
    Result := UiBlockCheck(@FTlUiFirst, @FTlUiLast, Live, 'TToolView');  {noi18n}
end;

procedure TToolView.WorkResize(Sender: TObject);
begin
  PL.Width := Max(S(400), Min(S(560), Work.ClientWidth div 2));
end;

procedure TToolView.UrlChanged(Sender: TObject);
var
  k: string;
begin
  if CBrand.ItemIndex < 0 then
    Exit;
  k := BRANDS[CBrand.ItemIndex].Key;
  EUrl.Text := BuildUrl(k, Trim(EHost.Text), SPort.Value, Trim(EUser.Text), EPass.Text, SCh.Value, not XSub.Checked);
  LNote.Caption := BrandNote(k);
end;

procedure TToolView.CalcChanged(Sender: TObject);
var
  kbps: Integer;
  b: Double;
begin
  kbps := EstimateKbps(CRes.ItemIndex, CCodec.ItemIndex, SFps.Value);
  b := StorageBytes(kbps, SCams.Value, SHours.Value, SDays.Value, SMotion.Value);
  LCalc.Caption := Format(_('Mỗi camera khoảng %d kbps. Cần %s cho %d camera trong %d ngày → nên dùng ổ %s.'),
    [kbps, HumanBytes(Round(b)), SCams.Value, SDays.Value, SuggestHdd(b)]);
  LDays.Caption := Format(_('Lưu được khoảng %s ngày.'),
    [FormatFloat('0.#', StorageDays(kbps, SCams.Value, SHours.Value, SMotion.Value, SHdd.Value))]);
end;

procedure TToolView.CopyClick(Sender: TObject);
begin
  if EUrl.Text <> '' then
  begin
    Clipboard.AsText := EUrl.Text;
    SetStatus(_('Đã sao chép đường dẫn (có mật khẩu – cẩn thận khi gửi cho người khác).'));
  end;
end;

procedure TToolView.WorkProbe;
begin
  FProbe := ProbeStream(FProbeUrl);
end;

procedure TToolView.ProbeDone(Ok: Boolean; const Err: string);
begin
  if FProbe.Ok then
  begin
    LProbe.Font.Color := ClrOk;
    LProbe.Caption := Format(_('Kết nối được: %s %d×%d, %s khung hình/giây%s.'), [FProbe.Codec, FProbe.Width, FProbe.Height,
      FormatFloat('0.#', FProbe.Fps), IfThen(FProbe.Audio <> '', ', ' + _('có tiếng') + ' (' + FProbe.Audio + ')', '')]);
  end
  else
  begin
    LProbe.Font.Color := ClrDanger;
    LProbe.Caption := IfThen(FProbe.Err <> '', FProbe.Err, Err);
  end;
end;

procedure TToolView.ProbeClick(Sender: TObject);
begin
  if EUrl.Text = '' then
    Exit;
  if not FFmpegReady then
  begin
    Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
    Exit;
  end;
  FProbeUrl := EUrl.Text;
  LProbe.Font.Color := ClrText;
  LProbe.Caption := _('Đang kết nối camera…');
  RunWork(@WorkProbe, _('Đang kiểm tra luồng'), @ProbeDone);
end;

procedure TToolView.ViewClick(Sender: TObject);
var
  err: string;
begin
  if (EUrl.Text <> '') and not OpenFullView(EUrl.Text, MaskUrl(EUrl.Text), err) then
    Fail(err);
end;

procedure TToolView.AddClick(Sender: TObject);
var
  c: TCamera;
begin
  if CBrand.ItemIndex < 0 then
    Exit;
  c := Default(TCamera);
  c.Id := NewCamId;
  c.Brand := BRANDS[CBrand.ItemIndex].Key;
  c.Host := Trim(EHost.Text);
  c.Port := SPort.Value;
  c.Ch := SCh.Value;
  c.User := Trim(EUser.Text);
  c.Pass := EPass.Text;
  c.Name := BrandName(c.Brand) + ' ' + c.Host;
  if Assigned(FOnAdd) then
    FOnAdd(c);
end;

procedure TToolView.OpenFile(const FN: string);
var
  scheme, u, p, h, path: string;
  port: Integer;
begin
  // đường dẫn luồng dán / truyền vào: điền tài khoản, IP rồi kiểm tra ngay
  if SplitUrl(FN, scheme, u, p, h, port, path) then
  begin
    EHost.Text := h;
    EUser.Text := u;
    EPass.Text := p;
    FProbeUrl := FN;
    EUrl.Text := FN;
    LProbe.Caption := _('Đang kết nối camera…');
    if FFmpegReady then
      RunWork(@WorkProbe, _('Đang kiểm tra luồng'), @ProbeDone);
  end;
end;

function TToolView.Accepts(const FN: string): Boolean;
begin
  Result := Pos('://', FN) > 0;
end;

end.
