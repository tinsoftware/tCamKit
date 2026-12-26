{ tCamKit – một cửa sổ (skill tkit-link mục 7c "Một cửa sổ hay cửa sổ mới"): tCamKit giữ khoá một phiên trên thư mục dữ liệu
  (running.lock – hai cửa sổ cùng mở một danh sách camera sẽ mở mọi luồng hai lần). Lần mở sau (bấm lối tắt, mở tệp từ Explorer,
  tKit Link "--mode …") KHÔNG báo "đang chạy" rồi bỏ mất tham số nữa mà chuyển tham số sang cửa sổ đang chạy:
  ghi một tệp vào DataDir/inbox/ (tên duy nhất, ghi tạm rồi đổi tên – cửa sổ chính không bao giờ đọc tệp viết dở), cửa sổ chính
  hỏi hộp thư mỗi 0,4 giây (SingleTake), đưa cửa sổ lên trước rồi mở tệp / chế độ. Cửa sổ kia không nhận trong 4 giây (treo) → xoá
  tệp, trả False (app báo như cũ). Dùng chung Windows / Linux / macOS; Windows cho phép cửa sổ kia lên trước (AllowSetForegroundWindow). }
unit tcc_single;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ gửi tham số của lần mở này (đường dẫn tương đối đã đổi thành tuyệt đối) sang cửa sổ đang chạy; True = đã nhận }
function SingleForward: Boolean;
{ cửa sổ chính: lấy một lượt tham số đang chờ (False = không có). Lượt rỗng = chỉ đưa cửa sổ lên trước }
function SingleTake(out Args: TStringArray): Boolean;
{ thư mục hộp thư (kiểm thử) }
function InboxDir: string;

implementation

uses
  {$IFDEF WINDOWS}Windows,{$ENDIF} tcc_sys;

{$IFDEF WINDOWS}
const
  ASFW_ANY = DWORD(-1);

function AllowSetForegroundWindow(dwProcessId: DWORD): BOOL; stdcall; external 'user32.dll';
{$ENDIF}

function InboxDir: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'inbox' + PathDelim;   {noi18n}
end;

function SingleForward: Boolean;
var
  L: TStringList;
  i: Integer;
  a, f, tmp: string;
  t0: QWord;
begin
  Result := False;
  L := TStringList.Create;
  try
    for i := 1 to ArgCount do
    begin
      a := Arg(i);
      if (a = '--relaunch') then   {noi18n}
        Continue;
      // đường dẫn tương đối theo thư mục hiện hành của lần mở này – cửa sổ kia có thư mục hiện hành khác
      if (a <> '') and (a[1] <> '-') and (FileExists(a) or DirectoryExists(a)) then
        a := ExpandFileName(a);
      L.Add(a);
    end;
    try
      ForceDirectories(InboxDir);
      f := InboxDir + Format('%.16d-%d.args', [GetTickCount64, GetProcessID]);   {noi18n}
      tmp := InboxDir + '~' + ExtractFileName(f) + '.part';   {noi18n}  // không khớp *.args khi đang viết
      L.SaveToFile(tmp);
      if not RenameFile(tmp, f) then
        Exit;
    except
      Exit;
    end;
  finally
    L.Free;
  end;
  {$IFDEF WINDOWS}
  AllowSetForegroundWindow(ASFW_ANY);   // lần mở này đang ở trước – cho phép cửa sổ kia lên trước
  {$ENDIF}
  t0 := GetTickCount64;
  while GetTickCount64 - t0 < 4000 do
  begin
    if not FileExists(f) then
      Exit(True);
    Sleep(100);
  end;
  // cửa sổ kia không trả lời – không để lại lệnh cũ; xoá không được vì tệp vừa biến mất = cửa sổ kia vừa nhận đúng lúc hết giờ
  if not SysUtils.DeleteFile(f) then
    Result := not FileExists(f);
end;

function SingleTake(out Args: TStringArray): Boolean;
var
  sr: TSearchRec;
  best, f: string;
  L: TStringList;
  i: Integer;
begin
  Result := False;
  Args := nil;
  best := '';
  if FindFirst(InboxDir + '*.args', faAnyFile, sr) = 0 then   {noi18n}
  try
    repeat
      if (best = '') or (sr.Name < best) then
        best := sr.Name;
    until FindNext(sr) <> 0;
  finally
    SysUtils.FindClose(sr);
  end;
  if best = '' then
    Exit;
  f := InboxDir + best;
  L := TStringList.Create;
  try
    try
      L.LoadFromFile(f);
    except
      // đang bị khoá – lần hỏi sau đọc
      Exit;
    end;
    // xoá không được (Windows: phần mềm diệt virus đang giữ tệp) → lần hỏi sau thử lại; không thì cùng một lệnh mở lặp mỗi 0,4 giây
    if not SysUtils.DeleteFile(f) and FileExists(f) then
      Exit;
    SetLength(Args, L.Count);
    for i := 0 to L.Count - 1 do
      Args[i] := L[i];
    Result := True;
  finally
    L.Free;
  end;
end;

end.
