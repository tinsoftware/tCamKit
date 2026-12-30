{ tCamKit – khung chung của 4 chế độ (TModeView): thanh công cụ trên (nút Trang chính + nút của chế độ),
  dòng trạng thái dưới, một việc nền tại một thời điểm (TFFTask hoặc TWorker) – giao diện hỏi trạng thái theo bộ đếm giờ,
  luồng nền không gọi ngược vào giao diện. Hỏi tải ffmpeg khi cần. }
unit tcc_view;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, Forms, Dialogs, LCLType,
  tcc_ui, tcc_modes, tcc_media;

type
  TWorkProc = procedure of object;

  { TWorker – chạy một thủ tục bất kỳ (tải công cụ, dò camera…) trong luồng nền }

  TWorker = class(TThread)
  private
    FWork: TWorkProc;
    FErr: string;
    FFinished: Boolean;
  protected
    procedure Execute; override;
  public
    constructor Create(AWork: TWorkProc);
    property Err: string read FErr;
    property Finished: Boolean read FFinished;
  end;

  TJobDone = procedure(Ok: Boolean; const Err: string) of object;

  { TModeView }

  TModeView = class(TPanel)
  private
    FStatus: TPanel;
    FStatusText: string;
    FJob: TThread;
    FJobMsg: string;
    FJobCancel: TWorkProc;
    FJobDone: TJobDone;
    FTimer: TTimer;
    FOnHome: TNotifyEvent;
    FAfterTools: TNotifyEvent;
    FToolErr: string;
    procedure Tick(Sender: TObject);
    procedure HomeClick(Sender: TObject);
    procedure StatusPaint(Sender: TObject);
    procedure WorkInstallFF;
    procedure ToolsDone(Ok: Boolean; const Err: string);
    procedure BarResize(Sender: TObject);
  protected
    FMode: TMode;
    Bar: TPanel;
    Work: TPanel;              // vùng làm việc (alClient) – chế độ tự dựng bên trong
    FDirty: Boolean;
    function AddBtn(const Cap, AIcon: string; K: TBtnKind; Ev: TNotifyEvent; IconOnly: Boolean = False): TTccButton;
    procedure AddGap;
    procedure SetStatus(const S: string);
    { chạy việc nền; Done gọi trên luồng giao diện khi xong }
    function RunFF(const Args: array of string; TotalSec: Double; const Msg: string; Done: TJobDone): Boolean;
    { Cancel (tuỳ chọn): gọi từ luồng giao diện khi bấm dòng trạng thái / rời chế độ – phải làm việc nền kết thúc sớm (VD dừng ffmpeg) }
    function RunWork(W: TWorkProc; const Msg: string; Done: TJobDone; Cancel: TWorkProc = nil): Boolean;
    function Busy: Boolean;
    { đổi chữ của việc nền đang chạy (tiến độ "3 / 12") – dòng trạng thái cập nhật ở lần Tick sau }
    procedure SetJobMsg(const Msg: string);
    procedure CancelJob;
    procedure StatusClick(Sender: TObject);
    { trưng bày (kiosk): ẩn / hiện thanh nút và dòng trạng thái }
    procedure SetChromeVisible(V: Boolean);
    { có ffmpeg thì gọi Next ngay; chưa có → hỏi tải về rồi gọi Next }
    procedure NeedFF(Next: TNotifyEvent);
    function AskSave(const DefName, Filter: string; out FN: string): Boolean;
    function AskOpen(const Filter: string; out FN: string): Boolean;
    procedure Info(const Msg: string);
    procedure Fail(const Msg: string);
  public
    constructor Create(AOwner: TComponent; AMode: TMode); reintroduce; virtual;
    destructor Destroy; override;
    { mở file được kéo thả / chọn từ màn hình chính }
    procedure OpenFile(const FN: string); virtual;
    { kéo thả: chế độ này dùng được file FN không (đang ở chế độ này thì thả vào là dùng luôn, không chuyển chế độ) }
    function Accepts(const FN: string): Boolean; virtual;
    { kéo thả / mở nhiều file cùng lúc (mặc định: mở file đầu) }
    procedure OpenFiles(Files: TStrings); virtual;
    { phím tắt khi chế độ đang hiện; True = đã xử lý }
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; virtual;
    { rời chế độ / đóng app: hỏi lưu nếu có thay đổi }
    function CanLeave: Boolean; virtual;
    property Mode: TMode read FMode;
    property OnHome: TNotifyEvent read FOnHome write FOnHome;
  end;

  TModeViewClass = class of TModeView;

