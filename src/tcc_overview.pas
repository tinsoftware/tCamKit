{ tCamKit – Tổng quan (tLive): số địa điểm / thiết bị / kênh, thiết bị trực tuyến (kiểm tra TCP nền, mỗi thiết bị một luồng,
  thử lần lượt địa chỉ chính rồi dự phòng), số kênh đang ghi, dung lượng trống của thư mục ghi, lỗi gần đây của các ô đang xem.
  Chỉ kiểm tra cổng mở – không đăng nhập, không gửi mật khẩu. }
unit tcc_overview;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Types, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, SyncObjs,
  tcc_ui, tcc_cams;

{ Errors: mỗi dòng "tên kênh: lỗi" (đã ẩn mật khẩu) }
procedure ShowOverview(AOwner: TComponent; const Cams: TCameras; RecCount: Integer; const OutDir: string; Errors: TStrings);

implementation

uses
  tcc_brand, tcc_i18n, tcc_sys, tcc_stream;

type
  TOverviewForm = class;

  TReachThread = class(TThread)
  private
    FForm: TOverviewForm;
    FIdx: Integer;
    FCam: TCamera;
  protected
    procedure Execute; override;
  end;

  TOverviewForm = class(TForm)
  private
    FCams: TCameras;
    FRecCount: Integer;
    FOutDir: string;
    FLock: TCriticalSection;
    FState: array of Integer;   // -2 đang kiểm tra · -1 không kiểm tra được · 0 không kết nối · 1 trực tuyến
    FPath: array of string;
    FThreads: array of TReachThread;
    FBox: TPaintBox;
    FList: TListView;
    FErr: TListBox;
    FTimer: TTimer;
    FShown: string;
    procedure BoxPaint(Sender: TObject);
    procedure TickH(Sender: TObject);
    procedure RecheckClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure StartCheck;
    procedure WaitThreads;
    procedure FillList;
  public
    constructor CreateOv(AOwner: TComponent; const Cams: TCameras; RecCount: Integer; const OutDir: string; Errors: TStrings);
    destructor Destroy; override;
    procedure SetResult(I, St: Integer; const Path: string);
  end;

procedure TReachThread.Execute;
var
  urls, labels: TStrArr;
  i, r, st: Integer;
  path: string;
begin
  st := -1;
  path := '';
  urls := StreamUrlsCh(FCam, ChanNo(FCam, 0), False, labels);
  for i := 0 to High(urls) do
  begin
    if Terminated then
      Exit;
    r := UrlReachable(urls[i], 2000);
    if r = 1 then
    begin
      st := 1;
      if i <= High(labels) then
        path := labels[i];
      Break;
    end
    else if r = 0 then
      st := 0;
  end;
  FForm.SetResult(FIdx, st, path);
end;

constructor TOverviewForm.CreateOv(AOwner: TComponent; const Cams: TCameras; RecCount: Integer; const OutDir: string; Errors: TStrings);
var
  bar: TPanel;
  lbl: TLabel;
  b: TTccButton;
  col: TListColumn;
  i: Integer;
