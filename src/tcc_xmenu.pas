{ tCamKit – menu chuột phải của Explorer (Windows, HKCU – không cần quyền quản trị, không DLL shell extension) theo quy tắc chung
  tKit (skill tkit-link mục 7c, bản gốc tfa_xmenu.pas): một menu con "t C a m K i t ▸" (KitMenuTitle) chỉ gồm lệnh của tCamKit:
  - thư mục / nền thư mục đang mở: Xem lại bản ghi trong thư mục (tRec) · Mở tCamKit – xem trực tiếp
  - video (.mp4 .mkv .mov .ts .avi): Xem lại bằng tCamKit (tRec)
  - danh sách camera (.tcc .m3u .m3u8 .tccbak): Mở bằng tCamKit (nhập vào tLive / khôi phục bản sao lưu)
  Lệnh mở màn hình đi qua "một cửa sổ" (tcc_single) – app đang chạy thì chuyển sang cửa sổ đó. Bật / tắt ở Cài đặt › Chung hoặc
  dòng lệnh --explorer-menu on|off; mở app tự ghi lại khi exe dời chỗ (portable) hoặc đổi ngôn ngữ (XMenuRefresh). }
unit tcc_xmenu;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

function XMenuTitle: string;
function XMenuInstalled: Boolean;
function XMenuInstall: Boolean;
function XMenuRemove: Boolean;
{ mở app: đã cài mà exe dời chỗ / đổi ngôn ngữ / bản menu cũ → ghi lại }
procedure XMenuRefresh;
{ có trên hệ điều hành này không (chỉ Windows) }
function XMenuSupported: Boolean;

implementation

uses
  {$IFDEF WINDOWS}Windows, Registry,{$ENDIF} StrUtils, tkit_link, tcc_brand, tcc_i18n;

const
  MENU_REV = 1;          // đổi cấu trúc menu → tăng để máy đã cài tự ghi lại
  XKEY = 'tCamKit';      {noi18n}
  VIDEO_EXTS: array[0..4] of string = ('.mp4', '.mkv', '.mov', '.ts', '.avi');   {noi18n}
  LIST_EXTS: array[0..3] of string = ('.tcc', '.m3u', '.m3u8', '.tccbak');       {noi18n}

type
  TXScope = (xsDir, xsBack, xsVideo, xsList);
  TXItem = record
    Key, Caption, Args: string;   // Args: %P = đường dẫn được chọn
    Scope: TXScope;
  end;

function XMenuTitle: string;
begin
  Result := KitMenuTitle(AppName);
end;

function XMenuSupported: Boolean;
begin
  {$IFDEF WINDOWS}
  Result := True;
  {$ELSE}
  Result := False;
  {$ENDIF}
end;

function Items: specialize TArray<TXItem>;

  procedure A(const K, C, Args: string; Sc: TXScope);
  var
    n: Integer;
  begin
    n := Length(Result);
    SetLength(Result, n + 1);
    Result[n].Key := K;
    Result[n].Caption := C;
    Result[n].Args := Args;
    Result[n].Scope := Sc;
  end;

begin
  Result := nil;
  A('01rec', _('Xem lại bản ghi trong thư mục (tRec)'), '--mode trec "%P"', xsDir);    {noi18n}
  A('02live', _('Mở tCamKit – xem trực tiếp'), '--mode tlive', xsDir);                  {noi18n}
  A('01rec', _('Xem lại bản ghi trong thư mục (tRec)'), '--mode trec "%P"', xsBack);   {noi18n}
  A('02live', _('Mở tCamKit – xem trực tiếp'), '--mode tlive', xsBack);                 {noi18n}
  A('01play', _('Xem lại bằng tCamKit (tRec)'), '"%P"', xsVideo);                       {noi18n}
  A('01open', _('Mở danh sách camera bằng tCamKit'), '"%P"', xsList);                   {noi18n}
end;

{$IFDEF WINDOWS}
const
  ECF_SEPARATORBEFORE = $20;

function XSHDeleteKeyW(hkey: HKEY; pszSubKey: PWideChar): LONG; stdcall; external 'shlwapi.dll' name 'SHDeleteKeyW';

{ các nơi ghi menu: (khoá gốc, phạm vi) }
procedure Bases(out Keys: specialize TArray<string>; out Scopes: specialize TArray<TXScope>);

  procedure Add(const K: string; Sc: TXScope);
  begin
    SetLength(Keys, Length(Keys) + 1);
    SetLength(Scopes, Length(Scopes) + 1);
    Keys[High(Keys)] := K;
    Scopes[High(Scopes)] := Sc;
  end;

var
  e: string;
