{ tCamKit – lõi thanh thời gian tRec (không phụ thuộc LCL – dùng cả cho tCamKit-cli).
  Đoạn ghi do tCamKit tạo tên theo giờ bắt đầu: <thư mục camera>/YYYY-MM-DD_HH-MM-SS.mp4 (MP4 phân mảnh, 15 phút một tệp);
  ảnh chụp: snap_YYYY-MM-DD_HH-MM-SS.jpg. Giờ kết thúc = thời điểm ghi tệp lần cuối (mtime), giới hạn hợp lý theo đoạn kế tiếp.
  Phát nối tiếp / xuất đoạn qua danh sách ffconcat (inpoint / outpoint) – ffmpeg chép nguyên hình (-c copy), không nén lại. }
unit tcc_timeline;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, DateUtils, Math, tcc_cams;

type
  TSeg = record
    Path: string;
    T0, T1: TDateTime;   // ảnh: T0 = T1
    IsImage: Boolean;
    Size: Int64;
  end;
  TSegs = array of TSeg;

{ "2026-01-31_08-30-15.mp4" / "snap_2026-01-31_08-30-15.jpg" → giờ bắt đầu }
function ParseSegName(const FN: string; out T: TDateTime): Boolean;
{ các thư mục camera có tệp ghi / ảnh (sắp xếp) }
function CamFolders(const Root: string): TStrArr;
{ đoạn ghi + ảnh của một thư mục camera giao với ngày Day (0 = mọi ngày), sắp theo giờ bắt đầu }
function ListSegs(const CamDir: string; Day: TDateTime): TSegs;
{ các ngày có đoạn ghi (sắp xếp tăng dần) }
function SegDays(const CamDir: string): TStrArr;
{ đoạn video chứa thời điểm T (-1 nếu không có); Offset = giây tính từ đầu đoạn }
function SegAt(const Segs: TSegs; T: TDateTime; out Offset: Double): Integer;
{ ghi danh sách ffconcat các đoạn video giao với [T0, T1]; trả số tệp đưa vào (0 = không có hình trong khoảng đó) }
function WriteConcat(const Segs: TSegs; T0, T1: TDateTime; const ListFile: string): Integer;
{ tham số ffmpeg xuất đoạn [T0, T1] (danh sách đã ghi bằng WriteConcat) ra Out (MP4, chép nguyên hình) }
function ClipArgs(const ListFile, OutFile: string): TStrArr;
{ tham số ffplay tua nhanh: Speed 1 / 2 / 4 / 8 / 16 (bỏ tiếng khi > 2) }
function SpeedArgs(Speed: Integer): TStrArr;
function FmtSecs(D: Double): string;

implementation

function FmtSecs(D: Double): string;
begin
  Result := FormatFloat('0.###', D, DefaultFormatSettings);
  Result := StringReplace(Result, DefaultFormatSettings.DecimalSeparator, '.', []);
end;

function ParseSegName(const FN: string; out T: TDateTime): Boolean;
var
  n: string;
  y, mo, d, h, mi, se: Integer;
begin
  Result := False;
  T := 0;
  n := ChangeFileExt(ExtractFileName(FN), '');
  if Copy(n, 1, 5) = 'snap_' then
    Delete(n, 1, 5);
  if (Length(n) <> 19) or (n[5] <> '-') or (n[8] <> '-') or (n[11] <> '_') or (n[14] <> '-') or (n[17] <> '-') then
    Exit;
  if not (TryStrToInt(Copy(n, 1, 4), y) and TryStrToInt(Copy(n, 6, 2), mo) and TryStrToInt(Copy(n, 9, 2), d) and
    TryStrToInt(Copy(n, 12, 2), h) and TryStrToInt(Copy(n, 15, 2), mi) and TryStrToInt(Copy(n, 18, 2), se)) then
    Exit;
  Result := TryEncodeDateTime(y, mo, d, h, mi, se, 0, T);
end;

function IsMediaExt(const Ext: string; out IsImage: Boolean): Boolean;
var
  e: string;
begin
  e := LowerCase(Ext);
  IsImage := e = '.jpg';
  Result := (e = '.mp4') or (e = '.mkv') or IsImage;
end;

function CamFolders(const Root: string): TStrArr;
var
  sr: TSearchRec;
  sl: TStringList;
  i: Integer;
begin
  Result := nil;
  sl := TStringList.Create;
  try
    sl.Sorted := True;
    if FindFirst(IncludeTrailingPathDelimiter(Root) + '*', faDirectory, sr) = 0 then
    try
      repeat
        if ((sr.Attr and faDirectory) <> 0) and (sr.Name <> '.') and (sr.Name <> '..') then
          sl.Add(sr.Name);
      until FindNext(sr) <> 0;
    finally
      FindClose(sr);
    end;
    SetLength(Result, sl.Count);
    for i := 0 to sl.Count - 1 do
      Result[i] := sl[i];
  finally
    sl.Free;
  end;
end;

procedure SortSegs(var A: TSegs);
var
  i, j: Integer;
  t: TSeg;
begin
  for i := 1 to High(A) do
  begin
    t := A[i];
    j := i - 1;
    while (j >= 0) and (A[j].T0 > t.T0) do
    begin
      A[j + 1] := A[j];
      Dec(j);
    end;
    A[j + 1] := t;
  end;
end;

function AllSegs(const CamDir: string): TSegs;
var
  sr: TSearchRec;
  s: TSeg;
  img: Boolean;
  i, j: Integer;
  dir: string;
