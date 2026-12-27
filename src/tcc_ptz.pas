{ tCamKit – bảng điều khiển PTZ (ONVIF): 8 hướng + dừng, zoom +/−, tốc độ, preset (đi tới / lưu vị trí hiện tại).
  Giữ nút = quay liên tục, thả = dừng; phím mũi tên / + / − khi bảng đang chọn. Lệnh ONVIF chạy tuần tự trong một luồng nền
  (TPtzWorker) – lệnh Dừng không bao giờ tới trước lệnh Quay; giao diện đọc kết quả theo đồng hồ. Cửa sổ không chặn (xem lưới bên cạnh).
  Tay cầm / cần điều khiển USB (tcc_joy, hỏi mỗi 100 ms khi bảng đang chọn): cần trái = xoay / nghiêng theo độ đẩy (nhân tốc độ đã chọn),
  cần phải dọc = zoom, nút 1–4 = vị trí đặt trước 1–4, nút 5 / 6 giữ = zoom − / +; chỉ gửi lệnh khi vận tốc (bước 0,1) đổi, về giữa = Dừng. }
unit tcc_ptz;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Dialogs, LCLType, SyncObjs,
  tcc_ui, tcc_combo, tcc_cams, tcc_onvif;

{ mở bảng PTZ cho kênh Ch của camera C (không chặn) }
procedure ShowPtz(AOwner: TComponent; const C: TCamera; Ch: Integer; const Title: string);

implementation

uses
  tcc_brand, tcc_i18n, tcc_joy;

