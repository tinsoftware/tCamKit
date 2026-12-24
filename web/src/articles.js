// tCamKit web – BÀI VIẾT hướng dẫn (SEO). NỘI DUNG CÔNG KHAI hiện cho người dùng: không đưa dữ liệu thật (tên thiết bị, IP, ID, mã QR
// của khách), kế hoạch kinh doanh hay liên kết tiếp thị vào đây. Ví dụ dùng địa chỉ giả 192.168.1.64, mật khẩu "matkhau".
// Đường dẫn blog chung mọi site tinsoftware (TS-SKILL mục 5, mẫu tFolderAudit): /blog · /blog/<slug> · /blog/cat/<chuyên mục> (vi) ·
// /en/blog · /en/blog/<slug> · /en/blog/cat/<category> (en); slug ngôn ngữ kia → 301; /chuyen-muc/, /category/ → /cat/;
// đường dẫn cũ /bai-viet[/…], /en/guides[/…], bài ở gốc tên miền → 301 (worker.js).
// Mỗi bài: id cố định (khoá nội bộ, related), topic (id chuyên mục – TOPICS), icon (web/src/icons.js), date (ngày cập nhật), tools (slug công cụ liên quan),
// related (id bài liên quan); vi / en: slug riêng từng ngôn ngữ, name (thẻ), title, desc (meta), h1, lead, secs [{ h, p[], ul[], ol[], code[] }], app (làm bằng tCamKit), faq [[hỏi, đáp]].

/** chuyên mục – thứ tự hiện ở trang Blog; id = khoá nội bộ (bài trỏ tới), slug = /blog/cat/<vi> · /en/blog/cat/<en>; [tên, mô tả] */
export const TOPICS = [
  { id: 'xem-camera', slug: { vi: 'xem-camera', en: 'viewing-cameras' }, icon: 'monitor-play',
    vi: ['Xem camera mọi hãng', 'Xem camera trên máy tính, gom nhiều hãng một màn hình, camera wifi giá rẻ, điều khiển camera xoay PTZ.'],
    en: ['Viewing cameras', 'Watch cameras on a PC, every brand on one screen, budget Wi-Fi cameras, PTZ control.'] },
  { id: 'ket-noi', slug: { vi: 'rtsp-onvif-mang', en: 'rtsp-onvif-network' }, icon: 'network',
    vi: ['RTSP, ONVIF & mạng', 'Link RTSP theo hãng, chuẩn ONVIF, tìm địa chỉ IP camera và đầu ghi trong mạng.'],
    en: ['RTSP, ONVIF & network', 'RTSP URLs by brand, the ONVIF standard, finding camera and NVR IP addresses.'] },
  { id: 'ghi-hinh', slug: { vi: 'ghi-hinh-xem-lai', en: 'recording-playback' }, icon: 'hard-drive',
    vi: ['Ghi hình & xem lại', 'Ghi hình bằng máy tính, tính ổ cứng, xem lại và trích xuất video từ đầu ghi.'],
    en: ['Recording & playback', 'Recording with a PC, storage sizing, playing back and exporting NVR video.'] },
  { id: 'an-toan', slug: { vi: 'xem-tu-xa-bao-mat', en: 'remote-security' }, icon: 'lock-keyhole',
    vi: ['Xem từ xa & bảo mật', 'Xem camera từ xa an toàn (P2P, DDNS, VPN) và bảo vệ camera khỏi bị xem trộm.'],
    en: ['Remote access & security', 'Safe remote viewing (P2P, DDNS, VPN) and keeping cameras from being spied on.'] },
];

export const ARTICLE_HUB = {
  icon: 'book-open', path: { vi: '/blog', en: '/en/blog' },
  vi: { name: 'Bài viết hướng dẫn camera', title: 'Hướng dẫn camera giám sát: xem trên máy tính, RTSP, ONVIF, xem từ xa, ghi hình | tCamKit',
    desc: 'Bài viết hướng dẫn camera giám sát dễ hiểu: xem camera trên máy tính, link RTSP, ONVIF, tìm IP camera, xem từ xa an toàn, ghi hình bằng máy tính, xem lại đầu ghi, camera PTZ, bảo mật camera.',
    h1: 'Bài viết hướng dẫn camera', lead: 'Hướng dẫn từng bước cho camera Hikvision, Dahua, KBVision, Ezviz, Imou, Tapo, Yoosee… – từ xem trên máy tính, xem từ xa đến ghi hình và bảo mật.',
    read: 'Đọc bài', upd: 'Cập nhật', toc: 'Nội dung bài', appH: 'Làm nhanh bằng tCamKit', relH: 'Bài viết liên quan', toolsRel: 'Công cụ liên quan', allH: 'Tất cả bài viết',
    cats: 'Chuyên mục', others: 'Chuyên mục khác', topicTitle: '{t} – bài viết hướng dẫn camera | tCamKit' },
  en: { name: 'Camera guides', title: 'Security camera guides: view on PC, RTSP, ONVIF, remote viewing, recording | tCamKit',
    desc: 'Plain-language security camera guides: view cameras on a computer, RTSP URLs, ONVIF, find a camera’s IP, safe remote viewing, record with a PC, NVR playback, PTZ, camera security.',
    h1: 'Security camera guides', lead: 'Step-by-step guides for Hikvision, Dahua, Ezviz, Imou, Tapo, Reolink, Yoosee… cameras – from viewing on a PC and remote access to recording and security.',
    read: 'Read', upd: 'Updated', toc: 'In this guide', appH: 'Do it faster with tCamKit', relH: 'Related guides', toolsRel: 'Related tools', allH: 'All guides',
    cats: 'Categories', others: 'Other categories', topicTitle: '{t} – security camera guides | tCamKit' },
};

