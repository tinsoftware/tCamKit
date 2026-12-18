{ tCamKit – tRec: video đã ghi và ảnh đã chụp (thư mục <Video>/tCamKit/<tên camera>/), mới nhất trước.
  Mở (ffplay), cắt đoạn ra MP4 (ffmpeg chép nguyên hình, không nén lại), mở thư mục, xoá (hỏi lại). Kéo thả / Mở video khác…
  mở cả video xuất từ đầu ghi (.mp4, .dav, .264…). }
unit tcc_rec;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Controls, Graphics, ExtCtrls, StdCtrls, ComCtrls, Forms, Dialogs, LCLType,
  tcc_ui, tcc_field, tcc_modes, tcc_view;

type
  TRecItem = record
    Path, Cam: string;
    When: TDateTime;
    Size: Int64;
    IsImage: Boolean;
  end;

  TRecView = class(TModeView)
  private
    FList: TListView;
    FItems: array of TRecItem;
    FCutSrc, FCutDst: string;
    FCutFrom, FCutLen: Double;
    procedure RefreshClick(Sender: TObject);
    procedure PlayClick(Sender: TObject);
    procedure CutClick(Sender: TObject);
    procedure FolderClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure OtherClick(Sender: TObject);
    procedure ListDbl(Sender: TObject);
    procedure CutDone(Ok: Boolean; const Err: string);
    procedure Scan;
    function SelItem: Integer;
    procedure PlayPath(const FN: string);
  public
    constructor Create(AOwner: TComponent; AMode: TMode); override;
    procedure OpenFile(const FN: string); override;
    function Accepts(const FN: string): Boolean; override;
    function HandleKey(Key: Word; Shift: TShiftState): Boolean; override;
  end;

implementation

uses
  StrUtils, tcc_brand, tcc_i18n, tcc_sys, tcc_media, tcc_tools, tcc_recent;

constructor TRecView.Create(AOwner: TComponent; AMode: TMode);
var
  col: TListColumn;
begin
  inherited Create(AOwner, AMode);
  AddBtn(_('Xem'), 'play', bkPrimary, @PlayClick);
  AddBtn(_('Cắt đoạn'), 'scissors', bkLight, @CutClick);
  AddBtn(_('Làm mới'), 'refresh-cw', bkLight, @RefreshClick);
  AddGap;
  AddBtn(_('Mở thư mục'), 'folder-open', bkLight, @FolderClick);
  AddBtn(_('Mở video khác…'), 'file-down', bkLight, @OtherClick);
  AddBtn(_('Xóa'), 'trash-2', bkLight, @DelClick);

  FList := TListView.Create(Self);
  FList.Parent := Work;
  FList.Align := alClient;
  FList.BorderSpacing.Around := S(12);
  FList.ViewStyle := vsReport;
  FList.ReadOnly := True;
  FList.RowSelect := True;
  FList.MultiSelect := False;
  FList.HideSelection := False;
  FList.OnDblClick := @ListDbl;
  col := FList.Columns.Add; col.Caption := _('Camera'); col.Width := S(220);
  col := FList.Columns.Add; col.Caption := _('Thời gian'); col.Width := S(180);
  col := FList.Columns.Add; col.Caption := _('Loại'); col.Width := S(90);
  col := FList.Columns.Add; col.Caption := _('Dung lượng'); col.Width := S(110);
  col := FList.Columns.Add; col.Caption := _('Tệp'); col.Width := S(420);
  WrapBox(FList);
  Scan;
end;

procedure TRecView.Scan;
var
  root: string;
  dirs: TSearchRec;
  files: TSearchRec;
  it: TListItem;
  r: TRecItem;
  i, j: Integer;
  ext: string;
  tmp: TRecItem;
begin
  FItems := nil;
  root := IncludeTrailingPathDelimiter(DefaultOutputDir);
  if FindFirst(root + '*', faDirectory, dirs) = 0 then
  try
    repeat
      if ((dirs.Attr and faDirectory) = 0) or (dirs.Name = '.') or (dirs.Name = '..') then
        Continue;
      if FindFirst(root + dirs.Name + PathDelim + '*', faAnyFile, files) = 0 then
      try
        repeat
          if (files.Attr and faDirectory) <> 0 then
            Continue;
          ext := LowerCase(ExtractFileExt(files.Name));
          if (ext <> '.mp4') and (ext <> '.jpg') and (ext <> '.mkv') then
            Continue;
          r.Path := root + dirs.Name + PathDelim + files.Name;
          r.Cam := dirs.Name;
          r.When := FileDateToDateTime(files.Time);
          r.Size := files.Size;
          r.IsImage := ext = '.jpg';
          SetLength(FItems, Length(FItems) + 1);
          FItems[High(FItems)] := r;
        until FindNext(files) <> 0;
      finally
        FindClose(files);
      end;
    until FindNext(dirs) <> 0;
  finally
    FindClose(dirs);
  end;
  // mới nhất trước (sắp xếp chèn – vài trăm tệp)
  for i := 1 to High(FItems) do
  begin
    tmp := FItems[i];
    j := i - 1;
    while (j >= 0) and (FItems[j].When < tmp.When) do
    begin
      FItems[j + 1] := FItems[j];
      Dec(j);
    end;
    FItems[j + 1] := tmp;
  end;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to High(FItems) do
    begin
      it := FList.Items.Add;
      it.Caption := FItems[i].Cam;
      it.SubItems.Add(FormatDateTime('yyyy-mm-dd hh:nn:ss', FItems[i].When));
      it.SubItems.Add(IfThen(FItems[i].IsImage, _('Ảnh'), _('Video')));
      it.SubItems.Add(HumanBytes(FItems[i].Size));
      it.SubItems.Add(ExtractFileName(FItems[i].Path));
      it.Data := Pointer(PtrInt(i));
    end;
  finally
    FList.Items.EndUpdate;
  end;
  SetStatus(Format(_('%d tệp trong %s'), [Length(FItems), DefaultOutputDir]));
