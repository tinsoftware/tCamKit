{ tCamKit – MQTT 3.1.1 tối thiểu (chuẩn mở OASIS, không thư viện ngoài) cho tCam Gateway → Home Assistant / Node-RED / broker bất kỳ.
  Chỉ những gì Gateway cần: CONNECT (client id, tài khoản tuỳ chọn, keepalive, clean session, Last Will), PUBLISH QoS 0 (có retain),
  PINGREQ, DISCONNECT. Đồng bộ, hết giờ ngắn; một kết nối chỉ dùng từ một luồng (luồng cảnh báo của Gateway).
  Mật khẩu broker không bao giờ nằm trong chữ lỗi trả về. }
unit tcc_mqtt;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, ssockets;

type
  TMqttClient = class
  private
    FSock: TInetSocket;
    FKeepAlive: Integer;
    FLastTx: QWord;
    function SendRaw(const B: RawByteString): Boolean;
    function ReadExact(out Buf: RawByteString; N: Integer): Boolean;
    procedure Drop;
  public
    Err: string;
    destructor Destroy; override;
    { kết nối + chờ CONNACK (mã 0). WillTopic <> '' → Last Will (QoS 0) giữ lại nếu WillRetain }
    function Connect(const Host: string; Port: Integer; const ClientId, User, Pass, WillTopic, WillMsg: string;
      WillRetain: Boolean; KeepAliveSec, TimeoutMs: Integer): Boolean;
    function Publish(const Topic: string; const Payload: RawByteString; Retain: Boolean): Boolean;
    { PINGREQ → chờ PINGRESP }
    function Ping: Boolean;
    { gửi PINGREQ nếu đã im lặng quá nửa keepalive; False = mất kết nối }
    function KeepAlive: Boolean;
    procedure Disconnect;
    function Connected: Boolean;
  end;

{ mã hoá "remaining length" (1–4 byte, tối đa 268 435 455) }
function MqttRemLen(N: Int64): RawByteString;
{ chuỗi UTF-8 có độ dài 2 byte phía trước }
function MqttStr(const S: RawByteString): RawByteString;
function MqttConnectPacket(const ClientId, User, Pass, WillTopic, WillMsg: RawByteString; WillRetain: Boolean;
  KeepAliveSec: Integer): RawByteString;
