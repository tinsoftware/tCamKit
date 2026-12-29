{ tCamKit – hộp thoại Sức khoẻ thiết bị & Báo cáo bàn giao (tLive). Kiểm tra chạy nền (tcc_health – chỉ đọc API của hãng / ONVIF,
  tối đa 4 thiết bị cùng lúc), bảng kết quả, kết luận của dòng đang chọn; Báo cáo bàn giao = HTML (in / lưu PDF từ trình duyệt) kèm ảnh
  chụp luồng phụ từng kênh – không có tài khoản / mật khẩu. Tên thiết bị / địa điểm là dữ liệu cá nhân – chữ xanh lá. }
unit tcc_healthdlg;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams;

procedure ShowHealth(AOwner: TComponent; const Cams: TCameras);

implementation

uses
  Math, StrUtils, Forms, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Dialogs, LCLIntf, SyncObjs,
  tcc_ui, tcc_i18n, tcc_sys, tcc_health, tcc_stream, tcc_tools;

type
  THealthForm = class;

  { luồng nền KHÔNG giữ con trỏ tới hộp thoại: nhận bản sao dữ liệu lúc tạo, để kết quả trong chính nó – đóng hộp thoại
    (hoặc Kiểm tra lại) chỉ bảo dừng rồi bỏ vào GGrave, không chờ curl / chụp ảnh xong }
  THealthWorker = class(TThread)
  private
    FCam: TCamera;
    FIdx: Integer;
    FTaken: Boolean;
  protected
    procedure Execute; override;
  public
    Res: TDevHealth;
  end;

  { báo cáo bàn giao: chụp ảnh từng kênh ở nền rồi ghi HTML }
  TReportWorker = class(TThread)
  private
    FCams: TCameras;
    FHs: TDevHealths;
    FDst: string;
  protected
    procedure Execute; override;
  public
    Progress, Total: Integer;
    Done: Boolean;
    Err: string;
  end;

  THealthForm = class(TForm)
  private
    FCams: TCameras;
    FRes: TDevHealths;
    FDone: array of Boolean;
    FLock: TCriticalSection;
    FWorkers: array of THealthWorker;
    FNext: Integer;
    FList: TListView;
    FMemo: TMemo;
    FStat: TLabel;
    FTimer: TTimer;
    FRep: TReportWorker;
    FBtnCheck, FBtnRep: TTccButton;
    procedure StartCheck;
    procedure Pump;
    procedure FillRow(I: Integer);
    procedure TickH(Sender: TObject);
    procedure SelChange(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure CheckClick(Sender: TObject);
    procedure ReportClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure StopAll;
  public
    constructor CreateH(AOwner: TComponent; const Cams: TCameras);
    destructor Destroy; override;
    procedure SetResult(I: Integer; const H: TDevHealth);
  end;

var
  GGrave: array of TThread;   // luồng đã bảo dừng, giải phóng khi tự kết thúc (ReapGrave)

procedure ReapGrave;
var
  i, n: Integer;
begin
  n := 0;
  for i := 0 to High(GGrave) do
    if GGrave[i].Finished then
      GGrave[i].Free
    else
    begin
      GGrave[n] := GGrave[i];
      Inc(n);
    end;
  SetLength(GGrave, n);
end;

procedure Bury(T: TThread);
begin
  if T = nil then
    Exit;
  T.Terminate;
  SetLength(GGrave, Length(GGrave) + 1);
  GGrave[High(GGrave)] := T;
end;

procedure THealthWorker.Execute;
begin
  Res := DeviceHealth(FCam);
end;

procedure TReportWorker.Execute;
var
  snaps: array of TStringArray;
  i, k, ch: Integer;
  tmp, f, serr: string;
  L: TStringList;
  cams: TCameras;
  hs: TDevHealths;
begin
  cams := FCams;
  hs := FHs;
  Total := 0;
  for i := 0 to High(cams) do
    Inc(Total, ChanCount(cams[i]));
  SetLength(snaps, Length(cams));
  tmp := IncludeTrailingPathDelimiter(GetTempDir) + 'tcc-handover-' + IntToStr(GetProcessID) + '-' + IntToStr(GetTickCount64) + PathDelim;   {noi18n}
  ForceDirectories(tmp);
  try
    for i := 0 to High(cams) do
    begin
      SetLength(snaps[i], ChanCount(cams[i]));
      for k := 0 to ChanCount(cams[i]) - 1 do
      begin
        if Terminated then
          Exit;
        Inc(Progress);
        ch := ChanNo(cams[i], k);
        if (FFmpegExe = '') or ChanHidden(cams[i], ch) or ChanPrivate(cams[i], ch) or ((cams[i].User <> '') and (cams[i].Pass = '')) then
          Continue;
        f := tmp + Format('%d_%d.jpg', [i, ch]);   {noi18n}
        if Snapshot(StreamUrlCh(cams[i], ch, False), f, serr) then
          snaps[i][k] := f;
      end;
    end;
    L := TStringList.Create;
    try
      L.Text := HandoverHtml(cams, hs, snaps, _('Biên bản bàn giao hệ thống camera'), '');
      L.WriteBOM := False;
      try
        L.SaveToFile(FDst);
      except
        on E: Exception do
          Err := E.Message;
      end;
    finally
      L.Free;
    end;
  finally
    for i := 0 to High(snaps) do
      for k := 0 to High(snaps[i]) do
        if snaps[i][k] <> '' then
          SysUtils.DeleteFile(snaps[i][k]);
    RemoveDir(tmp);
    Done := True;
  end;
end;

constructor THealthForm.CreateH(AOwner: TComponent; const Cams: TCameras);
var
  bar: TPanel;
  b: TTccButton;
  col: TListColumn;
  lbl: TLabel;
  i: Integer;
begin
  inherited CreateNew(AOwner, 1);
  FCams := Copy(Cams);
  FLock := TCriticalSection.Create;
  Caption := _('Sức khoẻ thiết bị & bàn giao');
  Position := poOwnerFormCenter;
  BorderIcons := [biSystemMenu, biMaximize];
  Font.Name := UIFontBody;
  Font.Size := FS(9);
  Color := ClrBg;
  Width := Min(S(1100), Screen.WorkAreaWidth - S(40));
  Height := Min(S(660), Screen.WorkAreaHeight - S(60));
  Constraints.MinWidth := S(700);
  Constraints.MinHeight := S(440);

  lbl := TLabel.Create(Self);
  lbl.Parent := Self;
  lbl.Align := alTop;
  lbl.ShowAccelChar := False;
  lbl.WordWrap := True;
  lbl.AutoSize := True;
  lbl.BorderSpacing.Left := S(16);
  lbl.BorderSpacing.Right := S(16);
  lbl.BorderSpacing.Top := S(10);
  lbl.BorderSpacing.Bottom := S(6);
  lbl.Font.Color := ClrMuted;
  lbl.Caption := _('Đọc thông tin qua API của hãng (Hikvision ISAPI, Dahua CGI) hoặc ONVIF: ổ cứng, giờ thiết bị, kênh đầu ghi mất kết nối, firmware.') + ' ' +
    _('Chỉ đọc – không đổi cấu hình, không đặt lại giờ, không nâng cấp firmware.');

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
  FBtnRep := TTccButton.Create(Self);
  FBtnRep.Parent := bar;
  FBtnRep.Caption := _('Báo cáo bàn giao…');
  FBtnRep.Icon := 'file-text';
  FBtnRep.Kind := bkPrimary;
  FBtnRep.FitWidth;
  FBtnRep.SetBounds(S(16), S(10), FBtnRep.Width, S(32));
  FBtnRep.OnClick := @ReportClick;
  FBtnCheck := TTccButton.Create(Self);
  FBtnCheck.Parent := bar;
  FBtnCheck.Caption := _('Kiểm tra lại');
  FBtnCheck.Icon := 'refresh-cw';
  FBtnCheck.Kind := bkLight;
  FBtnCheck.FitWidth;
  FBtnCheck.SetBounds(FBtnRep.Left + FBtnRep.Width + S(10), S(10), FBtnCheck.Width, S(32));
  FBtnCheck.OnClick := @CheckClick;
  FStat := TLabel.Create(Self);
  FStat.Parent := bar;
  FStat.ShowAccelChar := False;
  FStat.Font.Color := ClrMuted;
  FStat.SetBounds(FBtnCheck.Left + FBtnCheck.Width + S(16), S(17), S(420), S(20));

  FMemo := TMemo.Create(Self);
  FMemo.Parent := Self;
  FMemo.Align := alBottom;
  FMemo.Height := S(120);
  FMemo.ReadOnly := True;
  FMemo.ScrollBars := ssAutoVertical;
  FMemo.BorderSpacing.Left := S(16);
  FMemo.BorderSpacing.Right := S(16);
  FMemo.BorderSpacing.Top := S(6);

  FList := TListView.Create(Self);
  FList.Parent := Self;
  FList.Align := alClient;
  FList.BorderSpacing.Left := S(16);
  FList.BorderSpacing.Right := S(16);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.Font.Color := ClrMy;   // tên thiết bị, địa điểm – dữ liệu cá nhân
  FList.OnSelectItem := @SelChange;
  col := FList.Columns.Add; col.Caption := _('Thiết bị'); col.Width := S(180);
  col := FList.Columns.Add; col.Caption := _('Địa điểm'); col.Width := S(110);
  col := FList.Columns.Add; col.Caption := _('Đánh giá'); col.Width := S(100);
  col := FList.Columns.Add; col.Caption := _('Model'); col.Width := S(170);
  col := FList.Columns.Add; col.Caption := _('Số sê-ri'); col.Width := S(150);
  col := FList.Columns.Add; col.Caption := _('Ổ cứng'); col.Width := S(170);
  col := FList.Columns.Add; col.Caption := _('Giờ lệch'); col.Width := S(80);
  col := FList.Columns.Add; col.Caption := _('Kênh mất kết nối'); col.Width := S(120);
  bar.Top := 30000;
  FMemo.Top := 20000;
  SetLength(FRes, Length(FCams));
  SetLength(FDone, Length(FCams));
  for i := 0 to High(FCams) do
  begin
    with FList.Items.Add do
    begin
      Caption := FCams[i].Name;
      SubItems.Add(FCams[i].Site);
      SubItems.Add(_('Đang kiểm tra…'));
      SubItems.Add(''); SubItems.Add(''); SubItems.Add(''); SubItems.Add(''); SubItems.Add('');
    end;
  end;
  FTimer := TTimer.Create(Self);
  FTimer.Interval := 250;
  FTimer.OnTimer := @TickH;
  StartCheck;
end;

destructor THealthForm.Destroy;
begin
  FTimer.Enabled := False;
  StopAll;
  FLock.Free;
  inherited Destroy;
end;

procedure THealthForm.StopAll;
var
  i: Integer;
begin
  for i := 0 to High(FWorkers) do
    Bury(FWorkers[i]);
  FWorkers := nil;
  Bury(FRep);
  FRep := nil;
  ReapGrave;
end;

procedure THealthForm.SetResult(I: Integer; const H: TDevHealth);
begin
  FLock.Enter;
  try
    FRes[I] := H;
    FDone[I] := True;
  finally
    FLock.Leave;
  end;
end;

procedure THealthForm.StartCheck;
var
  i: Integer;
begin
  StopAll;
  FLock.Enter;
  try
    for i := 0 to High(FDone) do
      FDone[i] := False;
  finally
    FLock.Leave;
  end;
  for i := 0 to FList.Items.Count - 1 do
    FList.Items[i].SubItems[1] := _('Đang kiểm tra…');
  SetLength(FWorkers, Length(FCams));
  FNext := 0;
  Pump;
end;

{ chạy tối đa 4 thiết bị cùng lúc }
procedure THealthForm.Pump;
var
  i, running: Integer;
begin
  running := 0;
  for i := 0 to High(FWorkers) do
    if (FWorkers[i] <> nil) and not FWorkers[i].Finished then
      Inc(running);
  while (running < 4) and (FNext <= High(FCams)) do
  begin
    FWorkers[FNext] := THealthWorker.Create(True);
    FWorkers[FNext].FCam := FCams[FNext];
    FWorkers[FNext].FIdx := FNext;
    FWorkers[FNext].Start;
    Inc(FNext);
    Inc(running);
  end;
end;

procedure THealthForm.FillRow(I: Integer);
var
  h: TDevHealth;
  it: TListItem;
  k: Integer;
  tot, fr: Int64;
begin
  FLock.Enter;
  try
    h := FRes[I];
  finally
    FLock.Leave;
  end;
  it := FList.Items[I];
  it.SubItems[1] := HealthLevelText(h.Level);
  it.SubItems[2] := Trim(h.Maker + ' ' + h.Model);
  it.SubItems[3] := h.Serial;
  tot := 0;
  fr := 0;
  for k := 0 to High(h.Hdds) do
    if h.Hdds[k].Total > 0 then
    begin
      Inc(tot, h.Hdds[k].Total);
      Inc(fr, Max(0, h.Hdds[k].Free));
    end;
  if tot > 0 then
    it.SubItems[4] := Format(_('%d ổ · %s · trống %s'), [Length(h.Hdds), HumanBytes(tot), HumanBytes(fr)])
  else if Length(h.Hdds) > 0 then
    it.SubItems[4] := Format(_('%d ổ'), [Length(h.Hdds)])
  else
    it.SubItems[4] := '–';
  if h.DevTime > 0 then
    it.SubItems[5] := Format(_('%d giây'), [h.DriftSec])
  else
    it.SubItems[5] := '–';
  it.SubItems[6] := IfThen(h.ChOffline > 0, IntToStr(h.ChOffline), '–');
end;

procedure THealthForm.TickH(Sender: TObject);
var
  i, n, bad: Integer;
  d: Boolean;
begin
  // nhận kết quả từ luồng đã xong
  for i := 0 to High(FWorkers) do
    if (FWorkers[i] <> nil) and FWorkers[i].Finished and not FWorkers[i].FTaken then
    begin
      FWorkers[i].FTaken := True;
      SetResult(FWorkers[i].FIdx, FWorkers[i].Res);
    end;
  ReapGrave;
  n := 0;
  bad := 0;
  for i := 0 to High(FDone) do
  begin
    FLock.Enter;
    try
      d := FDone[i];
    finally
      FLock.Leave;
    end;
    if d then
    begin
      Inc(n);
      if FList.Items[i].SubItems[1] = _('Đang kiểm tra…') then
      begin
        FillRow(i);
        if FList.Selected = FList.Items[i] then
          SelChange(nil, FList.Items[i], True);
      end;
      if FRes[i].Level in [hlWarn, hlDanger] then
        Inc(bad);
    end;
  end;
  Pump;
  if FRep <> nil then
  begin
    if FRep.Done then
    begin
      FBtnRep.Enabled := True;
      if FRep.Err <> '' then
        MessageDlg(Caption, FRep.Err, mtError, [mbOK], 0)
      else
      begin
        FStat.Caption := _('Đã lưu báo cáo: ') + FRep.FDst;
        OpenURL('file://' + FRep.FDst);   {noi18n}
      end;
      FreeAndNil(FRep);
    end
    else
      FStat.Caption := Format(_('Đang chụp ảnh các kênh %d / %d…'), [FRep.Progress, FRep.Total]);
    Exit;
  end;
  if n < Length(FCams) then
    FStat.Caption := Format(_('Đang kiểm tra %d / %d thiết bị…'), [n, Length(FCams)])
  else
    FStat.Caption := Format(_('Đã kiểm tra %d thiết bị · %d cần chú ý'), [n, bad]);
end;

procedure THealthForm.SelChange(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  i, k: Integer;
  h: TDevHealth;
  d: Boolean;
begin
  if (Item = nil) or not Selected then
    Exit;
  i := Item.Index;
  FLock.Enter;
  try
    d := FDone[i];
    h := FRes[i];
  finally
    FLock.Leave;
  end;
  FMemo.Lines.BeginUpdate;
  try
    FMemo.Lines.Clear;
    if not d then
    begin
      FMemo.Lines.Add(_('Đang kiểm tra…'));
      Exit;
    end;
    FMemo.Lines.Add(FCams[i].Name + ' – ' + HealthLevelText(h.Level));
    if h.Firmware <> '' then
      FMemo.Lines.Add(Format(_('Firmware %s %s · MAC %s'), [h.Firmware, h.FwDate, h.Mac]));
    for k := 0 to High(h.Hdds) do
      FMemo.Lines.Add(Format(_('Ổ %s: %s · %s · trống %s'), [h.Hdds[k].Name, h.Hdds[k].Status,
        IfThen(h.Hdds[k].Total > 0, HumanBytes(h.Hdds[k].Total), '?'), IfThen(h.Hdds[k].Free >= 0, HumanBytes(h.Hdds[k].Free), '?')]));
    for k := 0 to High(h.Findings) do
      FMemo.Lines.Add('• ' + h.Findings[k]);
  finally
    FMemo.Lines.EndUpdate;
  end;
end;

procedure THealthForm.CheckClick(Sender: TObject);
begin
  if FRep = nil then
    StartCheck;
end;

procedure THealthForm.ReportClick(Sender: TObject);
var
  sd: TSaveDialog;
begin
  if FRep <> nil then
    Exit;
  sd := TSaveDialog.Create(Self);
  try
    sd.Title := _('Lưu báo cáo bàn giao');
    sd.Filter := _('Trang HTML') + ' (*.html)|*.html';   {noi18n}
    sd.DefaultExt := 'html';   {noi18n}
    sd.FileName := 'ban-giao-camera_' + FormatDateTime('yyyy-mm-dd', Now) + '.html';   {noi18n}
    sd.InitialDir := DefaultOutputDir;
    if not sd.Execute then
      Exit;
    FRep := TReportWorker.Create(True);
    FRep.FCams := Copy(FCams);
    FLock.Enter;
    try
      FRep.FHs := Copy(FRes);
    finally
      FLock.Leave;
    end;
    FRep.FDst := sd.FileName;
    FBtnRep.Enabled := False;
    FRep.Start;
  finally
    sd.Free;
  end;
end;

procedure THealthForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure ShowHealth(AOwner: TComponent; const Cams: TCameras);
var
  f: THealthForm;
begin
  if Length(Cams) = 0 then
    Exit;
  f := THealthForm.CreateH(AOwner, Cams);
  try
    f.ShowModal;
  finally
    f.Free;
  end;
end;

end.