end;

function TRecView.SelItem: Integer;
begin
  if FList.Selected = nil then
    Exit(-1);
  Result := PtrInt(FList.Selected.Data);
end;

procedure TRecView.PlayPath(const FN: string);
var
  err: string;
begin
  if LowerCase(ExtractFileExt(FN)) = '.jpg' then
  begin
    OpenInShell(FN);
    Exit;
  end;
  if not PlayFile(FN, 0, 0, False, err) then
    Fail(err)
  else
    RecentAdd(mdRec, FN);
end;

procedure TRecView.PlayClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i < 0 then
  begin
    Info(_('Chọn một tệp trong danh sách trước.'));
    Exit;
  end;
  PlayPath(FItems[i].Path);
end;

procedure TRecView.ListDbl(Sender: TObject);
begin
  PlayClick(Sender);
end;

procedure TRecView.CutDone(Ok: Boolean; const Err: string);
begin
  if Ok then
  begin
    SetStatus(_('Đã cắt: ') + FCutDst);
    Scan;
  end
  else
    Fail(Err);
end;

procedure TRecView.CutClick(Sender: TObject);
var
  i: Integer;
  v: string;
  inf: TMediaInfo;
begin
  i := SelItem;
  if (i < 0) or FItems[i].IsImage then
  begin
    Info(_('Chọn một video trong danh sách trước.'));
    Exit;
  end;
  inf := Probe(FItems[i].Path);
  v := '0:00';
  if not AskText(AppName, Format(_('Cắt từ (phút:giây) – video dài %s:'), [TimeStr(inf.Duration)]), v) then
    Exit;
  FCutFrom := ParseTime(v);
  v := '1:00';
  if not AskText(AppName, _('Độ dài đoạn cắt (phút:giây):'), v) then
    Exit;
  FCutLen := ParseTime(v);
  if (FCutFrom < 0) or (FCutLen <= 0) then
  begin
    Fail(_('Thời gian không hợp lệ.'));
    Exit;
  end;
  FCutSrc := FItems[i].Path;
  FCutDst := ChangeFileExt(FCutSrc, '') + '_cut_' + FormatDateTime('hhnnss', Now) + '.mp4';
  if not FFmpegReady then
  begin
    Fail(_('Chưa có ffmpeg – mở tLive để tải tự động, hoặc cài ffmpeg.'));
    Exit;
  end;
  RunFF(['-ss', FNum(FCutFrom), '-i', FCutSrc, '-t', FNum(FCutLen), '-c', 'copy', '-movflags', '+faststart', FCutDst],
    FCutLen, _('Đang cắt đoạn'), @CutDone);
end;

procedure TRecView.RefreshClick(Sender: TObject);
begin
  Scan;
end;

procedure TRecView.FolderClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i >= 0 then
    OpenInShell(ExtractFileDir(FItems[i].Path))
  else
  begin
    ForceDirectories(DefaultOutputDir);
    OpenInShell(DefaultOutputDir);
  end;
end;

procedure TRecView.DelClick(Sender: TObject);
var
  i: Integer;
begin
  i := SelItem;
  if i < 0 then
    Exit;
  if MessageDlg(AppName, Format(_('Xóa hẳn tệp "%s"?'), [ExtractFileName(FItems[i].Path)]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;
  if not SysUtils.DeleteFile(FItems[i].Path) then
    Fail(_('Không xóa được (tệp đang mở?).'));
  Scan;
end;

procedure TRecView.OtherClick(Sender: TObject);
var
  fn: string;
begin
  if AskOpen(_('Video') + '|*.mp4;*.mkv;*.mov;*.avi;*.ts;*.dav;*.264;*.h264;*.265;*.h265;*.asf|' + _('Mọi tệp') + '|*', fn) then
    PlayPath(fn);
end;

procedure TRecView.OpenFile(const FN: string);
begin
  PlayPath(FN);
end;

function TRecView.Accepts(const FN: string): Boolean;
begin
  Result := FileKindOf(FN) in [fkVideo, fkImage];
end;

function TRecView.HandleKey(Key: Word; Shift: TShiftState): Boolean;
begin
  Result := True;
  case Key of
    VK_F5: Scan;
    VK_RETURN: PlayClick(nil);
    VK_DELETE: DelClick(nil);
  else
    Result := inherited HandleKey(Key, Shift);
  end;
end;

end.