{ ô nhập số / chữ nhanh: True nếu người dùng bấm OK }
function AskText(const Caption, Prompt: string; var Value: string): Boolean;

{ thanh nút co giãn (dùng cho thanh nút chính và hàng nút phụ của chế độ): nút phụ thu còn biểu tượng từ phải sang khi chật }
procedure FitButtonBar(ABar: TPanel; X0: Integer);

var
  { mở tRec tại thư mục ghi của kênh + thời điểm (cửa sổ chính gán) – hộp thoại Sự kiện › Xem lại bản ghi }
  GOpenRecAt: procedure(const Folder: string; T: TDateTime) of object = nil;

implementation

uses
  tcc_brand, tcc_i18n, tcc_tools;

function AskText(const Caption, Prompt: string; var Value: string): Boolean;
begin
  Result := InputQuery(Caption, Prompt, Value);
end;

{ TWorker }

constructor TWorker.Create(AWork: TWorkProc);
begin
  FWork := AWork;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TWorker.Execute;
begin
  try
    FWork();
  except
    on E: Exception do
      FErr := E.Message;
  end;
  FFinished := True;
end;

{ TModeView }

constructor TModeView.Create(AOwner: TComponent; AMode: TMode);
var
  b: TTccButton;
begin
  inherited Create(AOwner);
  FMode := AMode;
  // gắn vào cửa sổ chính ngay (ẩn) trước khi dựng nút: FitWidth / TextWidth cần Canvas – control chưa có cửa sổ cha thì lỗi
  Visible := False;
  if AOwner is TWinControl then
    Parent := TWinControl(AOwner);
  BevelOuter := bvNone;
  Color := ClrBg;

  Bar := TPanel.Create(Self);
  Bar.Parent := Self;
  Bar.Align := alTop;
  Bar.Height := S(52);
  Bar.BevelOuter := bvNone;
  Bar.Color := clWhite;
  Bar.ChildSizing.LeftRightSpacing := S(10);
  Bar.ChildSizing.HorizontalSpacing := S(6);
  Bar.OnResize := @BarResize;

  b := AddBtn(_('Trang chính'), 'arrow-left', bkGhost, @HomeClick);
  b.Hint := _('Về màn hình chính (Esc)');
  b.ShowHint := True;
  AddGap;

  FStatus := TPanel.Create(Self);
  FStatus.Parent := Self;
  FStatus.Align := alBottom;
  FStatus.Height := S(28);
  FStatus.BevelOuter := bvNone;
  FStatus.Color := ClrSoft;
  FStatus.OnPaint := @StatusPaint;
  FStatus.OnClick := @StatusClick;

  Work := TPanel.Create(Self);
  Work.Parent := Self;
  Work.Align := alClient;
  Work.BevelOuter := bvNone;
  Work.Color := ClrBg;

  FTimer := TTimer.Create(Self);
  FTimer.Interval := 150;
  FTimer.OnTimer := @Tick;
  FTimer.Enabled := True;
  FStatusText := MODE_NAMES[AMode] + ' · ' + ModeTitle(AMode);
end;

destructor TModeView.Destroy;
begin
  FTimer.Enabled := False;
  CancelJob;
  inherited Destroy;
end;

function TModeView.AddBtn(const Cap, AIcon: string; K: TBtnKind; Ev: TNotifyEvent; IconOnly: Boolean = False): TTccButton;
var
  i, x: Integer;