begin
  Result := nil;
  dir := IncludeTrailingPathDelimiter(ExpandFileName(CamDir));   // ffconcat đọc đường dẫn tương đối theo vị trí tệp danh sách
  if FindFirst(dir + '*', faAnyFile, sr) = 0 then
  try
    repeat
      if (sr.Attr and faDirectory) <> 0 then
        Continue;
      if not IsMediaExt(ExtractFileExt(sr.Name), img) then
        Continue;
      if not ParseSegName(sr.Name, s.T0) then
        Continue;   // đoạn đã cắt / tệp khác – chỉ hiện ở danh sách
      s.Path := dir + sr.Name;
      s.IsImage := img;
      s.Size := sr.Size;
      if img then
        s.T1 := s.T0
      else
        s.T1 := FileDateToDateTime(sr.Time);
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := s;
    until FindNext(sr) <> 0;
  finally
    FindClose(sr);
  end;
  SortSegs(Result);
  // giờ kết thúc: mtime, nhưng không quá 1 giờ, không chồng lên đoạn video kế tiếp (tệp chép sang máy khác mất mtime gốc)
  for i := 0 to High(Result) do
    if not Result[i].IsImage then
    begin
      if (Result[i].T1 <= Result[i].T0) or (Result[i].T1 > Result[i].T0 + 1 / 24) then
        Result[i].T1 := Result[i].T0 + 15 / 1440;
      for j := i + 1 to High(Result) do
        if not Result[j].IsImage then
        begin
          if Result[j].T0 < Result[i].T1 then
            Result[i].T1 := Result[j].T0;
          Break;
        end;
    end;
end;

function ListSegs(const CamDir: string; Day: TDateTime): TSegs;
var
  a: TSegs;
  i: Integer;
  d0, d1: TDateTime;
begin
  a := AllSegs(CamDir);
  if Day = 0 then
    Exit(a);
  Result := nil;
  d0 := DateOf(Day);
  d1 := d0 + 1;
  for i := 0 to High(a) do
    if (a[i].T1 >= d0) and (a[i].T0 < d1) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := a[i];
    end;
end;

function SegDays(const CamDir: string): TStrArr;
var
  a: TSegs;
  sl: TStringList;
  i: Integer;
begin
  a := AllSegs(CamDir);
  sl := TStringList.Create;
  try
    sl.Sorted := True;
    sl.Duplicates := dupIgnore;
    for i := 0 to High(a) do
      sl.Add(FormatDateTime('yyyy-mm-dd', a[i].T0));
    SetLength(Result, sl.Count);
    for i := 0 to sl.Count - 1 do
      Result[i] := sl[i];
  finally
    sl.Free;
  end;
end;

function SegAt(const Segs: TSegs; T: TDateTime; out Offset: Double): Integer;
var
  i: Integer;
begin
  Result := -1;
  Offset := 0;
  for i := 0 to High(Segs) do
    if (not Segs[i].IsImage) and (T >= Segs[i].T0) and (T < Segs[i].T1) then
    begin
      Offset := (T - Segs[i].T0) * SecsPerDay;
      Exit(i);
    end;
end;

function QuoteConcat(const P: string): string;
begin
  // ffconcat: đường dẫn trong nháy đơn, nháy đơn bên trong viết '\''
  Result := '''' + StringReplace(P, '''', '''\''''', [rfReplaceAll]) + '''';
end;

function WriteConcat(const Segs: TSegs; T0, T1: TDateTime; const ListFile: string): Integer;
var
  sl: TStringList;
  i: Integer;
  a, b: Double;
begin
  Result := 0;
  sl := TStringList.Create;
  try
    sl.Add('ffconcat version 1.0');
    for i := 0 to High(Segs) do
    begin
      if Segs[i].IsImage or (Segs[i].T1 <= T0) or (Segs[i].T0 >= T1) then
        Continue;
      sl.Add('file ' + QuoteConcat(Segs[i].Path));
      if T0 > Segs[i].T0 then
      begin
        a := (T0 - Segs[i].T0) * SecsPerDay;
        sl.Add('inpoint ' + FmtSecs(a));
      end;
      if T1 < Segs[i].T1 then
      begin
        b := (T1 - Segs[i].T0) * SecsPerDay;
        sl.Add('outpoint ' + FmtSecs(b));
      end;
      Inc(Result);
    end;
    sl.WriteBOM := False;
    sl.SaveToFile(ListFile);
  finally
    sl.Free;
  end;
end;

function ClipArgs(const ListFile, OutFile: string): TStrArr;
begin
  Result := nil;
  SetLength(Result, 12);
  Result[0] := '-y';
  Result[1] := '-f';
  Result[2] := 'concat';
  Result[3] := '-safe';
  Result[4] := '0';
  Result[5] := '-i';
  Result[6] := ListFile;
  Result[7] := '-c';
  Result[8] := 'copy';
  Result[9] := '-movflags';
  Result[10] := '+faststart';
  Result[11] := OutFile;
end;

function SpeedArgs(Speed: Integer): TStrArr;
begin
  Result := nil;
  if Speed <= 1 then
    Exit;
  SetLength(Result, 2);
  Result[0] := '-vf';
  Result[1] := 'setpts=PTS/' + IntToStr(Speed);
  if Speed = 2 then
  begin
    SetLength(Result, 4);
    Result[2] := '-af';
    Result[3] := 'atempo=2';
  end
  else
  begin
    SetLength(Result, 3);
    Result[2] := '-an';
  end;
end;

end.
