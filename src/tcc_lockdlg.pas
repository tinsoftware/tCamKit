{ tCamKit – hộp mở khoá app (0.9) theo tGKIT: thanh đầu logo, ô mật khẩu, Mở khoá / Thoát, "Quên mật khẩu?".
  Sai mật khẩu → chờ tăng dần (2, 4, 8… tối đa 60 giây) trước lần thử sau; mọi lần đúng / sai ghi nhật ký thao tác (không ghi mật khẩu).
  Quên mật khẩu: KHÔNG có cửa sau – đặt lại = cất danh sách camera cũ (cameras.json → .reset-<giờ>, vẫn mã hóa) và mở lại app với danh
  sách trống; bản ghi, cài đặt giữ nguyên. RequireAdmin: việc cần quyền (sửa camera, xem lại, cài đặt, thoát…) khi đang khoá mức "chỉ xem". }
unit tcc_lockdlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TUnlockResult = (urOk, urCancel, urQuit);

{ hỏi mật khẩu. AllowQuit: có nút Thoát app (khoá cả app); không thì nút Huỷ }
function AskUnlock(AOwner: TComponent; const Why: string; AllowQuit: Boolean): TUnlockResult;
{ True nếu không khoá / đã mở khoá / nhập đúng mật khẩu ngay lúc này (mở khoá cả phiên tới khi khoá lại) }
function RequireAdmin(const Why: string): Boolean;

implementation

uses
  Math, Forms, Controls, Graphics, ExtCtrls, StdCtrls, Dialogs, LCLType,
  tcc_ui, tcc_i18n, tcc_brand, tcc_sys, tcc_cams, tcc_lock;

var
  GFails: Integer = 0;
  GWaitUntil: QWord = 0;

type
  TUnlockForm = class(TForm)
  private
    FPass: TEdit;
    FMsg: TLabel;
    FOk: TTccButton;
    FTimer: TTimer;
    FRes: TUnlockResult;
    procedure OkClick(Sender: TObject);
    procedure QuitClick(Sender: TObject);
    procedure ForgotClick(Sender: TObject);
    procedure TickH(Sender: TObject);
    procedure PassKey(Sender: TObject; var Key: Word; Shift: TShiftState);
  public
    constructor CreateU(AOwner: TComponent; const Why: string; AllowQuit: Boolean);
  end;

constructor TUnlockForm.CreateU(AOwner: TComponent; const Why: string; AllowQuit: Boolean);
var
  hd: TTccHeader;
  ft: TPanel;
  lbl, lnk: TLabel;
  b: TTccButton;
  w, y: Integer;
begin
  inherited CreateNew(AOwner, 1);
  FRes := urCancel;
  Caption := AppName + ' – ' + _('Đã khoá');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  FormStyle := fsStayOnTop;
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := clWhite;
  w := S(440);
  ClientWidth := w;
  hd := TTccHeader.Create(Self);
  hd.Parent := Self;
  hd.Align := alTop;
  hd.Height := S(60);
  hd.SubTitle := _('Đã khoá');

  y := hd.Height + S(16);
  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.ShowAccelChar := False;
  lbl.WordWrap := True;
  lbl.AutoSize := False;
  lbl.Font.Color := ClrText;
  lbl.Caption := Why;
  lbl.SetBounds(S(24), y, w - S(48), S(40));
  Inc(y, S(44));
  FPass := TEdit.Create(Self);
  FPass.Parent := Self;
  FPass.PasswordChar := '*';
  FPass.SetBounds(S(24), y, w - S(48), S(30));
  FPass.OnKeyDown := @PassKey;
  Inc(y, S(38));
  FMsg := TLabel.Create(Self);
  FMsg.Parent := Self;
  FMsg.ShowAccelChar := False;
  FMsg.Font.Color := ClrDanger;
  FMsg.SetBounds(S(24), y, w - S(48), S(20));
  Inc(y, S(24));
  lnk := TLabel.Create(Self);
  lnk.Parent := Self;
  lnk.ShowAccelChar := False;
  lnk.Caption := _('Quên mật khẩu?');
  lnk.Font.Color := ClrPrimary;
  lnk.Font.Style := [fsUnderline];
  lnk.Cursor := crHandPoint;
  lnk.OnClick := @ForgotClick;
  lnk.SetBounds(S(24), y, w - S(48), S(20));
  Inc(y, S(32));

  ft := TPanel.Create(Self);
  ft.Parent := Self;
  ft.BevelOuter := bvNone;
  ft.Color := ClrSoft;
  ft.ParentColor := False;
  ft.SetBounds(0, y, w, S(60));
  FOk := TTccButton.Create(Self);
  FOk.Parent := ft;
  FOk.Kind := bkPrimary;
  FOk.Caption := _('Mở khoá');
  FOk.Icon := 'lock-keyhole';
  FOk.FitWidth;
  FOk.SetBounds(w - S(24) - FOk.Width, S(12), FOk.Width, S(36));
  FOk.OnClick := @OkClick;
  b := TTccButton.Create(Self);
  b.Parent := ft;
  b.Kind := bkLight;
  if AllowQuit then
    b.Caption := _('Thoát app')
  else
    b.Caption := _('Huỷ');
  b.FitWidth;
  b.SetBounds(S(24), S(12), b.Width, S(36));
  b.OnClick := @QuitClick;
  ClientHeight := y + S(60);
  ActiveControl := FPass;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 500;
  FTimer.OnTimer := @TickH;
  if AllowQuit then
    FRes := urQuit;
  TickH(nil);