begin
  inherited CreateNew(AOwner, 1);
  FCams := Copy(Cams);
  FRecCount := RecCount;
  FOutDir := OutDir;
  FLock := TCriticalSection.Create;
  Caption := _('Tổng quan');
  Position := poOwnerFormCenter;
  BorderIcons := [biSystemMenu, biMaximize];
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := ClrBg;
  Width := S(900);
  Height := Min(S(600), Screen.WorkAreaHeight - S(60));
  Constraints.MinWidth := S(640);
  Constraints.MinHeight := S(420);

  FBox := TPaintBox.Create(Self);
  FBox.Parent := Self;
  FBox.Align := alTop;
  FBox.Height := S(96);
  FBox.OnPaint := @BoxPaint;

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
  b.Caption := _('Kiểm tra lại');
  b.Icon := 'refresh-cw';
  b.Kind := bkPrimary;
  b.FitWidth;
  b.SetBounds(S(16), S(10), b.Width, S(32));
  b.OnClick := @RecheckClick;

  FErr := TListBox.Create(Self);
  FErr.Parent := Self;
  FErr.Align := alBottom;
  FErr.Height := S(110);
  FErr.BorderSpacing.Left := S(16);
  FErr.BorderSpacing.Right := S(16);
  if (Errors <> nil) and (Errors.Count > 0) then
    FErr.Items.Assign(Errors)
  else
    FErr.Items.Add(_('Không có lỗi ở các ô đang xem.'));
  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.Align := alBottom;
  lbl.ShowAccelChar := False;
  lbl.Caption := _('Lỗi gần đây (các ô đang xem)');
  lbl.Font.Style := [fsBold];
  lbl.Font.Color := ClrInk;
  lbl.BorderSpacing.Left := S(16);
  lbl.BorderSpacing.Top := S(8);
  lbl.BorderSpacing.Bottom := S(4);

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.BorderSpacing.Left := S(16);
  FList.BorderSpacing.Right := S(16);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.Font.Color := ClrMy;   // tên thiết bị, địa điểm – dữ liệu cá nhân
  col := FList.Columns.Add; col.Caption := _('Thiết bị'); col.Width := S(240);
  col := FList.Columns.Add; col.Caption := _('Địa điểm'); col.Width := S(160);
  col := FList.Columns.Add; col.Caption := _('Kênh'); col.Width := S(60);
  col := FList.Columns.Add; col.Caption := _('Trạng thái'); col.Width := S(180);
  col := FList.Columns.Add; col.Caption := _('Đường kết nối'); col.Width := S(120);

  // thứ tự các phần dưới cùng (alBottom xếp theo Top): tiêu đề lỗi › danh sách lỗi › thanh nút
  lbl.Top := 10000;
  FErr.Top := 20000;
  bar.Top := 30000;
  SetLength(FState, Length(FCams));
  SetLength(FPath, Length(FCams));
  for i := 0 to High(FState) do
    FState[i] := -2;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 300;
  FTimer.OnTimer := @TickH;
  StartCheck;
end;

destructor TOverviewForm.Destroy;
begin
  FTimer.Enabled := False;
  WaitThreads;
  FLock.Free;
  inherited Destroy;
end;

procedure TOverviewForm.WaitThreads;
var
  i: Integer;
begin
  for i := 0 to High(FThreads) do
    if FThreads[i] <> nil then
    begin
      FThreads[i].Terminate;
      FThreads[i].WaitFor;
      FThreads[i].Free;
    end;
  FThreads := nil;
end;

procedure TOverviewForm.StartCheck;
var
  i: Integer;
begin
  WaitThreads;
  FLock.Enter;
  try
    for i := 0 to High(FState) do
    begin
      FState[i] := -2;
      FPath[i] := '';
    end;
  finally
    FLock.Leave;
  end;
  SetLength(FThreads, Length(FCams));
  for i := 0 to High(FCams) do
  begin
    FThreads[i] := TReachThread.Create(True);
    FThreads[i].FForm := Self;
    FThreads[i].FIdx := i;
    FThreads[i].FCam := FCams[i];
    FThreads[i].Start;
  end;
  FShown := '';
  FillList;
  FTimer.Enabled := True;
end;

procedure TOverviewForm.SetResult(I, St: Integer; const Path: string);
begin
  FLock.Enter;
  try
    FState[I] := St;
    FPath[I] := Path;
  finally
    FLock.Leave;
  end;
end;

procedure TOverviewForm.FillList;
var
  i: Integer;
  it: TListItem;
  key, st: string;
  sts: array of Integer;
  paths: TStrArr;
begin
  FLock.Enter;
  try
    sts := Copy(FState);
    paths := Copy(FPath);
  finally
    FLock.Leave;
  end;
  key := '';
  for i := 0 to High(sts) do
    key := key + IntToStr(sts[i]) + paths[i] + ';';
  if key = FShown then
    Exit;
  FShown := key;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to High(FCams) do
    begin
      it := FList.Items.Add;
      it.Caption := FCams[i].Name;
      it.SubItems.Add(FCams[i].Site);
      it.SubItems.Add(IntToStr(ChanCount(FCams[i])));
      case sts[i] of
        -2: st := _('Đang kiểm tra…');
        -1: st := _('Không kiểm tra được (P2P / chưa có địa chỉ)');
        0: st := _('Không kết nối được');
      else
        st := _('Trực tuyến');
      end;
      it.SubItems.Add(st);
      it.SubItems.Add(paths[i]);
    end;
  finally
    FList.Items.EndUpdate;
  end;
  FBox.Invalidate;
