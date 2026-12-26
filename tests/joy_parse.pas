{ tCamKit – kiểm thử phân tích sự kiện tay cầm Linux (js_event 8 byte) của tcc_joy, không cần thiết bị thật.
  Đọc các sự kiện từ tệp (mỗi bản ghi 8 byte), in "X Y Z nút" (2 chữ số thập phân) sau mỗi dòng trống – xem CI.
  Build: fpc -Fusrc -FUlib/cli -FEbin tests/joy_parse.pas · chạy: bin/joy_parse <tệp sự kiện> }
program joy_parse;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, tcc_joy;

var
  f: TFileStream;
  ev: array[0..7] of Byte;
  st: TJoyState;
  x, y, z: Double;
  b: Cardinal;
begin
  FillChar(st, SizeOf(st), 0);
  f := TFileStream.Create(ParamStr(1), fmOpenRead);
  try
    while f.Read(ev, 8) = 8 do
    begin
      if (ev[6] = $FF) then   // bản ghi đánh dấu (không phải sự kiện thật): in trạng thái hiện tại
      begin
        JsStateToXYZ(st, x, y, z, b);
        WriteLn(FormatFloat('0.00', x), ' ', FormatFloat('0.00', y), ' ', FormatFloat('0.00', z), ' ', b);
      end
      else
        JsApplyEvent(st, ev);
    end;
  finally
    f.Free;
  end;
end.
