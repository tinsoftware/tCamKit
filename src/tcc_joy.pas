{ tCamKit – tay cầm / cần điều khiển USB cho PTZ (không LCL, chỉ đọc trạng thái, không ghi gì ra thiết bị).
  - Windows: winmm joyGetPosEx (khai báo riêng ở đây – không dùng unit Windows, xem ghi chú TCriticalSection trong CLAUDE.md).
  - Linux: /dev/input/js0..3 (API joystick của nhân: sự kiện 8 byte – time u32, value s16, type u8 (1 nút, 2 trục, 0x80 khởi tạo),
    number u8), đọc không chặn, giữ trạng thái cuối.
  - macOS: chưa hỗ trợ (JoyOpen = False).
  Kết quả: X (phải +), Y (lên +), Z (zoom vào +) trong -1..1, đã trừ vùng chết 0,15; Buttons bit i = nút i + 1. }
unit tcc_joy;

{$mode objfpc}{$H+}

interface

const
  JOY_DEADZONE = 0.15;
  JS_MAX_AXES = 16;

type
  { trạng thái thô của thiết bị Linux js (dùng chung cho kiểm thử phân tích sự kiện) }
  TJoyState = record
    Axes: array[0..JS_MAX_AXES - 1] of SmallInt;
    AxisCount: Integer;       // số trục đã thấy (trục lớn nhất + 1)
    Buttons: Cardinal;
  end;

{ mở tay cầm đầu tiên tìm thấy (đếm số lần mở – JoyClose đóng khi về 0) }
function JoyOpen: Boolean;
{ đọc trạng thái hiện tại – False khi không có / đã rút tay cầm (khi đó tự đóng, không cần JoyClose; JoyOpen lại để dò) }
function JoyRead(out X, Y, Z: Double; out Buttons: Cardinal): Boolean;
procedure JoyClose;

{ áp một sự kiện js_event 8 byte vào trạng thái (Linux – tách riêng để kiểm thử) }
procedure JsApplyEvent(var St: TJoyState; const Ev: array of Byte);
{ trạng thái js → X / Y / Z / nút theo quy ước trên }
procedure JsStateToXYZ(const St: TJoyState; out X, Y, Z: Double; out Buttons: Cardinal);
{ -1..1 → vùng chết + co giãn lại phần còn lại về -1..1 }
function JoyDead(V: Double): Double;

implementation

{$IFDEF UNIX}
uses
  BaseUnix;
{$ENDIF}

var
  GRefs: Integer = 0;
  GOpen: Boolean = False;

function JoyDead(V: Double): Double;
begin
  if V > 1 then
    V := 1
  else if V < -1 then
    V := -1;
  if Abs(V) < JOY_DEADZONE then
    Result := 0
  else if V > 0 then
    Result := (V - JOY_DEADZONE) / (1 - JOY_DEADZONE)
  else
    Result := (V + JOY_DEADZONE) / (1 - JOY_DEADZONE);
end;

procedure JsApplyEvent(var St: TJoyState; const Ev: array of Byte);
var
  v: SmallInt;
  typ, num: Byte;
begin
  if Length(Ev) < 8 then
    Exit;
  v := SmallInt(Word(Ev[4]) or (Word(Ev[5]) shl 8));   // nhân gửi theo thứ tự byte của máy – x86 / ARM đều little-endian
  typ := Ev[6] and $7F;                                 // bỏ cờ 0x80 (sự kiện khởi tạo – vẫn là trạng thái thật)
  num := Ev[7];
  case typ of
    1:
      if num < 32 then
      begin
        if v <> 0 then
          St.Buttons := St.Buttons or (Cardinal(1) shl num)
        else
          St.Buttons := St.Buttons and not (Cardinal(1) shl num);
      end;
    2:
      if num < JS_MAX_AXES then
      begin
        St.Axes[num] := v;
        if num + 1 > St.AxisCount then
          St.AxisCount := num + 1;
      end;
  end;
end;

procedure JsStateToXYZ(const St: TJoyState; out X, Y, Z: Double; out Buttons: Cardinal);
var
  zi: Integer;
begin
  X := JoyDead(St.Axes[0] / 32767);
  Y := JoyDead(-St.Axes[1] / 32767);   // js: đẩy lên = âm
  // zoom = cần phải dọc: tay cầm kiểu Xbox (xpad) trục 4, tay cầm phổ thông trục 3; chỉ 3 trục → trục 2
  if St.AxisCount >= 5 then
    zi := 4
  else if St.AxisCount = 4 then
    zi := 3
  else if St.AxisCount = 3 then
    zi := 2
  else
    zi := -1;
  if zi >= 0 then
    Z := JoyDead(-St.Axes[zi] / 32767)
  else
    Z := 0;
  Buttons := St.Buttons;
end;

{$IFDEF WINDOWS}
type
  TJoyInfoEx = record
    dwSize, dwFlags, dwXpos, dwYpos, dwZpos, dwRpos, dwUpos, dwVpos, dwButtons, dwButtonNumber, dwPOV,
      dwReserved1, dwReserved2: LongWord;
  end;
  TJoyCapsA = record
    wMid, wPid: Word;
    szPname: array[0..31] of AnsiChar;
    wXmin, wXmax, wYmin, wYmax, wZmin, wZmax, wNumButtons, wPeriodMin, wPeriodMax,
      wRmin, wRmax, wUmin, wUmax, wVmin, wVmax, wCaps, wMaxAxes, wNumAxes, wMaxButtons: LongWord;
    szRegKey: array[0..31] of AnsiChar;
    szOEMVxD: array[0..259] of AnsiChar;
  end;

