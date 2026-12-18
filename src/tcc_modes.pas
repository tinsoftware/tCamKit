{ tCamKit – 4 chế độ (tLive · tScan · tRec · tTool): tên, mô tả, biểu tượng và nhận chế độ theo đuôi file.
  Không phụ thuộc LCL – dùng chung cho bản giao diện và tCamKit-cli (--detect). }
unit tcc_modes;

{$mode objfpc}{$H+}

interface

type
  TMode = (mdLive, mdScan, mdRec, mdTool);

const
  MODE_KEYS: array[TMode] of string = ('tlive', 'tscan', 'trec', 'ttool');
  MODE_NAMES: array[TMode] of string = ('tLive', 'tScan', 'tRec', 'tTool');
  { biểu tượng Lucide (scripts/gen_assets.py, màu D + B) }
  MODE_ICONS: array[TMode] of string = ('cctv', 'radar', 'history', 'wrench');

{ "Xem trực tiếp", "Tìm camera"… (đã dịch) }
function ModeTitle(M: TMode): string;
{ một câu mô tả ngắn (đã dịch) }
function ModeDesc(M: TMode): string;
{ chế độ hợp với file; False nếu không nhận ra đuôi file }
function ModeOfFile(const FileName: string; out M: TMode): Boolean;
{ 'tlive' → mdLive; False nếu sai tên }
function ModeOfKey(const Key: string; out M: TMode): Boolean;

type
  { loại file theo đuôi – dùng để các chế độ nhận file kéo thả }
  TFileKind = (fkUnknown, fkVideo, fkImage, fkCamList);

function FileKindOf(const FileName: string): TFileKind;

implementation

uses
  SysUtils, tcc_i18n;

const
  { video ghi từ camera / đầu ghi (ffmpeg đọc được) – .dav của Dahua và .264 / .h265 luồng thô cũng thử mở }
  EXT_VID = '.mp4 .mkv .mov .avi .ts .m2ts .mts .flv .webm .3gp .asf .wmv .mpg .mpeg .dav .264 .h264 .265 .h265 .hevc .mjpeg .mjpg';
  EXT_PIX = '.jpg .jpeg .png .bmp .webp';
  { danh sách camera: .tcc (tCamKit), .m3u / .m3u8 (danh sách URL), .csv (tên, url), .xml (xuất thiết bị Dahua SmartPSS / DSS) }
  EXT_LIST = '.tcc .tccbak .m3u .m3u8 .csv .xml';

function ModeTitle(M: TMode): string;
begin
  case M of
    mdLive: Result := _('Xem trực tiếp');
    mdScan: Result := _('Tìm camera');
    mdRec: Result := _('Ghi hình & xem lại');
    mdTool: Result := _('Công cụ camera');
  end;
end;

function ModeDesc(M: TMode): string;
begin
  case M of
    mdLive: Result := _('Xem cùng lúc camera của mọi hãng trên một lưới: Hikvision, Dahua, KBVision, Imou, Ezviz, Tapo, Uniview, Reolink, ONVIF. Chụp ảnh, ghi hình một chạm.');
    mdScan: Result := _('Dò camera và đầu ghi trong mạng nội bộ (ONVIF, cổng RTSP), đoán hãng, lấy sẵn đường dẫn luồng rồi thêm vào lưới xem.');
    mdRec: Result := _('Danh sách video đã ghi và ảnh đã chụp theo camera, ngày giờ. Mở video từ đầu ghi, cắt đoạn, xuất MP4.');
    mdTool: Result := _('Tạo đường dẫn RTSP theo hãng, kiểm tra luồng (độ phân giải, mã hóa, FPS), tính dung lượng ổ cứng ghi hình.');
  end;
end;

function InList(const Ext, List: string): Boolean;
begin
  Result := (Ext <> '') and (Pos(' ' + Ext + ' ', ' ' + List + ' ') > 0);
end;

function FileKindOf(const FileName: string): TFileKind;
var
  ext: string;
begin
  ext := LowerCase(ExtractFileExt(FileName));
  if InList(ext, EXT_LIST) then
    Result := fkCamList
  else if InList(ext, EXT_VID) then
    Result := fkVideo
  else if InList(ext, EXT_PIX) then
    Result := fkImage
  else
    Result := fkUnknown;
end;

function ModeOfFile(const FileName: string; out M: TMode): Boolean;
begin
  Result := True;
  case FileKindOf(FileName) of
    fkCamList: M := mdLive;
    fkVideo, fkImage: M := mdRec;
  else
    Result := False;
  end;
  // đường dẫn luồng (rtsp://, http://…) – mở ở tTool để kiểm tra
  if not Result then
  begin
    Result := (Pos('://', FileName) > 0);
    if Result then
      M := mdTool;
  end;
end;

function ModeOfKey(const Key: string; out M: TMode): Boolean;
var
  x: TMode;
begin
  for x := Low(TMode) to High(TMode) do
    if SameText(Key, MODE_KEYS[x]) or SameText(Key, MODE_NAMES[x]) then
    begin
      M := x;
      Exit(True);
    end;
  Result := False;
end;

end.