type
  TPtzCmd = record
    Kind: Char;       // R resolve · M move · S stop · G goto · P set preset · L list presets
    X, Y, Z: Double;
    Arg: string;
  end;

  TPtzWorker = class(TThread)
  private
    FLock: TCriticalSection;
    FQueue: array of TPtzCmd;
    FEvent: TEvent;
    FCam: TCamera;
    FCh: Integer;
    FTarget: TPtzTarget;
  protected
    procedure Execute; override;
  public
    // kết quả cho giao diện (đọc dưới FLock)
    Status: string;
    StatusErr: Boolean;
    Presets: TPtzPresets;
    PresetsSeq: Integer;
    Ready: Boolean;
    constructor Create(const C: TCamera; Ch: Integer);
    destructor Destroy; override;
    procedure Push(const Cmd: TPtzCmd);
    procedure Quit;
  end;

  TPtzForm = class(TForm)
  private
    FWorker: TPtzWorker;
    FTimer: TTimer;
    FDirs: array[0..9] of TTccButton;
    CSpeed, CPreset: TTccCombo;
    LStatus: TLabel;
    FSeq: Integer;
    FPresets: TPtzPresets;
    FMoving: Boolean;
    // tay cầm
    FJoyTimer: TTimer;
    FJoy: Boolean;          // đang mở tay cầm
    FJoyRetry: Integer;     // đếm nhịp tới lần dò lại
    FJoyMoving: Boolean;    // lệnh quay đang chạy là của tay cầm
    FJoyKey: string;        // vận tốc đã lượng tử gửi lần cuối
    FJoyLast: QWord;
    FMoveIdx: Integer;      // hướng đang giữ bằng chuột / phím – gửi lại mỗi 3 giây (Timeout PT5S)
    FMoveLast: QWord;        // lúc gửi lệnh quay cuối – ContinuousMove có Timeout PT5S, giữ cần thì gửi lại mỗi 3 giây
    FJoyBtns: Cardinal;
    LJoy: TLabel;
    procedure JoyTick(Sender: TObject);
    procedure JoySet(Present: Boolean);
    procedure DirDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure DirUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure GoClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure Tick(Sender: TObject);
    procedure KeyDownH(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure KeyUpH(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CloseH(Sender: TObject; var CloseAction: TCloseAction);
    function Speed: Double;
    procedure Move(Idx: Integer);
    procedure StopMove;
    procedure FormDeact(Sender: TObject);
  public
    constructor CreatePtz(AOwner: TComponent; const C: TCamera; Ch: Integer; const Title: string);
  end;

  TCrack = class(TControl);

const
  // 0..8 lưới 3 × 3 (4 = dừng), 9 = zoom +, 10 = zoom − (vector pan, tilt, zoom)
  DIR_ICON: array[0..9] of string = ('arrow-up-left', 'arrow-up', 'arrow-up-right', 'arrow-left', 'square', 'arrow-right',
    'arrow-down-left', 'arrow-down', 'arrow-down-right', 'zoom-in');
  DIR_PAN: array[0..10] of Integer = (-1, 0, 1, -1, 0, 1, -1, 0, 1, 0, 0);
  DIR_TILT: array[0..10] of Integer = (1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0);
  DIR_ZOOM: array[0..10] of Integer = (0, 0, 0, 0, 0, 0, 0, 0, 0, 1, -1);

function Cmd(K: Char; X: Double = 0; Y: Double = 0; Z: Double = 0; const A: string = ''): TPtzCmd;
begin
  Result.Kind := K;
  Result.X := X;
  Result.Y := Y;
  Result.Z := Z;
  Result.Arg := A;
end;

{ ───────── TPtzWorker ───────── }

constructor TPtzWorker.Create(const C: TCamera; Ch: Integer);
begin
  FCam := C;
  FCh := Ch;
  FLock := TCriticalSection.Create;
  FEvent := TEvent.Create(nil, False, False, '');
  FreeOnTerminate := False;
  inherited Create(False);
  Push(Cmd('R'));
  Push(Cmd('L'));
end;

destructor TPtzWorker.Destroy;
begin
  FEvent.Free;
  FLock.Free;
  inherited Destroy;
end;

procedure TPtzWorker.Push(const Cmd: TPtzCmd);
begin
  FLock.Enter;
  try
    // dồn lệnh quay liên tiếp: chỉ giữ lệnh mới nhất chưa chạy
    if (Cmd.Kind = 'M') and (Length(FQueue) > 0) and (FQueue[High(FQueue)].Kind = 'M') then
      FQueue[High(FQueue)] := Cmd
    else
    begin
      SetLength(FQueue, Length(FQueue) + 1);
      FQueue[High(FQueue)] := Cmd;
    end;
  finally
    FLock.Leave;
  end;
  FEvent.SetEvent;
end;

procedure TPtzWorker.Quit;
begin
  Terminate;
  FEvent.SetEvent;
end;

procedure TPtzWorker.Execute;
var
  c: TPtzCmd;
  have, ok: Boolean;
  err: string;
  p: TPtzPresets;
begin
  while not Terminated do
  begin
    FEvent.WaitFor(500);
    repeat
      FLock.Enter;
      have := Length(FQueue) > 0;
      if have then
      begin
        c := FQueue[0];
        Delete(FQueue, 0, 1);
      end;
      FLock.Leave;
      if not have or Terminated then
        Break;
      err := '';
      ok := True;
      if (c.Kind <> 'R') and not FTarget.Ok then
        Continue;
      case c.Kind of
        'R': ok := PtzResolve(FCam, FCh, FTarget, err);
        'M': ok := PtzMove(FTarget, c.X, c.Y, c.Z, err);
        'S': ok := PtzStop(FTarget, err);
        'G': ok := PtzGoto(FTarget, c.Arg, err);
        'P': ok := PtzSetPreset(FTarget, c.Arg, err);
        'L': ok := PtzPresets(FTarget, p, err);
      end;
      FLock.Enter;
      try
        if c.Kind = 'R' then
          Ready := ok;
        if not ok then
        begin
          Status := err;
          StatusErr := True;
        end
        else
        begin
          StatusErr := False;
          case c.Kind of
            'R': Status := _('Sẵn sàng – giữ nút để quay, thả để dừng.');
            'G': Status := _('Đã gọi vị trí đặt trước.');
            'P': Status := _('Đã lưu vị trí đặt trước.');
          end;
          if c.Kind = 'L' then
          begin
            Presets := p;
            Inc(PresetsSeq);
          end;
        end;
      finally
        FLock.Leave;
      end;
      if c.Kind = 'P' then
        Push(Cmd('L'));
    until False;
  end;
  // dừng hẳn trước khi đóng (phòng nút còn giữ)
  if FTarget.Ok then
    PtzStop(FTarget, err);
end;

{ ───────── TPtzForm ───────── }

constructor TPtzForm.CreatePtz(AOwner: TComponent; const C: TCamera; Ch: Integer; const Title: string);
var
  i, x0, y0, sz: Integer;
  lbl: TLabel;
  b: TTccButton;
begin
  inherited CreateNew(AOwner, 1);
  OnDeactivate := @FormDeact;
  Caption := _('Điều khiển PTZ') + ' – ' + Title;
  BorderStyle := bsToolWindow;
  FormStyle := fsStayOnTop;
  Position := poOwnerFormCenter;
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := clWhite;
  ClientWidth := S(320);
  ClientHeight := S(470);
  KeyPreview := True;
  OnKeyDown := @KeyDownH;
  OnKeyUp := @KeyUpH;
  OnClose := @CloseH;
  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.ShowAccelChar := False;
  lbl.Caption := Title;
  lbl.Font.Name := UIFontHead;
  lbl.Font.Style := [fsBold];
  lbl.Font.Size := FS(11);
  lbl.Font.Color := ClrMy;
  lbl.SetBounds(S(16), S(12), S(290), S(24));
  sz := S(64);
  x0 := (ClientWidth - 3 * sz - 2 * S(8)) div 2;
  y0 := S(48);
  for i := 0 to 8 do
  begin
    b := TTccButton.Create(Self);
    b.Parent := Self;
    b.Icon := DIR_ICON[i];
    b.IconOnly := True;
    b.Kind := bkLight;
    if i = 4 then
      b.Kind := bkWarn;
    b.SetBounds(x0 + (i mod 3) * (sz + S(8)), y0 + (i div 3) * (sz + S(8)), sz, sz);
    b.Tag := i;
    TCrack(b).OnMouseDown := @DirDown;
    TCrack(b).OnMouseUp := @DirUp;
    FDirs[i] := b;
  end;
  y0 := y0 + 3 * (sz + S(8)) + S(4);
  for i := 0 to 1 do
  begin
    b := TTccButton.Create(Self);
    b.Parent := Self;
    if i = 0 then
    begin
      b.Icon := 'zoom-in';
      b.Caption := _('Zoom +');
      b.Tag := 9;
    end
    else
    begin
      b.Icon := 'zoom-out';
      b.Caption := _('Zoom −');
      b.Tag := 10;
    end;
    b.Kind := bkLight;
    b.SetBounds(x0 + i * ((3 * sz + S(8)) div 2 + S(8)), y0, (3 * sz + S(8)) div 2, S(40));
    TCrack(b).OnMouseDown := @DirDown;
    TCrack(b).OnMouseUp := @DirUp;
  end;
  y0 := y0 + S(52);
  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.Caption := _('Tốc độ');
  lbl.SetBounds(S(16), y0 + S(8), S(80), S(20));
  CSpeed := TTccCombo.Create(Self);
  CSpeed.Parent := Self;
  CSpeed.SetBounds(S(100), y0, S(200), S(34));
  CSpeed.Items.Add(_('Chậm'));
  CSpeed.Items.Add(_('Vừa'));
  CSpeed.Items.Add(_('Nhanh'));
  CSpeed.ItemIndex := 1;
  y0 := y0 + S(46);
  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.Caption := _('Vị trí đặt trước');
  lbl.SetBounds(S(16), y0, S(280), S(20));
  CPreset := TTccCombo.Create(Self);
  CPreset.Parent := Self;
  CPreset.SetBounds(S(16), y0 + S(22), S(288), S(34));
  y0 := y0 + S(64);
  b := TTccButton.Create(Self);
  b.Parent := Self;
  b.Caption := _('Đi tới');
  b.Icon := 'crosshair';
  b.Kind := bkPrimary;
  b.FitWidth;
  b.SetBounds(S(16), y0, b.Width, S(36));
  b.OnClick := @GoClick;
  b := TTccButton.Create(Self);
  b.Parent := Self;
  b.Caption := _('Lưu vị trí hiện tại…');
  b.Icon := 'save';
  b.Kind := bkLight;
  b.FitWidth;
  b.SetBounds(S(304) - b.Width, y0, b.Width, S(36));
  b.OnClick := @SaveClick;
  LStatus := TLabel.Create(Self);
  LStatus.Parent := Self;
  LStatus.AutoSize := False;
  LStatus.WordWrap := True;
  LStatus.ShowAccelChar := False;
  LStatus.Font.Color := ClrMuted;
  LStatus.SetBounds(S(16), y0 + S(44), S(290), S(36));
  LStatus.Caption := _('Đang kết nối PTZ (ONVIF)…');
  LJoy := TLabel.Create(Self);
  LJoy.Parent := Self;
  LJoy.ShowAccelChar := False;
  LJoy.Font.Color := ClrOk;
  LJoy.SetBounds(S(16), y0 + S(82), S(290), S(20));
  LJoy.Caption := '';
  ClientHeight := y0 + S(108);   // dòng trạng thái + tay cầm nằm trong cửa sổ
  FWorker := TPtzWorker.Create(C, Ch);
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 200;
  FTimer.OnTimer := @Tick;
  JoySet(JoyOpen);
  FJoyTimer := TTimer.Create(Self);
  FJoyTimer.Interval := 100;
  FJoyTimer.OnTimer := @JoyTick;
end;

procedure TPtzForm.JoySet(Present: Boolean);
begin
  FJoy := Present;
  if Present then
    LJoy.Caption := _('Tay cầm: đã nhận')
  else
    LJoy.Caption := '';
end;

{ hỏi tay cầm (100 ms) – chỉ điều khiển khi bảng đang chọn (mất tiêu điểm → FormDeact dừng như chuột / phím) }
procedure TPtzForm.JoyTick(Sender: TObject);
var
  x, y, z, sp: Double;
  btn, pressed: Cardinal;
  qx, qy, qz, i: Integer;
  k: string;
begin
  // giữ nút hướng / phím mũi tên lâu hơn 5 giây: camera tự dừng theo Timeout của ContinuousMove → gửi lại lệnh
  if FMoving and not FJoyMoving and (GetTickCount64 - FMoveLast > 3000) then
    Move(FMoveIdx);
  if not FJoy then
  begin
    // dò lại mỗi 3 giây (cắm tay cầm khi bảng đang mở)
    Inc(FJoyRetry);
    if FJoyRetry >= 30 then
    begin
      FJoyRetry := 0;
      JoySet(JoyOpen);
    end;
    Exit;
  end;
  if not JoyRead(x, y, z, btn) then
  begin
    JoySet(False);   // đã rút – tcc_joy tự đóng
    if FJoyMoving then
    begin
      FJoyMoving := False;
      FJoyKey := '';
      StopMove;
    end;
    Exit;
  end;
  if not Active or (FWorker = nil) then
  begin
    FJoyBtns := btn;
    FJoyKey := '';
    FJoyMoving := False;
    Exit;
  end;
  // nút 1–4 (vừa bấm) = vị trí đặt trước 1–4 nếu có
  pressed := btn and not FJoyBtns;
  FJoyBtns := btn;
  for i := 0 to 3 do
    if (pressed and (Cardinal(1) shl i) <> 0) and (i <= High(FPresets)) then
    begin
      FWorker.Push(Cmd('G', 0, 0, 0, FPresets[i].Token));
      if CPreset.Items.Count > i then
        CPreset.ItemIndex := i;
    end;
  // nút 5 / 6 giữ = zoom − / + (thắng trục zoom)
  if btn and (1 shl 5) <> 0 then
    z := 1
  else if btn and (1 shl 4) <> 0 then
    z := -1;
  sp := Speed;
  qx := Round(x * sp * 10);
  qy := Round(y * sp * 10);
  qz := Round(z * sp * 10);
  k := IntToStr(qx) + ',' + IntToStr(qy) + ',' + IntToStr(qz);
  if (k = FJoyKey) and not (FJoyMoving and (GetTickCount64 - FJoyLast > 3000)) then
    Exit;
  if (qx = 0) and (qy = 0) and (qz = 0) then
  begin
    // về giữa: dừng (chỉ khi lệnh đang chạy là của tay cầm – không cắt chuột / phím đang giữ)
    if FJoyMoving then
    begin
      FJoyMoving := False;
      StopMove;
    end;
  end
  else
  begin
    FJoyMoving := True;
    FMoving := True;
    FWorker.Push(Cmd('M', qx / 10, qy / 10, qz / 10));
    FJoyLast := GetTickCount64;
  end;
  FJoyKey := k;
end;

function TPtzForm.Speed: Double;
begin
  case CSpeed.ItemIndex of
    0: Result := 0.2;
    2: Result := 1.0;
  else
    Result := 0.5;
  end;
end;

procedure TPtzForm.Move(Idx: Integer);
begin
  if Idx = 4 then
  begin
    StopMove;
    Exit;
  end;
  FMoving := True;
  FMoveIdx := Idx;
  FMoveLast := GetTickCount64;
  FWorker.Push(Cmd('M', DIR_PAN[Idx] * Speed, DIR_TILT[Idx] * Speed, DIR_ZOOM[Idx] * Speed));
end;

{ mất tiêu điểm khi đang giữ nút / phím: không còn MouseUp / KeyUp → dừng ngay }
procedure TPtzForm.FormDeact(Sender: TObject);
begin
  if FMoving then
    StopMove;
end;

procedure TPtzForm.StopMove;
begin
  FMoving := False;
  if FJoyMoving then
  begin
    FJoyMoving := False;
    FJoyKey := '';
  end;
  FWorker.Push(Cmd('S'));
end;

procedure TPtzForm.DirDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if Button = mbLeft then
    Move((Sender as TControl).Tag);
end;

procedure TPtzForm.DirUp(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FMoving then
    StopMove;
end;

procedure TPtzForm.KeyDownH(Sender: TObject; var Key: Word; Shift: TShiftState);
var
  i: Integer;
begin
  i := -1;
  case Key of
    VK_UP: i := 1;
    VK_DOWN: i := 7;
    VK_LEFT: i := 3;
    VK_RIGHT: i := 5;
    VK_ADD, VK_OEM_PLUS: i := 9;
    VK_SUBTRACT, VK_OEM_MINUS: i := 10;
    VK_ESCAPE: Close;
  end;
  if (i >= 0) and not FMoving then
    Move(i);
  if i >= 0 then
    Key := 0;
end;

procedure TPtzForm.KeyUpH(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if FMoving and (Key in [VK_UP, VK_DOWN, VK_LEFT, VK_RIGHT, VK_ADD, VK_OEM_PLUS, VK_SUBTRACT, VK_OEM_MINUS]) then
  begin
    StopMove;
    Key := 0;
  end;
end;

procedure TPtzForm.GoClick(Sender: TObject);
begin
  if (CPreset.ItemIndex >= 0) and (CPreset.ItemIndex <= High(FPresets)) then
    FWorker.Push(Cmd('G', 0, 0, 0, FPresets[CPreset.ItemIndex].Token));
end;

procedure TPtzForm.SaveClick(Sender: TObject);
var
  v: string;
begin
  v := Format(_('Vị trí %d'), [Length(FPresets) + 1]);
  if InputQuery(AppName, _('Tên vị trí đặt trước (VD: Cổng, Bãi xe):'), v) and (Trim(v) <> '') then
    FWorker.Push(Cmd('P', 0, 0, 0, Trim(v)));
end;

procedure TPtzForm.Tick(Sender: TObject);
var
  i: Integer;
begin
  FWorker.FLock.Enter;
  try
    LStatus.Caption := FWorker.Status;
    if FWorker.StatusErr then
      LStatus.Font.Color := ClrDanger
    else
      LStatus.Font.Color := ClrMuted;
    if FWorker.PresetsSeq <> FSeq then
    begin
      FSeq := FWorker.PresetsSeq;
      FPresets := Copy(FWorker.Presets);
      CPreset.Items.Clear;
      for i := 0 to High(FPresets) do
        CPreset.Items.Add(FPresets[i].Name);
      if CPreset.Items.Count > 0 then
        CPreset.ItemIndex := 0;
    end;
  finally
    FWorker.FLock.Leave;
  end;
end;

procedure TPtzForm.CloseH(Sender: TObject; var CloseAction: TCloseAction);
begin
  FTimer.Enabled := False;
  FJoyTimer.Enabled := False;
  if FJoy then
    JoyClose;
  FJoy := False;
  FWorker.Quit;
  FWorker.WaitFor;
  FreeAndNil(FWorker);
  CloseAction := caFree;
end;

procedure ShowPtz(AOwner: TComponent; const C: TCamera; Ch: Integer; const Title: string);
var
  f: TPtzForm;
begin
  f := TPtzForm.CreatePtz(AOwner, C, Ch, Title);
  f.Show;
end;

end.