begin
  Result := TTccButton.Create(Self);
  Result.Parent := Bar;
  Result.Kind := K;
  Result.Icon := AIcon;
  Result.Caption := Cap;
  Result.IconOnly := IconOnly;
  if IconOnly then
    Result.Tag := 1;           // nút chỉ biểu tượng do chế độ chọn – BarResize không hiện chữ
  Result.Hint := Cap;
  Result.ShowHint := IconOnly;
  Result.OnClick := Ev;
  Result.FitWidth;
  // xếp từ trái sang theo thứ tự thêm
  x := S(10);
  for i := 0 to Bar.ControlCount - 1 do
    if (Bar.Controls[i] <> Result) and Bar.Controls[i].Visible then
      x := Max(x, Bar.Controls[i].Left + Bar.Controls[i].Width + S(6));
  Result.SetBounds(x, (Bar.Height - Result.Height) div 2, Result.Width, Result.Height);
end;

{ thanh nút co giãn: cửa sổ hẹp (1280 px, cỡ chữ lớn) thì nút phụ chỉ còn biểu tượng (chữ chuyển thành gợi ý),
  từ phải sang trái; vẫn chật mới thu nút chính (Mở, Xuất…). Nút luôn theo thứ tự thêm. }
procedure TModeView.BarResize(Sender: TObject);
begin
  FitButtonBar(TPanel(Sender), S(10));
end;

procedure FitButtonBar(ABar: TPanel; X0: Integer);
var
  Bar: TPanel;
  i, pass: Integer;
  b: TTccButton;

  function Layout: Integer;
  var
    j, x: Integer;
    c: TControl;
  begin
    x := X0;
    for j := 0 to Bar.ControlCount - 1 do
    begin
      c := Bar.Controls[j];
      if not c.Visible then
        Continue;
      if c is TTccButton then
      begin
        c.Left := x;
        x := x + c.Width + S(6);
      end
      else
      begin
        c.Left := x + S(4);
        x := c.Left + c.Width + S(6);
      end;
    end;
    Result := x + S(4);
  end;

  procedure SetIcon(Btn: TTccButton; On: Boolean);
  begin
    if Btn.IconOnly = On then
      Exit;
    Btn.IconOnly := On;
    Btn.ShowHint := On;
    Btn.FitWidth;
    Btn.Invalidate;
  end;

begin
  Bar := ABar;
  if Bar.ClientWidth <= 0 then
    Exit;
  for i := 0 to Bar.ControlCount - 1 do
    if (Bar.Controls[i] is TTccButton) and (Bar.Controls[i].Tag = 0) then
      SetIcon(TTccButton(Bar.Controls[i]), False);
  if Layout <= Bar.ClientWidth then
    Exit;
  for pass := 0 to 1 do
    for i := Bar.ControlCount - 1 downto 1 do      // 0 = Trang chính – thu cuối cùng
      if Bar.Controls[i] is TTccButton then
      begin
        b := TTccButton(Bar.Controls[i]);
        if (b.Tag <> 0) or b.IconOnly then
          Continue;
        if (pass = 0) and (b.Kind in [bkPrimary, bkOk]) then
          Continue;
        SetIcon(b, True);
        if Layout <= Bar.ClientWidth then
          Exit;
      end;
  if Bar.Controls[0] is TTccButton then
    SetIcon(TTccButton(Bar.Controls[0]), True);
  Layout;
end;

procedure TModeView.AddGap;
var
  p: TPanel;
  i, x: Integer;
begin
  x := S(10);
  for i := 0 to Bar.ControlCount - 1 do
    x := Max(x, Bar.Controls[i].Left + Bar.Controls[i].Width + S(6));
  p := TPanel.Create(Self);
  p.Parent := Bar;
  p.BevelOuter := bvNone;
  p.Color := ClrLine;
  p.SetBounds(x + S(4), S(12), 1, Bar.Height - S(24));
end;

procedure TModeView.StatusPaint(Sender: TObject);
var
  c: TCanvas;
begin
  c := FStatus.Canvas;
  c.Brush.Color := ClrSoft;
  c.FillRect(FStatus.ClientRect);
  c.Pen.Color := ClrLine;
  c.Line(0, 0, FStatus.Width, 0);
  c.Brush.Style := bsClear;
  c.Font.Name := UIFontBody;
  c.Font.Size := FS(8);
  c.Font.Color := ClrText;
  c.TextOut(S(12), (FStatus.Height - c.TextHeight('Ag')) div 2, FStatusText);
  c.Brush.Style := bsSolid;