end;

procedure TOverviewForm.TickH(Sender: TObject);
var
  i: Integer;
  busy: Boolean;
begin
  FillList;
  busy := False;
  FLock.Enter;
  try
    for i := 0 to High(FState) do
      if FState[i] = -2 then
        busy := True;
  finally
    FLock.Leave;
  end;
  if not busy then
    FTimer.Enabled := False;
end;

procedure TOverviewForm.BoxPaint(Sender: TObject);
var
  cv: TCanvas;
  i, w, x, on, off, chans, total: Integer;
  fre, tot: Int64;
  vals, caps: array[0..5] of string;
  busy: Boolean;
  r: TRect;
begin
  cv := FBox.Canvas;
  cv.Brush.Color := ClrBg;
  cv.FillRect(FBox.ClientRect);
  on := 0;
  off := 0;
  busy := False;
  FLock.Enter;
  try
    for i := 0 to High(FState) do
      case FState[i] of
        -2: busy := True;
        0: Inc(off);
        1: Inc(on);
      end;
  finally
    FLock.Leave;
  end;
  chans := 0;
  for i := 0 to High(FCams) do
    Inc(chans, ChanCount(FCams[i]));
  caps[0] := _('Địa điểm');      vals[0] := IntToStr(Length(SiteList(FCams)));
  caps[1] := _('Thiết bị');      vals[1] := IntToStr(Length(FCams));
  caps[2] := _('Kênh');          vals[2] := IntToStr(chans);
  caps[3] := _('Trực tuyến');    vals[3] := Format('%d / %d', [on, on + off]);
  if busy then
    vals[3] := vals[3] + ' …';
  caps[4] := _('Đang ghi');      vals[4] := IntToStr(FRecCount);
  caps[5] := _('Ổ ghi còn trống');
  fre := DiskFreeOf(FOutDir, tot);
  if (fre >= 0) and (tot > 0) then
    vals[5] := Format('%.0f GB (%d%%)', [fre / 1073741824, Round(fre * 100 / tot)])
  else
    vals[5] := '—';
  total := 6;
  w := (FBox.ClientWidth - S(16) * 2 - S(10) * (total - 1)) div total;
  x := S(16);
  for i := 0 to total - 1 do
  begin
    r := Types.Rect(x, S(14), x + w, FBox.ClientHeight - S(6));
    cv.Brush.Color := clWhite;
    cv.Pen.Color := ClrLine;
    cv.RoundRect(r, S(10), S(10));
    cv.Brush.Style := bsClear;
    cv.Font.Name := UIFontBody;
    cv.Font.Size := FS(8);
    cv.Font.Style := [];
    cv.Font.Color := ClrMuted;
    cv.TextOut(r.Left + S(12), r.Top + S(10), caps[i]);
    cv.Font.Name := UIFontHead;
    cv.Font.Size := FS(15);
    cv.Font.Style := [fsBold];
    while (cv.Font.Size > FS(8)) and (cv.TextWidth(vals[i]) > w - S(20)) do
      cv.Font.Size := cv.Font.Size - 1;
    cv.Font.Color := ClrInk;
    if (i = 3) and (off > 0) then
      cv.Font.Color := HexToColor(HexLive);
    cv.TextOut(r.Left + S(12), r.Top + S(30), vals[i]);
    cv.Brush.Style := bsSolid;
    Inc(x, w + S(10));
  end;
end;

procedure TOverviewForm.RecheckClick(Sender: TObject);
begin
  StartCheck;
end;

procedure TOverviewForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrClose;
end;

procedure ShowOverview(AOwner: TComponent; const Cams: TCameras; RecCount: Integer; const OutDir: string; Errors: TStrings);
var
  f: TOverviewForm;
begin
  f := TOverviewForm.CreateOv(AOwner, Cams, RecCount, OutDir, Errors);
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

end.