const
  JOY_RETURNALL = $FF;
  JOYCAPS_HASZ = 1;
  JOYCAPS_HASR = 2;

function joyGetPosEx(uJoyID: LongWord; var pji: TJoyInfoEx): LongWord; stdcall; external 'winmm.dll' name 'joyGetPosEx';
function joyGetDevCapsA(uJoyID: PtrUInt; var pjc: TJoyCapsA; cbjc: LongWord): LongWord; stdcall;
  external 'winmm.dll' name 'joyGetDevCapsA';

var
  GId: LongWord = 0;
  GCaps: TJoyCapsA;

function ReadPos(Id: LongWord; out J: TJoyInfoEx): Boolean;
begin
  FillChar(J, SizeOf(J), 0);
  J.dwSize := SizeOf(J);
  J.dwFlags := JOY_RETURNALL;
  Result := joyGetPosEx(Id, J) = 0;
end;

function DevOpen: Boolean;
var
  i: LongWord;
  j: TJoyInfoEx;
begin
  Result := False;
  for i := 0 to 15 do
    if ReadPos(i, j) then
    begin
      FillChar(GCaps, SizeOf(GCaps), 0);
      if joyGetDevCapsA(i, GCaps, SizeOf(GCaps)) <> 0 then
        Continue;
      GId := i;
      Exit(True);
    end;
end;

procedure DevClose;
begin
end;

{ giá trị trục theo khoảng min..max của thiết bị → -1..1 }
function Norm(V, AMin, AMax: LongWord): Double;
begin
  if AMax <= AMin then
    Exit(0);
  Result := (2.0 * (Double(V) - AMin) / (Double(AMax) - AMin)) - 1;
end;

function DevRead(out X, Y, Z: Double; out Buttons: Cardinal): Boolean;
var
  j: TJoyInfoEx;
begin
  X := 0;
  Y := 0;
  Z := 0;
  Buttons := 0;
  Result := ReadPos(GId, j);
  if not Result then
    Exit;
  X := JoyDead(Norm(j.dwXpos, GCaps.wXmin, GCaps.wXmax));
  Y := JoyDead(-Norm(j.dwYpos, GCaps.wYmin, GCaps.wYmax));
  // zoom: trục R (cần phải dọc ở tay cầm Xbox / phổ thông), không có thì trục Z
  if GCaps.wCaps and JOYCAPS_HASR <> 0 then
    Z := JoyDead(-Norm(j.dwRpos, GCaps.wRmin, GCaps.wRmax))
  else if GCaps.wCaps and JOYCAPS_HASZ <> 0 then
    Z := JoyDead(-Norm(j.dwZpos, GCaps.wZmin, GCaps.wZmax));
  Buttons := j.dwButtons;
end;
{$ENDIF}

{$IFDEF LINUX}
var
  GFd: cint = -1;
  GSt: TJoyState;

function DevOpen: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to 3 do
  begin
    GFd := FpOpen('/dev/input/js' + Chr(Ord('0') + i), O_RDONLY or O_NONBLOCK);
    if GFd >= 0 then
    begin
      FillChar(GSt, SizeOf(GSt), 0);
      Exit(True);
    end;
  end;
end;

procedure DevClose;
begin
  if GFd >= 0 then
    FpClose(GFd);
  GFd := -1;
end;

function DevRead(out X, Y, Z: Double; out Buttons: Cardinal): Boolean;
var
  ev: array[0..7] of Byte;
  n: TSsize;
begin
  X := 0;
  Y := 0;
  Z := 0;
  Buttons := 0;
  Result := False;
  if GFd < 0 then
    Exit;
  repeat
    n := FpRead(GFd, ev, SizeOf(ev));
    if n = SizeOf(ev) then
      JsApplyEvent(GSt, ev);
  until n <> SizeOf(ev);
  if (n < 0) and (FpGetErrno <> ESysEAGAIN) and (FpGetErrno <> ESysEINTR) then
    Exit;   // ENODEV: đã rút tay cầm
  if n = 0 then
    Exit;
  JsStateToXYZ(GSt, X, Y, Z, Buttons);
  Result := True;
end;
{$ENDIF}

{$IF not defined(WINDOWS) and not defined(LINUX)}
function DevOpen: Boolean;
begin
  Result := False;
end;

procedure DevClose;
begin
end;

function DevRead(out X, Y, Z: Double; out Buttons: Cardinal): Boolean;
begin
  X := 0;
  Y := 0;
  Z := 0;
  Buttons := 0;
  Result := False;
end;
{$ENDIF}

function JoyOpen: Boolean;
begin
  if not GOpen then
    GOpen := DevOpen;
  Result := GOpen;
  if Result then
    Inc(GRefs);
end;

function JoyRead(out X, Y, Z: Double; out Buttons: Cardinal): Boolean;
begin
  if GOpen then
  begin
    Result := DevRead(X, Y, Z, Buttons);
    if not Result then
    begin
      // rút tay cầm: đóng hẳn (mọi nơi đang dùng thấy False, gọi JoyOpen lại để dò)
      DevClose;
      GOpen := False;
      GRefs := 0;
    end;
  end
  else
  begin
    X := 0;
    Y := 0;
    Z := 0;
    Buttons := 0;
    Result := False;
  end;
end;

procedure JoyClose;
begin
  if GRefs > 0 then
    Dec(GRefs);
  if (GRefs = 0) and GOpen then
  begin
    DevClose;
    GOpen := False;
  end;
end;

end.