end;

procedure TModeView.SetStatus(const S: string);
begin
  FStatusText := S;
  FStatus.Invalidate;
end;

procedure TModeView.HomeClick(Sender: TObject);
begin
  if Assigned(FOnHome) then
    FOnHome(Self);
end;

function TModeView.Busy: Boolean;
begin
  Result := FJob <> nil;
end;

procedure TModeView.SetJobMsg(const Msg: string);
begin
  if FJob <> nil then
    FJobMsg := Msg;
end;

function TModeView.RunFF(const Args: array of string; TotalSec: Double; const Msg: string; Done: TJobDone): Boolean;
begin
  Result := not Busy;
  if not Result then
  begin
    Info(_('Đang có việc chạy – chờ xong rồi thử lại.'));
    Exit;
  end;
  FJobMsg := Msg;
  FJobDone := Done;
  FJobCancel := nil;
  FJob := TFFTask.Create(FFmpegExe, Args, TotalSec);
  SetStatus(Msg);
end;

function TModeView.RunWork(W: TWorkProc; const Msg: string; Done: TJobDone; Cancel: TWorkProc): Boolean;
begin
  Result := not Busy;
  if not Result then
  begin
    Info(_('Đang có việc chạy – chờ xong rồi thử lại.'));
    Exit;
  end;
  FJobMsg := Msg;
  FJobDone := Done;
  FJobCancel := Cancel;
  FJob := TWorker.Create(W);
  SetStatus(Msg);
end;

procedure TModeView.SetChromeVisible(V: Boolean);
begin
  Bar.Visible := V;
  FStatus.Visible := V;
end;

{ việc ffmpeg dài (tải đoạn ghi, xuất…) dừng được bằng cách bấm dòng trạng thái }
procedure TModeView.StatusClick(Sender: TObject);

  function Running: Boolean;
  begin
    // trong lúc hộp hỏi mở, Tick vẫn chạy và có thể đã giải phóng FJob (việc vừa xong) → hỏi lại sau hộp thoại
    Result := ((FJob is TFFTask) and not TFFTask(FJob).Finished) or
      ((FJob is TWorker) and not TWorker(FJob).Finished and Assigned(FJobCancel));
  end;

begin
  if not Running then
    Exit;
  if (MessageDlg(AppName, _('Dừng việc đang chạy?'), mtConfirmation, [mbYes, mbNo], 0) <> mrYes) or not Running then
    Exit;
  if FJob is TFFTask then
    TFFTask(FJob).Cancel   // Tick nhận kết thúc như bình thường (lỗi "Đã dừng.")
  else
    FJobCancel;
end;

procedure TModeView.CancelJob;
begin
  if FJob = nil then
    Exit;
  if FJob is TFFTask then
    TFFTask(FJob).Cancel
  else if Assigned(FJobCancel) then
    FJobCancel;   // không thì WaitFor dưới đây treo giao diện tới khi việc nền tự xong (VD tìm theo vùng cả ngày)
  FJob.WaitFor;
  FreeAndNil(FJob);
end;

procedure TModeView.Tick(Sender: TObject);
var
  fin, ok: Boolean;
  err: string;
  d: TJobDone;
begin
  if FJob = nil then
    Exit;
  if FJob is TFFTask then
  begin
    fin := TFFTask(FJob).Finished;
    if not fin then
    begin
      SetStatus(Format('%s  %d%%  ·  %s', [FJobMsg, Round(TFFTask(FJob).Pct), _('bấm vào đây để dừng')]));
      FStatus.Cursor := crHandPoint;
      Exit;
    end;
    ok := TFFTask(FJob).Ok;
    err := TFFTask(FJob).Err;
  end
  else
  begin
    fin := TWorker(FJob).Finished;
    if not fin then
    begin
      if Assigned(FJobCancel) then
      begin
        SetStatus(FJobMsg + '  ·  ' + _('bấm vào đây để dừng'));
        FStatus.Cursor := crHandPoint;
      end;
      Exit;
    end;
    err := TWorker(FJob).Err;
    ok := err = '';
  end;
  FJob.WaitFor;
  FreeAndNil(FJob);
  FStatus.Cursor := crDefault;
  d := FJobDone;
  FJobDone := nil;
  if ok then
    SetStatus(FJobMsg + ' – ' + _('xong'))
  else
    SetStatus(FJobMsg + ' – ' + _('lỗi'));
  if Assigned(d) then
    d(ok, err);
