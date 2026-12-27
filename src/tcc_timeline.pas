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
{ xoá đoạn ghi cũ: quá KeepDays ngày (0 = không giới hạn) hoặc ổ dùng quá MaxUse % (0 = không giới hạn) – cũ nhất trước;
  bỏ qua đoạn đang ghi (sửa trong 2 phút) và đoạn đã khoá (SegLocked). Trả số tệp đã xoá, Freed = số byte }
function CleanupOld(const Root: string; KeepDays, MaxUse: Integer; out Freed: Int64): Integer;
{ sắp xếp theo giờ bắt đầu (cũ → mới), O(n log n) }
procedure SortSegs(var A: TSegs);
{ khoá đoạn ghi (giữ làm bằng chứng): tệp đánh dấu <tên>.lock cạnh tệp – không bị tự xoá, xoá tay phải xác nhận thêm }
function SegLocked(const Path: string): Boolean;
procedure SetSegLocked(const Path: string; V: Boolean);
{ các thư mục camera có tệp ghi / ảnh (sắp xếp) }
function CamFolders(const Root: string): TStrArr;
{ đoạn ghi + ảnh của một thư mục camera giao với ngày Day (0 = mọi ngày), sắp theo giờ bắt đầu }
function ListSegs(const CamDir: string; Day: TDateTime): TSegs;
{ các ngày có đoạn ghi (sắp xếp tăng dần) }
function SegDays(const CamDir: string): TStrArr;
{ đoạn video chứa thời điểm T (-1 nếu không có); Offset = giây tính từ đầu đoạn }
function SegAt(const Segs: TSegs; T: TDateTime; out Offset: Double): Integer;
{ ghi danh sách ffconcat các đoạn video giao với [T0, T1]; trả số tệp đưa vào (0 = không có hình trong khoảng đó) }
{ WithDuration: thêm "duration" (giờ thật của mỗi đoạn trong khoảng) – dòng thời gian của danh sách khớp giờ ghi kể cả khi thời lượng
  tệp lệch mtime (tìm theo vùng đổi giây → giờ). Không dùng khi phát / xuất: đoạn ngắn hơn khai báo sẽ thành khoảng đứng hình }
function WriteConcat(const Segs: TSegs; T0, T1: TDateTime; const ListFile: string; WithDuration: Boolean = False): Integer;
{ tham số ffmpeg xuất đoạn [T0, T1] (danh sách đã ghi bằng WriteConcat) ra Out (MP4, chép nguyên hình) }
function ClipArgs(const ListFile, OutFile: string): TStrArr;
{ tham số ffplay tua nhanh: Speed 1 / 2 / 4 / 8 / 16 (bỏ tiếng khi > 2) }
function SpeedArgs(Speed: Integer): TStrArr;
{ ── xem lại nhiều kênh đồng bộ (lưới ghép): N kênh (1–9) → lưới 1×1 / 2×1 / 2×2 / 3×3, mỗi ô TileW × TileH, ô trống màu đen
  Src[i] = nguồn của ô i: '' = ô đen (kênh không có đoạn ghi lúc đó). Speed > 1 = tua nhanh. }
function MosaicCells(N: Integer; out Cols, Rows: Integer): Integer;
{ đồ thị cho ffplay -f lavfi: Lists[i] = tên tệp ffconcat (tương đối – chạy ffplay ở thư mục chứa danh sách, tránh phải thoát C:\…) }
function MosaicPlayGraph(const Lists: array of string; TileW, TileH, Speed: Integer): string;
{ tham số ffmpeg xuất đoạn ghép: mỗi danh sách là một đầu vào concat; Dur giây; mã hoá H.264 }
function MosaicExportArgs(const Lists: array of string; const OutFile: string; Dur: Double; TileW, TileH: Integer): TStrArr;
function FmtSecs(D: Double): string;

implementation

uses
  StrUtils, tcc_sys;

procedure SortSegs(var A: TSegs);

  procedure QS(L, R: Integer);
  var
    i, j: Integer;
    pv: TDateTime;
    t: TSeg;
  begin
    while L < R do
    begin
      i := L;
      j := R;
      pv := A[(L + R) shr 1].T0;
      repeat
        while A[i].T0 < pv do
          Inc(i);
        while A[j].T0 > pv do
          Dec(j);
        if i <= j then
        begin
          t := A[i];
          A[i] := A[j];
          A[j] := t;
          Inc(i);
          Dec(j);
        end;
      until i > j;
      // đệ quy nửa nhỏ, lặp nửa lớn – độ sâu ngăn xếp O(log n)
      if j - L < R - i then
      begin
        QS(L, j);
        L := i;
      end
      else
      begin
        QS(i, R);
        R := j;
      end;
    end;
  end;

begin
  if Length(A) > 1 then
    QS(0, High(A));
end;

function SegLocked(const Path: string): Boolean;
begin
  Result := FileExists(Path + '.lock');
end;

procedure SetSegLocked(const Path: string; V: Boolean);
var
  f: TextFile;
