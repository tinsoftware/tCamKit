{ tCamKit – xem, tìm, ghi hình camera mọi hãng trên một màn hình (tinsoftware). Bản giao diện.
  Có tham số dòng lệnh (--help) thì chạy chế độ dòng lệnh (không mở cửa sổ). }
program tcc;

{$mode objfpc}{$H+}
{$R assets/tcc_assets.res}   // biểu tượng Lucide + phông (scripts/build-assets.sh)
{$R assets/tcc_guide.res}    // Hướng dẫn sử dụng trong app – F1 (scripts/build-guide.sh)

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces, Forms, Dialogs, SysUtils, tcc_sys,
  tcc_brand, tcc_cli, tcc_ui, tcc_i18n, tkit_link, tcc_update, tcc_settings, tcc_kitlink, tcc_license, tcc_single, tcc_main, tkit_browser, tcc_nativehost;

{$R *.res}

{ --relaunch (sau cập nhật / đổi ngôn ngữ): phiên cũ đang thoát → chờ tối đa ~20 giây lấy khóa một phiên }
function RelaunchLock: Boolean;
var
  i: Integer;
  again: Boolean;
begin
  again := False;
  for i := 1 to ParamCount do
    if ParamStr(i) = '--relaunch' then
      again := True;
  Result := AcquireInstanceLock;
  i := 0;
  while (not Result) and (i < 80) and again do
  begin
    Sleep(250);
    Inc(i);
    Result := AcquireInstanceLock;
  end;
end;

begin
  // trình duyệt gọi bản giao diện làm chương trình nhận (máy chỉ có tCamKit.exe – đăng ký trỏ vào exe này): phục vụ rồi thoát
  if KitIsNativeHostLaunch then
  begin
    NativeHostRun;
    Halt(0);
  end;
  if IsCliMode then
  begin
    ExitCode := RunCli;
    Halt(ExitCode);
  end;
  I18nInit(CfgLang);   // Cài đặt › Chung › Ngôn ngữ (auto / vi / en)
  UiZoom := CfgZoom;   // cỡ chữ & giao diện – trước khi dựng cửa sổ
  TranslateLclStrings;
  KitLinkInit;   // tKit Link: tải HTTPS, SHA-256, dịch (KitTranslate) – trang Cài đặt › Ứng dụng liên kết
  if not RelaunchLock then
  begin
    // một cửa sổ: chuyển tham số (tệp, --mode) sang cửa sổ đang chạy rồi thoát (tcc_single)
    if SingleForward then
      Halt(0);
    Application.Initialize;
    MessageDlg(AppName, _('tCamKit đang chạy.'), mtInformation, [mbOK], 0);
    Halt(0);
  end;
  CleanupUpdate;   // xóa *.old / thư mục tạm của lần cập nhật trước
  RequireDerivedFormResource := False;
  // giao diện dựng bằng code đã nhân DPI qua S() – tắt tự phóng của LCL (như tVideoAuto)
  Application.Scaled := False;
  Application.UpdateFormatSettings := False;
  Application.Title := AppName;
  Application.Initialize;
  RegisterBrandFonts;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