end;

procedure TUnlockForm.TickH(Sender: TObject);
var
  secs: Integer;
begin
  if GetTickCount64 < GWaitUntil then
  begin
    secs := (GWaitUntil - GetTickCount64 + 999) div 1000;
    FMsg.Caption := Format(_('Sai mật khẩu – thử lại sau %d giây.'), [secs]);
    FOk.Enabled := False;
  end
  else if not FOk.Enabled then
  begin
    FOk.Enabled := True;
    FMsg.Caption := '';
  end;
end;

procedure TUnlockForm.PassKey(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;
    if FOk.Enabled then
      OkClick(nil);
  end;
end;

procedure TUnlockForm.OkClick(Sender: TObject);
begin
  if GetTickCount64 < GWaitUntil then
    Exit;
  if LockVerify(FPass.Text) then
  begin
    GFails := 0;
    FPass.Text := '';
    FRes := urOk;
    ModalResult := mrOk;
    Exit;
  end;
  Inc(GFails);
  LogActivity('wrong-pass', '');   {noi18n}
  FPass.Text := '';
  // chờ tăng dần: 2, 4, 8, 16, 32, 60 giây
  GWaitUntil := GetTickCount64 + QWord(Min(60, 1 shl Min(GFails, 6))) * 1000;
  TickH(nil);
end;

procedure TUnlockForm.QuitClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TUnlockForm.ForgotClick(Sender: TObject);
var
  fn: string;
begin
  if MessageDlg(AppName, _('Không có cách mở khoá nào khác ngoài mật khẩu. Đặt lại sẽ CẤT danh sách camera hiện tại (vẫn mã hóa, không mở lại được) ') +
    _('và mở app với danh sách trống – bạn thêm lại camera và mật khẩu camera. Bản ghi, ảnh chụp, cài đặt giữ nguyên. Đặt lại?'),
    mtWarning, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  if MessageDlg(AppName, _('Chắc chắn đặt lại danh sách camera?'), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  fn := CamsFile;
  if FileExists(fn) then
    RenameFile(fn, fn + '.reset-' + FormatDateTime('yyyymmdd-hhnnss', Now));
  SetCamsLockJson('');
  LogActivity('reset-camera-list', 'forgot password');   {noi18n}
  ReleaseInstanceLock;
  RelaunchSelf;
  Halt(0);
end;

function AskUnlock(AOwner: TComponent; const Why: string; AllowQuit: Boolean): TUnlockResult;
var
  f: TUnlockForm;
begin
  if not LockEnabled then
    Exit(urOk);
  f := TUnlockForm.CreateU(AOwner, Why, AllowQuit);
  try
    if f.ShowModal = mrOk then
      Result := urOk
    else if AllowQuit then
      Result := urQuit
    else
      Result := urCancel;
  finally
    f.Free;
  end;
  if Result = urOk then
    LockSetUnlocked(True);
end;

function RequireAdmin(const Why: string): Boolean;
begin
  if LockUnlocked then
    Exit(True);
  Result := AskUnlock(Application.MainForm, Why + LineEnding + _('Nhập mật khẩu khoá app để tiếp tục.'), False) = urOk;
end;

end.