begin
  if V then
  begin
    AssignFile(f, Path + '.lock');
    try
      Rewrite(f);
      WriteLn(f, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now));
      CloseFile(f);
    except
    end;
  end
  else
    SysUtils.DeleteFile(Path + '.lock');
end;

function CleanupOld(const Root: string; KeepDays, MaxUse: Integer; out Freed: Int64): Integer;
var
  cams: TStrArr;
  all: TSegs;
  segs: TSegs;
  i, k, n: Integer;
  limit: TDateTime;
  fre, total: Int64;
  inUse: Boolean;
begin
  Result := 0;
  Freed := 0;
  all := nil;
  cams := CamFolders(Root);
  n := 0;
  for i := 0 to High(cams) do
  begin
    segs := ListSegs(IncludeTrailingPathDelimiter(Root) + cams[i], 0);
    if n + Length(segs) > Length(all) then
      SetLength(all, Max(2 * Length(all), n + Length(segs)));
    for k := 0 to High(segs) do
    begin
      all[n] := segs[k];
      Inc(n);
    end;
  end;
  SetLength(all, n);
  // cũ nhất trước (sắp xếp nhanh – 16 camera × 30 ngày ≈ 46 000 đoạn: sắp xếp chèn mất ~10 giây, chặn vòng chính Gateway)
  SortSegs(all);
  limit := 0;
  if KeepDays > 0 then
    limit := Now - KeepDays;
  for i := 0 to High(all) do
  begin
    // đoạn đang ghi (sửa trong 2 phút gần đây) không xoá
    inUse := (Now - all[i].T1) * MinsPerDay < 2;
    if inUse or SegLocked(all[i].Path) then
      Continue;
    if (limit > 0) and (all[i].T1 < limit) then
    begin
      if SysUtils.DeleteFile(all[i].Path) then
      begin
        Inc(Result);
        Inc(Freed, all[i].Size);
      end;
      Continue;
    end;
    if MaxUse > 0 then
    begin
      fre := DiskFreeOf(Root, total);
      if (total > 0) and (fre >= 0) and ((total - fre) * 100 div total > MaxUse) then
      begin
        if SysUtils.DeleteFile(all[i].Path) then
        begin
          Inc(Result);
          Inc(Freed, all[i].Size);
        end;
        Continue;
      end;
    end;
    // đoạn này không quá hạn và ổ không vượt mức → các đoạn sau còn mới hơn: dừng (khỏi hỏi dung lượng ổ cho từng tệp)
    if (limit = 0) or (all[i].T1 >= limit) then
      Break;
  end;
end;

function MosaicCells(N: Integer; out Cols, Rows: Integer): Integer;
begin
  if N <= 1 then
  begin
    Cols := 1;
    Rows := 1;
  end
  else if N = 2 then
  begin
    Cols := 2;
    Rows := 1;
  end
  else if N <= 4 then
  begin
    Cols := 2;
    Rows := 2;
  end
  else
  begin
    Cols := 3;
    Rows := 3;
  end;
  Result := Cols * Rows;
end;

{ phần chung: các ô [v0]…[vK] đã chuẩn hoá → xstack theo toạ độ điểm ảnh }
function StackTail(Cells, Cols, TileW, TileH: Integer): string;
var
  i: Integer;
  lay: string;
begin
  Result := '';
  lay := '';
  for i := 0 to Cells - 1 do
  begin
    Result := Result + '[v' + IntToStr(i) + ']';
    lay := lay + IfThen(i > 0, '|', '') + IntToStr((i mod Cols) * TileW) + '_' + IntToStr((i div Cols) * TileH);
  end;
  if Cells = 1 then
    Result := Result + 'null'   {noi18n}
  else
    Result := Result + 'xstack=inputs=' + IntToStr(Cells) + ':layout=' + lay + ':fill=black';   {noi18n}
end;

function TileChain(TileW, TileH: Integer): string;
begin
  Result := 'fps=15,scale=' + IntToStr(TileW) + ':' + IntToStr(TileH) + ':force_original_aspect_ratio=decrease,' +   {noi18n}
    'pad=' + IntToStr(TileW) + ':' + IntToStr(TileH) + ':(ow-iw)/2:(oh-ih)/2,setsar=1';   {noi18n}
end;

function MosaicPlayGraph(const Lists: array of string; TileW, TileH, Speed: Integer): string;
var
  cols, rows, cells, i: Integer;
begin
  cells := MosaicCells(Length(Lists), cols, rows);
  Result := '';
  for i := 0 to cells - 1 do
  begin
    if (i <= High(Lists)) and (Lists[i] <> '') then
      Result := Result + 'movie=filename=' + Lists[i] + ':format_name=concat:format_opts=safe=0,' + TileChain(TileW, TileH)   {noi18n}
    else
      Result := Result + 'color=c=black:s=' + IntToStr(TileW) + 'x' + IntToStr(TileH) + ':r=15';   {noi18n}
    Result := Result + '[v' + IntToStr(i) + '];';
  end;
  Result := Result + StackTail(cells, cols, TileW, TileH);
  if Speed > 1 then
    Result := Result + ',setpts=PTS/' + IntToStr(Speed);   {noi18n}