begin
  Keys := nil;
  Scopes := nil;
  Add('Software\Classes\Directory\shell\', xsDir);              {noi18n}
  Add('Software\Classes\Directory\Background\shell\', xsBack);  {noi18n}
  for e in VIDEO_EXTS do
    Add('Software\Classes\SystemFileAssociations\' + e + '\shell\', xsVideo);   {noi18n}
  for e in LIST_EXTS do
    Add('Software\Classes\SystemFileAssociations\' + e + '\shell\', xsList);    {noi18n}
end;

function ExePath: string;
var
  g: string;
begin
  Result := ParamStr(0);
  // gọi từ bản dòng lệnh (tCamKit-cli.exe --explorer-menu on) → menu trỏ tới bản giao diện cạnh đó
  if Pos('-cli', LowerCase(ExtractFileName(Result))) > 0 then
  begin
    g := ExtractFilePath(Result) + 'tCamKit.exe';   {noi18n}
    if FileExists(g) then
      Result := g;
  end;
end;

function XMenuInstalled: Boolean;
var
  r: TRegistry;
begin
  r := TRegistry.Create(KEY_READ);
  try
    r.RootKey := HKEY_CURRENT_USER;
    Result := r.KeyExists('Software\Classes\Directory\shell\' + XKEY);   {noi18n}
  finally
    r.Free;
  end;
end;

function XMenuRemove: Boolean;
var
  k: specialize TArray<string>;
  sc: specialize TArray<TXScope>;
  i: Integer;
begin
  Bases(k, sc);
  for i := 0 to High(k) do
    XSHDeleteKeyW(HKEY_CURRENT_USER, PWideChar(UnicodeString(k[i] + XKEY)));
  Result := not XMenuInstalled;
end;

function XMenuInstall: Boolean;
var
  r: TRegistry;
  k: specialize TArray<string>;
  sc: specialize TArray<TXScope>;
  it: specialize TArray<TXItem>;
  b, i: Integer;
  arg: string;
begin
  Result := True;
  XMenuRemove;
  Bases(k, sc);
  it := Items;
  r := TRegistry.Create(KEY_ALL_ACCESS);
  try
    r.RootKey := HKEY_CURRENT_USER;
    for b := 0 to High(k) do
      try
        if not r.OpenKey(k[b] + XKEY, True) then
        begin
          Result := False;
          Continue;
        end;
        r.WriteString('MUIVerb', XMenuTitle);            {noi18n}
        r.WriteString('Icon', '"' + ExePath + '",0');    {noi18n}
        r.WriteString('SubCommands', '');                {noi18n}
        r.WriteInteger('tccMenuRev', MENU_REV);          {noi18n}
        r.CloseKey;
        for i := 0 to High(it) do
        begin
          if it[i].Scope <> sc[b] then
            Continue;
          if not r.OpenKey(k[b] + XKEY + '\shell\' + it[i].Key, True) then   {noi18n}
            Continue;
          r.WriteString('MUIVerb', it[i].Caption);   {noi18n}
          r.CloseKey;
          // nền thư mục đang mở: %V · thư mục / tệp: %1
          arg := StringReplace(it[i].Args, '%P', IfThen(sc[b] = xsBack, '%V', '%1'), [rfReplaceAll]);   {noi18n}
          if r.OpenKey(k[b] + XKEY + '\shell\' + it[i].Key + '\command', True) then   {noi18n}
          begin
            r.WriteString('', '"' + ExePath + '" ' + arg);
            r.CloseKey;
          end;
        end;
      except
        Result := False;
      end;
  finally
    r.Free;
  end;
end;

procedure XMenuRefresh;
var
  r: TRegistry;
  cur, cmd: string;
  rev: Integer;
begin
  if not XMenuInstalled then
    Exit;
  cur := '';
  cmd := '';
  rev := 0;
  r := TRegistry.Create(KEY_READ);
  try
    r.RootKey := HKEY_CURRENT_USER;
    if r.OpenKeyReadOnly('Software\Classes\Directory\shell\' + XKEY) then   {noi18n}
    begin
      cur := r.ReadString('MUIVerb');   {noi18n}
      if r.ValueExists('tccMenuRev') then   {noi18n}
        rev := r.ReadInteger('tccMenuRev');   {noi18n}
      r.CloseKey;
    end;
    if r.OpenKeyReadOnly('Software\Classes\Directory\shell\' + XKEY + '\shell\02live\command') then   {noi18n}
    begin
      cmd := r.ReadString('');
      r.CloseKey;
    end;
  finally
    r.Free;
  end;
  if (rev <> MENU_REV) or (cur <> XMenuTitle) or (cmd <> '"' + ExePath + '" --mode tlive') then   {noi18n}
    XMenuInstall;
end;
{$ELSE}
function XMenuInstalled: Boolean;
begin
  Result := False;
end;

function XMenuInstall: Boolean;
begin
  Result := False;
end;

function XMenuRemove: Boolean;
begin
  Result := True;
end;

procedure XMenuRefresh;
begin
end;
{$ENDIF}

end.