end;

{ ───────── công cụ ngoài ───────── }

procedure TModeView.WorkInstallFF;
var
  e: string;
begin
  if not InstallFFmpeg(nil, e) then
    FToolErr := e;
end;

procedure TModeView.ToolsDone(Ok: Boolean; const Err: string);
var
  n: TNotifyEvent;
  e: string;
begin
  e := Err;
  if e = '' then
    e := FToolErr;
  n := FAfterTools;
  FAfterTools := nil;
  if (e = '') and Assigned(n) then
    n(Self)
  else if e <> '' then
    Fail(e);
end;

procedure TModeView.NeedFF(Next: TNotifyEvent);
begin
  if FFmpegReady then
  begin
    Next(Self);
    Exit;
  end;
  {$IFDEF LINUX}
  Fail(_('Linux: cài ffmpeg bằng trình quản lý gói (VD: sudo apt install ffmpeg) rồi mở lại.'));
  {$ELSE}
  if MessageDlg(AppName, _('tCamKit dùng ffmpeg để đọc luồng camera, chụp ảnh và ghi hình. Máy này chưa có – tải về ngay (khoảng 130 MB, một lần)?'),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  FToolErr := '';
  FAfterTools := Next;
  RunWork(@WorkInstallFF, _('Đang tải ffmpeg'), @ToolsDone);
  {$ENDIF}
end;

{ ───────── hộp thoại ───────── }

function TModeView.AskSave(const DefName, Filter: string; out FN: string): Boolean;
var
  d: TSaveDialog;
begin
  d := TSaveDialog.Create(nil);
  try
    d.Filter := Filter;
    d.FileName := DefName;
    d.InitialDir := ExtractFilePath(DefName);
    d.Options := d.Options + [ofOverwritePrompt];
    Result := d.Execute;
    FN := d.FileName;
  finally
    d.Free;
  end;
end;

function TModeView.AskOpen(const Filter: string; out FN: string): Boolean;
var
  d: TOpenDialog;
begin
  d := TOpenDialog.Create(nil);
  try
    d.Filter := Filter;
    Result := d.Execute;
    FN := d.FileName;
  finally
    d.Free;
  end;
end;

procedure TModeView.Info(const Msg: string);
begin
  MessageDlg(AppName, Msg, mtInformation, [mbOK], 0);
end;

procedure TModeView.Fail(const Msg: string);
begin
  MessageDlg(AppName, Msg, mtError, [mbOK], 0);
end;

procedure TModeView.OpenFile(const FN: string);
begin
end;

function TModeView.Accepts(const FN: string): Boolean;
var
  m: TMode;
begin
  Result := ModeOfFile(FN, m) and (m = FMode);
end;

procedure TModeView.OpenFiles(Files: TStrings);
begin
  if Files.Count > 0 then
    OpenFile(Files[0]);
end;

function TModeView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
begin
  Result := False;
  if (Key = VK_ESCAPE) and (Shift = []) and Assigned(FOnHome) then
  begin
    FOnHome(Self);
    Result := True;
  end;
end;

function TModeView.CanLeave: Boolean;
begin
  Result := True;
  if Busy then
  begin
    if MessageDlg(AppName, _('Đang có việc chạy. Dừng việc đó và rời chế độ này?'), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit(False);
    CancelJob;
  end;
  if FDirty then
    Result := MessageDlg(AppName, _('Có thay đổi chưa lưu. Vẫn rời đi (bỏ thay đổi)?'), mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

end.