end;

function MosaicExportArgs(const Lists: array of string; const OutFile: string; Dur: Double; TileW, TileH: Integer): TStrArr;
var
  cols, rows, cells, i, n: Integer;
  g: string;
  srcIdx: array of Integer;

  procedure A(const S: string);
  begin
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := S;
  end;

begin
  Result := nil;
  cells := MosaicCells(Length(Lists), cols, rows);
  A('-hide_banner'); A('-y');
  n := 0;
  SetLength(srcIdx, cells);
  for i := 0 to cells - 1 do
  begin
    srcIdx[i] := -1;
    if (i <= High(Lists)) and (Lists[i] <> '') then
    begin
      A('-f'); A('concat'); A('-safe'); A('0'); A('-i'); A(Lists[i]);   {noi18n}
      srcIdx[i] := n;
      Inc(n);
    end;
  end;
  g := '';
  for i := 0 to cells - 1 do
  begin
    if srcIdx[i] >= 0 then
      g := g + '[' + IntToStr(srcIdx[i]) + ':v]' + TileChain(TileW, TileH)
    else
      g := g + 'color=c=black:s=' + IntToStr(TileW) + 'x' + IntToStr(TileH) + ':r=15';   {noi18n}
    g := g + '[v' + IntToStr(i) + '];';
  end;
  g := g + StackTail(cells, cols, TileW, TileH) + '[out]';
  A('-filter_complex'); A(g);
  A('-map'); A('[out]');
  A('-t'); A(FormatFloat('0.###', Dur, DotFmt));
  A('-an');
  A('-c:v'); A('libx264'); A('-preset'); A('veryfast'); A('-crf'); A('23'); A('-pix_fmt'); A('yuv420p');   {noi18n}
  A('-movflags'); A('+faststart');   {noi18n}
  A(OutFile);
end;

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

{ so sánh tự nhiên: "Kênh 2" trước "Kênh 10" (đoạn số so theo giá trị), không phân biệt hoa thường }
function NaturalCompare(List: TStringList; I1, I2: Integer): Integer;
var
  a, b: string;
  i, j, ni, nj: Integer;
  va, vb: Int64;
begin
  a := LowerCase(List[I1]);
  b := LowerCase(List[I2]);
  i := 1;
  j := 1;
  while (i <= Length(a)) and (j <= Length(b)) do
  begin
    if (a[i] in ['0'..'9']) and (b[j] in ['0'..'9']) then
    begin
      ni := i;
      while (i <= Length(a)) and (a[i] in ['0'..'9']) do
        Inc(i);
      nj := j;
      while (j <= Length(b)) and (b[j] in ['0'..'9']) do
        Inc(j);
      va := StrToInt64Def(Copy(a, ni, Min(18, i - ni)), 0);
      vb := StrToInt64Def(Copy(b, nj, Min(18, j - nj)), 0);
      if va <> vb then
        Exit(Ord(va > vb) * 2 - 1);
    end
    else
    begin
      if a[i] <> b[j] then
        Exit(Ord(a[i] > b[j]) * 2 - 1);
      Inc(i);
      Inc(j);
    end;
  end;
  Result := (Length(a) - i) - (Length(b) - j);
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
    if FindFirst(IncludeTrailingPathDelimiter(Root) + '*', faDirectory, sr) = 0 then
    try
      repeat
        // bỏ thư mục ẩn (.pre – bộ đệm ghi trước sự kiện, .Trash…)
        if ((sr.Attr and faDirectory) <> 0) and (sr.Name <> '') and (sr.Name[1] <> '.') then
          sl.Add(sr.Name);
      until FindNext(sr) <> 0;
    finally
      FindClose(sr);
    end;
    sl.CustomSort(@NaturalCompare);
    SetLength(Result, sl.Count);
    for i := 0 to sl.Count - 1 do
      Result[i] := sl[i];
  finally
    sl.Free;
  end;
end;

function AllSegs(const CamDir: string): TSegs;
var
  sr: TSearchRec;
  s: TSeg;
  img: Boolean;
  i, j, n: Integer;
  dir: string;
begin
  Result := nil;
  n := 0;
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
      // tăng gấp đôi khi đầy (SetLength + 1 mỗi tệp là O(n²) với thư mục vài nghìn đoạn)
      if n >= Length(Result) then
        SetLength(Result, Max(64, n * 2));
      Result[n] := s;
      Inc(n);
    until FindNext(sr) <> 0;
  finally
    FindClose(sr);
  end;
  SetLength(Result, n);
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

function WriteConcat(const Segs: TSegs; T0, T1: TDateTime; const ListFile: string; WithDuration: Boolean): Integer;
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
      if WithDuration then
        sl.Add('duration ' + FmtSecs((Min(T1, Segs[i].T1) - Max(T0, Segs[i].T0)) * SecsPerDay));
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
