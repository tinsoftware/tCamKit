{ tCamKit – khoá app bằng mật khẩu (0.9) + nhật ký thao tác. Không phụ thuộc LCL (bản dòng lệnh, MCP cũng kiểm tra).
  Cấu hình khoá nằm TRONG danh sách camera đã mã hóa (tcc_cams.CamsLockJson):
    { "hash": "pbkdf2-sha256$<vòng>$<muối hex>$<băm hex>", "level": "full" | "live", "idleMin": 0, "tray": false, "kioskLock": false }
  – không có tệp riêng để xoá cho mất khoá; quên mật khẩu = đặt lại danh sách camera (bản ghi giữ nguyên).
  Mức: full = khoá cả app khi mở (Free) · live = vẫn xem trực tiếp, việc khác cần mật khẩu (Pro). Tự khoá sau N phút không thao tác,
  khoá khi mở lại từ khay, chặn thoát kiosk, kênh riêng tư: Pro (hết Pro thì quay về khoá cả app khi mở – không tự gỡ bảo vệ).
  Phải LoadCams trước khi hỏi LockEnabled. Nhật ký thao tác DataDir/activity.csv: giờ;thao tác;chi tiết – KHÔNG ghi mật khẩu. }
unit tcc_lock;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TLockLevel = (llFull, llLive);

function LockEnabled: Boolean;
{ mức đang áp dụng (live cần Pro – không còn Pro thì coi như full) }
function LockLevel: TLockLevel;
function LockLevelSet: TLockLevel;   // mức đã chọn (hiện trong Cài đặt)
function LockIdleMin: Integer;       // 0 = tắt (chỉ có hiệu lực với Pro)
function LockOnTray: Boolean;        // khoá khi mở lại từ khay (Pro)
function LockKiosk: Boolean;         // thoát kiosk cần mật khẩu (Pro)
function LockVerify(const Pass: string): Boolean;
{ đặt / đổi khoá – Pass = '' gỡ khoá. Ghi vào danh sách camera (SaveCams) – A là danh sách hiện tại }
procedure LockApply(const Pass: string; Level: TLockLevel; IdleMin: Integer; OnTray, Kiosk: Boolean);
procedure LockOptions(Level: TLockLevel; IdleMin: Integer; OnTray, Kiosk: Boolean);

{ trạng thái trong phiên: đã mở khoá chưa (không khoá thì luôn True) }
function LockUnlocked: Boolean;
procedure LockSetUnlocked(V: Boolean);
{ kênh riêng tư đang bị ẩn (có khoá, kênh đánh dấu, phiên chưa mở khoá) }
function PrivateHidden(Priv: Boolean): Boolean;

{ dòng lệnh / MCP: khoá bật thì cần TCC_LOCK_PASS đúng – trả False + Err nếu thiếu / sai }
function LockCliOk(out Err: string): Boolean;

{ nhật ký thao tác (không mật khẩu): mở khoá / sai mật khẩu, khoá, xoá / xuất đoạn ghi, sửa / xoá camera, đổi cài đặt khoá… }
procedure LogActivity(const Action, Detail: string);
function ActivityFile: string;

implementation

uses
  Math, StrUtils, fpjson, jsonparser, tcc_sys, tcc_crypto, tcc_cams, tcc_license, tcc_i18n;

var
  GUnlocked: Boolean = False;

function Cfg: TJSONObject;
var
  d: TJSONData;
begin
  Result := nil;
  if CamsLockJson = '' then
    Exit;
  try
    d := GetJSON(CamsLockJson);
  except
    Exit;
  end;
  if d is TJSONObject then
    Result := TJSONObject(d)
  else
    d.Free;
end;

function CfgStr(const K, Def: string): string;
var
  o: TJSONObject;
begin
  Result := Def;
  o := Cfg;
  if o <> nil then
    try
      Result := o.Get(K, Def);
    finally
      o.Free;
    end;
end;

function CfgInt(const K: string; Def: Integer): Integer;
var
  o: TJSONObject;
begin
  Result := Def;
  o := Cfg;
  if o <> nil then
    try
      Result := o.Get(K, Def);
    finally
      o.Free;
    end;
end;

function CfgBool(const K: string): Boolean;
var
  o: TJSONObject;
begin
  Result := False;
  o := Cfg;
  if o <> nil then
    try
      Result := o.Get(K, False);
    finally
      o.Free;
    end;
end;

function LockEnabled: Boolean;
begin
  Result := StartsStr('pbkdf2-sha256$', CfgStr('hash', ''));   {noi18n}
end;

function LockLevelSet: TLockLevel;
begin
  if CfgStr('level', 'full') = 'live' then   {noi18n}
    Result := llLive
  else
    Result := llFull;
end;

function LockLevel: TLockLevel;
begin
  Result := LockLevelSet;
  if (Result = llLive) and not ProActive then
    Result := llFull;
end;

function LockIdleMin: Integer;
begin
  Result := Max(0, CfgInt('idleMin', 0));
end;

function LockOnTray: Boolean;
begin
  Result := CfgBool('tray');
end;

