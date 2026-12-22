{ tCamKit – hằng số thương hiệu tinsoftware (theo TS-SKILL / docs/BRAND.md).
  Màu logo chỉ dùng cho logo & nhận diện; màu nút / chữ giao diện dùng bộ màu UI bên dưới.
  Khuôn theo tmk_brand của tMediaKit (gốc tva_brand của tVideoAuto) – giữ đủ tên hằng để các unit dùng chung (tcc_ui, tcc_sys…) biên dịch y nguyên. }
unit tcc_brand;

{$mode objfpc}{$H+}

interface

const
  AppName      = 'tCamKit';
  AppNameRest  = 'CamKit';               // phần sau chữ "t" (màu xanh #3d9bff)
  AppVersion = '0.5.0';
  { nguồn cập nhật, hỏi lần lượt (như tVideoAuto): 1. kho chỉ chứa bản phát hành (công khai) · 2. kho mã nguồn ·
    3. tệp JSON trên tinsoftware.net }
  UpdateRepo   = 'tinsoftware/tCamKit-releases';
  UpdateRepo2  = 'tinsoftware/tCamKit';
  UpdateJsonUrl = 'https://www.tinsoftware.net/tCamKit-update.json';
  { app cùng hệ sinh thái giới thiệu ở thanh trạng thái }
  TvaUrl       = 'https://tinsoftware.net/app/tvideoauto';
  TfaUrl       = 'https://tinsoftware.net/app/tfolderaudit';
  TnkUrl       = 'https://tinsoftware.net/app/tnetkit';
  TckUrl       = 'https://tinsoftware.net/app/tcleankit';
  TmkUrl       = 'https://tinsoftware.net/app/tmediakit';
  TdkUrl       = 'https://tinsoftware.net/app/tdeskit';
  AppPageUrl   = 'https://tinsoftware.net/app/tcamkit';
  ReleasesUrl  = 'https://github.com/' + UpdateRepo + '/releases/latest';
  GuideUrlVi   = 'https://github.com/' + UpdateRepo + '/blob/main/docs/huong-dan-su-dung.md';
  GuideUrlEn   = 'https://github.com/' + UpdateRepo + '/blob/main/docs/user-guide.md';
  AppTagline   = 'Xem camera mọi hãng trên một màn hình';
  AppTaglineFull = 'tCamKit – Xem, tìm, ghi hình camera mọi hãng trên một màn hình';
  Developer    = 'tinsoftware';
  DeveloperUrl = 'https://tinsoftware.net';
  DeveloperEmail = 'tinsoftware89@gmail.com';
  PrivacyNote  = 'tCamKit kết nối thẳng từ máy này tới camera. Danh sách camera và mật khẩu được mã hóa trên máy này, mật khẩu không hiện lại kể cả trong app; không gì được gửi về tinsoftware.';
  RightsNote   = 'Chỉ xem và ghi hình camera bạn sở hữu hoặc được phép truy cập. Ghi hình nơi có người khác cần tuân thủ quy định về bảo vệ dữ liệu cá nhân.';

  { Bộ màu nhận diện (hex) }
  HexTDark   = '#FDE047';  // chữ "t" / "tin" trên nền tối
  HexTLight  = '#F87171';  // chữ "t" / "tin" trên nền sáng
  HexBlue    = '#3d9bff';  // phần còn lại của tên app, chữ "software"
  HexLogoBlue = '#60A5FA';
  HexMy      = '#3E8C66';  // dữ liệu cá nhân

  { Màu giao diện (tGKIT mục 2) }
  HexNavy    = '#0F172A';  // thanh đầu
  HexNavy2   = '#1E293B';
  HexInk     = '#0F172A';
  HexText    = '#334155';
  HexMuted   = '#64748B';
  HexLine    = '#E2E8F0';
  HexSoft    = '#F1F5F9';
  HexPrimary = '#2563EB';  // nút hành động chính
  HexWarn    = '#D97706';
  HexDanger  = '#DC2626';
  HexOk      = '#15803D';
  HexLive    = '#E11D48';

  { logo: assets/brand/tcc-logo.svg (nhúng PNG qua scripts/build-assets.sh) }
  LogoSvg = '';

  { Phông chữ hệ sinh thái: Chakra Petch (tiêu đề, số, nút) + Exo 2 (nội dung) }
  FontHead = 'Chakra Petch';
  FontBody = 'Exo 2';

implementation

end.