export const ARTICLES = [
  {
    id: 'view-pc', topic: 'xem-camera', icon: 'monitor-play', date: '2026-12-20', tools: ['tao-link-rtsp', 'chuyen-danh-sach-camera'],
    related: ['rtsp', 'find-ip', 'p2p', 'lag'],
    vi: {
      slug: 'xem-camera-tren-may-tinh', name: 'Cách xem camera trên máy tính (mọi hãng)',
      title: 'Cách xem camera trên máy tính: Hikvision, Dahua, Ezviz, Imou, Tapo trên một màn hình | tCamKit',
      desc: 'Hướng dẫn xem camera giám sát trên máy tính Windows: dùng phần mềm hãng, VLC với link RTSP, hoặc xem chung nhiều hãng trên một lưới bằng tCamKit. Kèm cách lấy IP, mật khẩu và xử lý lỗi thường gặp.',
      h1: 'Cách xem camera trên máy tính – mọi hãng trên một màn hình',
      lead: 'Điện thoại tiện, nhưng màn hình máy tính mới đủ rộng để theo dõi 4, 9 hay 16 camera cùng lúc. Có 3 cách xem camera trên máy tính – chọn cách hợp với hệ thống của bạn.',
      secs: [
        { h: '3 cách xem camera trên máy tính', ul: [
          'Phần mềm máy tính của hãng: iVMS-4200 / HikCentral (Hikvision), SmartPSS / DSS (Dahua, KBVision), Ezviz Studio, Imou Life cho PC… Dễ dùng nhưng mỗi hãng một phần mềm.',
          'Trình phát VLC với đường dẫn RTSP: miễn phí, xem được hầu hết camera IP, nhưng mỗi camera một cửa sổ, không có lưới, không tự nối lại khi rớt mạng.',
          'Phần mềm xem chung nhiều hãng như tCamKit: gom camera mọi hãng (có RTSP / ONVIF) lên một lưới, tự nối lại, chụp ảnh, ghi hình, xem lại.'] },
        { h: 'Cần chuẩn bị gì?', ol: [
          'Máy tính cùng mạng (cùng wifi / router) với camera hoặc đầu ghi – hoặc đã nối VPN về mạng đó.',
          'Địa chỉ IP của camera / đầu ghi (xem bài Tìm địa chỉ IP camera).',
          'Tài khoản và mật khẩu thiết bị: đầu ghi Hikvision / Dahua thường là admin + mật khẩu đặt lúc kích hoạt; Ezviz dùng mã xác minh 6 chữ trên tem; Imou dùng Safety Code; Tapo cần tạo “Tài khoản camera” trong app.',
          'Camera bật RTSP / ONVIF (đầu ghi và camera IP hầu như bật sẵn; Reolink, Tapo, một số dòng Ezviz cần bật trong app).'] },
        { h: 'Xem bằng VLC', p: ['Mở VLC › Media › Open Network Stream, dán đường dẫn RTSP, ví dụ camera 1 của đầu ghi Hikvision:'],
          code: ['rtsp://admin:matkhau@192.168.1.64:554/Streaming/Channels/101'],
          ul: ['Luồng chính (101) nét nhưng nặng; luồng phụ (102) nhẹ, hợp khi xem nhiều camera.', 'Mật khẩu có ký tự đặc biệt (@, #, :) phải mã hóa trong đường dẫn – công cụ Tạo link RTSP làm việc này tự động.'] },
        { h: 'Lỗi thường gặp', ul: [
          'Màn hình đen, báo không kết nối: sai IP / cổng, hoặc máy tính khác mạng với camera.',
          'Báo 401 / sai mật khẩu: dùng mật khẩu thiết bị, không phải mật khẩu tài khoản app; nhập sai nhiều lần camera sẽ tạm khoá.',
          'Hình giật, trễ: xem nhiều ô thì dùng luồng phụ; wifi yếu thì dời router hoặc dùng dây mạng.',
          'Camera chỉ có trong app (P2P, không có RTSP): không xem được bằng phần mềm chung – xem bài Camera wifi P2P.'] },
      ],
      app: 'tCamKit tự dò camera trong mạng (tScan), tạo đúng đường dẫn cho từng hãng và xếp tất cả lên một lưới 1 – 36 ô (tLive): đầu ghi nhiều kênh, tự nối lại, chụp ảnh, ghi hình một chạm. Mật khẩu được mã hóa, không hiện lại ở bất cứ đâu.',
      faq: [
        ['Xem camera trên máy tính có cần phần mềm của hãng không?', 'Không bắt buộc. Nếu camera có RTSP / ONVIF, bạn xem được bằng VLC hoặc tCamKit; phần mềm của hãng chỉ cần cho tính năng riêng (cấu hình, đám mây).'],
        ['Xem nhiều hãng camera trên một màn hình được không?', 'Được, nếu các camera có RTSP hoặc ONVIF. tCamKit xếp Hikvision, Dahua, Ezviz, Imou, Tapo, Reolink… chung một lưới.'],
        ['Máy tính ở nhà khác có xem được không?', 'Được khi máy tính nối được tới mạng có camera – an toàn nhất là qua VPN (xem bài Xem camera từ xa an toàn).'],
      ],
    },
    en: {
      slug: 'view-security-cameras-on-pc', name: 'How to view security cameras on a PC',
      title: 'How to view security cameras on a PC: Hikvision, Dahua, Reolink, Tapo on one screen | tCamKit',
      desc: 'View security cameras on a Windows PC: vendor software, VLC with an RTSP URL, or every brand on one grid with tCamKit. Includes how to get the IP and password, and common fixes.',
      h1: 'How to view security cameras on a PC – every brand on one screen',
      lead: 'Phones are handy, but a computer screen is what lets you watch 4, 9 or 16 cameras at once. There are three ways to do it – pick the one that fits your system.',
      secs: [
        { h: 'Three ways to view cameras on a PC', ul: [
          'Vendor desktop software: iVMS-4200 / HikCentral (Hikvision), SmartPSS / DSS (Dahua), Ezviz Studio, Reolink Client… Easy, but one program per brand.',
          'VLC with an RTSP URL: free and works with most IP cameras, but one window per camera, no grid and no auto-reconnect.',
          'A multi-brand viewer such as tCamKit: every RTSP / ONVIF camera on one grid, auto-reconnect, snapshots, recording, playback.'] },
        { h: 'What you need', ol: [
          'The PC on the same network (same Wi-Fi / router) as the cameras or NVR – or connected to it by VPN.',
          'The camera / NVR IP address (see How to find a camera’s IP).',
          'The device login: Hikvision / Dahua NVRs usually use admin + the password set at activation; Ezviz uses the 6-letter verification code; Imou the Safety Code; Tapo needs a “Camera Account” created in the app.',
          'RTSP / ONVIF enabled (on by default on NVRs and most IP cameras; Reolink, Tapo and some Ezviz models need it switched on).'] },
        { h: 'Viewing with VLC', p: ['Open VLC › Media › Open Network Stream and paste the RTSP URL, e.g. camera 1 of a Hikvision NVR:'],
          code: ['rtsp://admin:password@192.168.1.64:554/Streaming/Channels/101'],
          ul: ['The main stream (101) is sharp but heavy; the sub stream (102) is light – use it for grids.', 'Special characters in the password (@, #, :) must be encoded in the URL – the RTSP URL generator does this for you.'] },
        { h: 'Common problems', ul: [
          'Black screen / cannot connect: wrong IP or port, or the PC is on a different network.',
          '401 / wrong password: use the device password, not your app account password; repeated failures lock the camera for a while.',
          'Choppy or delayed video: use sub streams for grids; weak Wi-Fi – move the router or use a cable.',
          'Camera only works in its app (P2P, no RTSP): generic software cannot show it – see the P2P Wi-Fi camera guide.'] },
      ],
      app: 'tCamKit finds cameras on your network (tScan), builds the right URL for each brand and puts them all on a 1 – 36 tile grid (tLive): multi-channel NVRs, auto-reconnect, one-click snapshot and recording. Passwords are encrypted and never shown again.',
      faq: [
        ['Do I need the vendor’s software to view cameras on a PC?', 'No. If the camera supports RTSP / ONVIF, VLC or tCamKit can show it; vendor software is only needed for its own features (settings, cloud).'],
        ['Can I view several camera brands on one screen?', 'Yes, as long as they support RTSP or ONVIF. tCamKit puts Hikvision, Dahua, Ezviz, Imou, Tapo, Reolink… on one grid.'],
        ['Can a PC in another building view them?', 'Yes, when it can reach the cameras’ network – a VPN is the safest way (see Safe remote viewing).'],
      ],
    },
  },
  {
    id: 'rtsp', topic: 'ket-noi', icon: 'link', date: '2026-12-20', tools: ['tao-link-rtsp'], related: ['onvif', 'view-pc', 'find-ip'],
    vi: {
      slug: 'rtsp-la-gi', name: 'RTSP là gì? Link RTSP camera theo hãng',
      title: 'RTSP là gì? Cách lấy link RTSP camera Hikvision, Dahua, Ezviz, Imou, Tapo, Reolink | tCamKit',
      desc: 'RTSP là gì, link RTSP camera gồm những phần nào, luồng chính và luồng phụ khác gì, cách bật RTSP trên Tapo, Reolink, Ezviz và mẫu đường dẫn của các hãng phổ biến.',
      h1: 'RTSP là gì? Cách lấy link RTSP của camera',
      lead: 'RTSP (Real Time Streaming Protocol) là chuẩn mở để phần mềm lấy hình trực tiếp từ camera IP và đầu ghi. Có link RTSP là xem được camera bằng VLC, tCamKit, phần mềm ghi hình hay hệ thống nhà thông minh.',
      secs: [
        { h: 'Cấu trúc một link RTSP', code: ['rtsp://tài_khoản:mật_khẩu@địa_chỉ_IP:554/đường_dẫn_theo_hãng'],
          ul: ['554 là cổng RTSP mặc định; nhiều camera cho đổi cổng.', 'Đường dẫn sau cổng mỗi hãng một kiểu và quyết định kênh, luồng chính hay phụ.', 'Ký tự đặc biệt trong mật khẩu phải mã hóa (VD @ thành %40).'] },
        { h: 'Luồng chính và luồng phụ', p: ['Hầu hết camera phát 2 luồng: luồng chính độ phân giải cao (2K, 4K) để ghi và xem toàn màn hình; luồng phụ nhỏ (D1, 720p) để xem nhiều ô hoặc qua mạng yếu. Xem lưới 9 – 16 camera nên dùng luồng phụ.'] },
        { h: 'Mẫu đường dẫn các hãng phổ biến', ul: [
          'Hikvision, HiLook, Ezviz: /Streaming/Channels/101 (kênh 1 luồng chính), 102 (luồng phụ), 201 (kênh 2)…',
          'Dahua, KBVision, Imou, Amcrest: /cam/realmonitor?channel=1&subtype=0 (chính), subtype=1 (phụ).',
          'Tapo: /stream1 (chính), /stream2 (phụ) – dùng Tài khoản camera tạo trong app.',
          'Reolink: /h264Preview_01_main hoặc /Preview_01_main (dòng H.265).',
          'Yoosee: /onvif1 (chính), /onvif2 (phụ).'],
          p: ['Bảng đầy đủ theo hãng có trong công cụ Tạo link RTSP.'] },
        { h: 'Bật RTSP trên camera wifi', ul: [
          'Tapo: app Tapo › Camera › Cài đặt nâng cao › Tài khoản camera › tạo tài khoản riêng.',
          'Reolink: Cài đặt › Mạng › Nâng cao › Dịch vụ › bật RTSP.',
          'Ezviz: một số dòng cần bật “Dịch vụ cục bộ / RTSP” trong app; mật khẩu là mã xác minh trên tem.',
          'Camera chỉ xem qua app (P2P) như nhiều dòng giá rẻ không có RTSP – không thể tạo link.'] },
      ],
      app: 'Công cụ Tạo link RTSP trên trang này ghép đường dẫn đúng cho 17 hãng ngay trên trình duyệt (mật khẩu không gửi đi đâu). tCamKit bản máy tính còn tự kiểm tra luồng (độ phân giải, FPS, chuẩn nén) và lấy đường dẫn qua ONVIF khi bạn không biết hãng.',
      faq: [
        ['Link RTSP có dùng được qua Internet không?', 'Kỹ thuật thì được nếu mở cổng 554 trên router, nhưng rất rủi ro: mật khẩu đi dạng dễ lộ và camera bị quét tấn công. Nên dùng VPN.'],
        ['Vì sao link RTSP đúng mà VLC vẫn không mở?', 'Thường do sai mật khẩu, RTSP chưa bật, cổng khác 554, hoặc tường lửa / mạng khác. Thử với luồng phụ và kiểm tra máy tính cùng mạng camera.'],
      ],
    },
    en: {
      slug: 'what-is-rtsp-camera-url', name: 'What is RTSP? Camera RTSP URLs by brand',
      title: 'What is RTSP? How to get the RTSP URL for Hikvision, Dahua, Reolink, Tapo, Ezviz cameras | tCamKit',
      desc: 'What RTSP is, the parts of a camera RTSP URL, main vs sub stream, how to enable RTSP on Tapo, Reolink and Ezviz, and URL patterns for popular brands.',
      h1: 'What is RTSP? How to get your camera’s RTSP URL',
      lead: 'RTSP (Real Time Streaming Protocol) is the open standard software uses to pull live video from IP cameras and NVRs. With the RTSP URL you can view a camera in VLC, tCamKit, recording software or smart-home systems.',
      secs: [
        { h: 'Anatomy of an RTSP URL', code: ['rtsp://user:password@camera_ip:554/brand_specific_path'],
          ul: ['554 is the default RTSP port; many cameras let you change it.', 'The path after the port differs per brand and selects the channel and main / sub stream.', 'Special characters in the password must be encoded (e.g. @ becomes %40).'] },
        { h: 'Main stream vs sub stream', p: ['Most cameras send two streams: a high-resolution main stream (2K, 4K) for recording and full screen, and a small sub stream (D1, 720p) for grids or slow links. Use sub streams when watching 9 – 16 cameras.'] },
        { h: 'URL patterns for popular brands', ul: [
          'Hikvision, HiLook, Ezviz: /Streaming/Channels/101 (channel 1 main), 102 (sub), 201 (channel 2)…',
          'Dahua, Amcrest, Imou: /cam/realmonitor?channel=1&subtype=0 (main), subtype=1 (sub).',
          'Tapo: /stream1 (main), /stream2 (sub) – with the Camera Account created in the app.',
          'Reolink: /h264Preview_01_main or /Preview_01_main (H.265 models).',
          'Yoosee: /onvif1 (main), /onvif2 (sub).'],
          p: ['The full per-brand table is in the RTSP URL generator.'] },
        { h: 'Enabling RTSP on Wi-Fi cameras', ul: [
          'Tapo: Tapo app › Camera › Advanced Settings › Camera Account › create a dedicated account.',
          'Reolink: Settings › Network › Advanced › Server Settings › enable RTSP.',
          'Ezviz: some models need “Local Service / RTSP” enabled in the app; the password is the verification code on the label.',
          'App-only (P2P) cameras, common among budget models, have no RTSP – no URL can be made.'] },
      ],
      app: 'The RTSP URL generator on this site builds the right URL for 17 brands in your browser (your password goes nowhere). tCamKit for desktop also checks the stream (resolution, FPS, codec) and gets the URL over ONVIF when you don’t know the brand.',
      faq: [
        ['Can I use an RTSP URL over the Internet?', 'Technically yes, by forwarding port 554, but it is risky: credentials are easy to expose and cameras get scanned and attacked. Use a VPN instead.'],
        ['The RTSP URL looks right but VLC won’t open it – why?', 'Usually a wrong password, RTSP not enabled, a non-default port, or a firewall / different network. Try the sub stream and check the PC is on the camera’s network.'],
      ],
    },
  },
  {
    id: 'onvif', topic: 'ket-noi', icon: 'network', date: '2026-12-20', tools: ['tao-link-rtsp'], related: ['rtsp', 'find-ip', 'ptz'],
    vi: {
      slug: 'onvif-la-gi', name: 'ONVIF là gì? Dùng camera khác hãng chung đầu ghi',
      title: 'ONVIF là gì? Profile S, G, T – dùng camera khác hãng chung đầu ghi, phần mềm | tCamKit',
      desc: 'ONVIF là chuẩn chung để camera, đầu ghi và phần mềm khác hãng nói chuyện với nhau: tự dò camera, lấy link luồng, điều khiển PTZ. Giải thích Profile S, G, T và cách bật ONVIF.',
      h1: 'ONVIF là gì? Vì sao camera nên có ONVIF',
      lead: 'ONVIF là chuẩn mở do các hãng camera lập ra để thiết bị khác hãng làm việc được với nhau. Nhờ ONVIF, đầu ghi Hikvision ghi được camera Dahua, và phần mềm như tCamKit tự tìm camera, lấy đường dẫn luồng, điều khiển xoay quét.',
      secs: [
        { h: 'ONVIF làm được gì?', ul: [
          'Dò camera trong mạng (WS-Discovery) – không cần biết IP trước.',
          'Hỏi hãng, model, các luồng và đường dẫn RTSP của từng luồng.',
          'Điều khiển PTZ: xoay, nghiêng, zoom, gọi / lưu vị trí đặt trước.',
          'Đồng bộ giờ, nhận sự kiện (chuyển động), xem lại bản ghi (tùy Profile).'] },
        { h: 'Profile S, G, T khác nhau thế nào?', ul: [
          'Profile S: xem trực tiếp, luồng video, PTZ cơ bản – gần như mọi camera IP có.',
          'Profile T: thêm H.265, sự kiện thông minh, cấu hình hình ảnh nâng cao.',
          'Profile G: lưu và xem lại bản ghi trên thiết bị.'],
          p: ['Khi mua camera để dùng chung đầu ghi / phần mềm khác hãng, tìm dòng ghi “ONVIF Profile S / T”.'] },
        { h: 'Bật ONVIF và tài khoản ONVIF', ul: [
          'Hikvision: Cấu hình › Mạng › Nâng cao › Integration Protocol › bật ONVIF và thêm người dùng ONVIF riêng.',
          'Dahua / KBVision: Mạng › Truy cập nền tảng / ONVIF – thường bật sẵn, dùng tài khoản đăng nhập.',
          'Camera wifi: Tapo, Reolink có ONVIF (dùng tài khoản camera); nhiều dòng chỉ-app không có.',
          'Giờ trên camera lệch nhiều so với máy tính có thể làm đăng nhập ONVIF thất bại – bật đồng bộ giờ (NTP).'] },
      ],
      app: 'tScan của tCamKit dò camera ONVIF (và cả Hikvision SADP, Dahua DHIP) trên mọi card mạng; trong hộp thoại camera, nút “Lấy từ ONVIF” tự điền đường dẫn luồng. Camera xoay quét có ONVIF điều khiển được ngay trong lưới xem (chuột phải › Điều khiển PTZ).',
      faq: [
        ['Camera không có ONVIF thì sao?', 'Vẫn xem được nếu có RTSP và bạn biết mẫu đường dẫn của hãng. Nếu chỉ xem qua app (P2P) thì không dùng được với phần mềm khác.'],
        ['ONVIF có an toàn không?', 'ONVIF dùng tài khoản của camera; nên tạo tài khoản ONVIF riêng, mật khẩu mạnh, và không mở cổng ONVIF ra Internet.'],
      ],
    },
    en: {
      slug: 'what-is-onvif', name: 'What is ONVIF? Mix camera brands on one NVR',
      title: 'What is ONVIF? Profile S, G, T – mix camera brands with NVRs and software | tCamKit',
      desc: 'ONVIF is the common standard that lets cameras, NVRs and software from different brands work together: discovery, stream URLs, PTZ control. Profiles S, G and T explained, plus how to enable ONVIF.',
      h1: 'What is ONVIF? Why your camera should have it',
      lead: 'ONVIF is an open standard created by camera makers so devices from different brands can work together. Thanks to ONVIF a Hikvision NVR can record a Dahua camera, and software like tCamKit can find cameras, get stream URLs and control pan / tilt.',
      secs: [
        { h: 'What ONVIF does', ul: [
          'Discovers cameras on the network (WS-Discovery) – no IP needed in advance.',
          'Reports brand, model, streams and the RTSP URL of each stream.',
          'PTZ control: pan, tilt, zoom, recall / save presets.',
          'Time sync, events (motion) and playback (depending on the profile).'] },
        { h: 'Profiles S, G and T', ul: [
          'Profile S: live view, video streams, basic PTZ – nearly every IP camera.',
          'Profile T: adds H.265, analytics events, advanced imaging settings.',
          'Profile G: on-device recording and playback.'],
          p: ['When buying cameras to mix with other brands’ NVRs or software, look for “ONVIF Profile S / T”.'] },
        { h: 'Enabling ONVIF and an ONVIF user', ul: [
          'Hikvision: Configuration › Network › Advanced › Integration Protocol › enable ONVIF and add a dedicated ONVIF user.',
          'Dahua: Network › Access Platform / ONVIF – usually on, using the device login.',
          'Wi-Fi cameras: Tapo and Reolink support ONVIF (camera account); many app-only models do not.',
          'A camera clock far off from the PC can make ONVIF logins fail – enable time sync (NTP).'] },
      ],
      app: 'tCamKit’s tScan discovers ONVIF cameras (plus Hikvision SADP and Dahua DHIP) on every network adapter; in the camera dialog, “Get from ONVIF” fills in the stream URL. ONVIF pan / tilt cameras can be controlled right in the grid (right-click › PTZ control).',
      faq: [
        ['What if my camera has no ONVIF?', 'You can still view it if it has RTSP and you know the brand’s URL pattern. App-only (P2P) cameras cannot be used with other software.'],
        ['Is ONVIF safe?', 'ONVIF uses the camera’s accounts; create a dedicated ONVIF user with a strong password and never expose the ONVIF port to the Internet.'],
      ],
    },
  },
  {
    id: 'find-ip', topic: 'ket-noi', icon: 'radar', date: '2026-12-20', tools: ['tao-link-rtsp'], related: ['onvif', 'view-pc', 'nvr-channels'],
    vi: {
      slug: 'tim-ip-camera', name: 'Cách tìm địa chỉ IP camera, đầu ghi',
      title: 'Cách tìm địa chỉ IP camera, đầu ghi Hikvision, Dahua trong mạng – kể cả khi quên | tCamKit',
      desc: 'Các cách tìm IP camera và đầu ghi: dò ONVIF, SADP (Hikvision), ConfigTool (Dahua), danh sách thiết bị trên router, app của hãng. Kèm lưu ý tường lửa Windows và đặt IP cố định.',
      h1: 'Cách tìm địa chỉ IP của camera và đầu ghi',
      lead: 'Muốn xem camera trên máy tính, tạo link RTSP hay vào trang quản trị, trước hết cần biết địa chỉ IP của thiết bị trong mạng nhà bạn (dạng 192.168.1.x).',
      secs: [
        { h: '5 cách tìm IP', ol: [
          'Dùng phần mềm dò camera: tScan của tCamKit, ONVIF Device Manager… tìm mọi camera ONVIF trong mạng.',
          'Công cụ của hãng: SADP (Hikvision, HiLook), ConfigTool (Dahua, KBVision) – hiện cả thiết bị chưa kích hoạt.',
          'Trang quản trị router: mục DHCP / Danh sách thiết bị, tìm tên có chữ HIK, Dahua, IPC hoặc theo địa chỉ MAC trên tem camera.',
          'App của hãng: phần Thông tin thiết bị thường ghi IP và MAC.',
          'Trên đầu ghi: Menu › Camera › danh sách kênh hiển thị IP từng camera.'] },
        { h: 'Máy tính không thấy camera?', ul: [
          'Máy tính và camera phải cùng mạng (cùng router). Wifi khách thường bị chặn liên lạc với thiết bị khác.',
          'Windows có thể hỏi “Windows Defender Firewall has blocked some features of this app” – tích Mạng riêng (Private networks) rồi Cho phép, sau đó dò lại.',
          'Nếu Windows đang đặt mạng là “Công cộng”, đổi sang “Riêng” trong Cài đặt › Mạng & Internet.',
          'Có nhiều card mạng (dây, wifi, VPN): chọn đúng dải mạng hoặc dò mọi card.'] },
        { h: 'Đặt IP cố định cho camera', p: ['Camera dùng IP động có thể đổi địa chỉ sau khi mất điện, làm phần mềm xem báo mất kết nối. Hãy đặt “IP tĩnh / DHCP reservation” cho từng camera trong router, hoặc đặt IP tĩnh trên chính camera (ngoài dải DHCP của router).'] },
      ],
      app: 'tScan dò cùng lúc ONVIF, Hikvision SADP, Dahua DHIP và quét cổng trên mọi card mạng; hiện hãng, model, địa chỉ MAC, số sê-ri, thiết bị chưa kích hoạt – bấm một dòng để thêm vào lưới xem. tScan chỉ đọc: không thử mật khẩu, không đổi cấu hình.',
      faq: [
        ['IP camera dạng 169.254.x.x là sao?', 'Camera không nhận được IP từ router (thường do lỗi DHCP hoặc cắm thẳng máy tính). Kiểm tra dây, router, rồi đặt IP thủ công bằng công cụ của hãng.'],
        ['Thiết bị hiện “chưa kích hoạt” là gì?', 'Camera / đầu ghi mới chưa đặt mật khẩu. Kích hoạt bằng trang quản trị, SADP hoặc ConfigTool – đặt mật khẩu mạnh.'],
      ],
    },
    en: {
      slug: 'find-camera-ip-address', name: 'How to find a camera’s or NVR’s IP address',
      title: 'How to find the IP address of a Hikvision, Dahua camera or NVR on your network | tCamKit',
      desc: 'Ways to find camera and NVR IP addresses: ONVIF discovery, SADP (Hikvision), ConfigTool (Dahua), the router’s device list, the vendor app – plus Windows firewall tips and fixed IPs.',
      h1: 'How to find the IP address of a camera or NVR',
      lead: 'To view a camera on a PC, build an RTSP URL or open its web admin, you first need its IP address on your network (like 192.168.1.x).',
      secs: [
        { h: 'Five ways to find the IP', ol: [
          'A discovery tool: tCamKit’s tScan, ONVIF Device Manager… find every ONVIF camera on the network.',
          'Vendor tools: SADP (Hikvision), ConfigTool (Dahua) – these also show inactive devices.',
          'The router’s admin page: DHCP / Device list – look for HIK, Dahua, IPC in the name or match the MAC address on the camera label.',
          'The vendor app: Device info usually shows the IP and MAC.',
          'On the NVR: Menu › Camera › the channel list shows each camera’s IP.'] },
        { h: 'PC can’t see the cameras?', ul: [
          'The PC and cameras must be on the same network (same router). Guest Wi-Fi usually blocks traffic between devices.',
          'Windows may say “Windows Defender Firewall has blocked some features of this app” – tick Private networks, click Allow access, then scan again.',
          'If Windows has the network set to Public, switch it to Private in Settings › Network & Internet.',
          'Several adapters (wired, Wi-Fi, VPN): pick the right range or scan all adapters.'] },
        { h: 'Give cameras a fixed IP', p: ['A camera on a dynamic IP can get a new address after a power cut and viewing software then loses it. Set a DHCP reservation per camera in the router, or a static IP on the camera itself (outside the router’s DHCP range).'] },
      ],
      app: 'tScan runs ONVIF, Hikvision SADP, Dahua DHIP discovery and a port scan on every network adapter at once; it shows brand, model, MAC address, serial number and inactive devices – click a row to add it to the grid. tScan is read-only: it never tries passwords or changes settings.',
      faq: [
        ['The camera IP is 169.254.x.x – why?', 'The camera got no address from the router (a DHCP problem or plugged straight into a PC). Check cables and router, then set an IP with the vendor tool.'],
        ['What does “not activated” mean?', 'A new camera / NVR with no password yet. Activate it in its web page, SADP or ConfigTool – with a strong password.'],
      ],
    },
  },
  {
    id: 'remote', topic: 'an-toan', icon: 'globe', date: '2026-12-20', tools: [], related: ['multi-site', 'security', 'p2p'],
    vi: {
      slug: 'xem-camera-tu-xa', name: 'Xem camera từ xa an toàn: P2P, DDNS hay VPN?',
      title: 'Xem camera từ xa an toàn qua 4G, mạng khác: P2P, mở cổng DDNS hay VPN (Tailscale)? | tCamKit',
      desc: 'So sánh các cách xem camera từ xa: app P2P của hãng, mở cổng + tên miền DDNS, VPN (Tailscale, WireGuard). Vì sao không nên mở cổng camera ra Internet và cách thiết lập an toàn.',
      h1: 'Xem camera từ xa an toàn: P2P, DDNS hay VPN?',
      lead: 'Ở công ty muốn xem camera nhà, đi xa muốn xem cửa hàng – có 3 cách chính, mức an toàn và độ ổn định khác nhau nhiều.',
      secs: [
        { h: '1. App P2P / đám mây của hãng', p: ['Cách dễ nhất: quét mã QR trên camera / đầu ghi vào app (Hik-Connect, DMSS, Ezviz, Imou, Tapo…). Hình đi qua máy chủ của hãng nên không cần cấu hình router. Nhược điểm: phụ thuộc hãng, mỗi hãng một app, đôi khi chậm; dữ liệu đi qua máy chủ bên ngoài.'] },
        { h: '2. Mở cổng (NAT) + tên miền DDNS', p: ['Mở cổng trên router để truy cập trực tiếp, kèm tên miền động (DDNS) khi IP nhà mạng thay đổi. Cách này từng phổ biến nhưng rủi ro cao: camera và đầu ghi bị quét, dò mật khẩu và khai thác lỗ hổng liên tục. Một số nhà mạng còn dùng CGNAT nên mở cổng không có tác dụng.'],
          ul: ['Nếu buộc phải mở cổng: chỉ mở đúng cổng cần, đổi sang số cổng khác mặc định, mật khẩu rất mạnh, cập nhật firmware, tắt UPnP.'] },
        { h: '3. VPN – cách nên dùng', p: ['VPN đưa điện thoại / máy tính của bạn “vào” mạng nhà như đang ở nhà, mọi thứ được mã hóa và không mở cổng nào ra Internet.'],
          ul: ['Tailscale / ZeroTier: cài trên một máy luôn bật ở nhà (PC, mini PC, Raspberry Pi) và trên điện thoại – vài phút là xong, chạy được cả sau CGNAT.',
            'WireGuard trên router (nhiều router đời mới có sẵn) – không cần máy luôn bật.',
            'Xem bằng địa chỉ IP nội bộ của camera như ở nhà.'] },
        { h: 'Nhiều đường kết nối cho cùng một camera', p: ['Ở nhà dùng IP nội bộ, ra ngoài dùng IP VPN (100.x.x.x của Tailscale) – phần mềm tốt nên tự chọn đường chạy được thay vì bạn phải sửa cấu hình mỗi lần.'] },
      ],
      app: 'Mỗi thiết bị trong tCamKit có địa chỉ chính và các địa chỉ dự phòng (DDNS, IP VPN): app thử lần lượt và tự chuyển, góc ô ghi rõ đường đang dùng (LAN / VPN / WAN). Muốn xem trên điện thoại khi không có máy tính, tCam Gateway (máy luôn bật) có trang web riêng có mật khẩu, nên xem qua VPN.',
      faq: [
        ['Xem camera bằng 4G có tốn nhiều dung lượng không?', 'Luồng phụ khoảng 0,3 – 1 Mbps, tức khoảng 150 – 450 MB mỗi giờ xem. Xem luồng chính 2K có thể gấp 3 – 5 lần.'],
        ['Có nên mở cổng 554 / 8000 / 37777 ra Internet không?', 'Không nên. Đây là các cổng bị quét nhiều nhất. Dùng app P2P của hãng hoặc VPN.'],
      ],
    },
    en: {
      slug: 'remote-camera-viewing-p2p-ddns-vpn', name: 'Safe remote camera viewing: P2P, DDNS or VPN?',
      title: 'View security cameras remotely and safely: P2P app, port forwarding + DDNS, or VPN (Tailscale)? | tCamKit',
      desc: 'Compare ways to view cameras remotely: the vendor P2P app, port forwarding with DDNS, or a VPN (Tailscale, WireGuard). Why you should not expose camera ports and how to set it up safely.',
      h1: 'Safe remote camera viewing: P2P, DDNS or VPN?',
      lead: 'Watching home from the office or the shop while travelling – there are three main ways, with very different security and reliability.',
      secs: [
        { h: '1. The vendor’s P2P / cloud app', p: ['The easiest: scan the QR code on the camera / NVR into the app (Hik-Connect, DMSS, Ezviz, Imou, Tapo…). Video goes via the vendor’s servers, so no router setup. Downsides: tied to the vendor, one app per brand, sometimes slow; data passes through outside servers.'] },
        { h: '2. Port forwarding + DDNS', p: ['Forwarding ports on the router gives direct access, with a dynamic DNS name for changing home IPs. Once common, but risky: cameras and NVRs are constantly scanned, brute-forced and exploited. Some ISPs use CGNAT so forwarding doesn’t even work.'],
          ul: ['If you must forward: only the needed port, a non-default port number, a very strong password, current firmware, UPnP off.'] },
        { h: '3. VPN – the recommended way', p: ['A VPN puts your phone / laptop “inside” your home network as if you were home – everything is encrypted and no port is exposed to the Internet.'],
          ul: ['Tailscale / ZeroTier: install on an always-on machine at home (PC, mini PC, Raspberry Pi) and on your phone – minutes to set up, works behind CGNAT.',
            'WireGuard on the router (built into many newer routers) – no always-on PC needed.',
            'Then view cameras by their local IP, just like at home.'] },
        { h: 'Several paths to the same camera', p: ['Local IP at home, VPN IP (Tailscale 100.x.x.x) when away – good software should pick the working path itself instead of you editing settings every time.'] },
      ],
      app: 'Each device in tCamKit has a main address plus backup addresses (DDNS, VPN IP): the app tries them in turn and switches automatically, and each tile shows the path in use (LAN / VPN / WAN). To watch on a phone with no PC around, tCam Gateway (an always-on box) has its own password-protected web page – best used over a VPN.',
      faq: [
        ['How much mobile data does remote viewing use?', 'A sub stream is about 0.3 – 1 Mbps, roughly 150 – 450 MB per hour. A 2K main stream can be 3 – 5 times more.'],
        ['Should I forward ports 554 / 8000 / 37777?', 'No. Those are among the most scanned ports. Use the vendor’s P2P app or a VPN.'],
      ],
    },
  },
  {
    id: 'record-pc', topic: 'ghi-hinh', icon: 'hard-drive', date: '2026-12-20', tools: ['tinh-o-cung-camera'], related: ['storage', 'playback', 'motion-alert'],
    vi: {
      slug: 'ghi-hinh-camera-bang-may-tinh', name: 'Ghi hình camera bằng máy tính thay đầu ghi',
      title: 'Ghi hình camera bằng máy tính, mini PC, Raspberry Pi thay đầu ghi: có nên không? | tCamKit',
      desc: 'Dùng máy tính, mini PC hay Raspberry Pi làm đầu ghi camera: ưu nhược điểm so với đầu ghi, cần phần cứng gì, tốn bao nhiêu ổ cứng, cách ghi 24/7, theo lịch, theo chuyển động và cảnh báo.',
      h1: 'Ghi hình camera bằng máy tính thay đầu ghi',
      lead: 'Camera wifi ghi vào thẻ nhớ dễ mất khi camera bị phá hoặc thẻ hỏng; đầu ghi thì mỗi hãng một kiểu. Một máy tính luôn bật có thể ghi hình nhiều camera khác hãng vào ổ cứng, kèm cảnh báo chuyển động.',
      secs: [
        { h: 'So với đầu ghi', ul: [
          'Ưu: ghi chung camera mọi hãng (RTSP / ONVIF), dùng ổ cứng lớn, dễ sao lưu, gửi cảnh báo Telegram, xem lại trên máy tính.',
          'Nhược: máy phải chạy 24/7 ổn định; cần UPS chống mất điện; tự cài đặt ban đầu.',
          'Đầu ghi vẫn hợp với hệ thống cùng hãng nhiều camera, cần lắp đặt trọn gói.'] },
        { h: 'Cần phần cứng gì?', ul: [
          'Máy: PC cũ, mini PC tiết kiệm điện (khoảng 6 – 15 W) hoặc Raspberry Pi 4 / 5.',
          'Ổ cứng chuyên dụng cho camera (dòng surveillance) – xem bài Camera ghi được bao lâu.',
          'Dây mạng cho máy ghi; camera nên có IP cố định.',
          'UPS nhỏ để ghi tiếp khi chập chờn điện.'] },
        { h: 'Ghi “chép nguyên hình” – nhẹ máy', p: ['Phần mềm tốt sẽ ghi luồng của camera nguyên bản (không nén lại), nên một máy yếu vẫn ghi được nhiều camera. Chia tệp 15 phút giúp tra cứu nhanh; định dạng MP4 phân mảnh giữ được hình nếu mất điện đột ngột.'] },
        { h: 'Ghi 24/7, theo lịch hay theo chuyển động?', ul: [
          'Liên tục 24/7: không bỏ sót, tốn ổ nhất.',
          'Theo lịch: ví dụ giờ đóng cửa cửa hàng, cuối tuần.',
          'Theo chuyển động: tiết kiệm ổ nhiều lần, kèm ảnh cảnh báo về điện thoại; nên đặt độ nhạy hợp lý để tránh báo nhầm khi mưa, đèn bật tắt.'] },
      ],
      app: 'tCamKit ghi hình một chạm trong lưới xem (MP4 phân mảnh 15 phút, chép nguyên hình). Cho máy luôn bật, tCam Gateway (tCamKit-cli --gateway, có bản cho Raspberry Pi ARM64) ghi theo lịch 7×24 hoặc theo chuyển động, gửi ảnh qua Telegram, tự xoá bản ghi cũ và có trang web xem trên điện thoại.',
      faq: [
        ['Ghi 8 camera có cần máy mạnh không?', 'Không, nếu ghi chép nguyên hình. Phần tốn CPU là phát hiện chuyển động và xem nhiều ô – dùng luồng phụ cho việc này.'],
        ['Lưu camera lên Google Drive / cloud miễn phí được không?', 'Không nên làm nơi ghi chính: dung lượng miễn phí nhỏ, tải lên liên tục tốn băng thông. Chỉ nên sao lưu đoạn quan trọng.'],
      ],
    },
    en: {
      slug: 'record-cameras-with-pc-instead-of-nvr', name: 'Record cameras with a PC instead of an NVR',
      title: 'Record security cameras with a PC, mini PC or Raspberry Pi instead of an NVR | tCamKit',
      desc: 'Using a PC, mini PC or Raspberry Pi as a camera recorder: pros and cons vs an NVR, hardware, storage, 24/7, scheduled and motion recording, and alerts.',
      h1: 'Recording cameras with a PC instead of an NVR',
      lead: 'Memory cards in Wi-Fi cameras are lost if the camera is stolen or the card fails; NVRs are tied to a brand. An always-on computer can record cameras of any brand to a hard drive, with motion alerts.',
      secs: [
        { h: 'Compared with an NVR', ul: [
          'Pros: records every brand (RTSP / ONVIF), large drives, easy backups, Telegram alerts, playback on the PC.',
          'Cons: the machine must run reliably 24/7; a UPS is advisable; you set it up yourself.',
          'An NVR is still the simpler choice for many same-brand cameras installed as a kit.'] },
        { h: 'Hardware', ul: [
          'Machine: an old PC, a low-power mini PC (about 6 – 15 W) or a Raspberry Pi 4 / 5.',
          'A surveillance-grade hard drive – see How long can cameras record.',
          'A cable connection for the recorder; fixed IPs for cameras.',
          'A small UPS to ride through power blips.'] },
        { h: 'Stream copy – light on CPU', p: ['Good software records the camera stream as-is (no re-encoding), so even a modest machine records many cameras. 15-minute files make searching quick; fragmented MP4 keeps the video if power is cut suddenly.'] },
        { h: '24/7, scheduled or motion?', ul: [
          'Continuous 24/7: nothing missed, uses the most space.',
          'Scheduled: e.g. shop closing hours, weekends.',
          'On motion: saves many times the space, with photo alerts to your phone; tune sensitivity to avoid false alarms from rain or lights.'] },
      ],
      app: 'tCamKit records with one click from the grid (15-minute fragmented MP4, stream copy). For an always-on box, tCam Gateway (tCamKit-cli --gateway, with an ARM64 build for Raspberry Pi) records on a 7×24 schedule or on motion, sends photos to Telegram, deletes old recordings and has a phone web page.',
      faq: [
        ['Does recording 8 cameras need a powerful PC?', 'No, with stream copy. CPU goes to motion detection and multi-tile viewing – use sub streams for those.'],
        ['Can I record to Google Drive / free cloud storage?', 'Not as the main recorder: free space is small and constant uploads eat bandwidth. Back up only important clips.'],
      ],
    },
  },
  {
    id: 'storage', topic: 'ghi-hinh', icon: 'calculator', date: '2026-12-20', tools: ['tinh-o-cung-camera'], related: ['record-pc', 'playback'],
    vi: {
      slug: 'camera-ghi-duoc-bao-lau', name: 'Camera ghi được bao nhiêu ngày? Cách tính ổ cứng',
      title: 'Camera ghi được bao nhiêu ngày? Cách tính ổ cứng đầu ghi, thẻ nhớ theo độ phân giải, H.265 | tCamKit',
      desc: 'Cách tính dung lượng ổ cứng, thẻ nhớ cho camera: bitrate, độ phân giải, H.264 / H.265, số ngày lưu. Ví dụ 4 – 8 camera 1080p, 2K và mẹo để lưu được lâu hơn.',
      h1: 'Camera ghi được bao nhiêu ngày? Cách tính ổ cứng',
      lead: 'Số ngày lưu phụ thuộc chủ yếu vào bitrate (lượng dữ liệu mỗi giây) của camera, không chỉ độ phân giải. Biết bitrate là tính được cần ổ bao nhiêu TB.',
      secs: [
        { h: 'Công thức', p: ['Dung lượng mỗi ngày (GB) ≈ bitrate (Mbps) × 10,8. Một camera 1 Mbps ghi liên tục tốn khoảng 10,8 GB / ngày, 30 ngày khoảng 324 GB.'],
          ul: ['1080p H.265: thường 1 – 2 Mbps → 11 – 22 GB / ngày.', '1080p H.264: khoảng 2 – 4 Mbps.', '2K / 4MP H.265: khoảng 2 – 4 Mbps; 4K: 4 – 8 Mbps.'] },
        { h: 'Ví dụ nhanh', ul: [
          '4 camera 1080p H.265 (~1,5 Mbps), ghi 24/7, lưu 30 ngày: khoảng 2 TB → ổ 2 TB vừa sát, nên 3 – 4 TB.',
          '8 camera 2K H.265 (~3 Mbps), lưu 15 ngày: khoảng 3,9 TB → ổ 4 TB.',
          'Thẻ nhớ 64 GB cho camera wifi 1 Mbps: khoảng 5 – 6 ngày ghi liên tục.'] },
        { h: 'Mẹo để lưu lâu hơn', ul: [
          'Bật H.265 / H.265+ (hoặc Smart Codec): giảm 30 – 60% dung lượng.',
          'Ghi theo chuyển động hoặc theo lịch cho camera ít hoạt động.',
          'Giảm FPS xuống 12 – 15 hình / giây – đủ cho giám sát.',
          'Đặt bitrate trần (CBR / VBR max) hợp lý trên camera.'] },
      ],
      app: 'Công cụ Tính ổ cứng camera trên trang này tính theo độ phân giải, chuẩn nén, FPS, số camera, giờ ghi và số ngày lưu. tCamKit bản máy tính đọc bitrate, độ phân giải, chuẩn nén thật của luồng (Kiểm tra luồng) để bạn tính chính xác hơn; tCam Gateway tự xoá bản ghi cũ khi quá số ngày hoặc ổ gần đầy.',
      faq: [
        ['Ổ cứng máy tính thường dùng cho camera được không?', 'Được nhưng mau hỏng khi ghi 24/7. Nên dùng dòng ổ cho camera / NAS, chịu ghi liên tục.'],
        ['Ổ đầy thì sao?', 'Đầu ghi và phần mềm ghi thường tự ghi đè bản cũ nhất. Kiểm tra tính năng ghi đè đã bật.'],
      ],
    },
    en: {
      slug: 'cctv-storage-how-many-days', name: 'How long can cameras record? Storage math',
      title: 'How many days can security cameras record? NVR hard drive and memory card calculator | tCamKit',
      desc: 'How to size hard drives and memory cards for cameras: bitrate, resolution, H.264 / H.265, retention days. Examples for 4 – 8 cameras at 1080p and 2K, plus tips to keep footage longer.',
      h1: 'How long can cameras record? Storage math',
      lead: 'Retention depends mainly on the camera’s bitrate (data per second), not just resolution. Know the bitrate and you know how many TB you need.',
      secs: [
        { h: 'The formula', p: ['Storage per day (GB) ≈ bitrate (Mbps) × 10.8. A 1 Mbps camera recording continuously uses about 10.8 GB per day, about 324 GB per 30 days.'],
          ul: ['1080p H.265: usually 1 – 2 Mbps → 11 – 22 GB per day.', '1080p H.264: about 2 – 4 Mbps.', '2K / 4MP H.265: about 2 – 4 Mbps; 4K: 4 – 8 Mbps.'] },
        { h: 'Quick examples', ul: [
          '4 × 1080p H.265 (~1.5 Mbps), 24/7, 30 days: about 2 TB → 2 TB is tight, get 3 – 4 TB.',
          '8 × 2K H.265 (~3 Mbps), 15 days: about 3.9 TB → a 4 TB drive.',
          'A 64 GB card in a 1 Mbps Wi-Fi camera: about 5 – 6 days of continuous recording.'] },
        { h: 'Tips to keep footage longer', ul: [
          'Enable H.265 / H.265+ (or Smart Codec): 30 – 60% less space.',
          'Record on motion or on a schedule for quiet cameras.',
          'Lower the frame rate to 12 – 15 fps – enough for surveillance.',
          'Set a sensible bitrate cap (CBR / VBR max) on the camera.'] },
      ],
      app: 'The CCTV storage calculator on this site works from resolution, codec, FPS, camera count, hours and retention days. tCamKit for desktop reads the real bitrate, resolution and codec of a stream (Check stream) so you can size precisely; tCam Gateway deletes old recordings when they pass the retention days or the drive gets full.',
      faq: [
        ['Can I use a normal desktop hard drive?', 'Yes, but it wears out quickly under 24/7 writing. Prefer surveillance / NAS drives rated for continuous writes.'],
        ['What happens when the drive is full?', 'NVRs and recording software usually overwrite the oldest footage. Check that overwrite is enabled.'],
      ],
    },
  },
  {
    id: 'playback', topic: 'ghi-hinh', icon: 'history', date: '2026-12-20', tools: ['chuyen-danh-sach-camera'], related: ['record-pc', 'storage', 'view-pc'],
    vi: {
      slug: 'xem-lai-trich-xuat-camera', name: 'Xem lại và trích xuất video camera, đầu ghi',
      title: 'Cách xem lại camera và trích xuất video từ đầu ghi Hikvision, Dahua ra máy tính, USB | tCamKit',
      desc: 'Cách xem lại (playback) camera trên đầu ghi, điện thoại, máy tính; tải đoạn ghi ra MP4 qua RTSP, xuất ra USB; mở tệp .dav, .264; cắt đoạn gửi công an, bảo hiểm.',
      h1: 'Xem lại camera và trích xuất video từ đầu ghi',
      lead: 'Khi có sự cố, bạn cần tìm đúng khoảnh khắc và lấy đoạn video ra ngoài – nhanh và giữ nguyên chất lượng.',
      secs: [
        { h: 'Xem lại ở đâu?', ul: [
          'Trên đầu ghi: Menu › Phát lại, chọn kênh và ngày – có thanh thời gian, tua nhanh.',
          'App điện thoại (Hik-Connect, DMSS…): mục Phát lại / Playback.',
          'Phần mềm máy tính của hãng hoặc phần mềm hỗ trợ xem lại qua RTSP.'] },
        { h: 'Xem lại qua RTSP', p: ['Nhiều đầu ghi cho phép mở thẳng bản ghi bằng đường dẫn RTSP kèm thời điểm, ví dụ:'],
          code: ['Hikvision: rtsp://admin:matkhau@192.168.1.64/Streaming/tracks/101?starttime=20260131T083000Z', 'Dahua: rtsp://admin:matkhau@192.168.1.108/cam/playback?channel=1&starttime=2026_01_31_08_30_00&endtime=2026_01_31_08_35_00'],
          ul: ['Giờ trong đường dẫn tính theo đồng hồ của đầu ghi.', 'Tải về bằng cách chép nguyên luồng (không nén lại) nên nhanh và giữ chất lượng gốc.'] },
        { h: 'Xuất ra USB và mở tệp lạ', ul: [
          'Đầu ghi xuất ra USB thường là .mp4, hoặc .dav (Dahua), .264 / .h265 – VLC hoặc phần mềm hỗ trợ ffmpeg mở được.',
          'Định dạng FAT32 cho USB nếu đầu ghi không nhận; tệp lớn bị chia nhỏ.',
          'Khi gửi cho công an / bảo hiểm: giữ tệp gốc, ghi rõ kênh và giờ, chỉ cắt đoạn cần thiết (không nén lại).'] },
      ],
      app: 'tCamKit tải đoạn ghi từ đầu ghi Hikvision, Ezviz, Dahua, Imou, KBVision, Uniview qua RTSP (chuột phải ô › Tải đoạn ghi về máy). Bản ghi của tCamKit hiện trên thanh thời gian 24 giờ của tRec: bấm đúp để phát nối tiếp, tua ×2 – ×16, xem từng khung hình, Shift + kéo để xuất đoạn MP4 ghép nhiều tệp. tRec mở được cả .dav, .264.',
      faq: [
        ['Đầu ghi chỉ cho xuất .dav, gửi người khác xem thế nào?', 'Mở bằng VLC, hoặc chuyển sang MP4 bằng phần mềm có ffmpeg (chép nguyên hình, không giảm chất lượng).'],
        ['Vì sao xem lại bị lệch giờ?', 'Đồng hồ đầu ghi sai hoặc sai múi giờ. Bật đồng bộ giờ (NTP) và đặt múi giờ GMT+7.'],
      ],
    },
    en: {
      slug: 'nvr-playback-export-video', name: 'Play back and export camera / NVR video',
      title: 'How to play back cameras and export video from a Hikvision, Dahua NVR to PC or USB | tCamKit',
      desc: 'Play back cameras on the NVR, phone or PC; download clips to MP4 over RTSP, export to USB; open .dav and .264 files; trim clips for police or insurance.',
      h1: 'Playing back cameras and exporting NVR video',
      lead: 'After an incident you need to find the exact moment and get the clip out – quickly and at full quality.',
      secs: [
        { h: 'Where to play back', ul: [
          'On the NVR: Menu › Playback, pick channel and date – with a timeline and fast-forward.',
          'Phone apps (Hik-Connect, DMSS…): Playback.',
          'Vendor desktop software or software that supports RTSP playback.'] },
        { h: 'Playback over RTSP', p: ['Many NVRs let you open a recording directly with an RTSP URL plus a time, for example:'],
          code: ['Hikvision: rtsp://admin:password@192.168.1.64/Streaming/tracks/101?starttime=20260131T083000Z', 'Dahua: rtsp://admin:password@192.168.1.108/cam/playback?channel=1&starttime=2026_01_31_08_30_00&endtime=2026_01_31_08_35_00'],
          ul: ['Times in the URL follow the NVR’s clock.', 'Downloading by stream copy (no re-encoding) is fast and keeps original quality.'] },
        { h: 'USB export and odd file types', ul: [
          'NVR USB exports are usually .mp4, or .dav (Dahua), .264 / .h265 – VLC or ffmpeg-based software opens them.',
          'Format the USB stick as FAT32 if the NVR doesn’t see it; large files get split.',
          'For police / insurance: keep the original file, note channel and time, trim only what is needed (no re-encoding).'] },
      ],
      app: 'tCamKit downloads clips from Hikvision, Ezviz, Dahua, Imou, Uniview NVRs over RTSP (right-click a tile › Download clip). tCamKit’s own recordings appear on tRec’s 24-hour timeline: double-click to play back to back, ×2 – ×16 fast-forward, frame by frame, Shift + drag to export one MP4 from several files. tRec also opens .dav and .264.',
      faq: [
        ['My NVR only exports .dav – how do I share it?', 'Open it in VLC, or convert to MP4 with ffmpeg-based software (stream copy, no quality loss).'],
        ['Why is the playback time off?', 'The NVR clock or time zone is wrong. Enable time sync (NTP) and set the right time zone.'],
      ],
    },
  },
  {
    id: 'ptz', topic: 'xem-camera', icon: 'move', date: '2026-12-20', tools: [], related: ['onvif', 'view-pc'],
    vi: {
      slug: 'dieu-khien-camera-ptz', name: 'Điều khiển camera xoay PTZ và vị trí đặt trước',
      title: 'Điều khiển camera xoay PTZ trên máy tính: xoay, zoom, vị trí đặt trước (preset) qua ONVIF | tCamKit',
      desc: 'Camera PTZ là gì, cách điều khiển xoay, nghiêng, zoom trên máy tính qua ONVIF, lưu và gọi vị trí đặt trước (preset), tuần tra và lưu ý với camera wifi xoay 360°.',
      h1: 'Điều khiển camera xoay PTZ và vị trí đặt trước',
      lead: 'PTZ là Pan – Tilt – Zoom: xoay ngang, nghiêng lên xuống và phóng to. Từ camera wifi xoay 360° trong nhà đến speed dome ngoài trời đều điều khiển được từ máy tính nếu hỗ trợ ONVIF.',
      secs: [
        { h: 'Điều khiển trên máy tính', ul: [
          'Phần mềm của hãng hoặc phần mềm hỗ trợ ONVIF PTZ.',
          'Giữ nút hướng để quay, thả để dừng; tốc độ chậm giúp canh khung hình chính xác.',
          'Zoom quang học (camera có ống kính zoom) khác zoom số (chỉ phóng to ảnh).'] },
        { h: 'Vị trí đặt trước (preset)', p: ['Preset lưu một góc quay + mức zoom (VD: Cổng, Bãi xe, Quầy thu ngân). Một chạm là camera quay về đúng chỗ – rất tiện khi có sự cố.'],
          ul: ['Lưu preset sau khi canh xong góc.', 'Đặt tên dễ nhớ; nhiều đầu ghi dùng preset để tuần tra tự động.'] },
        { h: 'Lưu ý', ul: [
          'Camera wifi xoay 360° (Tapo, Imou, Ezviz…) cần bật ONVIF / tài khoản camera; một số dòng chỉ điều khiển được trong app.',
          'Camera PTZ gắn sau đầu ghi: điều khiển qua đầu ghi theo từng kênh.',
          'Không nên để camera quay liên tục ngày đêm – mau mòn mô tơ.'] },
      ],
      app: 'Trong lưới tLive của tCamKit, chuột phải ô › Điều khiển PTZ: 8 hướng, zoom, tốc độ, gọi / lưu vị trí đặt trước; dùng phím mũi tên, + / − khi bảng đang chọn. Bảng không chặn – vẫn xem các ô khác. Có cả lệnh --ptz cho script.',
      faq: [
        ['Vì sao không điều khiển được camera xoay?', 'Camera chưa bật ONVIF, tài khoản không có quyền PTZ, hoặc dòng đó chỉ điều khiển qua app của hãng.'],
        ['Preset có bị mất khi mất điện không?', 'Không, preset lưu trên camera. Nhưng camera rẻ đôi khi lệch góc sau khi tự hiệu chỉnh – kiểm tra lại sau khi mất điện.'],
      ],
    },
    en: {
      slug: 'ptz-camera-control-presets', name: 'Control PTZ cameras and presets',
      title: 'Control PTZ cameras on a PC: pan, tilt, zoom and presets over ONVIF | tCamKit',
      desc: 'What a PTZ camera is, how to pan, tilt and zoom from a PC over ONVIF, save and recall presets, patrols, and notes for 360° Wi-Fi cameras.',
      h1: 'Controlling PTZ cameras and presets',
      lead: 'PTZ stands for Pan – Tilt – Zoom. From indoor 360° Wi-Fi cameras to outdoor speed domes, they can be controlled from a PC if they support ONVIF.',
      secs: [
        { h: 'Control from a PC', ul: [
          'Vendor software or any software with ONVIF PTZ.',
          'Hold a direction button to move, release to stop; slow speed helps frame precisely.',
          'Optical zoom (zoom lens) differs from digital zoom (just enlarging the image).'] },
        { h: 'Presets', p: ['A preset stores a position + zoom (e.g. Gate, Parking, Till). One tap and the camera returns to it – handy during an incident.'],
          ul: ['Save the preset once the view is framed.', 'Use memorable names; many NVRs use presets for automatic patrols.'] },
        { h: 'Notes', ul: [
          '360° Wi-Fi cameras (Tapo, Imou, Ezviz…) need ONVIF / a camera account enabled; some models can only be moved in the app.',
          'PTZ cameras behind an NVR: control them through the NVR per channel.',
          'Avoid constant 24/7 movement – it wears the motors.'] },
      ],
      app: 'In tCamKit’s tLive grid, right-click a tile › PTZ control: 8 directions, zoom, speed, recall / save presets; arrow keys and + / − when the panel is focused. The panel doesn’t block – keep watching other tiles. There is also a --ptz command for scripts.',
      faq: [
        ['Why can’t I move my PTZ camera?', 'ONVIF is off, the account lacks PTZ rights, or the model only moves in the vendor app.'],
        ['Are presets lost after a power cut?', 'No, presets live on the camera. Cheap models may drift after self-calibration – check after outages.'],
      ],
    },
  },
  {
    id: 'p2p', topic: 'xem-camera', icon: 'cctv', date: '2026-12-20', tools: ['tao-link-rtsp'], related: ['view-pc', 'rtsp', 'security'],
    vi: {
      slug: 'camera-wifi-p2p-xem-tren-may-tinh', name: 'Camera wifi giá rẻ (Yoosee, V360 Pro, iCSee…) xem trên máy tính được không?',
      title: 'Camera Yoosee, V360 Pro, iCSee, CareCam xem trên máy tính được không? Cách kiểm tra RTSP | tCamKit',
      desc: 'Camera wifi giá rẻ dùng app P2P (Yoosee, V360 Pro, iCSee, CareCam…) có xem được trên máy tính, phần mềm chung không? Cách kiểm tra RTSP / ONVIF, link Yoosee, và lưu ý khi chia sẻ mã QR.',
      h1: 'Camera wifi giá rẻ dùng app P2P có xem trên máy tính được không?',
      lead: 'Nhiều camera wifi giá rẻ chỉ hướng dẫn xem qua app điện thoại (Yoosee, V360 Pro, iCSee, CareCam…). Có dòng xem được trên máy tính bằng RTSP / ONVIF, có dòng thì không – kiểm tra vài phút là biết.',
      secs: [
        { h: 'P2P khác RTSP thế nào?', p: ['P2P (mã ID / mã QR trong app) là cách hãng nối điện thoại với camera qua máy chủ của họ – giao thức riêng, chỉ app của hãng dùng được. RTSP / ONVIF là chuẩn mở – phần mềm nào cũng dùng được trong mạng nội bộ. Phần mềm chung chỉ xem được camera có RTSP / ONVIF.'] },
        { h: 'Kiểm tra camera có RTSP không', ol: [
          'Cho máy tính và camera cùng wifi.',
          'Dò camera bằng phần mềm (tScan của tCamKit) – tìm dòng có địa chỉ MAC trùng với MAC trong app.',
          'Xem cổng đang mở: có 554 (RTSP) hoặc ONVIF (thường 80, 5000, 8899) là có hy vọng; chỉ có cổng lạ là thường chỉ xem qua app.',
          'Thử “Lấy từ ONVIF” hoặc mẫu đường dẫn của hãng.'] },
        { h: 'Một số dòng phổ biến', ul: [
          'Yoosee: thường có RTSP – rtsp://admin:<mật khẩu thiết bị>@IP:554/onvif1 (luồng phụ /onvif2). Mật khẩu là mật khẩu thiết bị đặt trong app, không phải mật khẩu tài khoản.',
          'iCSee / XMeye: nhiều dòng có RTSP / ONVIF; đường dẫn chứa tài khoản (user=…&password=…).',
          'V360 Pro, CareCam và nhiều dòng giá rẻ khác: phần lớn chỉ xem qua app; một số đời có ONVIF – cần dò để biết.',
          'Camera dùng pin / 4G: hầu như không có RTSP vì ngủ để tiết kiệm pin.'] },
        { h: 'Cẩn thận với mã QR chia sẻ', p: ['Mã QR “chia sẻ thiết bị” trong app cho phép người khác thêm camera vào tài khoản của họ. Không đăng ảnh mã QR lên mạng, nhóm chat; nếu lỡ gửi, bấm làm mới mã và xoá người lạ trong danh sách chia sẻ. Phần mềm xem chung không dùng được mã này.'] },
      ],
      app: 'tScan của tCamKit hiện cổng đang mở, MAC, cách tìm thấy (ONVIF / SADP / DHIP / quét cổng) để biết camera có xem được không; hãng Yoosee, CamHi, XMeye có sẵn mẫu đường dẫn. Camera chỉ có P2P thì tCamKit không xem được – tCamKit không dịch ngược giao thức riêng của hãng.',
      faq: [
        ['Mua camera mới để xem chung trên máy tính thì chọn gì?', 'Chọn dòng ghi rõ hỗ trợ RTSP hoặc ONVIF (Tapo, Reolink, Ezviz, Imou, Hikvision, Dahua, VIGI…). Xem trang Gợi ý chọn camera.'],
        ['Có phần mềm nào xem được camera chỉ-P2P trên máy tính?', 'Thường chỉ có app / phần mềm PC chính thức của hãng (nếu hãng làm). Tránh phần mềm lạ đòi tài khoản app của bạn.'],
      ],
    },
    en: {
      slug: 'p2p-wifi-camera-on-pc-yoosee-v360', name: 'Can budget Wi-Fi cameras (Yoosee, V360 Pro, iCSee…) be viewed on a PC?',
      title: 'Can Yoosee, V360 Pro, iCSee, CareCam cameras be viewed on a PC? How to check for RTSP | tCamKit',
      desc: 'Can budget P2P Wi-Fi cameras (Yoosee, V360 Pro, iCSee, CareCam…) be viewed on a PC or in multi-brand software? How to check for RTSP / ONVIF, the Yoosee URL, and a warning about share QR codes.',
      h1: 'Can budget P2P Wi-Fi cameras be viewed on a PC?',
      lead: 'Many budget Wi-Fi cameras only document viewing in a phone app (Yoosee, V360 Pro, iCSee, CareCam…). Some can be viewed on a PC over RTSP / ONVIF, some cannot – a few minutes of checking tells you which.',
      secs: [
        { h: 'P2P vs RTSP', p: ['P2P (the ID / QR code in the app) is how the vendor connects your phone to the camera through its servers – a private protocol only its app speaks. RTSP / ONVIF are open standards any software can use on the local network. Multi-brand software can only show RTSP / ONVIF cameras.'] },
        { h: 'Check whether the camera has RTSP', ol: [
          'Put the PC on the same Wi-Fi as the camera.',
          'Scan with discovery software (tCamKit’s tScan) – find the row whose MAC matches the MAC in the app.',
          'Look at open ports: 554 (RTSP) or ONVIF (often 80, 5000, 8899) is promising; only unusual ports usually means app-only.',
          'Try “Get from ONVIF” or the brand’s URL pattern.'] },
        { h: 'Popular lines', ul: [
          'Yoosee: usually has RTSP – rtsp://admin:<device password>@IP:554/onvif1 (sub stream /onvif2). Use the device password set in the app, not the account password.',
          'iCSee / XMeye: many models have RTSP / ONVIF; the URL carries the login (user=…&password=…).',
          'V360 Pro, CareCam and many other budget lines: mostly app-only; some revisions have ONVIF – scan to find out.',
          'Battery / 4G cameras: almost never RTSP, as they sleep to save power.'] },
        { h: 'Be careful with share QR codes', p: ['A “share device” QR code lets someone add your camera to their account. Never post it online or in group chats; if you did, refresh the code and remove strangers from the share list. Multi-brand software cannot use these codes anyway.'] },
      ],
      app: 'tCamKit’s tScan shows open ports, MAC and how each device was found (ONVIF / SADP / DHIP / port scan) so you know if a camera can be viewed; Yoosee, CamHi and XMeye URL patterns are built in. App-only P2P cameras cannot be shown – tCamKit does not reverse-engineer vendors’ private protocols.',
      faq: [
        ['Buying new cameras to view on a PC – what to look for?', 'Models that state RTSP or ONVIF support (Tapo, Reolink, Ezviz, Imou, Hikvision, Dahua, VIGI…). See the camera buying guide.'],
        ['Is there software that shows P2P-only cameras on a PC?', 'Usually only the vendor’s own app / PC client, if they make one. Avoid unknown software asking for your app account.'],
      ],
    },
  },
  {
    id: 'security', topic: 'an-toan', icon: 'lock-keyhole', date: '2026-12-20', tools: [], related: ['remote', 'find-ip', 'p2p'],
    vi: {
      slug: 'bao-mat-camera', name: 'Bảo mật camera giám sát: 10 việc nên làm',
      title: 'Bảo mật camera giám sát: 10 việc nên làm để camera không bị xem trộm, hack | tCamKit',
      desc: 'Hướng dẫn bảo mật camera và đầu ghi: đổi mật khẩu, cập nhật firmware, không mở cổng, tắt UPnP, tách mạng camera, cẩn thận mã QR chia sẻ, phần mềm lưu mật khẩu mã hóa.',
      h1: 'Bảo mật camera giám sát: 10 việc nên làm',
      lead: 'Camera nhìn vào nhà, cửa hàng của bạn – lộ ra ngoài là lộ đời tư. Phần lớn vụ camera bị xem trộm đến từ mật khẩu yếu, cổng mở ra Internet và firmware cũ.',
      secs: [
        { h: '10 việc nên làm', ol: [
          'Đổi mật khẩu mặc định ngay khi lắp; mỗi thiết bị một mật khẩu dài, không dùng lại mật khẩu email.',
          'Tạo tài khoản riêng (chỉ xem) cho người nhà, nhân viên, phần mềm – không đưa tài khoản admin.',
          'Cập nhật firmware camera, đầu ghi định kỳ 3 – 6 tháng.',
          'Không mở cổng camera / đầu ghi ra Internet; tắt UPnP trên router.',
          'Xem từ xa bằng app chính hãng hoặc VPN.',
          'Tách camera sang wifi khách / VLAN riêng nếu router hỗ trợ.',
          'Không đăng ảnh mã QR, ID thiết bị, đường dẫn có mật khẩu lên mạng xã hội, nhóm chat.',
          'Kiểm tra định kỳ danh sách người được chia sẻ trong app, xoá người không còn cần.',
          'Bật đồng bộ giờ, nhật ký đăng nhập; chú ý cảnh báo đăng nhập lạ.',
          'Dùng phần mềm xem lưu mật khẩu mã hóa, không lưu chữ thường trong tệp.'] },
        { h: 'Dấu hiệu camera có thể đã bị truy cập lạ', ul: [
          'Camera tự xoay, đèn hồng ngoại bật tắt bất thường, có tiếng lạ phát ra.',
          'Không đăng nhập được dù không đổi mật khẩu.',
          'App báo thiết bị được chia sẻ cho người lạ, hoặc nhật ký có IP lạ.'],
          p: ['Khi đó: khôi phục cài đặt gốc, cập nhật firmware, đặt mật khẩu mới, kiểm tra router (đổi mật khẩu quản trị router).'] },
        { h: 'Tôn trọng quyền riêng tư', p: ['Chỉ xem camera bạn sở hữu hoặc được phép truy cập; tránh quay vào khu vực riêng tư của người khác (nhà vệ sinh, phòng ngủ nhân viên, nhà hàng xóm) và thông báo có camera ở nơi làm việc, cửa hàng.'] },
      ],
      app: 'tCamKit mã hóa toàn bộ danh sách camera (tên, địa chỉ, tài khoản, mật khẩu) bằng ChaCha20-Poly1305 gắn với máy của bạn; mật khẩu không hiện lại ở bất cứ đâu, xuất danh sách không kèm mật khẩu, sao lưu sang máy khác bằng tệp .tccbak có mật khẩu riêng. tScan chỉ đọc – không thử mật khẩu.',
      faq: [
        ['Camera bị hack có thể làm gì?', 'Xem và nghe trộm, xoá bản ghi, biến camera thành công cụ tấn công mạng khác (botnet). Vì vậy đừng mở cổng và luôn cập nhật firmware.'],
        ['Đổi mật khẩu camera xong app không xem được?', 'Vào app chọn thiết bị và nhập mật khẩu mới; phần mềm xem trên máy tính cũng cần sửa lại mật khẩu.'],
      ],
    },
    en: {
      slug: 'security-camera-security-tips', name: 'Security camera security: 10 things to do',
      title: 'Security camera security: 10 things to do so your cameras aren’t spied on or hacked | tCamKit',
      desc: 'How to secure cameras and NVRs: change passwords, update firmware, don’t forward ports, turn off UPnP, isolate the camera network, guard share QR codes, use software that encrypts passwords.',
      h1: 'Security camera security: 10 things to do',
      lead: 'Cameras look into your home and business – exposing them exposes your private life. Most camera break-ins come from weak passwords, ports open to the Internet and old firmware.',
      secs: [
        { h: '10 things to do', ol: [
          'Change default passwords at install; a long, unique password per device, never your email password.',
          'Create separate (view-only) accounts for family, staff and software – don’t hand out admin.',
          'Update camera and NVR firmware every 3 – 6 months.',
          'Don’t forward camera / NVR ports to the Internet; turn off UPnP on the router.',
          'View remotely through the official app or a VPN.',
          'Put cameras on a guest Wi-Fi / separate VLAN if your router supports it.',
          'Never post QR codes, device IDs or URLs with passwords on social media or group chats.',
          'Review the app’s share list regularly and remove people who no longer need access.',
          'Enable time sync and login logs; watch for unknown login alerts.',
          'Use viewing software that encrypts stored passwords rather than keeping them in plain text.'] },
        { h: 'Signs someone else may be watching', ul: [
          'The camera moves by itself, IR lights switch oddly, strange sounds come out.',
          'You can’t log in although you didn’t change the password.',
          'The app shows the device shared with strangers, or logs show unknown IPs.'],
          p: ['Then: factory reset, update firmware, set a new password, and check the router (change its admin password).'] },
        { h: 'Respect privacy', p: ['Only view cameras you own or are allowed to access; avoid pointing at others’ private spaces (bathrooms, staff rooms, neighbours’ homes) and put up notices where cameras record staff or customers.'] },
      ],
      app: 'tCamKit encrypts the whole camera list (names, addresses, users, passwords) with ChaCha20-Poly1305 bound to your computer; passwords are never shown again, list exports never include them, and moving to another PC uses a .tccbak file protected by its own password. tScan is read-only – it never tries passwords.',
      faq: [
        ['What can a hacked camera be used for?', 'Spying, deleting recordings, or turning it into an attack tool (botnet). That is why you should never forward ports and should keep firmware updated.'],
        ['After changing the camera password the app stopped working?', 'Select the device in the app and enter the new password; desktop viewing software needs the new password too.'],
      ],
    },
  },
  {
    id: 'lag', topic: 'xem-camera', icon: 'refresh-cw', date: '2026-12-21', tools: [], related: ['many-cams', 'view-pc', 'remote'],
    vi: {
      slug: 'camera-bi-giat-lag-mat-ket-noi', name: 'Camera bị giật, lag, mất kết nối: cách xử lý',
      title: 'Camera bị giật, lag, chậm, mất kết nối: nguyên nhân và cách xử lý | tCamKit',
      desc: 'Vì sao camera xem bị giật, trễ vài giây, hay mất kết nối, màn hình đen? Kiểm tra wifi, luồng chính / phụ, bitrate, H.265, số người xem cùng lúc, đường truyền khi xem từ xa.',
      h1: 'Camera bị giật, lag, mất kết nối: nguyên nhân và cách xử lý',
      lead: 'Hình đứng hình, trễ vài giây hay chập chờn lúc có lúc không thường đến từ vài nguyên nhân quen thuộc. Kiểm tra lần lượt dưới đây là tìm ra chỗ nghẽn.',
      secs: [
        { h: 'Biết đúng triệu chứng trước', ul: [
          'Giật, đứng hình rồi chạy tiếp: thiếu băng thông (wifi yếu, đường truyền chậm) hoặc máy giải mã không kịp.',
          'Trễ đều vài giây nhưng mượt: bình thường với luồng phát qua mạng; trễ quá 3 – 5 giây thì giảm khung hình / dùng luồng phụ.',
          'Mất hẳn rồi tự có lại: camera khởi động lại (nguồn yếu, quá nóng), wifi rớt, hoặc camera đổi IP.',
          'Báo sai mật khẩu dù không đổi: camera tạm khoá do nhập sai nhiều lần, hoặc có máy khác đang dùng mật khẩu cũ.'] },
        { h: 'Camera wifi: sóng và nguồn', ul: [
          'Xem mức sóng trong app của hãng; dưới 2 vạch thì dời router, thêm bộ phát mesh hoặc dùng camera có dây.',
          'Wifi 2,4 GHz xuyên tường tốt hơn 5 GHz; tránh đặt camera sau tường bê tông dày, gần lò vi sóng.',
          'Nguồn yếu (dây dài, củ sạc kém) làm camera tự khởi động lại, nhất là ban đêm khi bật hồng ngoại.',
          'Đặt IP cố định cho camera trong router để phần mềm xem không mất dấu sau khi camera khởi động lại.'] },
        { h: 'Luồng chính, luồng phụ và bitrate', ul: [
          'Xem lưới 4 – 16 ô nên dùng luồng phụ (720p trở xuống); chỉ ô phóng to mới cần luồng chính 2K / 4K.',
          'Bitrate luồng chính quá cao (8 – 16 Mbps) dễ nghẽn wifi; 2K H.265 thường đủ 2 – 4 Mbps.',
          'Máy tính cũ giải mã H.265 chậm: nếu một ô H.265 giật mà ô H.264 mượt, đổi luồng phụ sang H.264.',
          'Khung hình 12 – 15 hình / giây đủ cho giám sát và nhẹ hơn nhiều so với 25 – 30.'] },
        { h: 'Nhiều người xem cùng lúc, xem từ xa', ul: [
          'Mỗi camera chỉ nhận vài kết nối luồng cùng lúc; app điện thoại, đầu ghi, phần mềm máy tính đều tính – tắt bớt nơi không xem.',
          'Xem từ xa dùng tốc độ tải lên (upload) của mạng nhà – thường nhỏ hơn nhiều tốc độ tải xuống. Xem luồng phụ khi ở ngoài.',
          'Đầu ghi xem nhiều kênh từ xa: giới hạn băng thông ra ngoài của đầu ghi cũng làm giật.'] },
      ],
      app: 'Lưới tLive của tCamKit tự dùng luồng phụ khi xem nhiều ô và luồng chính khi phóng to (bật Luồng chính riêng từng ô bằng chuột phải); góc dưới mỗi ô ghi đường kết nối · chuẩn nén · độ phân giải · FPS để biết ngay ô nào nặng. Mất kết nối thì tự nối lại; sai mật khẩu chờ 60 giây mới thử lại để camera không khoá tài khoản; Tổng quan cho biết thiết bị nào đang không kết nối được.',
      faq: [
        ['Xem camera trễ bao nhiêu giây là bình thường?', 'Khoảng 0,5 – 2 giây với luồng RTSP trong mạng nhà; qua app đám mây có thể 2 – 5 giây. Trễ lâu hơn thường do mạng nghẽn.'],
        ['Camera ban ngày mượt, ban đêm giật?', 'Ban đêm ảnh nhiễu hạt nên bitrate tăng, cộng thêm hồng ngoại tốn điện – kiểm tra nguồn, đặt bitrate trần, giảm khung hình.'],
      ],
    },
    en: {
      slug: 'camera-lag-choppy-disconnect-fix', name: 'Camera lag, choppy video, disconnects: fixes',
      title: 'Security camera lagging, choppy or disconnecting: causes and fixes | tCamKit',
      desc: 'Why camera video stutters, lags a few seconds, drops out or goes black: check Wi-Fi, main vs sub stream, bitrate, H.265, how many viewers connect at once, and remote upload speed.',
      h1: 'Camera lag, choppy video and disconnects: causes and fixes',
      lead: 'Freezing, seconds of delay or a feed that comes and goes usually comes down to a few familiar causes. Work through the checks below to find the bottleneck.',
      secs: [
        { h: 'Pin down the symptom first', ul: [
          'Stutters, freezes then continues: not enough bandwidth (weak Wi-Fi, slow link) or the PC cannot decode fast enough.',
          'A steady delay of a few seconds but smooth: normal for network streams; over 3 – 5 seconds, lower the frame rate / use the sub stream.',
          'Drops out completely then returns: the camera rebooted (weak power, overheating), Wi-Fi dropped, or its IP changed.',
          'Wrong password though nothing changed: the camera locked itself after failed logins, or another device still uses the old password.'] },
        { h: 'Wi-Fi cameras: signal and power', ul: [
          'Check signal strength in the vendor app; under 2 bars, move the router, add a mesh node or use a wired camera.',
          '2.4 GHz Wi-Fi goes through walls better than 5 GHz; avoid thick concrete walls and microwaves.',
          'Weak power (long cables, poor adapters) makes cameras reboot, especially at night with infrared on.',
          'Give cameras fixed IPs in the router so viewing software doesn’t lose them after a reboot.'] },
        { h: 'Main stream, sub stream and bitrate', ul: [
          'For 4 – 16 tile grids use sub streams (720p or less); only an enlarged tile needs the 2K / 4K main stream.',
          'A very high main-stream bitrate (8 – 16 Mbps) chokes Wi-Fi; 2K H.265 is usually fine at 2 – 4 Mbps.',
          'Old PCs decode H.265 slowly: if H.265 tiles stutter but H.264 ones are smooth, switch the sub stream to H.264.',
          '12 – 15 fps is enough for surveillance and much lighter than 25 – 30.'] },
        { h: 'Several viewers, remote viewing', ul: [
          'Each camera accepts only a few simultaneous stream connections; phone apps, NVRs and PC software all count – close the ones not in use.',
          'Remote viewing uses your home upload speed – usually far below download. Watch sub streams when away.',
          'NVRs viewed remotely: the NVR’s own outbound bandwidth limit also causes stutter.'] },
      ],
      app: 'tCamKit’s tLive grid uses sub streams for multi-tile views and main streams when enlarged (turn on Main stream per tile with a right-click); each tile shows path · codec · resolution · FPS so you see at once which tile is heavy. Lost connections reconnect automatically; a wrong password waits 60 seconds before retrying so the camera doesn’t lock the account; Overview shows which devices are unreachable.',
      faq: [
        ['How much delay is normal?', 'About 0.5 – 2 seconds for RTSP on your home network; 2 – 5 seconds through a cloud app. More usually means congestion.'],
        ['Smooth by day, choppy at night?', 'Night images are noisy so bitrate rises, and infrared draws more power – check the power supply, cap the bitrate, lower the frame rate.'],
      ],
    },
  },
  {
    id: 'nvr-channels', topic: 'ket-noi', icon: 'list', date: '2026-12-21', tools: ['tao-link-rtsp', 'chuyen-danh-sach-camera'], related: ['rtsp', 'onvif', 'find-ip'],
    vi: {
      slug: 'xem-tat-ca-kenh-dau-ghi', name: 'Xem đủ mọi kênh của đầu ghi',
      title: 'Xem tất cả kênh camera của đầu ghi Hikvision, Dahua trên máy tính: dò kênh, tên kênh | tCamKit',
      desc: 'Kết nối đầu ghi mà chỉ xem được kênh 1? Cách đầu ghi đánh số kênh, link RTSP từng kênh, dò kênh có camera, lấy tên kênh từ đầu ghi và ẩn kênh trống.',
      h1: 'Xem đủ mọi kênh của đầu ghi trên máy tính',
      lead: 'Đầu ghi 4, 8, 16 kênh có một địa chỉ IP nhưng mỗi kênh là một luồng riêng. Nhập IP đầu ghi vào phần mềm xem mà chỉ thấy kênh 1 là vì chưa khai báo các kênh còn lại.',
      secs: [
        { h: 'Đầu ghi đánh số kênh thế nào?', ul: [
          'Hikvision / HiLook: kênh N luồng chính là /Streaming/Channels/N01, luồng phụ N02 (kênh 1 = 101, kênh 12 = 1201).',
          'Dahua / KBVision / Imou: /cam/realmonitor?channel=N&subtype=0 (chính) hoặc subtype=1 (phụ).',
          'Đầu ghi có camera IP gắn vào cổng PoE hoặc thêm qua mạng: số kênh theo thứ tự trong danh sách camera của đầu ghi, không phải theo cổng.',
          'Kênh chưa gắn camera vẫn có số, chỉ là không có hình.'] },
        { h: 'Dò xem kênh nào có camera', p: ['Cách nhanh nhất là hỏi thẳng đầu ghi: Hikvision có danh sách kênh qua ISAPI, Dahua qua CGI, đầu ghi ONVIF trả về danh sách nguồn video – kèm luôn tên kênh đã đặt trên đầu ghi (Cổng trước, Kho…). Đầu ghi không trả lời thì thử mở luồng phụ từng kênh: kênh nào có hình là kênh đang dùng.'] },
        { h: 'Sắp xếp cho dễ xem', ul: [
          'Ẩn kênh trống để lưới không có ô đen.',
          'Đặt tên kênh rõ ràng; nhiều đầu ghi thì nhóm theo địa điểm.',
          'Xem tất cả kênh của một đầu ghi trên một trang; nhiều hơn 16 kênh thì chia trang hoặc tự xoay trang.',
          'Tài khoản dùng để xem nên là tài khoản riêng chỉ có quyền xem trực tiếp / xem lại.'] },
      ],
      app: 'Trong tCamKit, thêm đầu ghi một lần rồi bấm Dò kênh: app hỏi Hikvision ISAPI, Dahua CGI hoặc ONVIF để lấy số kênh và tên kênh, không được thì thử luồng từng kênh và ẩn kênh trống. Cây thiết bị hiện từng kênh; chuột phải để chọn kênh hiển thị, đổi tên, ẩn kênh, xem tất cả kênh hoặc ghi cả đầu ghi. Đã có danh sách thiết bị trong SmartPSS / DSS thì nhập tệp .xml để khỏi gõ lại.',
      faq: [
        ['Đầu ghi 8 kênh nhưng gắn thêm camera IP có được không?', 'Tuỳ đầu ghi: nhiều đầu ghi lai (XVR) cho thêm vài kênh IP ngoài số kênh analog. Kênh thêm có số tiếp theo trong danh sách.'],
        ['Có cần mở cổng cho từng kênh không?', 'Không. Mọi kênh đi chung cổng RTSP (thường 554) của đầu ghi; khác nhau ở đường dẫn.'],
      ],
    },
    en: {
      slug: 'view-all-nvr-channels', name: 'View every channel of your NVR',
      title: 'View all channels of a Hikvision, Dahua NVR on a PC: channel detection and names | tCamKit',
      desc: 'Connected the NVR but only see channel 1? How NVRs number channels, the RTSP URL per channel, detecting which channels have cameras, reading channel names and hiding empty ones.',
      h1: 'View every channel of your NVR on a PC',
      lead: 'A 4, 8 or 16-channel NVR has one IP address, but each channel is a separate stream. If viewing software only shows channel 1, the other channels simply haven’t been set up.',
      secs: [
        { h: 'How NVRs number channels', ul: [
          'Hikvision / HiLook: channel N main stream is /Streaming/Channels/N01, sub stream N02 (channel 1 = 101, channel 12 = 1201).',
          'Dahua / Amcrest / Imou: /cam/realmonitor?channel=N&subtype=0 (main) or subtype=1 (sub).',
          'IP cameras on PoE ports or added over the network: numbered by their order in the NVR’s camera list, not by port.',
          'Channels without a camera still exist – they just have no video.'] },
        { h: 'Find which channels have cameras', p: ['The fastest way is to ask the NVR: Hikvision lists channels over ISAPI, Dahua over CGI, ONVIF NVRs report their video sources – including the channel names set on the NVR (Front gate, Store…). If the NVR doesn’t answer, open each channel’s sub stream: channels with video are in use.'] },
        { h: 'Organize for easy viewing', ul: [
          'Hide empty channels so the grid has no black tiles.',
          'Give channels clear names; with several NVRs, group them by site.',
          'Show all channels of one NVR on one page; over 16 channels, use pages or an automatic page tour.',
          'Use a dedicated account with live view / playback rights only.'] },
      ],
      app: 'In tCamKit, add the NVR once and click Detect channels: the app asks Hikvision ISAPI, Dahua CGI or ONVIF for the channel count and names, otherwise tries each channel’s stream and hides empty ones. The device tree lists each channel; right-click to choose visible channels, rename or hide them, view all channels or record the whole NVR. Already have the device list in SmartPSS / DSS? Import its .xml file instead of retyping.',
      faq: [
        ['Can an 8-channel NVR take extra IP cameras?', 'Depends on the model: many hybrid recorders (XVR) add a few IP channels on top of the analog ones, numbered after them.'],
        ['Do I need to forward a port per channel?', 'No. All channels share the NVR’s RTSP port (usually 554); only the path differs.'],
      ],
    },
  },
  {
    id: 'motion-alert', topic: 'ghi-hinh', icon: 'triangle-alert', date: '2026-12-21', tools: [], related: ['cam-alerts', 'record-pc', 'storage'],
    vi: {
      slug: 'canh-bao-chuyen-dong-telegram', name: 'Phát hiện chuyển động & cảnh báo qua Telegram',
      title: 'Phát hiện chuyển động camera và gửi cảnh báo kèm ảnh qua Telegram, ghi hình khi có người | tCamKit',
      desc: 'Cách camera phát hiện chuyển động, cài đặt độ nhạy và vùng để bớt báo nhầm, ghi hình khi có chuyển động, gửi ảnh cảnh báo về Telegram bằng bot riêng của bạn.',
      h1: 'Phát hiện chuyển động và cảnh báo qua Telegram',
      lead: 'Không ai ngồi xem camera cả ngày. Phát hiện chuyển động giúp chỉ ghi khi có chuyện và báo ngay về điện thoại kèm ảnh – miễn là cài đúng để không bị báo nhầm liên tục.',
      secs: [
        { h: 'Camera phát hiện chuyển động thế nào?', ul: [
          'Cách phổ biến: so sánh từng khung hình với khung trước – nhiều điểm ảnh thay đổi là có chuyển động.',
          'Camera / đầu ghi đời mới có nhận dạng người, xe (AI) – ít báo nhầm hơn nhiều.',
          'Phần mềm trên máy tính cũng làm được trên luồng phụ thu nhỏ – nhẹ máy, không phụ thuộc hãng camera.'] },
        { h: 'Bớt báo nhầm', ul: [
          'Mưa, lá cây lay, đèn xe quét, côn trùng bay sát ống kính ban đêm, lúc camera chuyển hồng ngoại là nguyên nhân hay gặp.',
          'Giảm độ nhạy từng bước, tới khi người đi qua vẫn báo mà cây lay thì không.',
          'Đặt thời gian chờ giữa 2 lần báo (VD 2 phút) để một người đi qua không thành hàng chục tin.',
          'Chỉ báo theo lịch (giờ đóng cửa, ban đêm) nếu ban ngày người qua lại thường xuyên.'] },
        { h: 'Cảnh báo qua Telegram', ol: [
          'Trong Telegram, nhắn @BotFather › /newbot để tạo bot riêng và nhận token (giữ bí mật như mật khẩu).',
          'Nhắn một tin bất kỳ cho bot vừa tạo, rồi lấy mã cuộc trò chuyện (chat id) của bạn – hoặc thêm bot vào nhóm gia đình để cả nhà cùng nhận.',
          'Nhập token và chat id vào phần mềm, gửi thử một tin.',
          'Mỗi lần có chuyển động, bot gửi ảnh chụp lúc đó kèm tên camera và giờ.'] },
        { h: 'Ghi khi có chuyển động', p: ['Thay vì ghi liên tục, chỉ ghi khi có chuyển động và thêm khoảng một phút sau đó – ổ cứng lưu được lâu hơn nhiều lần, xem lại cũng nhanh vì chỉ có đoạn có chuyện. Vị trí quan trọng (cửa ra vào, quầy thu ngân) vẫn nên ghi liên tục.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli --gateway) chạy trên máy luôn bật, kể cả Raspberry Pi: phát hiện chuyển động trên luồng phụ cho từng kênh (độ nhạy chỉnh được), chụp ảnh và gửi Telegram bằng bot của bạn, thời gian chờ giữa 2 lần báo, ghi luôn / theo lịch / chỉ khi có chuyển động. Token Telegram được mã hóa, không ghi ra nhật ký; ảnh chụp hiện trên thanh thời gian tRec để xem lại đúng lúc.',
      faq: [
        ['Cảnh báo Telegram có tốn phí không?', 'Không. Bot Telegram miễn phí; ảnh gửi đi chỉ tốn chút dung lượng mạng của máy chạy phần mềm.'],
        ['Camera đã có báo chuyển động trong app hãng, cần gì thêm?', 'App hãng đủ dùng với một hãng. Gom nhiều hãng vào một kênh báo, ảnh nhận về một chỗ, ghi theo chuyển động lên ổ cứng của bạn thì cần phần mềm chung.'],
      ],
    },
    en: {
      slug: 'motion-alerts-telegram', name: 'Motion detection & Telegram alerts',
      title: 'Camera motion detection with photo alerts on Telegram and motion-triggered recording | tCamKit',
      desc: 'How cameras detect motion, tuning sensitivity and zones to cut false alarms, recording only on motion, and sending photo alerts to Telegram with your own bot.',
      h1: 'Motion detection and Telegram alerts',
      lead: 'Nobody watches cameras all day. Motion detection records only when something happens and alerts your phone with a photo – as long as it’s tuned so it doesn’t cry wolf.',
      secs: [
        { h: 'How cameras detect motion', ul: [
          'The common way: compare each frame with the previous one – many changed pixels means motion.',
          'Newer cameras / NVRs add person and vehicle detection (AI) – far fewer false alarms.',
          'PC software can do it too, on a scaled-down sub stream – light on CPU and brand-independent.'] },
        { h: 'Cutting false alarms', ul: [
          'Rain, swaying trees, sweeping headlights, insects near the lens at night and the infrared switch are the usual culprits.',
          'Lower sensitivity step by step until a person walking past still triggers but trees don’t.',
          'Set a cooldown between alerts (e.g. 2 minutes) so one visitor isn’t dozens of messages.',
          'Alert only on a schedule (closing hours, night) where daytime traffic is constant.'] },
        { h: 'Alerts on Telegram', ol: [
          'In Telegram, message @BotFather › /newbot to create your own bot and get its token (keep it secret like a password).',
          'Send any message to the new bot, then get your chat id – or add the bot to a family group so everyone gets alerts.',
          'Enter the token and chat id in the software and send a test message.',
          'On motion, the bot sends a snapshot with the camera name and time.'] },
        { h: 'Record on motion', p: ['Instead of recording continuously, record only on motion plus about a minute after – the drive lasts many times longer and playback is quick because only eventful parts exist. Key spots (entrances, tills) should still record continuously.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli --gateway) runs on an always-on box, even a Raspberry Pi: motion detection on each channel’s sub stream (adjustable sensitivity), a snapshot sent to Telegram with your own bot, a cooldown between alerts, and continuous / scheduled / motion-only recording. The Telegram token is encrypted and never logged; snapshots appear on tRec’s timeline so you can jump to the moment.',
      faq: [
        ['Do Telegram alerts cost anything?', 'No. Telegram bots are free; photos only use a little bandwidth on the machine running the software.'],
        ['My camera app already sends motion alerts – why more?', 'The vendor app is fine for one brand. To put several brands into one alert channel, keep photos in one place and record motion to your own drive, you need brand-independent software.'],
      ],
    },
  },
  {
    id: 'multi-site', topic: 'an-toan', icon: 'layout-grid', date: '2026-12-21', tools: [], related: ['remote', 'nvr-channels', 'security'],
    vi: {
      slug: 'xem-camera-nhieu-dia-diem', name: 'Xem camera nhiều cửa hàng, chi nhánh một màn hình',
      title: 'Xem camera nhiều cửa hàng, chi nhánh, kho trên một màn hình: địa điểm, DDNS, VPN | tCamKit',
      desc: 'Chủ chuỗi cửa hàng, nhà nhiều nơi: gom camera mọi địa điểm, mọi hãng lên một màn hình, kết nối qua VPN hoặc DDNS, tự chuyển đường khi mạng đổi, theo dõi chỗ nào mất kết nối.',
      h1: 'Xem camera nhiều cửa hàng, chi nhánh trên một màn hình',
      lead: 'Có cửa hàng, kho, nhà riêng – mỗi nơi một đầu ghi, đôi khi mỗi nơi một hãng. Xem từng app một rất mất thời gian; gom về một màn hình cần sắp xếp theo địa điểm và một cách kết nối ổn định tới từng nơi.',
      secs: [
        { h: 'Sắp xếp theo địa điểm', ul: [
          'Mỗi địa điểm (cửa hàng, chi nhánh, kho, nhà) là một nhóm; bên trong là đầu ghi / camera và từng kênh.',
          'Đặt tên kênh theo vị trí thật (Quầy, Cửa sau, Bãi xe) để nhìn là biết.',
          'Bấm một địa điểm là xem mọi kênh nơi đó; xem tất cả thì dùng nhiều trang hoặc tự xoay trang.'] },
        { h: 'Kết nối tới từng nơi', ul: [
          'An toàn nhất: VPN – cài Tailscale / WireGuard trên một máy hoặc router ở mỗi nơi, máy xem tham gia cùng mạng VPN.',
          'Tên miền DDNS + mở cổng RTSP: dùng được nhưng rủi ro bị quét mật khẩu – chỉ khi không có cách khác, và dùng mật khẩu rất mạnh.',
          'Ở ngay cửa hàng thì dùng IP nội bộ cho nhanh. Phần mềm tốt nên lưu nhiều địa chỉ cho cùng thiết bị và tự chọn đường đang chạy.'] },
        { h: 'Biết ngay chỗ nào có vấn đề', ul: [
          'Một màn hình tổng quan: bao nhiêu thiết bị trực tuyến, chỗ nào mất kết nối, kênh nào đang ghi, ổ còn trống bao nhiêu.',
          'Mất kết nối cả một địa điểm thường là mất điện / mất mạng ở đó – gọi người tại chỗ kiểm tra trước khi nghĩ camera hỏng.',
          'Ghi tại chỗ (đầu ghi hoặc máy ghi) để mất mạng vẫn có bản ghi; màn hình trung tâm chỉ để xem.'] },
      ],
      app: 'tCamKit sắp thiết bị theo Địa điểm › Đầu ghi › Kênh (kéo thả để chuyển địa điểm). Mỗi thiết bị có địa chỉ chính và địa chỉ dự phòng (DDNS, IP VPN): app thử lần lượt và tự chuyển, góc ô ghi đường đang dùng LAN / VPN / WAN. Tổng quan cho biết số địa điểm, thiết bị trực tuyến, kênh đang ghi và ổ trống. Danh sách camera mọi địa điểm được mã hóa; chuyển sang máy khác bằng tệp sao lưu có mật khẩu.',
      faq: [
        ['Mỗi cửa hàng một hãng camera có gom chung được không?', 'Được, nếu đầu ghi / camera có RTSP hoặc ONVIF – hầu hết đầu ghi Hikvision, Dahua, KBVision, Uniview đều có.'],
        ['Mạng cửa hàng không có IP tĩnh, xem từ xa thế nào?', 'Dùng VPN kiểu Tailscale – không cần IP tĩnh, không cần mở cổng, chạy được cả sau CGNAT của nhà mạng.'],
      ],
    },
    en: {
      slug: 'monitor-multiple-sites', name: 'Monitor several shops / branches on one screen',
      title: 'View cameras from multiple shops, branches and warehouses on one screen: sites, DDNS, VPN | tCamKit',
      desc: 'Run several shops or properties? Put cameras from every site and brand on one screen, connect over VPN or DDNS, fail over automatically when the network changes, and spot offline sites.',
      h1: 'Monitor cameras from several shops and branches on one screen',
      lead: 'A shop, a warehouse, your home – each with its own NVR, sometimes each a different brand. Checking app after app wastes time; one screen needs site-based organisation and a reliable path to every location.',
      secs: [
        { h: 'Organise by site', ul: [
          'Each site (shop, branch, warehouse, home) is a group holding its NVRs / cameras and their channels.',
          'Name channels after real places (Till, Back door, Car park) so they are obvious at a glance.',
          'Click a site to see all its channels; for everything at once, use pages or an automatic page tour.'] },
        { h: 'Connecting to each site', ul: [
          'Safest: a VPN – Tailscale / WireGuard on a machine or router at each site, with the viewing PC on the same VPN.',
          'A DDNS name + forwarded RTSP port works but invites password scanning – only as a last resort, with a very strong password.',
          'On site, the local IP is fastest. Good software keeps several addresses per device and picks the one that works.'] },
        { h: 'See problems at once', ul: [
          'One overview: devices online, which are unreachable, channels recording, free storage.',
          'A whole site offline is usually a power or Internet cut there – ask someone on site before assuming the cameras failed.',
          'Record locally (NVR or recorder box) so footage survives network outages; the central screen is for viewing.'] },
      ],
      app: 'tCamKit organises devices as Site › NVR › Channel (drag to move between sites). Each device has a main address plus backups (DDNS, VPN IP): the app tries them in turn and switches automatically, and each tile shows the path in use – LAN / VPN / WAN. Overview shows sites, devices online, channels recording and free storage. The camera list for all sites is encrypted; move it to another PC with a password-protected backup file.',
      faq: [
        ['Can shops with different camera brands be combined?', 'Yes, if their NVRs / cameras support RTSP or ONVIF – nearly all Hikvision, Dahua, Uniview NVRs do.'],
        ['The shop has no static IP – how to view remotely?', 'Use a Tailscale-style VPN – no static IP, no port forwarding, and it works behind ISP CGNAT.'],
      ],
    },
  },
  {
    id: 'cam-alerts', topic: 'ghi-hinh', icon: 'triangle-alert', date: '2026-12-23', tools: [], related: ['motion-alert', 'playback', 'floor-plan'],
    vi: {
      slug: 'canh-bao-nguoi-xe-tu-camera', name: 'Nhận cảnh báo người, xe, vượt hàng rào từ chính camera',
      title: 'Nhận cảnh báo người, xe, vượt hàng rào ảo từ camera Hikvision, Dahua, ONVIF trên máy tính | tCamKit',
      desc: 'Camera và đầu ghi đời mới tự phát hiện chuyển động, người, xe, vượt hàng rào. Cách gom các cảnh báo đó về máy tính, đánh dấu trên thanh thời gian và ghi hình theo cảnh báo – không tốn CPU.',
      h1: 'Nhận cảnh báo người, xe, vượt hàng rào từ chính camera',
      lead: 'Camera AI ngày nay tự nhận ra người, xe, người đi qua hàng rào ảo. Thay vì để phần mềm trên máy tính phân tích lại hình (nặng máy, hay báo nhầm), hãy nghe thẳng cảnh báo camera đã phát hiện.',
      secs: [
        { h: 'Camera tự phát hiện được gì?', ul: [
          'Chuyển động (motion) – camera nào cũng có.',
          'Vượt hàng rào ảo (line crossing) và xâm nhập vùng (intrusion) – vẽ đường / vùng trên hình, chỉ báo khi có vật đi qua.',
          'Phân loại người / xe trên camera AI (Hikvision AcuSense, Dahua SMD Plus…) – lá cây, mưa, đèn xe không gây báo nhầm.',
          'Che / phá camera, mất tín hiệu, ngõ vào báo động (cảm biến cửa, nút khẩn).'] },
        { h: 'Bật trên thiết bị trước', ol: [
          'Vào trang quản trị (trình duyệt) hoặc app của hãng › Sự kiện / Event › bật loại phát hiện cần dùng.',
          'Vẽ vùng / hàng rào ảo ở đúng chỗ người đi qua (cửa, cổng, lối đi), tránh vùng cây và đường xe.',
          'Bật lọc mục tiêu Người / Xe nếu camera có.',
          'Thử đi qua để chắc camera báo đúng, rồi mới cho phần mềm nghe.'] },
        { h: 'Phần mềm nghe cảnh báo thế nào?', ul: [
          'Hikvision / Ezviz: luồng sự kiện ISAPI (alertStream) – đầu ghi đẩy từng sự kiện ngay khi xảy ra.',
          'Dahua / KBVision / Imou: eventManager của CGI – mỗi sự kiện một dòng (VideoMotion, CrossLineDetection…).',
          'Hãng khác: đăng ký sự kiện ONVIF (PullPoint) – chuẩn chung, camera ONVIF Profile S / T đều có.',
          'Chỉ đọc: không đổi cấu hình thiết bị, chỉ dùng tài khoản để nghe.'] },
        { h: 'Dùng cảnh báo vào việc gì?', ul: [
          'Ô camera nháy để chú ý ngay kênh có chuyện khi đang xem nhiều camera.',
          'Đánh dấu trên thanh thời gian để xem lại đúng lúc có người / xe – khỏi tua cả ngày.',
          'Ghi hình và gửi ảnh Telegram theo cảnh báo của camera thay vì tự phân tích hình – máy yếu (Raspberry Pi) cũng gánh được nhiều kênh.'] },
      ],
      app: 'tCamKit (từ 0.7) tự nghe cảnh báo của mọi thiết bị trong danh sách: Hikvision ISAPI, Dahua CGI, ONVIF PullPoint. Có cảnh báo, ô kênh nháy viền cam kèm loại (Phát hiện người, Vượt hàng rào ảo…), nút Sự kiện liệt kê và lọc theo loại, tRec có vạch đỏ ở đúng giờ. tCam Gateway thêm --source camera: ghi hình và báo Telegram theo cảnh báo của camera. Sai mật khẩu thì thử lại thưa để không khoá tài khoản.',
      faq: [
        ['Camera không có AI thì sao?', 'Vẫn nhận được cảnh báo chuyển động thường. Nếu hay báo nhầm, dùng vùng phát hiện nhỏ lại, giảm độ nhạy, hoặc để tCam Gateway tự phân tích hình (--source scene).'],
        ['Có phải mở cổng hay dùng cloud của hãng không?', 'Không. Phần mềm kết nối thẳng tới thiết bị trong mạng (hoặc qua VPN) bằng API chính thức – không qua máy chủ cloud.'],
      ],
    },
    en: {
      slug: 'camera-person-vehicle-alerts', name: 'Get person, vehicle and line-crossing alerts from the camera itself',
      title: 'Receive person, vehicle and line-crossing alerts from Hikvision, Dahua and ONVIF cameras on a PC | tCamKit',
      desc: 'Modern cameras and NVRs detect motion, people, vehicles and line crossing themselves. How to collect those alerts on a PC, mark them on the timeline and record on them – at no CPU cost.',
      h1: 'Get person, vehicle and line-crossing alerts from the camera itself',
      lead: 'Today’s AI cameras recognise people, vehicles and someone crossing a virtual line. Instead of having PC software re-analyse the video (heavy, often false), listen to the alerts the camera already detected.',
      secs: [
        { h: 'What cameras detect on their own', ul: [
          'Motion – every camera has it.',
          'Line crossing and intrusion – draw a line / zone on the image, alerts only when something passes.',
          'Person / vehicle classification on AI cameras (Hikvision AcuSense, Dahua SMD Plus…) – trees, rain and headlights don’t trigger.',
          'Tamper, video loss, alarm inputs (door sensors, panic buttons).'] },
        { h: 'Turn it on in the device first', ol: [
          'Open the web page or vendor app › Event › enable the detection types you need.',
          'Draw zones / lines where people actually pass (doors, gates, paths), away from trees and roads.',
          'Enable the Person / Vehicle target filter if the camera has it.',
          'Walk past to confirm the camera alerts correctly before letting software listen.'] },
        { h: 'How software listens', ul: [
          'Hikvision / Ezviz: the ISAPI event stream (alertStream) – the NVR pushes each event as it happens.',
          'Dahua / KBVision / Imou: the CGI eventManager – one line per event (VideoMotion, CrossLineDetection…).',
          'Other brands: ONVIF event subscription (PullPoint) – the common standard of ONVIF Profile S / T cameras.',
          'Read-only: device settings are never changed; the account is only used to listen.'] },
        { h: 'What alerts are good for', ul: [
          'The camera tile flashes so you notice the right channel while watching many.',
          'Marks on the timeline let you play back the exact moment a person / vehicle appeared – no scrubbing through the day.',
          'Record and send Telegram photos on the camera’s alerts instead of analysing video yourself – even a Raspberry Pi handles many channels.'] },
      ],
      app: 'tCamKit (since 0.7) listens to alerts from every device in your list: Hikvision ISAPI, Dahua CGI, ONVIF PullPoint. On an alert the tile flashes orange with the type (Person detected, Line crossing…), the Events button lists and filters them, and tRec shows a red mark at that time. tCam Gateway adds --source camera: record and send Telegram alerts on the camera’s own detections. Wrong passwords are retried slowly so the account isn’t locked.',
      faq: [
        ['What if the camera has no AI?', 'You still get ordinary motion alerts. If they are noisy, shrink the detection zone, lower sensitivity, or let tCam Gateway analyse the video itself (--source scene).'],
        ['Do I need port forwarding or the vendor cloud?', 'No. The software connects straight to the device on your network (or over a VPN) using the official API – no cloud server involved.'],
      ],
    },
  },
  {
    id: 'nvr-health', topic: 'ghi-hinh', icon: 'shield-check', date: '2026-12-23', tools: ['tinh-o-cung-camera'], related: ['storage', 'handover', 'playback'],
    vi: {
      slug: 'kiem-tra-o-cung-dau-ghi', name: 'Kiểm tra sức khoẻ đầu ghi: ổ cứng, giờ, kênh mất kết nối',
      title: 'Kiểm tra sức khoẻ đầu ghi camera: ổ cứng lỗi, đầy, giờ lệch, kênh mất kết nối, firmware cũ | tCamKit',
      desc: 'Đầu ghi hỏng ổ cứng thường chỉ bị phát hiện khi cần xem lại. Cách kiểm tra ổ cứng, giờ thiết bị, kênh mất kết nối và firmware của đầu ghi Hikvision, Dahua định kỳ – chỉ đọc, không đổi cấu hình.',
      h1: 'Kiểm tra sức khoẻ đầu ghi: ổ cứng, giờ, kênh',
      lead: 'Câu chuyện hay gặp: có trộm, mở đầu ghi ra mới thấy ổ cứng hỏng từ tháng trước, hoặc giờ lệch nửa ngày nên không tìm ra đoạn cần xem. Vài phút kiểm tra định kỳ tránh được chuyện đó.',
      secs: [
        { h: 'Bốn thứ cần kiểm tra', ul: [
          'Ổ cứng: còn hoạt động không (trạng thái OK / lỗi / chưa định dạng), dung lượng, còn trống bao nhiêu. Đầu ghi không có ổ thì không ghi gì cả.',
          'Giờ thiết bị: lệch vài phút đã khó tìm đoạn ghi; lệch nhiều giờ thì bản ghi gần như vô dụng làm bằng chứng.',
          'Kênh đầu ghi: camera nào đang mất kết nối (đứt dây, mất nguồn PoE, đổi IP).',
          'Firmware: bản quá cũ thường có lỗ hổng bảo mật đã được hãng vá.'] },
        { h: 'Đọc các thông tin này ở đâu?', ul: [
          'Trang quản trị của đầu ghi: Lưu trữ / Storage, Hệ thống / System › Thời gian, Thông tin thiết bị.',
          'Phần mềm đọc qua API chính thức: Hikvision ISAPI, Dahua CGI, hoặc ONVIF (thông tin thiết bị, giờ hệ thống).',
          'Nên đọc định kỳ (mỗi tuần, hoặc để máy luôn bật tự kiểm tra) thay vì đợi có chuyện.'] },
        { h: 'Khi phát hiện vấn đề', ol: [
          'Ổ cứng lỗi: thay ổ (loại chuyên camera như WD Purple, Seagate SkyHawk), định dạng trên đầu ghi.',
          'Giờ lệch: bật đồng bộ giờ NTP trên đầu ghi và camera, đặt đúng múi giờ.',
          'Kênh mất kết nối: kiểm tra dây mạng, nguồn PoE, địa chỉ IP của camera.',
          'Firmware cũ: tải bản mới đúng model từ trang chính thức của hãng, đọc ghi chú trước khi nâng cấp.'] },
      ],
      app: 'tCamKit (từ 0.7): nút Sức khoẻ trong tLive (hoặc chuột phải thiết bị › Kiểm tra sức khoẻ…) đọc ổ cứng, giờ lệch so với máy tính, kênh mất kết nối, model, sê-ri, firmware và ngày phát hành – đánh giá Tốt / Cần chú ý / Nguy hiểm. Chỉ đọc: không đổi cấu hình, không đặt lại giờ, không nâng cấp firmware. tCam Gateway tự kiểm tra mỗi 6 giờ và báo vấn đề mới qua Telegram. Dòng lệnh: tCamKit-cli --health all.',
      faq: [
        ['Ổ cứng đầy có phải lỗi không?', 'Thường không – đầu ghi ghi đè đoạn cũ nhất khi đầy. Cần chú ý là ổ lỗi, chưa định dạng, hoặc số ngày lưu ít hơn mong muốn.'],
        ['Camera lẻ (không đầu ghi) có kiểm tra được không?', 'Được phần thông tin thiết bị, firmware và giờ (qua ONVIF). Thẻ nhớ trong camera tuỳ hãng mới đọc được.'],
      ],
    },
    en: {
      slug: 'check-nvr-hard-drive-health', name: 'Check NVR health: hard drives, clock, offline channels',
      title: 'Check camera NVR health: failed or full drives, clock drift, offline channels, old firmware | tCamKit',
      desc: 'A failed NVR drive is usually found only when you need footage. How to check drives, device clock, offline channels and firmware on Hikvision and Dahua NVRs regularly – read-only, no settings changed.',
      h1: 'Check NVR health: drives, clock, channels',
      lead: 'A familiar story: after a break-in you open the NVR and the drive died last month, or the clock is half a day off and the clip can’t be found. A few minutes of regular checks prevent that.',
      secs: [
        { h: 'Four things to check', ul: [
          'Hard drives: working or not (OK / error / unformatted), capacity, free space. An NVR without a drive records nothing.',
          'Device clock: a few minutes off makes clips hard to find; hours off makes footage nearly useless as evidence.',
          'NVR channels: which cameras are offline (cable, PoE power, changed IP).',
          'Firmware: very old versions often have security holes the vendor already fixed.'] },
        { h: 'Where to read this', ul: [
          'The NVR web page: Storage, System › Time, Device information.',
          'Software via official APIs: Hikvision ISAPI, Dahua CGI, or ONVIF (device information, system time).',
          'Check regularly (weekly, or let an always-on box check itself) instead of waiting for trouble.'] },
        { h: 'When something is wrong', ol: [
          'Failed drive: replace it (a surveillance drive such as WD Purple or Seagate SkyHawk) and format it in the NVR.',
          'Clock drift: enable NTP time sync on the NVR and cameras, set the right time zone.',
          'Offline channel: check the network cable, PoE power and the camera’s IP address.',
          'Old firmware: download the right model’s update from the vendor’s official site and read the notes before upgrading.'] },
      ],
      app: 'tCamKit (since 0.7): the Health button in tLive (or right-click a device › Check health…) reads drives, clock drift vs the PC, offline channels, model, serial, firmware and its release date – rated Good / Warning / Danger. Read-only: no settings changed, no clock set, no firmware upgrade. tCam Gateway checks every 6 hours and sends new problems to Telegram. Command line: tCamKit-cli --health all.',
      faq: [
        ['Is a full drive a problem?', 'Usually not – the NVR overwrites the oldest footage when full. Watch for failed or unformatted drives, or fewer days of recording than you expect.'],
        ['Can single cameras (no NVR) be checked?', 'Device information, firmware and clock, yes (via ONVIF). The camera’s SD card depends on the brand.'],
      ],
    },
  },
  {
    id: 'handover', topic: 'an-toan', icon: 'file-text', date: '2026-12-23', tools: ['tinh-o-cung-camera'], related: ['nvr-health', 'security', 'multi-site'],
    vi: {
      slug: 'bien-ban-ban-giao-camera', name: 'Biên bản bàn giao hệ thống camera cho khách',
      title: 'Lập biên bản bàn giao hệ thống camera: danh sách thiết bị, ảnh từng kênh, ổ cứng, số ngày lưu | tCamKit',
      desc: 'Thợ lắp camera nên bàn giao gì cho khách? Mẫu nội dung biên bản bàn giao: thiết bị, số sê-ri, ảnh từng kênh, ổ cứng, số ngày lưu – và vì sao không ghi mật khẩu vào biên bản.',
      h1: 'Biên bản bàn giao hệ thống camera',
      lead: 'Lắp xong mà chỉ đưa khách mật khẩu app là chưa đủ. Một biên bản bàn giao rõ ràng giúp khách biết mình có gì, giúp thợ có bằng chứng hệ thống chạy tốt lúc bàn giao, và dễ bảo hành về sau.',
      secs: [
        { h: 'Biên bản nên có', ul: [
          'Địa điểm, ngày bàn giao, đơn vị lắp đặt.',
          'Danh sách thiết bị: hãng, model, số sê-ri, firmware, địa chỉ IP trong mạng.',
          'Từng kênh: tên vị trí (Cổng, Quầy, Kho…) và ảnh chụp góc quay lúc bàn giao.',
          'Ổ cứng: dung lượng, tình trạng, số ngày lưu ước tính.',
          'Kết luận tình trạng: tất cả kênh có hình, giờ đúng, ổ cứng tốt.'] },
        { h: 'Không ghi mật khẩu vào biên bản', ul: [
          'Biên bản hay được in, chụp, gửi qua chat – mật khẩu trong đó coi như lộ.',
          'Bàn giao mật khẩu riêng (giấy niêm phong, nhắn trực tiếp chủ nhà) và khuyên khách đổi mật khẩu sau khi nhận.',
          'Tài khoản quản trị nên do chủ nhà giữ; thợ dùng tài khoản phụ nếu cần bảo trì.'] },
        { h: 'Ảnh từng kênh để làm gì?', p: ['Ảnh góc quay lúc bàn giao là bằng chứng camera đã lắp đúng vị trí, đủ sáng, không bị che. Về sau camera bị xoay lệch, bị che hay mất hình, so với ảnh này là biết ngay.'] },
      ],
      app: 'tCamKit (từ 0.7): nút Sức khoẻ › Báo cáo bàn giao… tự kiểm tra từng thiết bị, chụp ảnh luồng phụ của mọi kênh và tạo trang HTML (in hoặc lưu PDF từ trình duyệt): địa điểm, thiết bị, model, sê-ri, firmware, ổ cứng và số ngày lưu ước tính, kết luận sức khoẻ, ảnh từng kênh – không có tài khoản / mật khẩu. Dòng lệnh: tCamKit-cli --handover ban-giao.html --site "Cửa hàng".',
      faq: [
        ['Khách không rành máy tính thì xem biên bản thế nào?', 'Biên bản là trang web một tệp, mở bằng trình duyệt nào cũng được, in ra giấy hoặc lưu PDF gửi qua Zalo / email.'],
        ['Có lập được cho nhiều địa điểm?', 'Có – lập theo từng địa điểm (cửa hàng, chi nhánh) hoặc gộp tất cả.'],
      ],
    },
    en: {
      slug: 'cctv-handover-report', name: 'A CCTV handover report for your customer',
      title: 'Write a CCTV system handover report: device list, a photo of every channel, drives, days of recording | tCamKit',
      desc: 'What should installers hand over to customers? What a CCTV handover report should contain – devices, serial numbers, a photo per channel, drives, days of recording – and why passwords stay out of it.',
      h1: 'A CCTV system handover report',
      lead: 'Handing over just the app password isn’t enough. A clear handover report tells the customer what they own, proves the system worked at handover, and makes warranty work easier later.',
      secs: [
        { h: 'What the report should contain', ul: [
          'Site, handover date, installer.',
          'Device list: brand, model, serial number, firmware, local IP address.',
          'Each channel: a location name (Gate, Till, Warehouse…) and a snapshot of the view at handover.',
          'Drives: capacity, status, estimated days of recording.',
          'Conclusion: all channels have video, the clock is right, drives are healthy.'] },
        { h: 'Keep passwords out of the report', ul: [
          'Reports get printed, photographed and sent over chat – any password in them is as good as leaked.',
          'Hand passwords over separately (a sealed note, a direct message to the owner) and advise changing them after handover.',
          'The owner should keep the admin account; installers use a secondary account for maintenance.'] },
        { h: 'Why a photo of every channel?', p: ['A snapshot of each view at handover proves cameras were mounted in the right place, well lit and unobstructed. If a camera is later turned, covered or loses video, comparing with this photo shows it at once.'] },
      ],
      app: 'tCamKit (since 0.7): Health › Handover report… checks every device, takes a sub-stream snapshot of each channel and builds an HTML page (print or save as PDF from the browser): sites, devices, model, serial, firmware, drives and estimated days of recording, health findings, a photo per channel – no usernames / passwords. Command line: tCamKit-cli --handover handover.html --site "Shop".',
      faq: [
        ['How does a non-technical customer open it?', 'It is a single-file web page that opens in any browser, prints on paper or saves as PDF to send by email or chat.'],
        ['Can it cover several sites?', 'Yes – one report per site (shop, branch) or all together.'],
      ],
    },
  },
  {
    id: 'sync-playback', topic: 'ghi-hinh', icon: 'layout-grid', date: '2026-12-23', tools: [], related: ['playback', 'cam-alerts', 'record-pc'],
    vi: {
      slug: 'xem-lai-nhieu-camera-cung-luc', name: 'Xem lại nhiều camera cùng lúc, cùng một giờ',
      title: 'Xem lại nhiều camera cùng lúc trên một màn hình, đồng bộ thời gian, xuất video ghép nhiều kênh | tCamKit',
      desc: 'Lần theo một người đi qua cổng, sân, kho? Cách xem lại 2–9 camera cùng một mốc giờ trên lưới ghép và xuất đoạn ghép thành một video để gửi đi hoặc làm bằng chứng.',
      h1: 'Xem lại nhiều camera cùng lúc, cùng một giờ',
      lead: 'Một sự việc thường đi qua nhiều camera: người vào cổng, đi qua sân, vào kho. Xem lại từng camera một rồi dò giờ rất mất công; xem đồng bộ nhiều kênh cùng một giờ thì thấy ngay đường đi.',
      secs: [
        { h: 'Khi nào cần xem đồng bộ?', ul: [
          'Lần theo một người / xe qua nhiều vị trí.',
          'Đối chiếu hai góc quay cùng một sự việc (trong quầy và ngoài cửa).',
          'Làm bằng chứng: một video ghép cho thấy cả diễn biến, dễ gửi cho người khác xem.'] },
        { h: 'Điều kiện để đồng bộ đúng', ul: [
          'Giờ trên các camera / đầu ghi phải đúng và giống nhau – bật NTP.',
          'Bản ghi có tên / mốc giờ rõ ràng; phần mềm chọn đúng đoạn của từng camera theo giờ.',
          'Camera không có bản ghi lúc đó hiện ô đen thay vì làm lệch giờ các ô khác.'] },
        { h: 'Làm thế nào', ol: [
          'Mở phần xem lại theo thanh thời gian.',
          'Chọn các camera cần xem (2–9).',
          'Bấm vào thời điểm cần xem, phát lưới ghép.',
          'Muốn lưu: chọn khoảng thời gian, xuất thành một video ghép.'] },
      ],
      app: 'tCamKit (từ 0.7), chế độ tRec: Ctrl + bấm tên 2–9 camera bên trái thanh thời gian, bấm thời điểm, bấm Xem đồng bộ – một cửa sổ lưới 2×1 / 2×2 / 3×3 phát mọi camera cùng giờ. Giữ Shift kéo để chọn khoảng rồi bấm Xuất đoạn ghép → tệp ghep_<ngày>_<giờ>.mp4. Vạch đỏ cảnh báo từ camera giúp tìm đúng lúc có người / xe. Dòng lệnh: tCamKit-cli --mosaic "Cổng" "Sân" "Kho" ghep.mp4 --from … --to ….',
      faq: [
        ['Xem đồng bộ bản ghi trên đầu ghi được không?', 'Tính năng này dùng bản ghi trên máy tính (tCamKit / tCam Gateway ghi). Bản ghi trên đầu ghi thì tải đoạn về trước, hoặc dùng phần mềm của hãng.'],
        ['Video ghép có nặng không?', 'Mỗi ô 640×360, cả lưới 1280×720 (lưới 3×3: 1920×1080), mã hoá H.264 – vài phút chỉ vài chục MB.'],
      ],
    },
    en: {
      slug: 'synced-multi-camera-playback', name: 'Play back several cameras at the same time',
      title: 'Play back several cameras at once on one screen, time-synced, and export a multi-channel mosaic video | tCamKit',
      desc: 'Following someone through the gate, yard and warehouse? How to play back 2–9 cameras at the same moment on a mosaic and export the range as one video to share or keep as evidence.',
      h1: 'Play back several cameras at the same time',
      lead: 'An incident usually crosses several cameras: in through the gate, across the yard, into the warehouse. Playing each camera back and matching times is slow; synced playback shows the whole path at once.',
      secs: [
        { h: 'When synced playback helps', ul: [
          'Following a person / vehicle across locations.',
          'Comparing two angles of the same incident (inside the shop and at the door).',
          'Evidence: one mosaic video shows the whole sequence and is easy to share.'] },
        { h: 'What it needs', ul: [
          'Cameras / NVRs with correct, matching clocks – turn on NTP.',
          'Recordings with clear time stamps; the software picks each camera’s segment by time.',
          'Cameras with no recording at that moment show a black tile instead of shifting the others.'] },
        { h: 'How to do it', ol: [
          'Open timeline playback.',
          'Select the cameras (2–9).',
          'Click the moment to watch and play the mosaic.',
          'To keep it: select a time range and export one mosaic video.'] },
      ],
      app: 'tCamKit (since 0.7), tRec mode: Ctrl + click 2–9 camera names left of the timeline, click a time, click Synced playback – one 2×1 / 2×2 / 3×3 mosaic window plays every camera at the same time. Shift + drag to select a range, then Export mosaic clip → ghep_<date>_<time>.mp4. Red camera-alert marks help find the moment a person / vehicle appeared. Command line: tCamKit-cli --mosaic "Gate" "Yard" "Warehouse" mosaic.mp4 --from … --to ….',
      faq: [
        ['Does it work with footage stored on the NVR?', 'It uses recordings on the PC (recorded by tCamKit / tCam Gateway). For NVR footage, download the clips first or use the vendor software.'],
        ['Is the mosaic video large?', 'Each tile is 640×360, the grid 1280×720 (3×3: 1920×1080), H.264 – a few minutes is a few tens of MB.'],
      ],
    },
  },
  {
    id: 'floor-plan', topic: 'xem-camera', icon: 'image', date: '2026-12-23', tools: [], related: ['multi-site', 'cam-alerts', 'view-pc'],
    vi: {
      slug: 'so-do-mat-bang-camera', name: 'Sơ đồ mặt bằng: đặt camera lên bản vẽ',
      title: 'Sơ đồ mặt bằng camera: đặt camera lên bản vẽ nhà, xưởng, bấm vào để xem, báo động nháy trên sơ đồ | tCamKit',
      desc: 'Nhiều camera, khó nhớ kênh nào ở đâu? Đặt camera lên ảnh bản vẽ mặt bằng của từng địa điểm, bấm vào điểm để xem đúng kênh, và thấy ngay vị trí đang có cảnh báo.',
      h1: 'Sơ đồ mặt bằng: đặt camera lên bản vẽ',
      lead: 'Với 16, 32 camera, tên kênh "Kênh 7", "Kênh 12" chẳng nói lên gì. Một sơ đồ mặt bằng có vị trí từng camera giúp người trực biết ngay chỗ nào, nhất là khi có báo động.',
      secs: [
        { h: 'Ảnh sơ đồ lấy ở đâu?', ul: [
          'Bản vẽ mặt bằng của toà nhà / xưởng (chụp hoặc xuất PNG).',
          'Ảnh chụp màn hình bản đồ vệ tinh cho bãi xe, khuôn viên rộng.',
          'Sơ đồ vẽ tay rồi chụp lại – miễn thể hiện được các khu vực chính.'] },
        { h: 'Đặt camera hợp lý', ul: [
          'Mỗi điểm đặt đúng vị trí lắp camera, tên kênh đặt theo khu vực (Cổng, Quầy, Kho…).',
          'Mỗi địa điểm một sơ đồ riêng (cửa hàng, kho, nhà).',
          'Nhìn sơ đồ còn thấy được vùng chưa có camera để bổ sung.'] },
        { h: 'Dùng khi trực', ul: [
          'Bấm vào điểm trên sơ đồ để mở ngay kênh đó.',
          'Có cảnh báo (người, xe, vượt hàng rào), điểm trên sơ đồ nháy – biết chỗ nào mà không phải đọc tên kênh.'] },
      ],
      app: 'tCamKit (từ 0.7), tLive › Sơ đồ: chọn ảnh sơ đồ cho từng địa điểm, bật Đặt camera, chọn kênh rồi bấm vào ảnh để đặt; kéo để dời, chuột phải để bỏ. Khi xem, bấm điểm để xem kênh trên lưới; điểm nháy cam khi kênh đang có cảnh báo từ camera. Ảnh và vị trí chỉ lưu trên máy của bạn.',
      faq: [
        ['Ảnh sơ đồ có bị gửi đi đâu không?', 'Không. Ảnh được chép vào thư mục dữ liệu của app trên máy bạn, không tải lên đâu cả.'],
        ['Một sơ đồ có cả camera của nhiều đầu ghi được không?', 'Được – chọn bất kỳ kênh nào của mọi thiết bị để đặt lên sơ đồ.'],
      ],
    },
    en: {
      slug: 'camera-floor-plan-map', name: 'Floor plan: place cameras on a drawing',
      title: 'Camera floor plan: place cameras on a drawing of your home or plant, click to view, alerts flash on the map | tCamKit',
      desc: 'Too many cameras to remember which channel is where? Place cameras on a floor plan image of each site, click a point to open that channel, and see at once where an alert is happening.',
      h1: 'Floor plan: place cameras on a drawing',
      lead: 'With 16 or 32 cameras, names like “Channel 7” or “Channel 12” mean nothing. A floor plan showing where each camera is lets whoever is on watch know the place instantly – especially during an alarm.',
      secs: [
        { h: 'Where to get the plan image', ul: [
          'The building / plant floor plan (photographed or exported as PNG).',
          'A satellite map screenshot for car parks and large grounds.',
          'A hand sketch photographed – as long as it shows the main areas.'] },
        { h: 'Placing cameras well', ul: [
          'Put each point where the camera is mounted; name channels after areas (Gate, Till, Warehouse…).',
          'One plan per site (shop, warehouse, home).',
          'The plan also shows areas with no coverage yet.'] },
        { h: 'Using it on watch', ul: [
          'Click a point on the plan to open that channel.',
          'On an alert (person, vehicle, line crossing) the point flashes – you know where without reading channel names.'] },
      ],
      app: 'tCamKit (since 0.7), tLive › Map: choose a plan image for each site, turn on Place cameras, pick a channel and click the image to place it; drag to move, right-click to remove. When viewing, click a point to show that channel in the grid; points flash orange while that channel has a camera alert. The image and positions stay on your computer.',
      faq: [
        ['Is the plan image uploaded anywhere?', 'No. It is copied into the app’s data folder on your computer and never uploaded.'],
        ['Can one plan hold cameras from several NVRs?', 'Yes – any channel of any device can be placed on the plan.'],
      ],
    },
  },
  {
    id: 'ai-assistant', topic: 'xem-camera', icon: 'wand-sparkles', date: '2026-12-23', tools: [], related: ['cam-alerts', 'nvr-health', 'view-pc'],
    vi: {
      slug: 'hoi-tro-ly-ai-ve-camera', name: 'Hỏi trợ lý AI về camera của bạn (Claude, Cursor, VS Code)',
      title: 'Hỏi trợ lý AI về camera: camera nào offline, hôm nay có người ở cổng lúc nào – MCP chỉ đọc, không lộ mật khẩu | tCamKit',
      desc: 'Kết nối trợ lý AI (Claude, Cursor, VS Code…) với hệ thống camera qua MCP để hỏi bằng lời: camera nào mất kết nối, có cảnh báo gì, ổ cứng còn tốt không – chỉ đọc, không bao giờ trả mật khẩu.',
      h1: 'Hỏi trợ lý AI về camera của bạn',
      lead: 'Thay vì mở từng màn hình, hỏi một câu: "Camera nào đang offline?", "Hôm nay có người ở cổng lúc mấy giờ?". MCP (Model Context Protocol) là cách chuẩn để trợ lý AI dùng công cụ trên máy bạn.',
      secs: [
        { h: 'MCP là gì?', p: ['MCP là chuẩn mở để trợ lý AI (Claude Desktop, Claude Code, Cursor, VS Code Copilot…) gọi công cụ của phần mềm trên máy bạn. Phần mềm quyết định công cụ nào có và trả về dữ liệu gì – trợ lý AI không tự vào thiết bị được.'] },
        { h: 'Hỏi được gì?', ul: [
          '"Liệt kê camera ở cửa hàng" · "Camera nào đang offline?"',
          '"Hôm nay có cảnh báo người ở cổng lúc nào?" · "Chụp kênh 2 đầu ghi kho cho tôi xem."',
          '"Ổ cứng đầu ghi còn tốt không, giờ có lệch không?"',
          '"Ổ 4 TB lưu được bao nhiêu ngày cho 8 camera 4MP H.265?" · "Link RTSP camera Dahua kênh 3?"'] },
        { h: 'An toàn thế nào?', ul: [
          'Chỉ đọc: không thêm / sửa / xoá camera, không đổi cấu hình thiết bị.',
          'Không bao giờ trả tài khoản, mật khẩu hay đường dẫn có mật khẩu – chỉ báo "có mật khẩu".',
          'Dữ liệu trợ lý nhận được đi tới nhà cung cấp AI bạn dùng theo chính sách của họ – cân nhắc trước khi cho xem ảnh chụp camera.'] },
      ],
      app: 'tCamKit (từ 0.6): Cài đặt › Trợ lý AI (MCP) › Thêm vào mọi trợ lý AI có trên máy – tự ghi cấu hình cho Claude Desktop, Claude Code, Cursor, Windsurf, VS Code, Codex… (sao lưu tệp cũ). Máy chủ MCP chỉ đọc gồm danh sách thiết bị, tình trạng trực tuyến, bản ghi, cảnh báo từ camera, sức khoẻ đầu ghi, chụp ảnh, dò camera, tính ổ cứng, link RTSP. Dòng lệnh: tCamKit-cli --mcp-install all.',
      faq: [
        ['Có phải mở tCamKit khi hỏi không?', 'Không. Trợ lý AI tự chạy tCamKit-cli --mcp khi cần; chỉ cần đã thêm camera vào tCamKit trên máy đó.'],
        ['Trợ lý AI có xem được camera liên tục không?', 'Không – chỉ chụp một ảnh khi bạn yêu cầu. Xem trực tiếp vẫn dùng tCamKit.'],
      ],
    },
    en: {
      slug: 'ask-ai-assistant-about-cameras', name: 'Ask an AI assistant about your cameras (Claude, Cursor, VS Code)',
      title: 'Ask an AI assistant about your cameras: which are offline, when was someone at the gate – read-only MCP, no passwords | tCamKit',
      desc: 'Connect AI assistants (Claude, Cursor, VS Code…) to your camera system via MCP and ask in plain words: which cameras are offline, what alerts happened, are the drives OK – read-only, never returns passwords.',
      h1: 'Ask an AI assistant about your cameras',
      lead: 'Instead of opening screen after screen, ask: “Which cameras are offline?”, “When was someone at the gate today?”. MCP (Model Context Protocol) is the standard way for AI assistants to use tools on your computer.',
      secs: [
        { h: 'What is MCP?', p: ['MCP is an open standard that lets AI assistants (Claude Desktop, Claude Code, Cursor, VS Code Copilot…) call tools of software on your computer. The software decides which tools exist and what data they return – the assistant cannot reach your devices on its own.'] },
        { h: 'What you can ask', ul: [
          '“List the cameras at the shop” · “Which cameras are offline?”',
          '“When was a person detected at the gate today?” · “Show me a snapshot of channel 2 on the warehouse NVR.”',
          '“Are the NVR drives healthy, is the clock right?”',
          '“How many days does a 4 TB drive hold for 8 cameras at 4MP H.265?” · “RTSP URL for a Dahua camera, channel 3?”'] },
        { h: 'How safe is it?', ul: [
          'Read-only: no cameras added / edited / deleted, no device settings changed.',
          'Never returns usernames, passwords or URLs with credentials – only “has a password”.',
          'What the assistant receives goes to your AI provider under its policy – think before sharing camera snapshots.'] },
      ],
      app: 'tCamKit (since 0.6): Settings › AI assistants (MCP) › Add to every AI assistant on this computer – writes the config for Claude Desktop, Claude Code, Cursor, Windsurf, VS Code, Codex… (backing up the old file). The read-only MCP server covers devices, online status, recordings, camera alerts, NVR health, snapshots, camera discovery, storage maths and RTSP URLs. Command line: tCamKit-cli --mcp-install all.',
      faq: [
        ['Must tCamKit be open when I ask?', 'No. The assistant runs tCamKit-cli --mcp itself; you only need your cameras added in tCamKit on that computer.'],
        ['Can the assistant watch cameras continuously?', 'No – it only takes a single snapshot when you ask. Live viewing is still tCamKit.'],
      ],
    },
  },
  {
    id: 'many-cams', topic: 'xem-camera', icon: 'laptop', date: '2026-12-23', tools: [], related: ['lag', 'view-pc', 'nvr-channels'],
    vi: {
      slug: 'xem-nhieu-camera-khong-nang-may', name: 'Xem 16–36 camera trên một máy mà không nặng',
      title: 'Xem 16, 25, 36 camera trên một máy tính không giật, không nóng máy: luồng phụ, GPU, tạm dừng khi ẩn | tCamKit',
      desc: 'Xem nhiều camera làm máy nóng, quạt kêu, hình giật? Ba cách giảm tải: lưới dùng luồng phụ và ít hình / giây hơn, giải mã bằng card đồ hoạ, tạm dừng xem khi không nhìn.',
      h1: 'Xem 16–36 camera trên một máy mà không nặng',
      lead: 'Mỗi camera là một luồng video phải giải mã liên tục. 16 luồng 4MP có thể làm máy văn phòng quá tải. Cái khó là: lưới càng nhiều ô thì mỗi ô càng nhỏ, không cần hình nét và mượt như xem một camera.',
      secs: [
        { h: 'Luồng phụ cho lưới, luồng chính khi phóng to', ul: [
          'Camera nào cũng có 2 luồng: chính (nét, nặng) và phụ (nhỏ, nhẹ).',
          'Lưới nhiều ô chỉ cần luồng phụ; bấm phóng to một ô mới chuyển sang luồng chính.',
          'Ô càng nhỏ càng không cần nhiều hình / giây – 2–5 hình / giây là đủ theo dõi.'] },
        { h: 'Giải mã bằng card đồ hoạ (GPU)', ul: [
          'Card đồ hoạ Intel, AMD, NVIDIA đều có khối giải mã H.264 / H.265 riêng – nhẹ CPU hơn nhiều.',
          'Card không hỗ trợ (hoặc driver lỗi) thì phần mềm nên tự quay về giải mã bằng CPU.'] },
        { h: 'Không xem thì không giải mã', ul: [
          'Thu nhỏ cửa sổ hay chuyển sang việc khác thì ngắt luồng xem – ghi hình (nếu có) vẫn chạy riêng.',
          'Chỉ mở luồng của trang lưới đang hiện, không mở tất cả camera cùng lúc.'] },
      ],
      app: 'tCamKit (từ 0.6) tự làm cả ba: lưới dùng luồng phụ và giảm hình / giây theo số ô (4 ô: 5 · 9 ô: 4 · 16 ô: 3 · 25–36 ô: 2), phóng to một ô dùng luồng chính; giải mã bằng GPU khi có (lỗi thì kênh đó tự chuyển sang CPU); thu nhỏ hoặc chuyển chế độ thì tạm ngắt luồng xem, camera đang ghi vẫn ghi. Bật / tắt ở Cài đặt › Chung › Xem trực tiếp.',
      faq: [
        ['Máy văn phòng xem được bao nhiêu camera?', 'Với luồng phụ và GPU tích hợp đời mới, 16–25 ô là thoải mái; 36 ô nên có CPU / GPU khá hơn. Ghi hình chép nguyên luồng nên gần như không tốn CPU.'],
        ['Hình ở lưới mờ hơn trong app hãng?', 'Lưới dùng luồng phụ cho nhẹ. Bấm đúp ô (phóng to) hoặc bật Luồng chính cho riêng ô đó khi cần nét.'],
      ],
    },
    en: {
      slug: 'view-many-cameras-without-lag', name: 'View 16–36 cameras on one PC without overload',
      title: 'View 16, 25 or 36 cameras on one PC without stutter or a hot CPU: sub streams, GPU decoding, pause when hidden | tCamKit',
      desc: 'Many cameras making the PC hot, loud and choppy? Three ways to cut the load: sub streams and fewer frames per second in big grids, GPU decoding, and pausing live view when you aren’t looking.',
      h1: 'View 16–36 cameras on one PC without overload',
      lead: 'Every camera is a video stream decoded non-stop. Sixteen 4MP streams can overload an office PC. The trick: the more tiles in the grid, the smaller each tile – it needs neither full resolution nor full frame rate.',
      secs: [
        { h: 'Sub stream for the grid, main stream when enlarged', ul: [
          'Every camera has two streams: main (sharp, heavy) and sub (small, light).',
          'Big grids only need the sub stream; switch to the main stream when a tile is enlarged.',
          'Small tiles don’t need many frames per second – 2–5 fps is enough to keep watch.'] },
        { h: 'Decode on the graphics card (GPU)', ul: [
          'Intel, AMD and NVIDIA graphics all have dedicated H.264 / H.265 decoders – far lighter on the CPU.',
          'If the card isn’t supported (or the driver fails), software should fall back to CPU decoding.'] },
        { h: 'Not watching? Don’t decode', ul: [
          'Minimising the window or switching tasks should pause live streams – recording (if any) keeps running separately.',
          'Open only the streams of the grid page on screen, not every camera at once.'] },
      ],
      app: 'tCamKit (since 0.6) does all three: grids use sub streams and fewer fps as tiles increase (4 tiles: 5 · 9: 4 · 16: 3 · 25–36: 2), an enlarged tile uses the main stream; GPU decoding when available (a channel falls back to the CPU on failure); minimising or switching mode pauses live view while recording continues. Toggle in Settings › General › Live view.',
      faq: [
        ['How many cameras can an office PC show?', 'With sub streams and a recent integrated GPU, 16–25 tiles are comfortable; 36 needs a stronger CPU / GPU. Recording copies streams as-is, so it costs almost no CPU.'],
        ['Why is the grid less sharp than the vendor app?', 'The grid uses the sub stream to stay light. Double-click (enlarge) a tile or turn on Main stream for that tile when you need detail.'],
      ],
    },
  },
  {
    id: 'ntp-time', topic: 'ghi-hinh', icon: 'clock', date: '2026-12-24', tools: [], related: ['nvr-health', 'playback', 'sync-playback'],
    vi: {
      slug: 'dong-bo-gio-camera-dau-ghi-ntp', name: 'Đồng bộ giờ camera, đầu ghi (NTP) để bản ghi đúng giờ',
      title: 'Camera, đầu ghi bị sai giờ: cách đồng bộ giờ tự động bằng NTP, đặt đúng múi giờ Việt Nam | tCamKit',
      desc: 'Đầu ghi lệch giờ làm bản ghi sai mốc, khó tìm đoạn cần xem và mất giá trị làm bằng chứng. Cách bật đồng bộ giờ NTP, chọn máy chủ giờ, đặt múi giờ GMT+7 và kiểm tra định kỳ.',
      h1: 'Đồng bộ giờ camera, đầu ghi (NTP)',
      lead: 'Đồng hồ trong đầu ghi chạy lệch dần theo thời gian, lệch hẳn sau mỗi lần mất điện nếu pin CMOS yếu. Vài phút lệch đã làm việc tìm lại đoạn ghi rối; lệch vài giờ thì bản ghi gần như vô dụng.',
      secs: [
        { h: 'Vì sao giờ đúng quan trọng?', ul: [
          'Tìm đoạn ghi theo giờ: khách báo "khoảng 14h" – đầu ghi lệch 40 phút là tua mãi không thấy.',
          'Bằng chứng: video có mốc giờ sai dễ bị nghi ngờ khi làm việc với công an, bảo hiểm.',
          'Nhiều camera phải cùng giờ mới xem lại đồng bộ, lần theo một người qua nhiều góc được.',
          'Giờ lệch nhiều còn làm đăng nhập ONVIF thất bại (chữ ký có mốc thời gian).'] },
        { h: 'Bật đồng bộ giờ NTP', ol: [
          'Trang quản trị đầu ghi › Cấu hình › Hệ thống › Thời gian (Time Settings).',
          'Múi giờ: GMT+07:00 (Bangkok, Hà Nội, Jakarta).',
          'Chế độ: NTP, máy chủ pool.ntp.org hoặc time.google.com; chu kỳ 60 phút.',
          'Đầu ghi thường tự đồng bộ giờ cho camera của nó; camera lẻ thì bật NTP trên từng camera.',
          'Lưu rồi xem lại đồng hồ trên hình đã khớp với điện thoại chưa.'] },
        { h: 'Mạng không có Internet thì sao?', ul: [
          'Dùng một máy trong mạng làm máy chủ giờ (router nhiều hãng có sẵn NTP server, hoặc PC / NAS).',
          'Tối thiểu: chỉnh tay và kiểm tra định kỳ, nhất là sau khi mất điện.'] },
      ],
      app: 'tCamKit (từ 0.7) kiểm tra giờ của đầu ghi / camera so với máy tính trong Sức khoẻ thiết bị (Hikvision ISAPI, Dahua CGI, ONVIF) và báo "Cần chú ý" khi lệch quá 2 phút; tCam Gateway kiểm tra mỗi 6 giờ và báo Telegram. tCamKit chỉ đọc – không tự đặt giờ cho thiết bị; bạn bật NTP trên thiết bị theo hướng dẫn trên.',
      faq: [
        ['Đầu ghi mất điện xong lại sai giờ?', 'Pin CMOS trên bo mạch đầu ghi yếu. Bật NTP để đầu ghi tự lấy lại giờ khi có mạng, và thay pin nếu lần nào cũng sai.'],
        ['Có cần bật giờ mùa hè (DST) không?', 'Việt Nam không dùng giờ mùa hè – để tắt.'],
      ],
    },
    en: {
      slug: 'sync-camera-nvr-time-ntp', name: 'Sync camera and NVR clocks (NTP) for correct timestamps',
      title: 'Camera or NVR showing the wrong time: enable automatic NTP time sync and the right time zone | tCamKit',
      desc: 'A drifting NVR clock stamps footage wrongly, makes clips hard to find and weakens it as evidence. How to enable NTP time sync, pick a time server, set the time zone and check it regularly.',
      h1: 'Sync camera and NVR clocks (NTP)',
      lead: 'An NVR clock drifts over time and can jump after every power cut if its CMOS battery is weak. A few minutes off already makes finding clips messy; hours off makes footage nearly useless.',
      secs: [
        { h: 'Why the right time matters', ul: [
          'Finding clips by time: “around 2 pm” – with the NVR 40 minutes off you scrub forever.',
          'Evidence: footage with wrong timestamps is easy to question with police or insurers.',
          'Cameras must share the same time to play back in sync and follow someone across angles.',
          'A large drift also breaks ONVIF logins (the signature includes a timestamp).'] },
        { h: 'Turn on NTP time sync', ol: [
          'NVR web page › Configuration › System › Time Settings.',
          'Time zone: your local zone.',
          'Mode: NTP, server pool.ntp.org or time.google.com, interval 60 minutes.',
          'NVRs usually sync their own cameras; standalone cameras need NTP enabled one by one.',
          'Save and check that the on-screen clock matches your phone.'] },
        { h: 'No Internet on the network?', ul: [
          'Use a local machine as the time server (many routers have an NTP server built in, or a PC / NAS).',
          'At minimum: set the time by hand and check it regularly, especially after power cuts.'] },
      ],
      app: 'tCamKit (since 0.7) compares the NVR / camera clock with the PC in Device health (Hikvision ISAPI, Dahua CGI, ONVIF) and flags “Warning” when it is off by more than 2 minutes; tCam Gateway checks every 6 hours and sends a Telegram alert. tCamKit is read-only – it never sets the device clock; enable NTP on the device as above.',
      faq: [
        ['The NVR loses the time after every power cut?', 'The CMOS battery on its board is weak. Enable NTP so it resyncs when the network is back, and replace the battery if it keeps happening.'],
        ['Should daylight saving be on?', 'Only if your country uses daylight saving time; otherwise leave it off.'],
      ],
    },
  },
  {
    id: 'hdd-choice', topic: 'ghi-hinh', icon: 'hard-drive', date: '2026-12-24', tools: ['tinh-o-cung-camera'], related: ['storage', 'nvr-health', 'record-pc'],
    vi: {
      slug: 'chon-o-cung-cho-dau-ghi-camera', name: 'Chọn ổ cứng cho đầu ghi camera: loại nào, bao nhiêu TB?',
      title: 'Chọn ổ cứng cho đầu ghi camera: ổ chuyên camera (WD Purple, SkyHawk) hay ổ thường, dung lượng bao nhiêu | tCamKit',
      desc: 'Ổ cứng chuyên camera khác ổ máy tính ở đâu, nên chọn bao nhiêu TB cho 4, 8, 16 camera, ghi liên tục hay theo chuyển động, và dấu hiệu ổ sắp hỏng cần thay.',
      h1: 'Chọn ổ cứng cho đầu ghi camera',
      lead: 'Ổ cứng là thứ hay hỏng nhất trong hệ thống camera, vì phải ghi liên tục 24/7. Chọn đúng loại và đủ dung lượng giúp lưu đủ ngày và bớt cảnh mở ra xem lại thì ổ đã chết.',
      secs: [
        { h: 'Ổ chuyên camera khác gì ổ thường?', ul: [
          'Thiết kế cho ghi liên tục 24/7 nhiều luồng cùng lúc (WD Purple, Seagate SkyHawk, Toshiba S300…).',
          'Firmware ưu tiên ghi đều, không dừng lại sửa lỗi lâu gây mất khung hình.',
          'Ổ máy tính thường vẫn chạy được nhưng hay hỏng sớm hơn khi ghi liên tục.',
          'Tránh ổ SMR giá rẻ cho đầu ghi nhiều kênh – ghi chậm khi đầy.'] },
        { h: 'Bao nhiêu TB là đủ?', ul: [
          'Phụ thuộc số camera, độ phân giải, chuẩn nén (H.265 nhẹ hơn H.264 khoảng một nửa), ghi liên tục hay theo chuyển động, và số ngày muốn lưu.',
          'Tham khảo 2MP H.265 ghi liên tục: khoảng 20 GB / camera / ngày – 4 camera × 30 ngày ≈ 2,4 TB.',
          'Ghi theo chuyển động giảm còn 30–50 % tuỳ nơi đông hay vắng.',
          'Dùng công cụ tính dung lượng để ra con số theo đúng cấu hình của bạn.'] },
        { h: 'Dấu hiệu ổ sắp hỏng', ul: [
          'Đầu ghi báo lỗi ổ / ổ chưa định dạng / mất ổ sau khi khởi động lại.',
          'Bản ghi bị đứt quãng dù camera vẫn có hình.',
          'Ổ kêu lạch cạch, đầu ghi khởi động lâu bất thường.',
          'Ổ đã chạy liên tục 3–5 năm – nên tính chuyện thay trước khi hỏng.'] },
      ],
      app: 'Công cụ Tính ổ cứng camera trên trang này (và tTool trong tCamKit) tính dung lượng theo số camera, độ phân giải, chuẩn nén, giờ ghi mỗi ngày và số ngày lưu, gợi ý cỡ ổ. Sức khoẻ thiết bị trong tCamKit (từ 0.7) đọc ổ cứng của đầu ghi Hikvision / Dahua: dung lượng, còn trống, ổ lỗi / chưa định dạng – báo "Nguy hiểm" để thay kịp; tCam Gateway tự kiểm tra mỗi 6 giờ.',
      faq: [
        ['Đầu ghi có nhận ổ dung lượng lớn không?', 'Xem thông số đầu ghi: mỗi khe nhận tối đa bao nhiêu TB (thường 6, 8, 10 hoặc 16 TB). Đầu ghi đời cũ có thể không nhận ổ lớn.'],
        ['Có cần ổ dự phòng (RAID) không?', 'Với cửa hàng, gia đình thì thường không. Nơi cần chắc chắn có bản ghi (ngân hàng, kho lớn) nên dùng đầu ghi hỗ trợ RAID hoặc ghi song song lên máy thứ hai.'],
      ],
    },
    en: {
      slug: 'choose-hard-drive-for-nvr', name: 'Choosing a hard drive for your NVR: which type, how many TB?',
      title: 'Choose a hard drive for a camera NVR: surveillance drives (WD Purple, SkyHawk) or desktop, and how many TB | tCamKit',
      desc: 'How surveillance drives differ from desktop drives, how many TB for 4, 8 or 16 cameras, continuous vs motion recording, and signs a drive is about to fail.',
      h1: 'Choosing a hard drive for your NVR',
      lead: 'The hard drive is what fails most often in a camera system, because it writes 24/7. The right type and enough capacity keep the days you need – and avoid finding a dead drive when you need footage.',
      secs: [
        { h: 'Surveillance vs desktop drives', ul: [
          'Built for 24/7 writing of many streams at once (WD Purple, Seagate SkyHawk, Toshiba S300…).',
          'Firmware favours steady writing over long error recovery that drops frames.',
          'Desktop drives work but tend to fail sooner under constant writing.',
          'Avoid cheap SMR drives in multi-channel NVRs – they slow down when full.'] },
        { h: 'How many TB is enough?', ul: [
          'It depends on camera count, resolution, codec (H.265 is about half of H.264), continuous vs motion recording, and days to keep.',
          'Rule of thumb, 2MP H.265 continuous: about 20 GB per camera per day – 4 cameras × 30 days ≈ 2.4 TB.',
          'Motion-only recording cuts that to 30–50 % depending on activity.',
          'Use a storage calculator for figures that match your setup.'] },
        { h: 'Signs a drive is failing', ul: [
          'The NVR reports a drive error / unformatted drive / missing drive after reboot.',
          'Recordings have gaps while cameras still show video.',
          'Clicking noises, unusually slow NVR start-up.',
          'The drive has run 3–5 years non-stop – plan a replacement before it dies.'] },
      ],
      app: 'The CCTV storage calculator on this site (and tTool in tCamKit) sizes storage by camera count, resolution, codec, hours per day and days to keep, and suggests a drive size. tCamKit’s Device health (since 0.7) reads Hikvision / Dahua NVR drives: capacity, free space, failed / unformatted drives – flagged “Danger” so you replace in time; tCam Gateway checks every 6 hours.',
      faq: [
        ['Does my NVR support large drives?', 'Check its specs: maximum TB per bay (often 6, 8, 10 or 16 TB). Old NVRs may not recognise large drives.'],
        ['Do I need RAID?', 'Homes and shops usually don’t. Where footage must never be lost (banks, big warehouses), use an NVR with RAID or record in parallel on a second machine.'],
      ],
    },
  },
  {
    id: 'pi-recorder', topic: 'ghi-hinh', icon: 'video', date: '2026-12-24', tools: ['tinh-o-cung-camera'], related: ['record-pc', 'motion-alert', 'cam-alerts'],
    vi: {
      slug: 'raspberry-pi-ghi-hinh-camera', name: 'Biến Raspberry Pi thành máy ghi camera',
      title: 'Dùng Raspberry Pi 4 / 5 làm máy ghi camera IP: ghi 24/7, cảnh báo Telegram, xem trên điện thoại | tCamKit',
      desc: 'Raspberry Pi tốn chưa tới 10 W điện có thể ghi camera IP 24/7 thay đầu ghi: cần gì, cài đặt từng bước, ghi theo lịch hoặc theo cảnh báo của camera, xem trên điện thoại qua VPN.',
      h1: 'Biến Raspberry Pi thành máy ghi camera',
      lead: 'Không muốn để máy tính bật cả ngày, cũng không muốn mua thêm đầu ghi? Raspberry Pi 4 / 5 với một ổ cứng gắn ngoài ghi được nhiều camera IP, tốn rất ít điện, chạy âm thầm 24/7.',
      secs: [
        { h: 'Cần chuẩn bị', ul: [
          'Raspberry Pi 4 hoặc 5 (từ 4 GB RAM), nguồn chuẩn, tản nhiệt.',
          'Hệ điều hành 64-bit (Raspberry Pi OS 64-bit hoặc Ubuntu ARM64).',
          'Ổ cứng gắn ngoài qua USB 3 (SSD hoặc HDD có nguồn riêng) – không ghi lên thẻ nhớ.',
          'Mạng dây tới router; camera đã xem được bằng RTSP.'] },
        { h: 'Pi ghi được bao nhiêu camera?', ul: [
          'Ghi chép nguyên luồng (không nén lại) nên CPU rất nhẹ – giới hạn thường là băng thông mạng và tốc độ ổ.',
          'Phát hiện chuyển động bằng phần mềm thì tốn CPU hơn; dùng cảnh báo của chính camera (người / xe) thì gần như không tốn.',
          'Thực tế: 4–8 camera 2–4MP là thoải mái với Pi 4 / 5.'] },
        { h: 'Các bước', ol: [
          'Cài ffmpeg: sudo apt install ffmpeg.',
          'Tải bản dòng lệnh ARM64 của phần mềm ghi, giải nén.',
          'Thêm camera và chọn kênh cần ghi (ghi liên tục, theo lịch, hay theo chuyển động).',
          'Đặt thư mục ghi lên ổ gắn ngoài, đặt số ngày giữ bản ghi.',
          'Cài chạy tự động khi Pi khởi động (dịch vụ systemd).',
          'Xem từ xa qua VPN (Tailscale) – không mở cổng ra Internet.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli-linux-arm64, từ 0.5): tCamKit-cli --gateway channel "Cổng" --record always · --record motion --source camera (ghi theo cảnh báo người / xe của camera, từ 0.7) · --gateway set --keep-days 30 · --gateway web-pass (trang web cho điện thoại ở cổng 8787) · --gateway telegram · --gateway install (systemd). Tự xoá bản ghi cũ, tự kiểm tra sức khoẻ đầu ghi mỗi 6 giờ; bản ghi xem được bằng tRec trên máy tính.',
      faq: [
        ['Mất điện Pi có làm hỏng bản ghi không?', 'Bản ghi dạng MP4 phân mảnh 15 phút một tệp – mất điện chỉ mất vài giây cuối, các tệp trước vẫn xem được. Nên dùng bộ lưu điện nhỏ.'],
        ['Pi 3 hoặc Pi Zero có dùng được không?', 'Bản ARM64 cần hệ điều hành 64-bit; Pi 3 chạy được nhưng chậm và chỉ hợp vài camera. Pi Zero không phù hợp.'],
      ],
    },
    en: {
      slug: 'raspberry-pi-camera-recorder', name: 'Turn a Raspberry Pi into a camera recorder',
      title: 'Use a Raspberry Pi 4 / 5 as an IP camera recorder: 24/7 recording, Telegram alerts, phone viewing | tCamKit',
      desc: 'A Raspberry Pi drawing under 10 W can record IP cameras 24/7 instead of an NVR: what you need, step-by-step setup, scheduled or camera-alert recording, and phone viewing over a VPN.',
      h1: 'Turn a Raspberry Pi into a camera recorder',
      lead: 'Don’t want a PC running all day, or another NVR? A Raspberry Pi 4 / 5 with an external drive records several IP cameras, uses very little power and runs silently 24/7.',
      secs: [
        { h: 'What you need', ul: [
          'Raspberry Pi 4 or 5 (4 GB RAM or more), a proper power supply, cooling.',
          'A 64-bit OS (Raspberry Pi OS 64-bit or Ubuntu ARM64).',
          'An external USB 3 drive (SSD or powered HDD) – never record to the SD card.',
          'Wired network to the router; cameras already viewable over RTSP.'] },
        { h: 'How many cameras can a Pi record?', ul: [
          'Recording copies streams as-is (no re-encoding), so CPU load is tiny – network and drive speed are the usual limits.',
          'Software motion detection costs more CPU; using the camera’s own person / vehicle alerts costs almost nothing.',
          'In practice: 4–8 cameras at 2–4MP are comfortable on a Pi 4 / 5.'] },
        { h: 'Steps', ol: [
          'Install ffmpeg: sudo apt install ffmpeg.',
          'Download the recorder’s ARM64 command-line build and extract it.',
          'Add cameras and choose channels to record (continuous, scheduled or on motion).',
          'Point the recordings folder at the external drive and set the days to keep.',
          'Install it to start at boot (systemd service).',
          'View remotely over a VPN (Tailscale) – no ports opened to the Internet.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli-linux-arm64, since 0.5): tCamKit-cli --gateway channel "Gate" --record always · --record motion --source camera (record on the camera’s person / vehicle alerts, since 0.7) · --gateway set --keep-days 30 · --gateway web-pass (phone web page on port 8787) · --gateway telegram · --gateway install (systemd). Old footage is deleted automatically and NVR health is checked every 6 hours; recordings can be played back with tRec on a PC.',
      faq: [
        ['Does a power cut corrupt recordings?', 'Recordings are fragmented MP4, one file per 15 minutes – a cut loses only the last seconds and earlier files stay playable. A small UPS is still a good idea.'],
        ['Can a Pi 3 or Pi Zero be used?', 'The ARM64 build needs a 64-bit OS; a Pi 3 works but is slow and suits only a few cameras. A Pi Zero is not suitable.'],
      ],
    },
  },
  {
    id: 'tailscale', topic: 'an-toan', icon: 'globe', date: '2026-12-24', tools: [], related: ['remote', 'multi-site', 'security'],
    vi: {
      slug: 'xem-camera-tu-xa-tailscale', name: 'Xem camera từ xa bằng Tailscale: từng bước, không mở cổng',
      title: 'Xem camera từ xa qua Tailscale (VPN miễn phí) từng bước: không mở cổng, không cần IP tĩnh, an toàn | tCamKit',
      desc: 'Hướng dẫn từng bước xem camera ở nhà, cửa hàng từ xa bằng Tailscale: cài trên một máy luôn bật, bật subnet router, thêm địa chỉ VPN cho camera – không mở cổng, không cần IP tĩnh.',
      h1: 'Xem camera từ xa bằng Tailscale',
      lead: 'Mở cổng camera ra Internet là cách nhanh nhất để bị dò mật khẩu. Tailscale tạo mạng riêng giữa điện thoại / laptop của bạn với máy ở nhà, giống như đang ở nhà – miễn phí cho cá nhân, cài trong vài phút.',
      secs: [
        { h: 'Tailscale hoạt động thế nào?', ul: [
          'Mỗi thiết bị cài Tailscale được một địa chỉ 100.x.y.z trong mạng riêng của bạn, mã hoá đầu cuối.',
          'Không cần IP tĩnh, không mở cổng; chạy được cả khi nhà mạng dùng CGNAT.',
          'Camera không cần cài gì: một máy trong nhà làm "cổng" (subnet router) chuyển tiếp vào mạng nội bộ.'] },
        { h: 'Cài đặt từng bước', ol: [
          'Tạo tài khoản Tailscale, cài trên máy luôn bật ở nhà (PC, mini PC, Raspberry Pi, NAS hoặc router hỗ trợ).',
          'Trên máy đó bật subnet router cho dải mạng camera, VD: tailscale up --advertise-routes=192.168.1.0/24.',
          'Vào trang quản trị Tailscale › Machines › duyệt route vừa quảng bá.',
          'Cài Tailscale trên điện thoại / laptop, đăng nhập cùng tài khoản.',
          'Từ xa, mở camera bằng chính IP nội bộ (192.168.1.64…) như đang ở nhà.'] },
        { h: 'Lưu ý', ul: [
          'Bật xác thực hai lớp cho tài khoản Tailscale – ai vào được tài khoản là vào được mạng nhà.',
          'Hai địa điểm dùng trùng dải 192.168.1.x thì đổi dải ở một nơi, hoặc cài Tailscale trên máy có địa chỉ riêng ở mỗi nơi.',
          'Băng thông phụ thuộc mạng ở nhà: xem từ xa nên dùng luồng phụ.'] },
      ],
      app: 'tCamKit lưu nhiều địa chỉ cho mỗi thiết bị: địa chỉ chính (LAN) và địa chỉ dự phòng (IP Tailscale 100.x hoặc DDNS – trong hộp thoại Sửa, hoặc --alt khi thêm bằng dòng lệnh). Ở nhà dùng LAN, ra ngoài tự chuyển sang VPN; mỗi ô hiện đường đang dùng (LAN / VPN / WAN). tCam Gateway cài cùng máy với Tailscale thì trang web cho điện thoại xem được từ xa qua địa chỉ 100.x mà không mở cổng.',
      faq: [
        ['Tailscale có miễn phí không?', 'Gói cá nhân miễn phí cho số thiết bị đủ dùng ở nhà / cửa hàng nhỏ. Doanh nghiệp nhiều người dùng xem bảng giá của Tailscale.'],
        ['Có giải pháp tự host thay Tailscale?', 'Có: WireGuard tự dựng (cần mở một cổng UDP), hoặc Headscale. Tailscale dễ nhất cho người không chuyên.'],
      ],
    },
    en: {
      slug: 'remote-camera-viewing-tailscale', name: 'View cameras remotely with Tailscale: step by step, no port forwarding',
      title: 'View cameras remotely with Tailscale (free VPN) step by step: no port forwarding, no static IP, safe | tCamKit',
      desc: 'Step-by-step guide to viewing home or shop cameras remotely with Tailscale: install on an always-on machine, enable a subnet router, add a VPN address for cameras – no ports, no static IP.',
      h1: 'View cameras remotely with Tailscale',
      lead: 'Exposing camera ports to the Internet is the quickest way to get passwords brute-forced. Tailscale builds a private network between your phone / laptop and a machine at home, as if you were home – free for personal use, set up in minutes.',
      secs: [
        { h: 'How Tailscale works', ul: [
          'Every device running Tailscale gets a 100.x.y.z address on your private network, end-to-end encrypted.',
          'No static IP, no port forwarding; works even behind ISP CGNAT.',
          'Cameras need nothing installed: one machine at home acts as a subnet router into the local network.'] },
        { h: 'Step-by-step setup', ol: [
          'Create a Tailscale account and install it on an always-on machine at home (PC, mini PC, Raspberry Pi, NAS or supported router).',
          'On that machine, advertise the camera subnet, e.g. tailscale up --advertise-routes=192.168.1.0/24.',
          'In the Tailscale admin console › Machines › approve the advertised route.',
          'Install Tailscale on your phone / laptop and sign in with the same account.',
          'From anywhere, open cameras by their local IP (192.168.1.64…) as if at home.'] },
        { h: 'Notes', ul: [
          'Enable two-factor authentication on the Tailscale account – whoever gets in reaches your home network.',
          'If two sites use the same 192.168.1.x range, change one, or install Tailscale on a machine with its own address at each site.',
          'Bandwidth depends on the home connection: use sub streams when viewing remotely.'] },
      ],
      app: 'tCamKit stores several addresses per device: the main (LAN) address and backups (a Tailscale 100.x IP or DDNS – in the Edit dialog, or --alt when adding from the command line). At home it uses the LAN, away it switches to the VPN automatically; each tile shows the path in use (LAN / VPN / WAN). Run tCam Gateway on the same machine as Tailscale and its phone web page is reachable remotely over the 100.x address without opening ports.',
      faq: [
        ['Is Tailscale free?', 'The personal plan is free for as many devices as a home / small shop needs. Businesses with many users should check Tailscale’s pricing.'],
        ['A self-hosted alternative?', 'Yes: your own WireGuard (needs one UDP port open) or Headscale. Tailscale is the easiest for non-specialists.'],
      ],
    },
  },
  {
    id: 'stream-settings', topic: 'ket-noi', icon: 'film', date: '2026-12-24', tools: ['tinh-o-cung-camera', 'tao-link-rtsp'], related: ['many-cams', 'storage', 'lag'],
    vi: {
      slug: 'luong-chinh-luong-phu-h265-bitrate', name: 'Luồng chính, luồng phụ, H.264 / H.265, bitrate: cài thế nào cho hợp lý?',
      title: 'Cài đặt camera: luồng chính, luồng phụ, H.264 hay H.265, bitrate, FPS bao nhiêu là hợp lý | tCamKit',
      desc: 'Giải thích luồng chính và luồng phụ của camera, chọn H.264 hay H.265, độ phân giải, số hình / giây và bitrate sao cho hình rõ, ổ cứng lưu lâu và xem nhiều camera không giật.',
      h1: 'Luồng chính, luồng phụ, H.264 / H.265, bitrate',
      lead: 'Trang cấu hình video của camera có cả chục ô số. Để mặc định thường không tối ưu: hình nét mà ổ đầy nhanh, hoặc xem từ xa giật. Vài thông số dưới đây quyết định gần hết chất lượng và dung lượng.',
      secs: [
        { h: 'Luồng chính và luồng phụ', ul: [
          'Luồng chính (main stream): độ phân giải đầy đủ – dùng để ghi và xem phóng to.',
          'Luồng phụ (sub stream): nhỏ (VGA – 720p), nhẹ – dùng cho lưới nhiều ô, xem trên điện thoại, xem từ xa.',
          'Đặt luồng phụ khoảng 640×360 – 1280×720, 10–15 hình / giây, 256–1024 kbps là hợp lý.'] },
        { h: 'H.264 hay H.265?', ul: [
          'H.265 nén tốt hơn khoảng một nửa với cùng chất lượng – ổ lưu được gấp đôi ngày.',
          'H.264 tương thích rộng hơn với phần mềm / trình duyệt cũ.',
          'Các chế độ "+" (H.264+, H.265+, Smart Codec) giảm thêm dung lượng khi cảnh ít thay đổi; có thể làm mờ chi tiết khi có chuyển động nhanh.'] },
        { h: 'Độ phân giải, FPS, bitrate', ul: [
          'FPS: 15 hình / giây là đủ cho giám sát; 25 cho chỗ cần thấy chuyển động nhanh (biển số, quầy thu ngân).',
          'Bitrate: chọn VBR (thay đổi) với mức trần; 2MP H.265 ~1–2 Mbps, 4MP ~2–4 Mbps, 8MP ~4–8 Mbps.',
          'I-frame interval (GOP) bằng khoảng 1–2 lần FPS – tua và xuất đoạn chính xác hơn.',
          'Tăng độ phân giải mà không tăng bitrate thì hình chỉ to hơn chứ không nét hơn.'] },
      ],
      app: 'tCamKit hiện thông tin luồng gốc ngay trên mỗi ô (chuẩn nén, độ phân giải, FPS, luồng chính / phụ, đường kết nối) và trong menu ô › Thông tin luồng. Lưới nhiều ô tự dùng luồng phụ, phóng to dùng luồng chính. Công cụ Tính ổ cứng camera ước tính bitrate theo độ phân giải / chuẩn nén / FPS và số ngày lưu; Tạo link RTSP cho ra đường dẫn luồng chính / phụ theo hãng.',
      faq: [
        ['Luồng phụ có được ghi không?', 'Thường không – đầu ghi và phần mềm ghi luồng chính. Một số đầu ghi cho ghi luồng phụ để tiết kiệm ổ (hình kém).'],
        ['Đổi H.265 xong phần mềm không xem được?', 'Phần mềm / máy cũ có thể chưa giải mã H.265. Dùng phần mềm có ffmpeg đời mới, hoặc để luồng phụ ở H.264 cho thiết bị yếu.'],
      ],
    },
    en: {
      slug: 'main-sub-stream-h265-bitrate-settings', name: 'Main stream, sub stream, H.264 / H.265, bitrate: sensible settings',
      title: 'Camera settings: main vs sub stream, H.264 or H.265, bitrate and FPS that make sense | tCamKit',
      desc: 'Main and sub streams explained, choosing H.264 or H.265, resolution, frames per second and bitrate so images stay clear, drives last longer and many cameras play smoothly.',
      h1: 'Main stream, sub stream, H.264 / H.265, bitrate',
      lead: 'A camera’s video settings page has a dozen numbers. Defaults are rarely ideal: sharp video that fills drives fast, or choppy remote viewing. A few settings decide nearly all of quality and storage.',
      secs: [
        { h: 'Main and sub streams', ul: [
          'Main stream: full resolution – for recording and enlarged viewing.',
          'Sub stream: small (VGA – 720p) and light – for big grids, phones and remote viewing.',
          'A sub stream around 640×360 – 1280×720, 10–15 fps, 256–1024 kbps is sensible.'] },
        { h: 'H.264 or H.265?', ul: [
          'H.265 compresses about twice as well at the same quality – twice the days on the same drive.',
          'H.264 is more widely compatible with older software / browsers.',
          '“+” modes (H.264+, H.265+, Smart Codec) save more when scenes are static; they can blur detail during fast motion.'] },
        { h: 'Resolution, FPS, bitrate', ul: [
          'FPS: 15 is enough for surveillance; 25 where fast motion matters (number plates, tills).',
          'Bitrate: VBR with a ceiling; 2MP H.265 ~1–2 Mbps, 4MP ~2–4 Mbps, 8MP ~4–8 Mbps.',
          'I-frame interval (GOP) about 1–2× the FPS – more precise seeking and clip export.',
          'Raising resolution without raising bitrate makes images bigger, not sharper.'] },
      ],
      app: 'tCamKit shows the source stream info right on each tile (codec, resolution, FPS, main / sub, connection path) and in tile menu › Stream info. Big grids use sub streams automatically, enlarged tiles the main stream. The CCTV storage calculator estimates bitrate from resolution / codec / FPS and the days you keep; the RTSP URL generator gives main / sub stream URLs by brand.',
      faq: [
        ['Is the sub stream recorded?', 'Usually not – NVRs and recording software record the main stream. Some NVRs can record the sub stream to save space (lower quality).'],
        ['After switching to H.265 the software shows nothing?', 'Older software / PCs may not decode H.265. Use software with a recent ffmpeg, or keep the sub stream on H.264 for weak devices.'],
      ],
    },
  },
  {
    id: 'viewer-account', topic: 'an-toan', icon: 'lock-keyhole', date: '2026-12-24', tools: [], related: ['security', 'handover', 'remote'],
    vi: {
      slug: 'tao-tai-khoan-chi-xem-camera', name: 'Tạo tài khoản chỉ xem cho camera, đầu ghi',
      title: 'Tạo tài khoản phụ chỉ xem trên camera, đầu ghi Hikvision, Dahua: không dùng chung mật khẩu admin | tCamKit',
      desc: 'Đừng đưa mật khẩu admin cho mọi người và mọi phần mềm. Cách tạo tài khoản phụ chỉ có quyền xem trên đầu ghi, phân quyền theo kênh, và quyền nào cần thêm cho cảnh báo, xem lại.',
      h1: 'Tạo tài khoản chỉ xem cho camera, đầu ghi',
      lead: 'Cả nhà, nhân viên, thợ bảo trì và mọi phần mềm đều dùng chung tài khoản admin là chuyện rất hay gặp. Lộ một chỗ là mất quyền cả hệ thống – ai cũng đổi được mật khẩu, xoá bản ghi, tắt camera.',
      secs: [
        { h: 'Vì sao nên có tài khoản phụ?', ul: [
          'Tài khoản admin có toàn quyền: đổi cấu hình, xoá ổ, nâng cấp firmware.',
          'Người chỉ cần xem không nên có quyền đó – lỡ tay hoặc bị lộ cũng không phá được hệ thống.',
          'Nhân viên nghỉ việc chỉ cần xoá tài khoản của họ, không phải đổi mật khẩu cho cả nhà.'] },
        { h: 'Tạo tài khoản phụ', ol: [
          'Trang quản trị đầu ghi › Cấu hình › Hệ thống › Quản lý người dùng (User Management) › Thêm.',
          'Loại người dùng: Operator / User (không chọn Administrator).',
          'Chỉ tích quyền cần thiết: Xem trực tiếp (Live View), có thể thêm Xem lại (Playback); bỏ Cấu hình, Định dạng ổ, Nâng cấp, Tắt máy.',
          'Giới hạn theo kênh nếu cần (VD nhân viên chỉ xem quầy, không xem phòng riêng).',
          'Đặt mật khẩu mạnh riêng cho tài khoản này.'] },
        { h: 'Phần mềm cần quyền gì?', ul: [
          'Xem trực tiếp qua RTSP: quyền Xem trực tiếp (Live View).',
          'Xem lại / tải đoạn ghi từ đầu ghi: thêm quyền Xem lại (Playback).',
          'Nhận cảnh báo và đọc thông tin ổ cứng, giờ: tuỳ hãng cần thêm quyền nhận thông báo / xem trạng thái – nếu phần mềm báo thiếu quyền thì thêm đúng quyền đó, không cần quyền admin.'] },
      ],
      app: 'tCamKit dùng được tài khoản phụ cho mọi việc chỉ đọc: xem trực tiếp, xem lại, nhận cảnh báo, kiểm tra sức khoẻ – không bao giờ đổi cấu hình thiết bị. Mật khẩu được mã hóa trên máy, không hiện lại ở bất cứ đâu; sai mật khẩu thì app thử lại thưa để không khoá tài khoản. Biên bản bàn giao (Sức khoẻ › Báo cáo bàn giao) không chứa tài khoản / mật khẩu.',
      faq: [
        ['Thợ lắp đặt có nên giữ tài khoản admin?', 'Admin nên thuộc về chủ nhà. Thợ dùng một tài khoản riêng (có thể tạm cấp quyền cao khi bảo trì rồi hạ lại).'],
        ['App của hãng trên điện thoại có dùng được tài khoản phụ?', 'Được – thêm thiết bị trong app bằng tài khoản phụ; quyền trong app theo quyền của tài khoản đó.'],
      ],
    },
    en: {
      slug: 'create-view-only-camera-account', name: 'Create a view-only account on cameras and NVRs',
      title: 'Create a view-only user on Hikvision and Dahua cameras / NVRs: stop sharing the admin password | tCamKit',
      desc: 'Don’t hand the admin password to everyone and every app. How to create a secondary view-only user on an NVR, restrict it per channel, and which extra rights alerts and playback need.',
      h1: 'Create a view-only account on cameras and NVRs',
      lead: 'The whole family, staff, the installer and every app sharing the admin account is very common. One leak and the whole system is gone – anyone can change passwords, wipe recordings or turn cameras off.',
      secs: [
        { h: 'Why a secondary account?', ul: [
          'Admin has full control: configuration, formatting drives, firmware upgrades.',
          'People who only need to watch shouldn’t have that – mistakes or leaks then can’t break the system.',
          'When someone leaves, delete their account instead of changing the password for everyone.'] },
        { h: 'Create the secondary account', ol: [
          'NVR web page › Configuration › System › User Management › Add.',
          'User type: Operator / User (not Administrator).',
          'Tick only what’s needed: Live View, maybe Playback; untick Configuration, Format, Upgrade, Shutdown.',
          'Restrict channels if needed (e.g. staff see the till, not private rooms).',
          'Give this account its own strong password.'] },
        { h: 'What software needs', ul: [
          'Live viewing over RTSP: the Live View right.',
          'Playback / downloading NVR clips: add Playback.',
          'Alerts and reading drive / clock status: depending on the brand, add the notification / status right – if the software reports missing permission, add exactly that, no admin needed.'] },
      ],
      app: 'tCamKit works with a secondary account for everything read-only: live view, playback, alerts, health checks – it never changes device settings. Passwords are encrypted on the PC and never shown again; wrong passwords are retried slowly so the account isn’t locked. The handover report (Health › Handover report) contains no usernames / passwords.',
      faq: [
        ['Should the installer keep the admin account?', 'Admin should belong to the owner. The installer uses a separate account (temporarily raised for maintenance, then lowered).'],
        ['Does the vendor phone app work with a secondary account?', 'Yes – add the device in the app with the secondary account; the app follows that account’s rights.'],
      ],
    },
  },
];

/** đường dẫn trang tổng hợp (không có a) hoặc một bài – giống tFolderAudit: /bai-viet/<slug vi> · /en/guides/<slug en> */
export const artPath = (lang, a) => ARTICLE_HUB.path[lang === 'en' ? 'en' : 'vi'] + (a ? '/' + a[lang === 'en' ? 'en' : 'vi'].slug : '');
export const articleById = (id) => ARTICLES.find((a) => a.id === id) || null;
export const topicById = (id) => TOPICS.find((x) => x.id === id) || null;
export const topicBySlug = (lang, slug) => TOPICS.find((x) => x.slug[lang === 'en' ? 'en' : 'vi'] === slug) || null;
export const topicPath = (lang, tp) => ARTICLE_HUB.path[lang === 'en' ? 'en' : 'vi'] + '/cat/' + tp.slug[lang === 'en' ? 'en' : 'vi'];
export const articleBySlug = (lang, slug) => ARTICLES.find((a) => a[lang === 'en' ? 'en' : 'vi'].slug === slug) || null;
/** bài từng đặt ở gốc tên miền (/<slug vi>, /en/<slug vi> – 20/12/2026, vài giờ) → 301 về /blog/… */
export const LEGACY_ROOT = ['xem-camera-tren-may-tinh', 'rtsp-la-gi', 'onvif-la-gi', 'tim-ip-camera', 'xem-camera-tu-xa', 'ghi-hinh-camera-bang-may-tinh',
  'camera-ghi-duoc-bao-lau', 'xem-lai-trich-xuat-camera', 'dieu-khien-camera-ptz', 'camera-wifi-p2p-xem-tren-may-tinh', 'bao-mat-camera'];   // cố định – không thêm bài mới