function MqttPublishPacket(const Topic: RawByteString; const Payload: RawByteString; Retain: Boolean): RawByteString;
{ chủ đề hợp lệ để gửi: không trống, không ký tự đại diện + #, không ký tự NUL }
function MqttTopicOk(const T: string): Boolean;

implementation

uses
  tcc_i18n;

const
  MQTT_MAX_REMLEN = 268435455;

function MqttRemLen(N: Int64): RawByteString;
var
  b: Byte;
begin
  Result := '';
  if (N < 0) or (N > MQTT_MAX_REMLEN) then
    raise Exception.Create('MQTT: packet too large');   {noi18n}
  repeat
    b := N mod 128;
    N := N div 128;
    if N > 0 then
      b := b or $80;
    Result := Result + Chr(b);
  until N = 0;
end;

function MqttStr(const S: RawByteString): RawByteString;
begin
  if Length(S) > 65535 then
    raise Exception.Create('MQTT: string too long');   {noi18n}
  Result := Chr(Length(S) shr 8) + Chr(Length(S) and $FF) + S;
end;

function MqttConnectPacket(const ClientId, User, Pass, WillTopic, WillMsg: RawByteString; WillRetain: Boolean;
  KeepAliveSec: Integer): RawByteString;
var
  flags: Byte;
  vh, pl: RawByteString;
begin
  flags := $02;   // clean session
  pl := MqttStr(ClientId);
  if WillTopic <> '' then
  begin
    flags := flags or $04;
    if WillRetain then
      flags := flags or $20;
    pl := pl + MqttStr(WillTopic) + MqttStr(WillMsg);
  end;
  if User <> '' then
  begin
    flags := flags or $80;
    pl := pl + MqttStr(User);
    if Pass <> '' then
    begin
      flags := flags or $40;
      pl := pl + MqttStr(Pass);
    end;
  end;
  vh := MqttStr('MQTT') + #4 + Chr(flags) + Chr((KeepAliveSec shr 8) and $FF) + Chr(KeepAliveSec and $FF);
  Result := #$10 + MqttRemLen(Length(vh) + Length(pl)) + vh + pl;
end;

function MqttPublishPacket(const Topic: RawByteString; const Payload: RawByteString; Retain: Boolean): RawByteString;
var
  t: RawByteString;
  h: Byte;
begin
  t := MqttStr(Topic);
  h := $30;
  if Retain then
    h := h or $01;
  Result := Chr(h) + MqttRemLen(Int64(Length(t)) + Length(Payload)) + t + Payload;
end;

function MqttTopicOk(const T: string): Boolean;
begin
  Result := (T <> '') and (Length(T) <= 65535) and (Pos('+', T) = 0) and (Pos('#', T) = 0) and (Pos(#0, T) = 0);
end;

{ ───────── TMqttClient ───────── }

destructor TMqttClient.Destroy;
begin
  Drop;
  inherited Destroy;
end;

procedure TMqttClient.Drop;
begin
  FreeAndNil(FSock);
end;

function TMqttClient.Connected: Boolean;
begin
  Result := FSock <> nil;
end;

function TMqttClient.SendRaw(const B: RawByteString): Boolean;
var
  off, n: Integer;
begin
  Result := False;
  if FSock = nil then
    Exit;
  off := 1;
  try
    while off <= Length(B) do
    begin
      n := FSock.Write(B[off], Length(B) - off + 1);
      if n <= 0 then
      begin
        Err := _('MQTT: mất kết nối tới broker.');
        Drop;
        Exit;
      end;
      Inc(off, n);
    end;
    FLastTx := GetTickCount64;
    Result := True;
  except
    on E: Exception do
    begin
      Err := 'MQTT: ' + E.Message;   {noi18n}
      Drop;
    end;
  end;
end;

function TMqttClient.ReadExact(out Buf: RawByteString; N: Integer): Boolean;
var
  got, r: Integer;
begin
  Result := False;
  Buf := '';
  if FSock = nil then
    Exit;
  SetLength(Buf, N);
  got := 0;
  try
    while got < N do
    begin
      r := FSock.Read(Buf[got + 1], N - got);
      if r <= 0 then
      begin
        Err := _('MQTT: broker không trả lời.');
        Drop;
        Exit;
      end;
      Inc(got, r);
    end;
    Result := True;
  except
    on E: Exception do
    begin
      Err := 'MQTT: ' + E.Message;   {noi18n}
      Drop;
    end;
  end;
end;

function TMqttClient.Connect(const Host: string; Port: Integer; const ClientId, User, Pass, WillTopic, WillMsg: string;
  WillRetain: Boolean; KeepAliveSec, TimeoutMs: Integer): Boolean;
var
  ack: RawByteString;
begin
  Result := False;
  Err := '';
  Drop;
  FKeepAlive := KeepAliveSec;
  try
    FSock := TInetSocket.Create(Host, Port, TimeoutMs);
    FSock.IOTimeout := TimeoutMs;
  except
    on E: Exception do
    begin
      Err := Format(_('MQTT: không kết nối được %s:%d (%s)'), [Host, Port, E.Message]);
      FSock := nil;
      Exit;
    end;
  end;
  if not SendRaw(MqttConnectPacket(ClientId, User, Pass, WillTopic, WillMsg, WillRetain, KeepAliveSec)) then
    Exit;
  if not ReadExact(ack, 4) then
    Exit;
  if (Ord(ack[1]) <> $20) or (Ord(ack[2]) <> 2) then
  begin
    Err := _('MQTT: trả lời CONNACK không hợp lệ.');
    Drop;
    Exit;
  end;
  case Ord(ack[4]) of
    0: Result := True;
    1: Err := _('MQTT: broker không hỗ trợ MQTT 3.1.1.');
    2: Err := _('MQTT: broker từ chối mã máy khách.');
    3: Err := _('MQTT: broker đang không phục vụ.');
    4: Err := _('MQTT: sai tài khoản hoặc mật khẩu broker.');
    5: Err := _('MQTT: tài khoản không được phép kết nối.');
  else
    Err := Format(_('MQTT: broker từ chối (mã %d).'), [Ord(ack[4])]);
  end;
  if not Result then
    Drop;
end;

function TMqttClient.Publish(const Topic: string; const Payload: RawByteString; Retain: Boolean): Boolean;
begin
  Result := False;
  if FSock = nil then
  begin
    Err := _('MQTT: chưa kết nối.');
    Exit;
  end;
  try
    Result := SendRaw(MqttPublishPacket(Topic, Payload, Retain));
  except
    on E: Exception do
      Err := 'MQTT: ' + E.Message;   {noi18n}
  end;
end;

function TMqttClient.Ping: Boolean;
var
  r: RawByteString;
begin
  Result := SendRaw(#$C0#$00) and ReadExact(r, 2) and (Ord(r[1]) = $D0);   {noi18n}
  if not Result and (FSock <> nil) then
  begin
    Err := _('MQTT: trả lời PINGRESP không hợp lệ.');
    Drop;
  end;
end;

function TMqttClient.KeepAlive: Boolean;
begin
  Result := FSock <> nil;
  if Result and (FKeepAlive > 0) and (GetTickCount64 - FLastTx > QWord(FKeepAlive) * 500) then
    Result := Ping;
end;

procedure TMqttClient.Disconnect;
begin
  if FSock <> nil then
    SendRaw(#$E0#$00);   {noi18n}
  Drop;
end;

end.