function LockKiosk: Boolean;
begin
  Result := CfgBool('kioskLock');
end;

function HashPass(const Pass: string): string;
var
  salt: string;
begin
  salt := RandomBytes(16);
  Result := 'pbkdf2-sha256$200000$' + BinToHexStr(salt) + '$' + BinToHexStr(Pbkdf2Sha256(Pass, salt, 200000, 32));   {noi18n}
end;

function LockVerify(const Pass: string): Boolean;
var
  h, salt, want: string;
  it: Integer;
begin
  Result := False;
  h := CfgStr('hash', '');
  if (WordCount(h, ['$']) <> 4) or (ExtractWord(1, h, ['$']) <> 'pbkdf2-sha256') then   {noi18n}
    Exit;
  it := StrToIntDef(ExtractWord(2, h, ['$']), 0);
  if (it < 1000) or (it > 5000000) then
    Exit;
  salt := HexToBin(ExtractWord(3, h, ['$']));
  want := HexToBin(ExtractWord(4, h, ['$']));
  Result := (Length(want) = 32) and SameBytes(Pbkdf2Sha256(Pass, salt, it, 32), want);
end;

procedure WriteCfg(const Hash: string; Level: TLockLevel; IdleMin: Integer; OnTray, Kiosk: Boolean);
var
  o: TJSONObject;
  a: TCameras;
begin
  a := LoadCams;   // danh sách mới nhất trên đĩa (tLive lưu sau mỗi thay đổi)
  if CamsLocked then
    Exit;          // không giải mã được danh sách → không ghi đè
  if Hash = '' then
    SetCamsLockJson('')
  else
  begin
    o := TJSONObject.Create;
    try
      o.Add('hash', Hash);
      if Level = llLive then
        o.Add('level', 'live')   {noi18n}
      else
        o.Add('level', 'full');   {noi18n}
      o.Add('idleMin', IdleMin);
      o.Add('tray', OnTray);
      o.Add('kioskLock', Kiosk);
      SetCamsLockJson(o.AsJSON);
    finally
      o.Free;
    end;
  end;
  SaveCams(a);
end;

procedure LockApply(const Pass: string; Level: TLockLevel; IdleMin: Integer; OnTray, Kiosk: Boolean);
begin
  if Pass = '' then
  begin
    WriteCfg('', Level, IdleMin, OnTray, Kiosk);
    LogActivity('lock-off', '');   {noi18n}
  end
  else
  begin
    WriteCfg(HashPass(Pass), Level, IdleMin, OnTray, Kiosk);
    LogActivity('lock-set', '');   {noi18n}
  end;
  GUnlocked := True;   // người vừa đặt đang ở phiên này
end;

procedure LockOptions(Level: TLockLevel; IdleMin: Integer; OnTray, Kiosk: Boolean);
begin
  if LockEnabled then
    WriteCfg(CfgStr('hash', ''), Level, IdleMin, OnTray, Kiosk);
end;

function LockUnlocked: Boolean;
begin
  Result := GUnlocked or not LockEnabled;
end;

procedure LockSetUnlocked(V: Boolean);
begin
  if V <> GUnlocked then
    LogActivity(IfThen(V, 'unlock', 'lock'), '');   {noi18n}
  GUnlocked := V;
end;

function PrivateHidden(Priv: Boolean): Boolean;
begin
  Result := Priv and LockEnabled and not GUnlocked;
end;

function LockCliOk(out Err: string): Boolean;
begin
  Err := '';
  Result := not LockEnabled or LockVerify(GetEnvironmentVariable('TCC_LOCK_PASS'));
  if not Result then
  begin
    if GetEnvironmentVariable('TCC_LOCK_PASS') = '' then
      Err := _('tCamKit đang khoá bằng mật khẩu – đặt biến môi trường TCC_LOCK_PASS để dùng dòng lệnh / trợ lý AI.')
    else
    begin
      Err := _('Sai mật khẩu khoá app (TCC_LOCK_PASS).');
      LogActivity('cli-wrong-pass', '');   {noi18n}
    end;
  end;
end;

function ActivityFile: string;
begin
  Result := IncludeTrailingPathDelimiter(DataDir) + 'activity.csv';
end;

procedure LogActivity(const Action, Detail: string);
var
  f: TextFile;
  fn, d: string;
begin
  fn := ActivityFile;
  // tối đa ~1 MB: quá thì giữ một bản cũ .1
  if FileSizeOf(fn) > 1024 * 1024 then
  begin
    SysUtils.DeleteFile(fn + '.1');
    RenameFile(fn, fn + '.1');
  end;
  d := StringReplace(StringReplace(ScrubSecrets(Detail), ';', ',', [rfReplaceAll]), LineEnding, ' ', [rfReplaceAll]);
  AssignFile(f, fn);
  try
    if FileExists(fn) then
      Append(f)
    else
    begin
      Rewrite(f);
      WriteLn(f, 'time;action;detail');   {noi18n}
    end;
    WriteLn(f, FormatDateTime('yyyy-mm-dd hh:nn:ss', Now) + ';' + Action + ';' + d);
    CloseFile(f);
  except
  end;
end;

end.
