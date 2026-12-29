{ tCamKit – tìm camera trong mạng nội bộ (không LCL – dùng chung giao diện tScan, dòng lệnh --scan / --onvif):
  - WS-Discovery (ONVIF): gửi Probe tới 239.255.255.250:3702, nhận ProbeMatch → địa chỉ dịch vụ (XAddrs), tên / hãng / model (Scopes).
  - Quét cổng TCP trên dải /24 của máy này: 554 (RTSP), 80, 8000 (Hikvision), 37777 (Dahua), 34567 (XMeye), 9000 (Reolink)…
  - ONVIF GetDeviceInformation / GetProfiles / GetStreamUri (WS-Security UsernameToken, mật khẩu dạng digest SHA-1) qua curl.
  Chỉ đọc – không đổi cấu hình camera. Luồng nền không gọi ngược giao diện: giao diện đọc kết quả khi xong. }
unit tcc_onvif;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, tcc_cams;

type
  TFoundDevice = record
    Ip: string;
    Ports: array of Integer;   // cổng đang mở
    Onvif: string;             // XAddr dịch vụ thiết bị ONVIF ('' = không trả lời ONVIF)
    Maker, Model, Name: string;
    Brand: string;             // khoá BRANDS đoán được ('' = chưa rõ)
    Mac, Serial: string;       // từ SADP / DHIP
    Via: string;               // nguồn tìm thấy: ONVIF, SADP, DHIP, Cổng (gộp bằng " + ")
    NotActivated: Boolean;     // SADP: thiết bị Hikvision chưa kích hoạt (chưa đặt mật khẩu)
  end;
  TFoundDevices = array of TFoundDevice;

  TOnvifStream = record
    Token, Name: string;
    Width, Height: Integer;
    Uri: string;
  end;
  TOnvifStreams = array of TOnvifStream;

const
  CAM_PORTS: array[0..7] of Integer = (554, 80, 443, 8000, 37777, 34567, 9000, 8080);

{ IPv4 của máy này dùng để ra mạng ('' nếu không có) }
function LocalIPv4: string;
{ mọi IPv4 của các card mạng (bỏ 127.x, 169.254.x) }
function LocalIPv4List: TStrArr;
{ Hikvision SADP (multicast 239.255.255.250:37020) – cả thiết bị chưa bật ONVIF / chưa kích hoạt, kèm MAC, model, sê-ri }
function SadpDiscover(TimeoutMs: Integer): TFoundDevices;
{ Dahua DHIP (UDP 37810, broadcast + multicast 239.255.255.251) – Dahua / KBVision / Imou… }
function DhipDiscover(TimeoutMs: Integer): TFoundDevices;
{ WS-Discovery: chờ TimeoutMs, trả về thiết bị ONVIF trả lời }
function WsDiscover(TimeoutMs: Integer): TFoundDevices;
{ quét cổng camera trên dải "a.b.c.1–254" (Prefix = "a.b.c"); Cancel đặt True để dừng; Progress 0..100 }
function PortScan(const Prefix: string; TimeoutMs: Integer; var Cancel: Boolean; var Progress: Integer): TFoundDevices;
{ gộp: WS-Discovery + quét cổng dải của máy này (Prefix '' = tự lấy) }
function DiscoverAll(const Prefix: string; var Cancel: Boolean; var Progress: Integer): TFoundDevices;
{ dải /24 người dùng gõ ("192.168.1", "192.168.1.0", "192.168.1.0/24", "192.168.1.x") → "192.168.1"; sai dạng → '' }
function NormalizePrefix(const P: string): string;
function IsPrivateIPv4(const Ip: string): Boolean;
{ Windows: có card mạng đang được đặt là "Công cộng" (Public) – tường lửa chặn trả lời của camera hơn; nơi khác: False }
function WinPublicNetwork: Boolean;
{ cổng P có trong danh sách cổng mở không }
function HasPort(const D: TFoundDevice; P: Integer): Boolean;
function PortsText(const D: TFoundDevice): string;
{ ONVIF: hãng / model; False + Err nếu lỗi (sai mật khẩu → Err nói rõ) }
function OnvifDeviceInfo(const XAddr, User, Pass: string; out Maker, Model, Err: string): Boolean;
{ ONVIF: các luồng (profile) kèm đường dẫn RTSP – luồng đầu thường là luồng chính }
function OnvifStreams(const XAddr, User, Pass: string; out Streams: TOnvifStreams; out Err: string): Boolean;
{ dò kênh bằng API của đầu ghi (nhanh, lấy cả tên kênh):
  Hikvision / Ezviz: ISAPI /ISAPI/ContentMgmt/InputProxy/channels (đầu ghi) → /ISAPI/System/Video/inputs/channels (camera);
  Dahua / Imou / KBVision: CGI configManager.cgi?action=getConfig&name=ChannelTitle; còn lại: ONVIF GetProfiles (đếm nguồn hình).
  Tài khoản gửi qua tệp cấu hình curl tạm (quyền 600, xoá ngay) – không nằm trong tham số dòng lệnh. Names[i] = tên kênh i+1. }
function ApiChannels(const C: TCamera; out Names: TStrArr; out Source, Err: string): Boolean;
{ HTTP GET có xác thực Digest / Basic (curl --anyauth) }
function HttpAuthGet(const Url, User, Pass: string; out Body: string; out Code: Integer): Boolean;
{ XML theo tên cục bộ (bỏ tiền tố) – dùng chung cho sự kiện ONVIF / ISAPI }
function TagValues(const Xml, Name: string): TStringList;
function TagValue(const Xml, Name: string): string;
function XmlEscape(const S: string): string;
{ SOAP ONVIF có WS-Security; Extra = header thêm (VD WS-Addressing), TimeoutS giây }
function SoapEx(const Url, User, Pass, Extra, Body: string; out Resp, Err: string; TimeoutS: Integer): Boolean;
{ giờ lệch của thiết bị (giờ UTC thiết bị − giờ UTC máy tính, giây) đã ghi nhớ cho máy của Url – False = chưa biết.
  SoapEx tự hỏi GetSystemDateAndTime (không cần đăng nhập) khi bị từ chối xác thực rồi thử lại một lần theo giờ thiết bị. }
function OnvifClockSkew(const Url: string; out Sec: Integer): Boolean;
{ giờ UTC của thiết bị qua GetSystemDateAndTime không xác thực (Url bất kỳ của máy đó – hỏi dịch vụ thiết bị) }
function OnvifDeviceUtc(const Url: string; TimeoutS: Integer; out Utc: TDateTime): Boolean;

type
  TPtzTarget = record
    Ok: Boolean;
    PtzUrl, Profile, User, Pass: string;
  end;
  TPtzPreset = record
    Token, Name: string;
  end;
  TPtzPresets = array of TPtzPreset;

{ PTZ qua ONVIF: tìm dịch vụ PTZ và profile của kênh Ch (đầu ghi: profile đầu tiên của nguồn hình thứ Ch) }
function PtzResolve(const C: TCamera; Ch: Integer; out T: TPtzTarget; out Err: string): Boolean;
{ xoay / nghiêng / zoom liên tục (vận tốc -1..1) tới khi PtzStop }
function PtzMove(const T: TPtzTarget; Pan, Tilt, Zoom: Double; out Err: string): Boolean;
function PtzStop(const T: TPtzTarget; out Err: string): Boolean;
function PtzPresets(const T: TPtzTarget; out P: TPtzPresets; out Err: string): Boolean;
function PtzGoto(const T: TPtzTarget; const Token: string; out Err: string): Boolean;
function PtzSetPreset(const T: TPtzTarget; const AName: string; out Err: string): Boolean;

{ XAddr mặc định khi chỉ biết IP }
function OnvifDefaultXAddr(const Ip: string): string;

implementation

uses
  {$IFDEF WINDOWS}WinSock2,{$ENDIF}
  {$IFDEF UNIX}BaseUnix,{$ENDIF}
  Math, Sockets, ssockets, StrUtils, DateUtils, base64, sha1, SyncObjs, tcc_sys, tcc_i18n;

{ ───────── tiện ích XML (không cần DOM – tiền tố namespace mỗi hãng một kiểu) ───────── }

{ giá trị các phần tử có tên cục bộ Name: <a:Name …>giá trị</a:Name> }
function TagValues(const Xml, Name: string): TStringList;
var
  p, q, gt, e: Integer;
  tagEnd, full: string;
begin
  Result := TStringList.Create;
  p := 1;
  while True do
  begin
    // tìm "<Name" hoặc ":Name" ngay sau "<prefix"
    q := PosEx(Name, Xml, p);
    if q = 0 then
      Break;
    p := q + Length(Name);
    if (q < 2) or not ((Xml[q - 1] = '<') or (Xml[q - 1] = ':')) then
      Continue;
    if (p <= Length(Xml)) and not (Xml[p] in ['>', ' ', '/', #9, #10, #13]) then
      Continue;
    // phải là thẻ mở (không phải </…)
    e := q - 1;
    while (e > 0) and (Xml[e] <> '<') and (Xml[e] <> '>') do
      Dec(e);
    if (e = 0) or (Xml[e] <> '<') or ((e < Length(Xml)) and (Xml[e + 1] = '/')) then
      Continue;
    gt := PosEx('>', Xml, p);
    if gt = 0 then
      Break;
    if Xml[gt - 1] = '/' then
    begin
      Result.Add(Copy(Xml, e, gt - e + 1));   // thẻ rỗng – trả về cả thẻ để đọc thuộc tính
      Continue;
    end;
    full := Copy(Xml, e + 1, q + Length(Name) - e - 1);   // "prefix:Name"
    tagEnd := '</' + full + '>';
    q := PosEx(tagEnd, Xml, gt);
    if q = 0 then
      Continue;
    Result.Add(Copy(Xml, gt + 1, q - gt - 1));
    p := q + Length(tagEnd);
  end;
end;

function TagValue(const Xml, Name: string): string;
var
  sl: TStringList;
begin
  sl := TagValues(Xml, Name);
  try
    if sl.Count > 0 then
      Result := Trim(sl[0])
    else
      Result := '';
  finally
    sl.Free;
  end;
end;

{ thuộc tính Attr của thẻ mở đầu tiên tên Name }
function TagAttrs(const Xml, Name, Attr: string): TStringList;
var
  p, q, e, gt, a: Integer;
  head: string;
begin
  Result := TStringList.Create;
  p := 1;
  while True do
  begin
    q := PosEx(Name, Xml, p);
    if q = 0 then
      Break;
    p := q + Length(Name);
    if (q < 2) or not ((Xml[q - 1] = '<') or (Xml[q - 1] = ':')) then
      Continue;
    if (p <= Length(Xml)) and not (Xml[p] in ['>', ' ', '/', #9, #10, #13]) then
      Continue;
    e := q - 1;
    while (e > 0) and (Xml[e] <> '<') and (Xml[e] <> '>') do
      Dec(e);
    if (e = 0) or (Xml[e] <> '<') or (Xml[e + 1] = '/') then
      Continue;
    gt := PosEx('>', Xml, p);
    if gt = 0 then
      Break;
    head := Copy(Xml, p, gt - p);
    a := Pos(Attr + '="', head);
    if a > 0 then
      Result.Add(Copy(head, a + Length(Attr) + 2, PosEx('"', head, a + Length(Attr) + 2) - a - Length(Attr) - 2));
  end;
end;

function XmlUnescape(const S: string): string;
begin
  Result := StringReplace(S, '&amp;', '&', [rfReplaceAll]);
  Result := StringReplace(Result, '&lt;', '<', [rfReplaceAll]);
  Result := StringReplace(Result, '&gt;', '>', [rfReplaceAll]);
  Result := StringReplace(Result, '&quot;', '"', [rfReplaceAll]);
end;

function XmlEscape(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function UrlDecode(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if (S[i] = '%') and (i + 2 <= Length(S)) then
    begin
      Result := Result + Chr(StrToIntDef('$' + Copy(S, i + 1, 2), 32));
      Inc(i, 3);
    end
    else
    begin
      Result := Result + S[i];
      Inc(i);
    end;
  end;
end;

function NewUuid: string;
var
  g: TGUID;
begin
  CreateGUID(g);
  Result := LowerCase(Copy(GUIDToString(g), 2, 36));
end;

{ ───────── mạng ───────── }

function LocalIPv4: string;
var
  s: TSocket;
  a, b: TInetSockAddr;
  len: TSockLen;
begin
  Result := '';
  s := fpSocket(AF_INET, SOCK_DGRAM, 0);
  if s < 0 then
    Exit;
  try
    FillChar(a, SizeOf(a), 0);
    a.sin_family := AF_INET;
    a.sin_port := htons(53);
    a.sin_addr := StrToNetAddr('8.8.8.8');
    // UDP "connect" không gửi gói nào – chỉ để hệ điều hành chọn card mạng ra ngoài
    if fpConnect(s, @a, SizeOf(a)) <> 0 then
      Exit;
    len := SizeOf(b);
    if fpGetSockName(s, @b, @len) = 0 then
      Result := NetAddrToStr(b.sin_addr);
    if Result = '0.0.0.0' then
      Result := '';
  finally
    CloseSocket(s);
  end;
end;

procedure SetRecvTimeout(s: TSocket; Ms: Integer);
{$IFDEF WINDOWS}
var
  t: DWORD;
begin
  t := Ms;
  fpSetSockOpt(s, SOL_SOCKET, SO_RCVTIMEO, @t, SizeOf(t));
end;
{$ELSE}
var
  t: TTimeVal;
begin
  t.tv_sec := Ms div 1000;
  t.tv_usec := (Ms mod 1000) * 1000;
  fpSetSockOpt(s, SOL_SOCKET, SO_RCVTIMEO, @t, SizeOf(t));
end;
{$ENDIF}

function ScopeValue(const Scopes, Key: string): string;
var
  p, q: Integer;
begin
  // onvif://www.onvif.org/name/DS-2CD2143G2 · /hardware/… · /mfr/… (một số hãng)
  Result := '';
  p := Pos('onvif://www.onvif.org/' + Key + '/', Scopes);
  if p = 0 then
    Exit;
  p := p + Length('onvif://www.onvif.org/' + Key + '/');
  q := p;
  while (q <= Length(Scopes)) and not (Scopes[q] in [' ', #9, #10, #13]) do
    Inc(q);
  Result := UrlDecode(Copy(Scopes, p, q - p));
end;

function IpOfUrl(const Url: string): string;
var
  sch, u, p, path: string;
  port: Integer;
begin
  if not SplitUrl(Url, sch, u, p, Result, port, path) then
    Result := '';
end;

function TcpOpen(const Ip: string; Port, TimeoutMs: Integer): Boolean;
var
  so: TInetSocket;
begin
  Result := False;
  try
    so := TInetSocket.Create(Ip, Port, TimeoutMs);
    so.Free;
    Result := True;
  except
    Result := False;
  end;
end;

type
  TScanShared = class
    Lock: TRTLCriticalSection;
    Next, Done, Total: Integer;
    Prefix: string;
    Timeout: Integer;
    Res: TFoundDevices;
    CancelPtr: PBoolean;
    constructor Create;
    destructor Destroy; override;
  end;

  TScanWorker = class(TThread)
  private
    FSh: TScanShared;
  protected
    procedure Execute; override;
  public
    constructor Create(Sh: TScanShared);
  end;

constructor TScanShared.Create;
begin
  InitCriticalSection(Lock);
end;

destructor TScanShared.Destroy;
begin
  DoneCriticalSection(Lock);
  inherited Destroy;
end;

constructor TScanWorker.Create(Sh: TScanShared);
begin
  FSh := Sh;
  FreeOnTerminate := False;
  inherited Create(False);
end;

procedure TScanWorker.Execute;
var
  h, k: Integer;
  ip: string;
  open: array of Integer;
  d: TFoundDevice;
begin
  while not FSh.CancelPtr^ do
  begin
    EnterCriticalSection(FSh.Lock);
    h := FSh.Next;
    Inc(FSh.Next);
    LeaveCriticalSection(FSh.Lock);
    if h > 254 then
      Break;
    ip := FSh.Prefix + '.' + IntToStr(h);
    open := nil;
    // RTSP trước: không mở 554 và không mở 80 → bỏ qua các cổng còn lại cho nhanh
    for k := 0 to High(CAM_PORTS) do
    begin
      if FSh.CancelPtr^ then
        Break;
      if (k = 2) and (Length(open) = 0) then
        Break;
      if TcpOpen(ip, CAM_PORTS[k], FSh.Timeout) then
      begin
        SetLength(open, Length(open) + 1);
        open[High(open)] := CAM_PORTS[k];
      end;
    end;
    EnterCriticalSection(FSh.Lock);
    Inc(FSh.Done);
    // chỉ giữ máy có dấu hiệu camera: RTSP hoặc cổng riêng của hãng
    if Length(open) > 0 then
    begin
      d := Default(TFoundDevice);
      d.Ip := ip;
      d.Ports := open;
      d.Brand := GuessBrandByPorts(open);
      if (d.Brand <> '') or (open[0] = 554) or HasPort(d, 554) then
      begin
        SetLength(FSh.Res, Length(FSh.Res) + 1);
        FSh.Res[High(FSh.Res)] := d;
      end;
    end;
    LeaveCriticalSection(FSh.Lock);
  end;
end;

function HasPort(const D: TFoundDevice; P: Integer): Boolean;
var
  i: Integer;
begin
  for i := 0 to High(D.Ports) do
    if D.Ports[i] = P then
      Exit(True);
  Result := False;
end;

function PortsText(const D: TFoundDevice): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to High(D.Ports) do
    Result := Result + IfThen(Result <> '', ', ', '') + IntToStr(D.Ports[i]);
end;

function PortScan(const Prefix: string; TimeoutMs: Integer; var Cancel: Boolean; var Progress: Integer): TFoundDevices;
const
  THREADS = 48;
var
  sh: TScanShared;
  w: array of TScanWorker;
  i: Integer;
  alive: Boolean;
begin
  Result := nil;
  if Prefix = '' then
    Exit;
  sh := TScanShared.Create;
  try
    sh.Next := 1;
    sh.Prefix := Prefix;
    sh.Timeout := TimeoutMs;
    sh.CancelPtr := @Cancel;
    SetLength(w, THREADS);
    for i := 0 to High(w) do
      w[i] := TScanWorker.Create(sh);
    repeat
      Sleep(100);
      Progress := sh.Done * 100 div 254;
      alive := False;
      for i := 0 to High(w) do
        if not w[i].Finished then
          alive := True;
    until not alive;
    for i := 0 to High(w) do
    begin
      w[i].WaitFor;
      w[i].Free;
    end;
    Result := sh.Res;
  finally
    sh.Free;
  end;
end;

function IsIPv4(const S: string): Boolean;
var
  i, n: Integer;
begin
  Result := WordCount(S, ['.']) = 4;
  if Result then
    for i := 1 to 4 do
    begin
      n := StrToIntDef(ExtractWord(i, S, ['.']), -1);
      if (n < 0) or (n > 255) then
        Exit(False);
    end;
end;

function LocalIPv4List: TStrArr;
var
  o, w, ln: string;
  sl: TStringList;
  i, k: Integer;

  procedure AddIp(const Ip: string);
  var
    j: Integer;
  begin
    if not IsIPv4(Ip) or StartsStr('127.', Ip) or StartsStr('169.254.', Ip) or (Ip = '0.0.0.0') then
      Exit;
    for j := 0 to High(Result) do
      if Result[j] = Ip then
        Exit;
    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := Ip;
  end;

begin
  Result := nil;
  AddIp(LocalIPv4);   // card ra Internet đứng đầu
  sl := TStringList.Create;
  try
    {$IFDEF WINDOWS}
    RunCapture('ipconfig', [], o, 10000);
    sl.Text := o;
    for i := 0 to sl.Count - 1 do
      if Pos('IPv4', sl[i]) > 0 then
      begin
        ln := sl[i];
        for k := 1 to WordCount(ln, [' ', ':', '(', ')']) do
          AddIp(ExtractWord(k, ln, [' ', ':', '(', ')']));
      end;
    {$ELSE}
    if RunCapture('ip', ['-4', '-o', 'addr', 'show'], o, 10000) <> 0 then
      RunCapture('ifconfig', [], o, 10000);
    sl.Text := o;
    for i := 0 to sl.Count - 1 do
    begin
      ln := sl[i];
      for k := 1 to WordCount(ln, [' ', #9]) - 1 do
      begin
        w := ExtractWord(k, ln, [' ', #9]);
        if (w = 'inet') then
          AddIp(ExtractWord(1, ExtractWord(k + 1, ln, [' ', #9]), ['/']));
      end;
    end;
    {$ENDIF}
  finally
    sl.Free;
  end;
end;

type
  TUdpReply = record
    From: string;
    Data: string;
  end;
  TUdpReplies = array of TUdpReply;

  TIpMreq = packed record
    Multi, Iface: in_addr;
  end;

{ gửi Payload tới các địa chỉ Dests (cổng DestPort) qua từng card mạng, nhận trả lời trong TimeoutMs.
  BindPort > 0: nghe ở cổng đó (thiết bị trả lời vào cổng chuẩn), Group <> '': tham gia nhóm multicast trên từng card. }
function UdpAsk(const Payload: string; const Dests: array of string; DestPort, BindPort: Integer; const Group: string;
  TimeoutMs: Integer): TUdpReplies;
var
  s: TSocket;
  a, from: TInetSockAddr;
  len: TSockLen;
  ips: TStrArr;
  i, j, n, one: Integer;
  buf: array[0..32767] of Byte;
  t0: QWord;
  mr: TIpMreq;
  ifa: in_addr;
  d: string;
begin
  Result := nil;
  s := fpSocket(AF_INET, SOCK_DGRAM, 0);
  if s < 0 then
    Exit;
  try
    one := 1;
    fpSetSockOpt(s, SOL_SOCKET, SO_REUSEADDR, @one, SizeOf(one));
    fpSetSockOpt(s, SOL_SOCKET, SO_BROADCAST, @one, SizeOf(one));
    one := 4;
    fpSetSockOpt(s, IPPROTO_IP, IP_MULTICAST_TTL, @one, SizeOf(one));
    FillChar(a, SizeOf(a), 0);
    a.sin_family := AF_INET;
    a.sin_port := htons(BindPort);
    if fpBind(s, @a, SizeOf(a)) <> 0 then
    begin
      // cổng chuẩn đang bận (phần mềm của hãng đang mở) → cổng bất kỳ
      a.sin_port := 0;
      fpBind(s, @a, SizeOf(a));
    end;
    SetRecvTimeout(s, 250);
    ips := LocalIPv4List;
    if Group <> '' then
      for i := 0 to High(ips) do
      begin
        mr.Multi := StrToNetAddr(Group);
        mr.Iface := StrToNetAddr(ips[i]);
        fpSetSockOpt(s, IPPROTO_IP, IP_ADD_MEMBERSHIP, @mr, SizeOf(mr));
      end;
    for j := 0 to High(Dests) do
    begin
      FillChar(a, SizeOf(a), 0);
      a.sin_family := AF_INET;
      a.sin_port := htons(DestPort);
      a.sin_addr := StrToNetAddr(Dests[j]);
      if Length(ips) = 0 then
        fpSendTo(s, PChar(Payload), Length(Payload), 0, @a, SizeOf(a))
      else
        for i := 0 to High(ips) do
        begin
          // multicast đi ra đúng từng card mạng
          ifa := StrToNetAddr(ips[i]);
          fpSetSockOpt(s, IPPROTO_IP, IP_MULTICAST_IF, @ifa, SizeOf(ifa));
          fpSendTo(s, PChar(Payload), Length(Payload), 0, @a, SizeOf(a));
        end;
    end;
    t0 := GetTickCount64;
    while GetTickCount64 - t0 < QWord(TimeoutMs) do
    begin
      len := SizeOf(from);
      n := fpRecvFrom(s, @buf, SizeOf(buf), 0, @from, @len);
      if n <= 0 then
        Continue;
      SetString(d, PChar(@buf[0]), n);
      if d = Payload then
        Continue;   // gói của chính mình (multicast vòng lại)
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)].From := NetAddrToStr(from.sin_addr);
      Result[High(Result)].Data := d;
    end;
  finally
    CloseSocket(s);
  end;
end;

procedure AddFound(var A: TFoundDevices; const D: TFoundDevice);
var
  i, k: Integer;
begin
  for i := 0 to High(A) do
    if A[i].Ip = D.Ip then
    begin
      if (A[i].Brand = '') then A[i].Brand := D.Brand;
      if (A[i].Model = '') then A[i].Model := D.Model;
      if (A[i].Maker = '') then A[i].Maker := D.Maker;
      if (A[i].Name = '') then A[i].Name := D.Name;
      if (A[i].Mac = '') then A[i].Mac := D.Mac;
      if (A[i].Serial = '') then A[i].Serial := D.Serial;
      if (A[i].Onvif = '') then A[i].Onvif := D.Onvif;
      if D.NotActivated then A[i].NotActivated := True;
      if (D.Via <> '') and (Pos(D.Via, A[i].Via) = 0) then
        A[i].Via := A[i].Via + IfThen(A[i].Via <> '', ' + ', '') + D.Via;
      for k := 0 to High(D.Ports) do
        if not HasPort(A[i], D.Ports[k]) then
        begin
          SetLength(A[i].Ports, Length(A[i].Ports) + 1);
          A[i].Ports[High(A[i].Ports)] := D.Ports[k];
        end;
      Exit;
    end;
  SetLength(A, Length(A) + 1);
  A[High(A)] := D;
end;

function WsDiscover(TimeoutMs: Integer): TFoundDevices;
const
  PROBE = '<?xml version="1.0" encoding="UTF-8"?>' +
    '<e:Envelope xmlns:e="http://www.w3.org/2003/05/soap-envelope" xmlns:w="http://schemas.xmlsoap.org/ws/2004/08/addressing" ' +
    'xmlns:d="http://schemas.xmlsoap.org/ws/2005/04/discovery" xmlns:dn="http://www.onvif.org/ver10/network/wsdl">' +
    '<e:Header><w:MessageID>uuid:%s</w:MessageID><w:To e:mustUnderstand="true">urn:schemas-xmlsoap-org:ws:2005:04:discovery</w:To>' +
    '<w:Action e:mustUnderstand="true">http://schemas.xmlsoap.org/ws/2005/04/discovery/Probe</w:Action></e:Header>' +
    '<e:Body><d:Probe><d:Types>dn:NetworkVideoTransmitter</d:Types></d:Probe></e:Body></e:Envelope>';
var
  r: TUdpReplies;
  msg, xml, xaddrs, scopes, ip: string;
  n, i: Integer;
  d: TFoundDevice;
  found: Boolean;
begin
  Result := nil;
  // gửi qua TỪNG card mạng (UdpAsk) – trước chỉ đi card có đường mặc định, camera ONVIF ở card thứ hai (switch PoE) / sau VPN bị sót
  msg := Format(PROBE, [NewUuid]);
  r := UdpAsk(msg, ['239.255.255.250'], 3702, 0, '', TimeoutMs);
  for n := 0 to High(r) do
  begin
    xml := r[n].Data;
    if Pos('ProbeMatch', xml) = 0 then
      Continue;
    xaddrs := TagValue(xml, 'XAddrs');
    scopes := TagValue(xml, 'Scopes');
    ip := r[n].From;
    d := Default(TFoundDevice);
    d.Ip := ip;
    // XAddrs có thể nhiều địa chỉ (IPv4 / IPv6) – lấy cái trùng IP trả lời, không thì cái đầu
    // chỉ nhận XAddr trỏ đúng máy đã trả lời – máy lạ trong mạng có thể khai địa chỉ khác để hứng tài khoản khi app đăng nhập ONVIF
    d.Onvif := '';
    for i := 0 to WordCount(xaddrs, [' ']) - 1 do
      if IpOfUrl(ExtractWord(i + 1, xaddrs, [' '])) = ip then
      begin
        d.Onvif := ExtractWord(i + 1, xaddrs, [' ']);
        Break;
      end;
    if (d.Onvif = '') and (xaddrs <> '') then
      d.Onvif := 'http://' + ip + '/onvif/device_service';   {noi18n}
    d.Name := ScopeValue(scopes, 'name');
    d.Model := ScopeValue(scopes, 'hardware');
    d.Maker := ScopeValue(scopes, 'mfr');
    if d.Maker = '' then
      d.Maker := ScopeValue(scopes, 'manufacturer');
    d.Brand := GuessBrandByText(d.Maker + ' ' + d.Name + ' ' + d.Model);
    found := False;
    for i := 0 to High(Result) do
      if Result[i].Ip = ip then
        found := True;
    if not found then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := d;
    end;
  end;
end;

function SadpDiscover(TimeoutMs: Integer): TFoundDevices;
var
  r: TUdpReplies;
  i: Integer;
  d: TFoundDevice;
  x: string;
begin
  Result := nil;
  r := UdpAsk('<?xml version="1.0" encoding="utf-8"?><Probe><Uuid>' + UpperCase(NewUuid) + '</Uuid><Types>inquiry</Types></Probe>',
    ['239.255.255.250'], 37020, 37020, '239.255.255.250', TimeoutMs);
  for i := 0 to High(r) do
  begin
    x := r[i].Data;
    if Pos('<ProbeMatch', x) = 0 then
      Continue;
    d := Default(TFoundDevice);
    // địa chỉ nguồn của gói trả lời, không phải địa chỉ thiết bị tự khai (giả mạo được)
    d.Ip := r[i].From;
    if not IsIPv4(d.Ip) then
      d.Ip := TagValue(x, 'IPv4Address');
    d.Model := TagValue(x, 'DeviceDescription');
    d.Serial := TagValue(x, 'DeviceSN');
    d.Mac := TagValue(x, 'MAC');
    d.Maker := 'Hikvision';   {noi18n}
    d.Brand := 'hikvision';
    d.NotActivated := SameText(TagValue(x, 'Activated'), 'false');
    d.Via := 'SADP';   {noi18n}
    if StrToIntDef(TagValue(x, 'HttpPort'), 0) > 0 then
      d.Ports := [StrToIntDef(TagValue(x, 'HttpPort'), 80)];
    AddFound(Result, d);
  end;
end;

function JsonStr(const J, Key: string): string;
var
  p, q: Integer;
begin
  // "Key" : "giá trị" – đọc nhanh, không cần cây JSON (gói DHIP có khi thừa byte cuối)
  Result := '';
  p := Pos('"' + Key + '"', J);
  if p = 0 then
    Exit;
  p := PosEx(':', J, p + Length(Key) + 2);
  if p = 0 then
    Exit;
  Inc(p);
  while (p <= Length(J)) and (J[p] in [' ', #9]) do
    Inc(p);
  if (p <= Length(J)) and (J[p] = '"') then
  begin
    q := PosEx('"', J, p + 1);
    if q > 0 then
      Result := Copy(J, p + 1, q - p - 1);
  end
  else
  begin
    q := p;
    while (q <= Length(J)) and not (J[q] in [',', '}', ' ']) do
      Inc(q);
    Result := Copy(J, p, q - p);
  end;
end;

function DhipDiscover(TimeoutMs: Integer): TFoundDevices;
var
  r: TUdpReplies;
  i, p: Integer;
  d: TFoundDevice;
  js, pk: string;

  function Le32S(V: LongWord): string;
  begin
    Result := Chr(V and $FF) + Chr((V shr 8) and $FF) + Chr((V shr 16) and $FF) + Chr((V shr 24) and $FF);
  end;

begin
  Result := nil;
  js := '{"method":"DHDiscover.search","params":{"mac":"","uni":1}}';
  // đầu gói DHIP 32 byte: 20 00 00 00 'DHIP' 0×8 | độ dài | 0 | độ dài | 0
  pk := #$20#0#0#0'DHIP'#0#0#0#0#0#0#0#0 + Le32S(Length(js)) + #0#0#0#0 + Le32S(Length(js)) + #0#0#0#0 + js;
  r := UdpAsk(pk, ['255.255.255.255', '239.255.255.251'], 37810, 37810, '239.255.255.251', TimeoutMs);
  for i := 0 to High(r) do
  begin
    p := Pos('{', r[i].Data);
    if (p = 0) or (Pos('deviceInfo', r[i].Data) = 0) then
      Continue;
    js := Copy(r[i].Data, p, MaxInt);
    d := Default(TFoundDevice);
    d.Ip := r[i].From;   // địa chỉ nguồn thật (xem SADP)
    if not IsIPv4(d.Ip) then
      d.Ip := JsonStr(Copy(js, Pos('IPv4Address', js), MaxInt), 'IPAddress');
    d.Model := JsonStr(js, 'DeviceType');
    d.Serial := JsonStr(js, 'SerialNo');
    d.Mac := JsonStr(js, 'mac');
    if d.Mac = '' then
      d.Mac := JsonStr(js, 'Mac');
    d.Maker := JsonStr(js, 'Vendor');
    if d.Maker = '' then
      d.Maker := 'Dahua';   {noi18n}
    d.Brand := GuessBrandByText(d.Maker + ' ' + d.Model);
    if d.Brand = '' then
      d.Brand := 'dahua';
    d.Via := 'DHIP';   {noi18n}
    AddFound(Result, d);
  end;
end;

function WinPublicNetwork: Boolean;
{$IFDEF WINDOWS}
var
  o: string;
{$ENDIF}
begin
  Result := False;
  {$IFDEF WINDOWS}
  if RunCapture('powershell.exe', ['-NoProfile', '-NonInteractive', '-Command',
    '(Get-NetConnectionProfile).NetworkCategory'], o, 8000) = 0 then   {noi18n}
    Result := Pos('Public', o) > 0;
  {$ENDIF}
end;

function IsPrivateIPv4(const Ip: string): Boolean;
var
  a, b: Integer;
begin
  a := StrToIntDef(ExtractWord(1, Ip, ['.']), -1);
  b := StrToIntDef(ExtractWord(2, Ip, ['.']), -1);
  Result := (a = 10) or ((a = 172) and (b >= 16) and (b <= 31)) or ((a = 192) and (b = 168));
end;

function NormalizePrefix(const P: string): string;
var
  s: string;
  i, n, v: Integer;
begin
  Result := '';
  s := Trim(P);
  if Pos('/', s) > 0 then
    s := Copy(s, 1, Pos('/', s) - 1);
  if WordCount(s, ['.']) = 4 then
    s := Copy(s, 1, RPos('.', s) - 1);   // bỏ số cuối (.0 / .x / .1)
  if WordCount(s, ['.']) <> 3 then
    Exit;
  n := 0;
  for i := 1 to 3 do
  begin
    v := StrToIntDef(ExtractWord(i, s, ['.']), -1);
    if (v < 0) or (v > 255) then
      Exit;
    Inc(n);
  end;
  if n = 3 then
    Result := IntToStr(StrToInt(ExtractWord(1, s, ['.']))) + '.' + IntToStr(StrToInt(ExtractWord(2, s, ['.']))) + '.' +
      IntToStr(StrToInt(ExtractWord(3, s, ['.'])));
end;

function DiscoverAll(const Prefix: string; var Cancel: Boolean; var Progress: Integer): TFoundDevices;
var
  ips: TStrArr;
  pres: TStringList;
  part: TFoundDevices;
  i, k, prog: Integer;
begin
  Progress := 0;
  Result := nil;
  part := WsDiscover(2500);
  for i := 0 to High(part) do
  begin
    if part[i].Via = '' then
      part[i].Via := 'ONVIF';   {noi18n}
    AddFound(Result, part[i]);
  end;
  Progress := 4;
  if Cancel then
    Exit;
  part := SadpDiscover(2000);
  for i := 0 to High(part) do
    AddFound(Result, part[i]);
  Progress := 7;
  if Cancel then
    Exit;
  part := DhipDiscover(2000);
  for i := 0 to High(part) do
    AddFound(Result, part[i]);
  Progress := 10;
  if Cancel then
    Exit;
  // quét cổng: dải đã chọn, hoặc dải /24 của từng card mạng (tối đa 4 dải)
  pres := TStringList.Create;
  try
    pres.Duplicates := dupIgnore;
    pres.Sorted := False;
    if Prefix <> '' then
    begin
      // chỉ nhận dải dạng số (trước: "127.0.0.0/24" thành tên máy → tra DNS từng địa chỉ, 40 giây rồi 0 thiết bị)
      if NormalizePrefix(Prefix) <> '' then
        pres.Add(NormalizePrefix(Prefix));
    end
    else
    begin
      ips := LocalIPv4List;
      // tự quét chỉ dải mạng riêng (10.x, 172.16–31.x, 192.168.x) – không quét dải công cộng / CGNAT / Tailscale 100.x của card
      // mạng (VPS, card WAN): người dùng muốn quét dải khác thì nhập dải đó
      for i := 0 to High(ips) do
        if IsPrivateIPv4(ips[i]) and (pres.IndexOf(Copy(ips[i], 1, RPos('.', ips[i]) - 1)) < 0) then
          pres.Add(Copy(ips[i], 1, RPos('.', ips[i]) - 1));
      while pres.Count > 4 do
        pres.Delete(pres.Count - 1);
    end;
    for k := 0 to pres.Count - 1 do
    begin
      if Cancel then
        Break;
      prog := 0;
      if pres.Count = 1 then
        part := PortScan(pres[k], 350, Cancel, Progress)   // một dải (thường gặp): thanh tiến độ chạy theo quét cổng
      else
        part := PortScan(pres[k], 350, Cancel, prog);
      for i := 0 to High(part) do
      begin
        part[i].Via := 'Port';   {noi18n} // tScan dịch khi hiển thị
        AddFound(Result, part[i]);
      end;
      Progress := 10 + (k + 1) * 90 div Max(1, pres.Count);
    end;
  finally
    pres.Free;
  end;
  Progress := 100;
end;

{ ───────── ONVIF SOAP ───────── }

function OnvifDefaultXAddr(const Ip: string): string;
begin
  Result := 'http://' + Ip + '/onvif/device_service';
end;

function Sha1Raw(const S: string): string;
var
  d: TSHA1Digest;
begin
  d := SHA1String(S);
  SetLength(Result, SizeOf(d));
  Move(d[0], Result[1], SizeOf(d));
end;

{ OffSec: giờ lệch đã biết của thiết bị – Created = giờ UTC máy tính + OffSec (camera từ chối khi Created lệch giờ của nó) }
function SecurityHeader(const User, Pass: string; OffSec: Integer): string;
var
  nonce, created, digest: string;
  g: TGUID;
begin
  Result := '';
  if User = '' then
    Exit;
  CreateGUID(g);
  SetLength(nonce, 16);
  Move(g, nonce[1], 16);
  created := FormatDateTime('yyyy"-"mm"-"dd"T"hh":"nn":"ss"Z"', IncSecond(LocalTimeToUniversal(Now), OffSec)); {noi18n}
  digest := EncodeStringBase64(Sha1Raw(nonce + created + Pass));
  Result := '<s:Header><Security s:mustUnderstand="1" xmlns="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd">' +
    '<UsernameToken><Username>' + XmlEscape(User) + '</Username>' +
    '<Password Type="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-username-token-profile-1.0#PasswordDigest">' + digest + '</Password>' +
    '<Nonce EncodingType="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-soap-message-security-1.0#Base64Binary">' +
    EncodeStringBase64(nonce) + '</Nonce>' +
    '<Created xmlns="http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd">' + created + '</Created>' +
    '</UsernameToken></Security></s:Header>';
end;

{ ───────── giờ lệch theo máy (cả phiên chạy, an toàn đa luồng) ───────── }

var
  GSkewLock: TCriticalSection = nil;
  GSkew: TStringList = nil;   // "scheme://máy:cổng" = giây lệch

{ "http://192.168.1.64:80/onvif/ptz" → "http://192.168.1.64:80" (khoá ghi nhớ) – '' nếu không có "://" }
function UrlAuthority(const Url: string): string;
var
  p, q: Integer;
begin
  Result := '';
  p := Pos('://', Url);
  if p = 0 then
    Exit;
  q := PosEx('/', Url, p + 3);
  if q = 0 then
    q := Length(Url) + 1;
  Result := LowerCase(Copy(Url, 1, q - 1));
  // bỏ user:pass@ nếu có (không dùng làm khoá)
  q := Pos('@', Result);
  if q > 0 then
    Result := Copy(Result, 1, p + 2) + Copy(Result, q + 1, MaxInt);
end;

function OnvifClockSkew(const Url: string; out Sec: Integer): Boolean;
var
  k: string;
  i: Integer;
begin
  Sec := 0;
  Result := False;
  k := UrlAuthority(Url);
  if (k = '') or (GSkewLock = nil) then
    Exit;
  GSkewLock.Enter;
  try
    i := GSkew.IndexOfName(k);
    if i >= 0 then
    begin
      Sec := StrToIntDef(GSkew.ValueFromIndex[i], 0);
      Result := True;
    end;
  finally
    GSkewLock.Leave;
  end;
end;

procedure RememberSkew(const Url: string; Sec: Integer);
var
  k: string;
begin
  k := UrlAuthority(Url);
  if (k = '') or (GSkewLock = nil) then
    Exit;
  GSkewLock.Enter;
  try
    GSkew.Values[k] := IntToStr(Sec);
  finally
    GSkewLock.Leave;
  end;
end;

const
  SOAP_HEAD = '<?xml version="1.0" encoding="UTF-8"?><s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope" ' + {noi18n}
    'xmlns:tds="http://www.onvif.org/ver10/device/wsdl" xmlns:trt="http://www.onvif.org/ver10/media/wsdl" ' + {noi18n}
    'xmlns:tt="http://www.onvif.org/ver10/schema" xmlns:tptz="http://www.onvif.org/ver20/ptz/wsdl" ' + {noi18n}
    'xmlns:tev="http://www.onvif.org/ver10/events/wsdl" xmlns:wsa="http://www.w3.org/2005/08/addressing" ' + {noi18n}
    'xmlns:wsnt="http://docs.oasis-open.org/wsn/b-2">'; {noi18n}

{ gửi một phong bì SOAP qua curl (tệp tạm quyền 600) – Output = câu trả lời thô }
function PostSoap(const Url, Env: string; TimeoutS: Integer; out Output: string): Boolean;
var
  tmp: string;
  rc: Integer;
begin
  tmp := UniqueTempFile('tcc', '.xml');
  // phong bì có WS-Security (digest + nonce của mật khẩu camera) – quyền 600 ngay khi tạo
  if not WritePrivateFile(tmp, Env) then
  begin
    Output := 'temp file';   {noi18n}
    Exit(False);
  end;
  try
    rc := RunCapture(CurlExe, ['-s', '-m', IntToStr(TimeoutS), '-H', 'Content-Type: application/soap+xml; charset=utf-8',
      '--data-binary', '@' + tmp, Url], Output, (TimeoutS + 4) * 1000);
  finally
    SysUtils.DeleteFile(tmp);
  end;
  Result := (rc = 0) and (Output <> '');
end;

function IsAuthFault(const O: string): Boolean;
begin
  // WS-Security: một số hãng trả FailedAuthentication / MessageExpired / InvalidSecurity khi Created lệch giờ
  Result := (Pos('NotAuthorized', O) > 0) or (Pos('Sender not Authorized', O) > 0) or
    (Pos('FailedAuthentication', O) > 0) or (Pos('MessageExpired', O) > 0) or (Pos('InvalidSecurity', O) > 0) or
    (Pos('401 unauthorized', LowerCase(Copy(O, 1, 200))) > 0);
end;

{ dịch vụ thiết bị của cùng máy: Url đã là device_service thì giữ, không thì scheme://máy:cổng/onvif/device_service }
function DeviceServiceOf(const Url: string): string;
begin
  if Pos('device_service', LowerCase(Url)) > 0 then
    Result := Url
  else
    Result := UrlAuthority(Url) + '/onvif/device_service'; {noi18n}
end;

function ParseUtcDateTime(const R: string; out Utc: TDateTime): Boolean;
var
  dt, d, t: string;
begin
  dt := TagValue(R, 'UTCDateTime');
  d := TagValue(dt, 'Date');
  t := TagValue(dt, 'Time');
  Result := (dt <> '') and TryEncodeDateTime(StrToIntDef(TagValue(d, 'Year'), 0), StrToIntDef(TagValue(d, 'Month'), 0),
    StrToIntDef(TagValue(d, 'Day'), 0), StrToIntDef(TagValue(t, 'Hour'), 0), StrToIntDef(TagValue(t, 'Minute'), 0),
    StrToIntDef(TagValue(t, 'Second'), 0), 0, Utc);
end;

function OnvifDeviceUtc(const Url: string; TimeoutS: Integer; out Utc: TDateTime): Boolean;
var
  o: string;
begin
  Utc := 0;
  Result := False;
  if UrlAuthority(Url) = '' then
    Exit;
  // ONVIF Core: GetSystemDateAndTime luôn trả lời không cần xác thực (để máy khách biết giờ thiết bị trước khi ký)
  if PostSoap(DeviceServiceOf(Url), SOAP_HEAD + '<s:Body><tds:GetSystemDateAndTime/></s:Body></s:Envelope>', TimeoutS, o) and
    (Pos(':Fault', o) = 0) then
    Result := ParseUtcDateTime(o, Utc);
end;

{ hỏi giờ thiết bị (chờ tối đa 3 giây), ghi nhớ giờ lệch – True khi khác giá trị đang dùng (đáng thử lại) }
function LearnSkew(const Url: string; OldSec: Integer; out NewSec: Integer): Boolean;
var
  t0, t1, utc: TDateTime;
begin
  NewSec := OldSec;
  Result := False;
  t0 := LocalTimeToUniversal(Now);
  if not OnvifDeviceUtc(Url, 3, utc) then
    Exit;
  t1 := LocalTimeToUniversal(Now);
  // so với giữa lúc gửi và lúc nhận (bù thời gian mạng)
  NewSec := Round((utc - (t0 + (t1 - t0) / 2)) * SecsPerDay);
  RememberSkew(Url, NewSec);
  Result := Abs(NewSec - OldSec) >= 2;
end;

function Soap(const Url, User, Pass, Body: string; out Resp, Err: string): Boolean;
begin
  Result := SoapEx(Url, User, Pass, '', Body, Resp, Err, 6);
end;

{ một lần gửi với giờ lệch OffSec – AuthFail = bị từ chối xác thực }
function SoapOnce(const Url, User, Pass, Extra, Body: string; OffSec, TimeoutS: Integer; out Resp, Err: string;
  out AuthFail: Boolean): Boolean;
var
  o, hdr: string;
begin
  Result := False;
  AuthFail := False;
  Resp := '';
  Err := '';
  hdr := SecurityHeader(User, Pass, OffSec);
  if Extra <> '' then
  begin
    if hdr = '' then
      hdr := '<s:Header>' + Extra + '</s:Header>'
    else
      hdr := StringReplace(hdr, '</s:Header>', Extra + '</s:Header>', []);
  end;
  if not PostSoap(Url, SOAP_HEAD + hdr + '<s:Body>' + Body + '</s:Body></s:Envelope>', TimeoutS, o) then
  begin
    Resp := o;
    Err := _('Không kết nối được dịch vụ ONVIF') + ' (' + MaskUrl(Url) + ')';   // địa chỉ có thể kèm tài khoản
    Exit;
  end;
  Resp := o;
  if IsAuthFault(o) then
  begin
    AuthFail := True;
    Err := _('Sai tài khoản hoặc mật khẩu (hoặc giờ trên camera lệch quá nhiều).');
    Exit;
  end;
  if Pos(':Fault', o) > 0 then
  begin
    Err := Trim(TagValue(o, 'Text'));
    if Err = '' then
      Err := 'SOAP Fault';
    Exit;
  end;
  Result := True;
end;

{ Extra: khối header thêm (WS-Addressing của sự kiện ONVIF) · TimeoutS: thời gian chờ trả lời (PullMessages chờ sự kiện tới 10 giây).
  Bị từ chối xác thực → hỏi giờ thiết bị (GetSystemDateAndTime không xác thực, chờ 3 giây); giờ lệch khác giá trị đang dùng thì thử lại
  MỘT lần với Created theo giờ thiết bị; vẫn bị từ chối → trả lỗi xác thực ban đầu. Giờ lệch ghi nhớ theo máy cho mọi lệnh sau.
  Lỗi khác (không kết nối, Fault của lệnh) không thử lại. }
function SoapEx(const Url, User, Pass, Extra, Body: string; out Resp, Err: string; TimeoutS: Integer): Boolean;
var
  off, newOff: Integer;
  authFail, af2: Boolean;
  r2, e2: string;
begin
  OnvifClockSkew(Url, off);
  Result := SoapOnce(Url, User, Pass, Extra, Body, off, TimeoutS, Resp, Err, authFail);
  if Result or not authFail or (User = '') then
    Exit;
  if not LearnSkew(Url, off, newOff) then
    Exit;
  if SoapOnce(Url, User, Pass, Extra, Body, newOff, TimeoutS, r2, e2, af2) then
  begin
    Resp := r2;
    Err := '';
    Result := True;
  end
  else if not af2 then
  begin
    // đã qua xác thực nhờ giờ đúng nhưng lệnh lỗi khác – trả lỗi thật của lệnh
    Resp := r2;
    Err := e2;
  end;
end;

function OnvifDeviceInfo(const XAddr, User, Pass: string; out Maker, Model, Err: string): Boolean;
var
  r: string;
begin
  Maker := '';
  Model := '';
  Result := Soap(XAddr, User, Pass, '<tds:GetDeviceInformation/>', r, Err);
  if Result then
  begin
    Maker := TagValue(r, 'Manufacturer');
    Model := TagValue(r, 'Model');
  end;
end;

function HttpAuthGet(const Url, User, Pass: string; out Body: string; out Code: Integer): Boolean;
var
  cfg, o, mark: string;
  sl: TStringList;
  p: Integer;
begin
  Body := '';
  Code := 0;
  cfg := UniqueTempFile('tccc', '.cfg');
  sl := TStringList.Create;
  try
    // \ và " trong mật khẩu phải thoát theo cú pháp tệp cấu hình curl
    sl.Add('user = "' + StringReplace(StringReplace(User + ':' + Pass, '\', '\\', [rfReplaceAll]), '"', '\"', [rfReplaceAll]) + '"');
    if not WritePrivateFile(cfg, sl.Text) then   // tên đã có (người khác tạo sẵn) → không để curl đọc tệp lạ
    begin
      Body := '';
      Exit(False);
    end;
  finally
    sl.Free;
  end;
  mark := '__TCC_HTTP_CODE__';
  try
    RunCapture(CurlExe, ['-s', '-m', '8', '--anyauth', '-K', cfg, '-w', mark + '%{http_code}', Url], o, 12000);
  finally
    SysUtils.DeleteFile(cfg);
  end;
  p := Pos(mark, o);
  if p > 0 then
  begin
    Code := StrToIntDef(Trim(Copy(o, p + Length(mark), 5)), 0);
    Body := Copy(o, 1, p - 1);
  end;
  Result := Code = 200;
end;

function ApiChannels(const C: TCamera; out Names: TStrArr; out Source, Err: string): Boolean;
var
  base, body, xa: string;
  code, i, n, p, q, idx: Integer;
  blocks, ids, toks: TStringList;
  sl: TStringList;
begin
  Names := nil;
  Source := '';
  Err := '';
  Result := False;
  if C.Host = '' then
  begin
    Err := _('Chưa có địa chỉ IP.');
    Exit;
  end;
  base := 'http://' + C.Host;
  if (C.Brand = 'hikvision') or (C.Brand = 'ezviz') then
  begin
    if HttpAuthGet(base + '/ISAPI/ContentMgmt/InputProxy/channels', C.User, C.Pass, body, code) then
    begin
      blocks := TagValues(body, 'InputProxyChannel');
      try
        for i := 0 to blocks.Count - 1 do
        begin
          idx := StrToIntDef(TagValue(blocks[i], 'id'), 0);
          if (idx < 1) or (idx > MAX_CHANS) then
            Continue;
          if Length(Names) < idx then
            SetLength(Names, idx);
          Names[idx - 1] := XmlUnescape(TagValue(blocks[i], 'name'));
        end;
      finally
        blocks.Free;
      end;
      Source := 'ISAPI';   {noi18n}
    end
    else if (code <> 401) and HttpAuthGet(base + '/ISAPI/System/Video/inputs/channels', C.User, C.Pass, body, code) then
    begin
      blocks := TagValues(body, 'VideoInputChannel');
      try
        SetLength(Names, Max(1, blocks.Count));
        for i := 0 to blocks.Count - 1 do
          Names[i] := XmlUnescape(TagValue(blocks[i], 'name'));
      finally
        blocks.Free;
      end;
      Source := 'ISAPI';   {noi18n}
    end;
    if code = 401 then
    begin
      Err := _('Sai tài khoản hoặc mật khẩu.');
      Exit;
    end;
  end
  else if (C.Brand = 'dahua') or (C.Brand = 'imou') then
  begin
    if HttpAuthGet(base + '/cgi-bin/configManager.cgi?action=getConfig&name=ChannelTitle', C.User, C.Pass, body, code) then
    begin
      // table.ChannelTitle[0].Name=Cổng trước
      sl := TStringList.Create;
      try
        sl.Text := body;
        for i := 0 to sl.Count - 1 do
        begin
          p := Pos('ChannelTitle[', sl[i]);
          q := Pos('].Name=', sl[i]);
          if (p > 0) and (q > p) then
          begin
            idx := StrToIntDef(Copy(sl[i], p + 13, q - p - 13), -1) + 1;
            if (idx < 1) or (idx > MAX_CHANS) then
              Continue;
            if Length(Names) < idx then
              SetLength(Names, idx);
            Names[idx - 1] := Trim(Copy(sl[i], q + 7, MaxInt));
          end;
        end;
      finally
        sl.Free;
      end;
      Source := 'CGI';   {noi18n}
    end
    else if code = 401 then
    begin
      Err := _('Sai tài khoản hoặc mật khẩu.');
      Exit;
    end;
  end;
  if Length(Names) = 0 then
  begin
    // ONVIF: đếm nguồn hình khác nhau (mỗi kênh thường có 2–3 profile chính / phụ)
    xa := C.Onvif;
    if xa = '' then
      xa := OnvifDefaultXAddr(C.Host);
    if Soap(xa, C.User, C.Pass, '<tds:GetCapabilities><tds:Category>Media</tds:Category></tds:GetCapabilities>', body, Err) then
    begin
      blocks := TagValues(body, 'Media');
      try
        for i := 0 to blocks.Count - 1 do
          if TagValue(blocks[i], 'XAddr') <> '' then
          begin
            xa := TagValue(blocks[i], 'XAddr');
            Break;
          end;
      finally
        blocks.Free;
      end;
      if Soap(xa, C.User, C.Pass, '<trt:GetProfiles/>', body, Err) then
      begin
        toks := TagValues(body, 'SourceToken');
        ids := TStringList.Create;
        try
          ids.Sorted := True;
          ids.Duplicates := dupIgnore;
          for i := 0 to toks.Count - 1 do
            ids.Add(Trim(toks[i]));
          n := ids.Count;
        finally
          ids.Free;
          toks.Free;
        end;
        if n > 0 then
        begin
          SetLength(Names, n);
          Source := 'ONVIF';   {noi18n}
        end;
      end;
    end;
  end;
  Result := Length(Names) > 0;
  if not Result and (Err = '') then
    Err := _('Thiết bị không trả lời API (ISAPI / CGI / ONVIF) – dùng cách thử từng kênh.');
  if Result then
    Err := '';
end;

function PtzResolve(const C: TCamera; Ch: Integer; out T: TPtzTarget; out Err: string): Boolean;
var
  xa, body, media: string;
  blocks, toks, srcs: TStringList;
  i: Integer;
  src: string;
begin
  T := Default(TPtzTarget);
  T.User := C.User;
  T.Pass := C.Pass;
  Result := False;
  xa := C.Onvif;
  if xa = '' then
    xa := OnvifDefaultXAddr(C.Host);
  if not Soap(xa, C.User, C.Pass, '<tds:GetCapabilities><tds:Category>All</tds:Category></tds:GetCapabilities>', body, Err) then
    Exit;
  media := '';
  blocks := TagValues(body, 'Media');
  try
    for i := 0 to blocks.Count - 1 do
      if (media = '') and (TagValue(blocks[i], 'XAddr') <> '') then
        media := TagValue(blocks[i], 'XAddr');
  finally
    blocks.Free;
  end;
  blocks := TagValues(body, 'PTZ');
  try
    for i := 0 to blocks.Count - 1 do
      if (T.PtzUrl = '') and (TagValue(blocks[i], 'XAddr') <> '') then
        T.PtzUrl := TagValue(blocks[i], 'XAddr');
  finally
    blocks.Free;
  end;
  if T.PtzUrl = '' then
  begin
    Err := _('Thiết bị không có PTZ qua ONVIF (camera cố định, hoặc chưa bật ONVIF).');
    Exit;
  end;
  if media = '' then
    media := xa;
  if not Soap(media, C.User, C.Pass, '<trt:GetProfiles/>', body, Err) then
    Exit;
  // profile → nguồn hình; kênh Ch = nguồn hình thứ Ch (theo thứ tự xuất hiện)
  toks := TagAttrs(body, 'Profiles', 'token');
  blocks := TagValues(body, 'Profiles');
  srcs := TStringList.Create;
  try
    for i := 0 to Min(toks.Count, blocks.Count) - 1 do
    begin
      src := TagValue(blocks[i], 'SourceToken');
      if srcs.IndexOf(src) < 0 then
      begin
        srcs.Add(src);
        if srcs.Count = Max(1, Ch) then
        begin
          T.Profile := toks[i];
          Break;
        end;
      end;
    end;
    if (T.Profile = '') and (toks.Count > 0) then
      T.Profile := toks[0];
  finally
    srcs.Free;
    blocks.Free;
    toks.Free;
  end;
  T.Ok := T.Profile <> '';
  Result := T.Ok;
  if not Result then
    Err := _('Camera không trả về profile ONVIF.');
end;

function FNumX(V: Double): string;
begin
  Result := FormatFloat('0.###', V, DotFmt);
end;

function PtzMove(const T: TPtzTarget; Pan, Tilt, Zoom: Double; out Err: string): Boolean;
var
  r: string;
begin
  Result := Soap(T.PtzUrl, T.User, T.Pass, '<tptz:ContinuousMove><tptz:ProfileToken>' + XmlEscape(T.Profile) + '</tptz:ProfileToken>' +
    '<tptz:Velocity><tt:PanTilt x="' + FNumX(Pan) + '" y="' + FNumX(Tilt) + '"/><tt:Zoom x="' + FNumX(Zoom) + '"/></tptz:Velocity>' +
    // tự dừng sau 5 giây nếu lệnh Dừng bị lỡ (Alt+Tab khi đang giữ phím – không có KeyUp, mất mạng…)
    '<tptz:Timeout>PT5S</tptz:Timeout></tptz:ContinuousMove>', r, Err);
end;

function PtzStop(const T: TPtzTarget; out Err: string): Boolean;
var
  r: string;
begin
  Result := Soap(T.PtzUrl, T.User, T.Pass, '<tptz:Stop><tptz:ProfileToken>' + XmlEscape(T.Profile) + '</tptz:ProfileToken>' +
    '<tptz:PanTilt>true</tptz:PanTilt><tptz:Zoom>true</tptz:Zoom></tptz:Stop>', r, Err);
end;

function PtzPresets(const T: TPtzTarget; out P: TPtzPresets; out Err: string): Boolean;
var
  r: string;
  toks, blocks: TStringList;
  i: Integer;
begin
  P := nil;
  Result := Soap(T.PtzUrl, T.User, T.Pass, '<tptz:GetPresets><tptz:ProfileToken>' + XmlEscape(T.Profile) +
    '</tptz:ProfileToken></tptz:GetPresets>', r, Err);
  if not Result then
    Exit;
  toks := TagAttrs(r, 'Preset', 'token');
  blocks := TagValues(r, 'Preset');
  try
    for i := 0 to toks.Count - 1 do
    begin
      SetLength(P, Length(P) + 1);
      P[High(P)].Token := toks[i];
      if i < blocks.Count then
        P[High(P)].Name := XmlUnescape(TagValue(blocks[i], 'Name'));
      if P[High(P)].Name = '' then
        P[High(P)].Name := toks[i];
    end;
  finally
    toks.Free;
    blocks.Free;
  end;
end;

function PtzGoto(const T: TPtzTarget; const Token: string; out Err: string): Boolean;
var
  r: string;
begin
  Result := Soap(T.PtzUrl, T.User, T.Pass, '<tptz:GotoPreset><tptz:ProfileToken>' + XmlEscape(T.Profile) + '</tptz:ProfileToken>' +
    '<tptz:PresetToken>' + XmlEscape(Token) + '</tptz:PresetToken></tptz:GotoPreset>', r, Err);
end;

function PtzSetPreset(const T: TPtzTarget; const AName: string; out Err: string): Boolean;
var
  r: string;
begin
  Result := Soap(T.PtzUrl, T.User, T.Pass, '<tptz:SetPreset><tptz:ProfileToken>' + XmlEscape(T.Profile) + '</tptz:ProfileToken>' +
    '<tptz:PresetName>' + XmlEscape(AName) + '</tptz:PresetName></tptz:SetPreset>', r, Err);
end;

function OnvifStreams(const XAddr, User, Pass: string; out Streams: TOnvifStreams; out Err: string): Boolean;
var
  r, media, uri: string;
  tokens, names, profs, ws, hs: TStringList;
  i: Integer;
  st: TOnvifStream;
begin
  Streams := nil;
  Result := False;
  // địa chỉ dịch vụ Media
  media := XAddr;
  if Soap(XAddr, User, Pass, '<tds:GetCapabilities><tds:Category>Media</tds:Category></tds:GetCapabilities>', r, Err) then
  begin
    profs := TagValues(r, 'Media');
    try
      for i := 0 to profs.Count - 1 do
        if TagValue(profs[i], 'XAddr') <> '' then
        begin
          media := TagValue(profs[i], 'XAddr');
          Break;
        end;
    finally
      profs.Free;
    end;
  end
  else if Pos(_('Sai tài khoản'), Err) > 0 then
    Exit;
  if not Soap(media, User, Pass, '<trt:GetProfiles/>', r, Err) then
    Exit;
  tokens := TagAttrs(r, 'Profiles', 'token');
  profs := TagValues(r, 'Profiles');
  try
    for i := 0 to tokens.Count - 1 do
    begin
      st := Default(TOnvifStream);
      st.Token := tokens[i];
      if i < profs.Count then
      begin
        names := TagValues(profs[i], 'Name');
        ws := TagValues(profs[i], 'Width');
        hs := TagValues(profs[i], 'Height');
        try
          if names.Count > 0 then st.Name := Trim(names[0]);
          if ws.Count > 0 then st.Width := StrToIntDef(Trim(ws[0]), 0);
          if hs.Count > 0 then st.Height := StrToIntDef(Trim(hs[0]), 0);
        finally
          names.Free;
          ws.Free;
          hs.Free;
        end;
      end;
      if Soap(media, User, Pass, '<trt:GetStreamUri><trt:StreamSetup><tt:Stream>RTP-Unicast</tt:Stream><tt:Transport>' +
        '<tt:Protocol>RTSP</tt:Protocol></tt:Transport></trt:StreamSetup><trt:ProfileToken>' + XmlEscape(st.Token) +
        '</trt:ProfileToken></trt:GetStreamUri>', r, Err) then
      begin
        uri := XmlUnescape(TagValue(r, 'Uri'));
        if uri <> '' then
        begin
          st.Uri := uri;
          SetLength(Streams, Length(Streams) + 1);
          Streams[High(Streams)] := st;
        end;
      end;
      if Length(Streams) >= 4 then
        Break;
    end;
  finally
    tokens.Free;
    profs.Free;
  end;
  Result := Length(Streams) > 0;
  if Result then
    Err := ''
  else if Err = '' then
    Err := _('Camera không trả về đường dẫn luồng.');
end;

initialization
  GSkewLock := TCriticalSection.Create;
  GSkew := TStringList.Create;

finalization
  FreeAndNil(GSkew);
  FreeAndNil(GSkewLock);

end.
