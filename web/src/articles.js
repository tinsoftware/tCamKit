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
      app: 'Công cụ Tạo link RTSP trên trang này ghép đường dẫn đúng cho hơn 15 dòng hãng ngay trên trình duyệt (mật khẩu không gửi đi đâu). tCamKit bản máy tính còn tự kiểm tra luồng (độ phân giải, FPS, chuẩn nén) và lấy đường dẫn qua ONVIF khi bạn không biết hãng.',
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
      app: 'The RTSP URL generator on this site builds the right URL for 15+ brand families in your browser (your password goes nowhere). tCamKit for desktop also checks the stream (resolution, FPS, codec) and gets the URL over ONVIF when you don’t know the brand.',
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
  {
    id: 'offline', topic: 'xem-camera', icon: 'circle-help', date: '2026-12-25', tools: ['tao-link-rtsp'], related: ['lag', 'find-ip', 'static-ip'],
    vi: {
      slug: 'camera-mat-ket-noi-offline-nguyen-nhan', name: 'Camera báo mất kết nối, offline: nguyên nhân và cách kiểm tra',
      title: 'Camera báo mất kết nối, không có hình, offline: 10 nguyên nhân thường gặp và cách kiểm tra từng bước | tCamKit',
      desc: 'Camera đang xem bỗng báo mất kết nối, đầu ghi báo Video Loss? Cách khoanh vùng nguyên nhân: nguồn, dây mạng, IP đổi, sai mật khẩu, RTSP tắt, mạng quá tải – kiểm tra theo thứ tự từ dễ đến khó.',
      h1: 'Camera báo mất kết nối, offline: nguyên nhân và cách kiểm tra',
      lead: 'Một camera không lên hình có thể do chục lý do, từ cái nguồn lỏng tới địa chỉ IP bị đổi. Kiểm tra theo thứ tự từ ngoài vào trong sẽ nhanh hơn nhiều so với đoán mò.',
      secs: [
        { h: 'Kiểm tra theo thứ tự', ol: [
          'Nguồn: đèn camera / switch PoE có sáng không; camera có kêu tạch khi chuyển hồng ngoại ban đêm không.',
          'Dây mạng: đầu bấm lỏng, dây bị chuột cắn, cắm sang cổng switch khác thử.',
          'Địa chỉ IP: router cấp IP mới sau khi mất điện – camera chuyển sang IP khác.',
          'Mật khẩu: ai đó vừa đổi mật khẩu, hoặc camera khoá tài khoản sau nhiều lần đăng nhập sai.',
          'RTSP / ONVIF bị tắt sau khi cập nhật firmware hoặc đặt lại cấu hình.',
          'Mạng quá tải: nhiều camera luồng chính qua wifi / dây mạng yếu.'] },
        { h: 'Đọc thông báo lỗi', ul: [
          '"Không kết nối được" – camera tắt, sai IP hoặc khác mạng (kiểm tra nguồn, dây, IP).',
          '"Sai tài khoản hoặc mật khẩu" – nhập lại; đợi vài phút nếu camera đang khoá tài khoản.',
          '"Từ chối kết nối" – cổng RTSP sai hoặc RTSP đang tắt trên camera.',
          '"Sai đường dẫn luồng" – kênh / luồng không tồn tại (sai số kênh, sai mẫu đường dẫn của hãng).'] },
        { h: 'Phòng tránh', ul: [
          'Đặt IP tĩnh hoặc giữ IP trên router cho mọi camera, đầu ghi.',
          'Dùng nguồn / switch PoE có lưu điện cho hệ thống quan trọng.',
          'Kiểm tra định kỳ để phát hiện kênh mất kết nối trước khi cần xem lại.'] },
      ],
      app: 'tCamKit hiện lỗi dễ hiểu ngay trên ô (không kết nối được, sai mật khẩu, từ chối kết nối, sai đường dẫn) và tự kết nối lại; sai mật khẩu thì thử lại thưa để không khoá tài khoản. Tổng quan cho biết thiết bị nào không kết nối được (chỉ kiểm tra cổng, không đăng nhập). Sức khoẻ thiết bị liệt kê kênh đầu ghi mất kết nối; tScan dò lại camera để biết IP mới.',
      faq: [
        ['Đầu ghi vẫn có hình mà phần mềm báo mất kết nối?', 'Thường do sai mật khẩu / tài khoản không có quyền xem, sai cổng RTSP, hoặc máy tính khác mạng với đầu ghi.'],
        ['Camera mất kết nối mỗi đêm?', 'Hay gặp khi bật hồng ngoại làm nguồn yếu bị sụt áp, hoặc nguồn PoE không đủ công suất. Thay nguồn / switch PoE mạnh hơn.'],
      ],
    },
    en: {
      slug: 'camera-offline-no-video-causes', name: 'Camera offline or disconnected: causes and how to check',
      title: 'Camera disconnected, no video, offline: 10 common causes and a step-by-step check | tCamKit',
      desc: 'A camera suddenly shows “disconnected” or the NVR reports video loss? Narrow it down: power, cable, changed IP, wrong password, RTSP disabled, overloaded network – checked from easiest to hardest.',
      h1: 'Camera offline or disconnected: causes and how to check',
      lead: 'A camera with no video can have a dozen causes, from a loose power plug to a changed IP address. Checking from the outside in is far faster than guessing.',
      secs: [
        { h: 'Check in this order', ol: [
          'Power: are the camera / PoE switch lights on; does the camera click when switching to night mode?',
          'Cable: loose connectors, chewed cable, try another switch port.',
          'IP address: the router handed out a new IP after a power cut.',
          'Password: someone changed it, or the camera locked the account after failed logins.',
          'RTSP / ONVIF disabled after a firmware update or factory reset.',
          'Network overload: many main streams over Wi-Fi or a weak link.'] },
        { h: 'Reading the error', ul: [
          '“Cannot connect” – camera off, wrong IP or different network (check power, cable, IP).',
          '“Wrong username or password” – re-enter it; wait a few minutes if the camera locked the account.',
          '“Connection refused” – wrong RTSP port or RTSP disabled on the camera.',
          '“Wrong stream path” – the channel / stream doesn’t exist (wrong channel number or brand URL pattern).'] },
        { h: 'Prevention', ul: [
          'Give every camera and NVR a static IP or a DHCP reservation on the router.',
          'Use a UPS-backed power supply / PoE switch for important systems.',
          'Check regularly so offline channels are found before you need footage.'] },
      ],
      app: 'tCamKit shows a plain-language error right on the tile (cannot connect, wrong password, connection refused, wrong stream path) and reconnects automatically; wrong passwords are retried slowly so the account isn’t locked. Overview shows which devices are unreachable (port check only, no login). Device health lists offline NVR channels; tScan rediscovers cameras to find a new IP.',
      faq: [
        ['The NVR shows video but the software says disconnected?', 'Usually a wrong password / an account without view rights, a wrong RTSP port, or the PC being on a different network from the NVR.'],
        ['The camera drops every night?', 'Common when infrared switches on and a weak power supply sags, or the PoE budget is too small. Use a stronger power supply / PoE switch.'],
      ],
    },
  },
  {
    id: 'static-ip', topic: 'ket-noi', icon: 'network', date: '2026-12-25', tools: [], related: ['find-ip', 'offline', 'tailscale'],
    vi: {
      slug: 'dat-ip-tinh-cho-camera', name: 'Đặt IP tĩnh cho camera, đầu ghi để không mất kết nối',
      title: 'Đặt IP tĩnh cho camera, đầu ghi (hoặc giữ IP trên router) để không mất kết nối sau khi mất điện | tCamKit',
      desc: 'Camera dùng IP động (DHCP) dễ đổi địa chỉ sau khi router khởi động lại, làm đầu ghi và phần mềm mất kết nối. Hai cách giữ địa chỉ cố định: đặt IP tĩnh trên camera hoặc giữ IP trên router.',
      h1: 'Đặt IP tĩnh cho camera, đầu ghi',
      lead: 'Sáng ra cả hệ thống camera mất hình sau một đêm cúp điện – rất hay do router cấp lại địa chỉ IP khác cho camera. Cố định địa chỉ là việc nên làm ngay khi lắp.',
      secs: [
        { h: 'Vì sao IP bị đổi?', ul: [
          'Mặc định camera nhận IP tự động (DHCP) từ router.',
          'Router khởi động lại hoặc hết hạn cấp phát có thể đưa camera địa chỉ khác.',
          'Đầu ghi / phần mềm vẫn gọi địa chỉ cũ nên báo mất kết nối.'] },
        { h: 'Cách 1: giữ IP trên router (khuyên dùng)', ol: [
          'Vào trang quản trị router › DHCP › Danh sách thiết bị.',
          'Tìm camera theo địa chỉ MAC (in trên nhãn camera hoặc hiện trong công cụ dò).',
          'Chọn "Giữ địa chỉ" / Address Reservation / Static Lease.',
          'Khởi động lại camera để nhận đúng địa chỉ.'] },
        { h: 'Cách 2: đặt IP tĩnh trên camera', ol: [
          'Trang quản trị camera › Mạng › TCP/IP › bỏ DHCP.',
          'Chọn địa chỉ cùng dải với router nhưng ngoài vùng router tự cấp (VD router cấp .100–.200 thì dùng .20–.99).',
          'Nhập Subnet mask (thường 255.255.255.0), Gateway (IP router), DNS (IP router hoặc 8.8.8.8).',
          'Ghi lại danh sách IP từng camera để bảo trì về sau.'] },
      ],
      app: 'tScan trong tCamKit dò camera trên mọi card mạng và hiện IP, MAC, số sê-ri – tiện để giữ IP trên router. Mỗi thiết bị trong tCamKit có thêm ô Địa chỉ dự phòng (DDNS, IP VPN): địa chỉ chính không kết nối được thì app tự thử địa chỉ khác.',
      faq: [
        ['Đặt trùng IP với thiết bị khác thì sao?', 'Hai thiết bị cùng IP sẽ chập chờn cả hai. Luôn chọn địa chỉ ngoài vùng router tự cấp và kiểm tra chưa có thiết bị nào dùng.'],
        ['Camera nối vào đầu ghi PoE có cần đặt IP không?', 'Đầu ghi PoE thường tự cấp và quản lý IP cho camera ở mạng riêng của nó – không cần đặt tay.'],
      ],
    },
    en: {
      slug: 'set-static-ip-for-cameras', name: 'Give cameras and NVRs a static IP so they stay connected',
      title: 'Set a static IP for cameras and NVRs (or reserve it on the router) so they stay connected after power cuts | tCamKit',
      desc: 'Cameras on dynamic IP (DHCP) can change address after a router restart, so the NVR and software lose them. Two ways to fix the address: a static IP on the camera or a reservation on the router.',
      h1: 'Give cameras and NVRs a static IP',
      lead: 'The whole system shows no video after a night-time power cut – very often because the router handed cameras different IP addresses. Fixing addresses is worth doing right at installation.',
      secs: [
        { h: 'Why the IP changes', ul: [
          'By default cameras get an automatic IP (DHCP) from the router.',
          'A router restart or lease expiry can give the camera another address.',
          'The NVR / software still calls the old address and reports disconnected.'] },
        { h: 'Option 1: reserve the IP on the router (recommended)', ol: [
          'Router web page › DHCP › client list.',
          'Find the camera by MAC address (on its label or shown by a discovery tool).',
          'Choose Address Reservation / Static Lease.',
          'Restart the camera so it takes the reserved address.'] },
        { h: 'Option 2: static IP on the camera', ol: [
          'Camera web page › Network › TCP/IP › turn DHCP off.',
          'Pick an address in the router’s range but outside its DHCP pool (e.g. pool .100–.200, use .20–.99).',
          'Enter the subnet mask (usually 255.255.255.0), gateway (router IP), DNS (router IP or 8.8.8.8).',
          'Keep a list of each camera’s IP for maintenance.'] },
      ],
      app: 'tCamKit’s tScan discovers cameras on every network adapter and shows IP, MAC and serial – handy for router reservations. Each device in tCamKit also has a Backup addresses field (DDNS, VPN IP): if the main address fails, the app tries the others automatically.',
      faq: [
        ['What if the IP clashes with another device?', 'Two devices on one IP both become unreliable. Always pick an address outside the DHCP pool and check nothing else uses it.'],
        ['Do cameras on a PoE NVR need a static IP?', 'A PoE NVR usually assigns and manages camera IPs on its own internal network – no manual setup needed.'],
      ],
    },
  },
  {
    id: 'poe', topic: 'ket-noi', icon: 'link', date: '2026-12-25', tools: ['tinh-nguon-poe'], related: ['offline', 'nvr-dvr', 'static-ip'],
    vi: {
      slug: 'poe-la-gi-cap-nguon-camera', name: 'PoE là gì? Cấp nguồn camera qua dây mạng',
      title: 'PoE là gì? Cấp nguồn camera IP qua dây mạng, chọn switch PoE, đầu ghi PoE, khoảng cách tối đa | tCamKit',
      desc: 'PoE cho phép một sợi dây mạng vừa truyền hình vừa cấp nguồn cho camera. Chuẩn 802.3af / at, công suất cần cho camera có hồng ngoại / PTZ, khoảng cách 100 m và lỗi hay gặp.',
      h1: 'PoE là gì? Cấp nguồn camera qua dây mạng',
      lead: 'Không phải kéo thêm dây điện tới từng camera: với PoE (Power over Ethernet), một sợi dây mạng làm cả hai việc. Đây là cách lắp camera IP gọn và bền nhất hiện nay.',
      secs: [
        { h: 'Các chuẩn PoE', ul: [
          '802.3af (PoE): tối đa ~15 W mỗi cổng – đủ cho đa số camera cố định.',
          '802.3at (PoE+): tối đa ~30 W – camera có hồng ngoại mạnh, có sưởi, PTZ nhỏ.',
          '802.3bt (PoE++): 60–90 W – camera PTZ lớn, đèn chiếu sáng.',
          'Tránh "PoE thụ động" 12 V / 24 V không chuẩn nếu không chắc camera hỗ trợ.'] },
        { h: 'Chọn switch / đầu ghi PoE', ul: [
          'Cộng công suất mọi camera, cộng thêm 20–30 % dự phòng – tổng phải nhỏ hơn "PoE budget" của switch.',
          'Đầu ghi có cổng PoE: cắm thẳng camera, gọn, tự cấp IP.',
          'Switch PoE + đầu ghi thường: linh hoạt khi camera ở xa đầu ghi.'] },
        { h: 'Khoảng cách và dây', ul: [
          'Tối đa 100 m mỗi đoạn với dây Cat5e / Cat6 lõi đồng.',
          'Dây lõi nhôm / đồng pha nhôm giá rẻ làm sụt áp – camera chập chờn ban đêm.',
          'Xa hơn 100 m: dùng switch PoE trung gian, bộ kéo dài PoE hoặc cáp quang.'] },
      ],
      app: 'tCamKit không điều khiển nguồn PoE, nhưng giúp phát hiện hậu quả: Tổng quan cho biết thiết bị nào mất kết nối, Sức khoẻ đầu ghi liệt kê kênh mất kết nối, cảnh báo "mất tín hiệu" từ đầu ghi được ghi nhật ký – thường là dấu hiệu nguồn PoE không đủ hoặc dây kém.',
      faq: [
        ['Camera chỉ mất hình vào ban đêm?', 'Hồng ngoại bật làm camera tốn điện hơn; switch PoE thiếu công suất hoặc dây kém sẽ làm camera khởi động lại. Kiểm tra PoE budget và chất lượng dây.'],
        ['Camera không hỗ trợ PoE có dùng được switch PoE không?', 'Switch PoE chuẩn chỉ cấp điện khi thiết bị yêu cầu – camera không hỗ trợ vẫn dùng như cổng mạng thường. Cần nguồn riêng hoặc bộ tách PoE.'],
      ],
    },
    en: {
      slug: 'what-is-poe-power-cameras', name: 'What is PoE? Powering cameras over the network cable',
      title: 'What is PoE? Powering IP cameras over Ethernet, choosing a PoE switch or NVR, maximum distance | tCamKit',
      desc: 'PoE lets one network cable carry both video and power to a camera. The 802.3af / at standards, power needed for infrared / PTZ cameras, the 100 m limit and common problems.',
      h1: 'What is PoE? Powering cameras over the network cable',
      lead: 'No separate power run to each camera: with PoE (Power over Ethernet) one network cable does both jobs. It is the neatest and most reliable way to install IP cameras today.',
      secs: [
        { h: 'PoE standards', ul: [
          '802.3af (PoE): up to ~15 W per port – enough for most fixed cameras.',
          '802.3at (PoE+): up to ~30 W – strong infrared, heaters, small PTZ.',
          '802.3bt (PoE++): 60–90 W – large PTZ cameras, floodlights.',
          'Avoid non-standard “passive PoE” 12 V / 24 V unless the camera supports it.'] },
        { h: 'Choosing a PoE switch / NVR', ul: [
          'Add up every camera’s power plus 20–30 % headroom – it must stay below the switch’s PoE budget.',
          'An NVR with PoE ports: plug cameras straight in, tidy, IPs assigned automatically.',
          'PoE switch + regular NVR: flexible when cameras are far from the NVR.'] },
        { h: 'Distance and cable', ul: [
          'Up to 100 m per run with solid-copper Cat5e / Cat6.',
          'Cheap copper-clad aluminium cable drops voltage – cameras flicker at night.',
          'Beyond 100 m: an intermediate PoE switch, a PoE extender or fibre.'] },
      ],
      app: 'tCamKit doesn’t control PoE power, but helps spot the symptoms: Overview shows unreachable devices, NVR health lists offline channels, and “video loss” alerts from the NVR are logged – typical signs of an insufficient PoE budget or poor cable.',
      faq: [
        ['The camera only drops at night?', 'Infrared raises power draw; a PoE switch short on budget or poor cable makes the camera reboot. Check the PoE budget and cable quality.'],
        ['Can a non-PoE camera use a PoE switch?', 'A standard PoE switch only supplies power when the device asks for it – a non-PoE camera works like on a normal port and needs its own supply or a PoE splitter.'],
      ],
    },
  },
  {
    id: 'night-vision', topic: 'xem-camera', icon: 'moon', date: '2026-12-25', tools: [], related: ['placement', 'resolution', 'offline'],
    vi: {
      slug: 'camera-ban-dem-bi-mo-nhieu', name: 'Camera ban đêm bị mờ, nhiễu, trắng xoá: cách khắc phục',
      title: 'Camera ban đêm bị mờ, nhiễu hạt, loá trắng, không có màu: hồng ngoại, Full Color, ColorVu – cách khắc phục | tCamKit',
      desc: 'Ban ngày rõ mà ban đêm mờ, nhiễu hạt, loá trắng một góc? Nguyên nhân thường gặp: hồng ngoại dội vào kính / tường, mạng nhện, đèn chói, bitrate thấp – và khi nào nên chọn camera có màu ban đêm.',
      h1: 'Camera ban đêm bị mờ, nhiễu, trắng xoá',
      lead: 'Phần lớn sự cố cần xem lại lại xảy ra vào ban đêm – đúng lúc hình camera kém nhất. Vài chỉnh sửa nhỏ về vị trí và cài đặt cải thiện rất nhiều.',
      secs: [
        { h: 'Nguyên nhân thường gặp', ul: [
          'Hồng ngoại dội ngược: camera lắp sát tường, mái hiên, hoặc nhìn qua kính cửa sổ – hình loá trắng.',
          'Mạng nhện, côn trùng bám gần ống kính phản chiếu hồng ngoại thành đốm sáng, còn gây báo chuyển động nhầm.',
          'Đèn chói chiếu thẳng vào camera làm vùng tối đen kịt.',
          'Bitrate quá thấp: ban đêm hình nhiễu hạt cần nhiều bitrate hơn ban ngày.'] },
        { h: 'Khắc phục', ul: [
          'Dời camera ra xa tường / mái, không đặt sau kính; lau ống kính định kỳ.',
          'Bật WDR / BLC khi có đèn chói; chỉnh độ nhạy chuyển ngày / đêm.',
          'Tăng bitrate tối đa (VBR) để ban đêm bớt vỡ hình.',
          'Thêm đèn chiếu sáng nhẹ ở khu vực cần nhìn màu (cổng, sân).'] },
        { h: 'Có nên dùng camera màu ban đêm?', ul: [
          'Camera Full Color / ColorVu dùng cảm biến nhạy sáng + đèn trắng nhẹ để có màu ban đêm – nhận dạng quần áo, xe dễ hơn.',
          'Đèn trắng có thể làm phiền hàng xóm; nhiều mẫu cho chế độ thông minh chỉ bật đèn khi có người.',
          'Nơi hoàn toàn tối và kín đáo vẫn nên dùng hồng ngoại.'] },
      ],
      app: 'Khi xem lại đoạn ban đêm trong tRec của tCamKit, dùng S để xem từng khung hình và phóng to một ô (luồng chính) để thấy rõ chi tiết; thông tin luồng trên ô cho biết độ phân giải, FPS đang nhận. Mạng nhện gây báo chuyển động nhầm? Dùng cảnh báo người / xe của camera AI thay cho chuyển động thường.',
      faq: [
        ['Ban đêm hình chuyển sang đen trắng là lỗi?', 'Không – camera hồng ngoại chuyển đen trắng để nhìn trong bóng tối. Muốn có màu cần camera Full Color / ColorVu hoặc đủ ánh sáng.'],
        ['Hồng ngoại chiếu được bao xa?', 'Ghi trên thông số (VD 30 m, 50 m) là điều kiện lý tưởng; thực tế để nhận diện người nên tính khoảng một nửa.'],
      ],
    },
    en: {
      slug: 'night-camera-blurry-noisy-fix', name: 'Blurry, noisy or washed-out night video: fixes',
      title: 'Camera night video blurry, grainy, washed out, no colour: infrared, Full Color, ColorVu – how to fix | tCamKit',
      desc: 'Sharp by day but blurry, grainy or washed out at night? Usual causes: infrared bouncing off glass / walls, cobwebs, glare, low bitrate – and when a colour-at-night camera is worth it.',
      h1: 'Blurry, noisy or washed-out night video',
      lead: 'Most incidents you need to review happen at night – exactly when camera video is worst. A few small changes to placement and settings help a lot.',
      secs: [
        { h: 'Common causes', ul: [
          'Infrared bounce-back: camera close to a wall or eave, or looking through a window – washed-out image.',
          'Cobwebs and insects near the lens reflect infrared as bright blobs and trigger false motion.',
          'Bright lights pointed at the camera make dark areas black.',
          'Bitrate too low: grainy night images need more bitrate than daytime.'] },
        { h: 'Fixes', ul: [
          'Move the camera away from walls / eaves, never behind glass; clean the lens regularly.',
          'Enable WDR / BLC against glare; adjust day / night switch sensitivity.',
          'Raise the maximum bitrate (VBR) so night video breaks up less.',
          'Add gentle lighting where you need colour (gate, yard).'] },
        { h: 'Is a colour-at-night camera worth it?', ul: [
          'Full Color / ColorVu cameras use a light-sensitive sensor plus a soft white light for colour at night – clothes and vehicles are easier to identify.',
          'White light can bother neighbours; many models only switch it on when a person appears.',
          'Completely dark, discreet spots are still best with infrared.'] },
      ],
      app: 'When reviewing night footage in tCamKit’s tRec, press S to step frame by frame and enlarge a tile (main stream) for detail; the stream info on each tile shows the resolution and FPS received. Cobwebs causing false motion alerts? Use the AI camera’s person / vehicle alerts instead of plain motion.',
      faq: [
        ['Night video turns black and white – is that a fault?', 'No – infrared cameras switch to black and white to see in the dark. For colour you need a Full Color / ColorVu camera or enough light.'],
        ['How far does infrared reach?', 'The spec (e.g. 30 m, 50 m) is ideal conditions; to recognise a person, count on about half.'],
      ],
    },
  },
  {
    id: 'wifi-weak', topic: 'ket-noi', icon: 'loader-circle', date: '2026-12-25', tools: [], related: ['lag', 'p2p', 'offline'],
    vi: {
      slug: 'camera-wifi-hay-mat-ket-noi', name: 'Camera wifi hay mất kết nối, giật: cách khắc phục',
      title: 'Camera wifi hay mất kết nối, giật lag: sóng yếu, băng 2.4 GHz, kênh nhiễu, bộ kích sóng – cách khắc phục | tCamKit',
      desc: 'Camera wifi chập chờn, rớt mạng, hình giật? Kiểm tra cường độ sóng, kênh wifi bị nhiễu, băng 2.4 GHz, số camera trên một router, và khi nào nên chuyển sang dây mạng hoặc mesh.',
      h1: 'Camera wifi hay mất kết nối, giật',
      lead: 'Camera wifi lắp nhanh nhưng phụ thuộc hoàn toàn vào sóng. Phần lớn camera giá rẻ chỉ dùng băng 2.4 GHz – băng đông đúc nhất – nên rất dễ chập chờn khi xa router hoặc cách tường dày.',
      secs: [
        { h: 'Nguyên nhân', ul: [
          'Sóng yếu: xa router, xuyên qua tường bê tông, cửa cuốn kim loại.',
          'Kênh 2.4 GHz trùng với wifi hàng xóm, lò vi sóng, thiết bị Bluetooth.',
          'Router phổ thông quá tải khi nhiều camera cùng đẩy luồng chính.',
          'Mật khẩu / tên wifi đổi, router bật chế độ chỉ 5 GHz hoặc WPA3 mà camera không hỗ trợ.'] },
        { h: 'Khắc phục', ul: [
          'Đặt router / bộ phát mesh gần camera, đường truyền ít tường nhất.',
          'Chọn kênh 1, 6 hoặc 11 ít nhiễu nhất; tách tên wifi 2.4 GHz riêng nếu router gộp băng.',
          'Giảm bitrate, độ phân giải luồng chính; xem trên phần mềm bằng luồng phụ.',
          'Camera quan trọng hoặc xa: kéo dây mạng (PoE) – ổn định hơn hẳn.'] },
        { h: 'Bao nhiêu camera wifi là quá nhiều?', p: ['Router gia đình thường gánh tốt 4–6 camera 2MP; nhiều hơn nên dùng router / mesh tốt hơn hoặc tách camera sang mạng riêng. Camera ghi lên thẻ nhớ vẫn nên có dây nếu cần xem liên tục.'] },
      ],
      app: 'tCamKit xem camera wifi qua RTSP / ONVIF nếu camera hỗ trợ: lưới nhiều ô tự dùng luồng phụ cho nhẹ mạng, tự kết nối lại khi rớt (2 → 30 giây), ô hiện "đang thử lại" thay vì treo. Camera chỉ xem được bằng app P2P của hãng thì không xem được qua RTSP.',
      faq: [
        ['Có nên dùng bộ kích sóng (repeater)?', 'Được nhưng băng thông giảm một nửa. Hệ thống mesh hoặc kéo một sợi dây tới điểm phát gần camera ổn định hơn.'],
        ['Camera wifi 5 GHz có tốt hơn?', 'Ít nhiễu và nhanh hơn nhưng xuyên tường kém. Dùng tốt khi camera gần router.'],
      ],
    },
    en: {
      slug: 'wifi-camera-keeps-disconnecting', name: 'Wi-Fi camera keeps disconnecting or lagging: fixes',
      title: 'Wi-Fi camera keeps disconnecting or lagging: weak signal, 2.4 GHz band, interference, extenders – fixes | tCamKit',
      desc: 'Wi-Fi camera unstable, dropping off, choppy? Check signal strength, crowded Wi-Fi channels, the 2.4 GHz band, how many cameras share one router, and when to switch to cable or mesh.',
      h1: 'Wi-Fi camera keeps disconnecting or lagging',
      lead: 'Wi-Fi cameras install quickly but depend entirely on signal. Most budget cameras only use 2.4 GHz – the most crowded band – so they flicker easily when far from the router or behind thick walls.',
      secs: [
        { h: 'Causes', ul: [
          'Weak signal: far from the router, through concrete walls or metal shutters.',
          '2.4 GHz channel shared with neighbours’ Wi-Fi, microwaves, Bluetooth devices.',
          'A consumer router overloaded when several cameras push main streams.',
          'Wi-Fi name / password changed, or the router switched to 5 GHz-only or WPA3 that the camera doesn’t support.'] },
        { h: 'Fixes', ul: [
          'Put the router / mesh node near the camera with as few walls as possible.',
          'Pick the least crowded of channels 1, 6 or 11; give 2.4 GHz its own network name if the router merges bands.',
          'Lower the main stream bitrate / resolution; view with the sub stream in software.',
          'Important or distant cameras: run a cable (PoE) – far more stable.'] },
        { h: 'How many Wi-Fi cameras is too many?', p: ['A home router usually handles 4–6 cameras at 2MP; beyond that use a better router / mesh or put cameras on their own network. Cameras recording to SD cards still deserve a cable if you watch them continuously.'] },
      ],
      app: 'tCamKit views Wi-Fi cameras over RTSP / ONVIF when the camera supports it: big grids use the sub stream to spare the network, it reconnects automatically after drops (2 → 30 seconds), and the tile shows “retrying” instead of freezing. Cameras that only work with the vendor’s P2P app can’t be viewed over RTSP.',
      faq: [
        ['Should I use a Wi-Fi extender?', 'You can, but bandwidth halves. A mesh system or one cable run to an access point near the camera is more stable.'],
        ['Are 5 GHz Wi-Fi cameras better?', 'Less interference and faster, but worse through walls. Good when the camera is close to the router.'],
      ],
    },
  },
  {
    id: 'nvr-dvr', topic: 'ghi-hinh', icon: 'hard-drive', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['hdd-choice', 'poe', 'nvr-channels'],
    vi: {
      slug: 'dau-ghi-nvr-dvr-xvr-khac-nhau', name: 'Đầu ghi NVR, DVR, XVR khác nhau thế nào?',
      title: 'Đầu ghi NVR, DVR, XVR khác nhau thế nào? Chọn loại nào cho camera IP, camera analog, hệ thống lai | tCamKit',
      desc: 'NVR dành cho camera IP, DVR cho camera analog (cáp đồng trục), XVR / HVR nhận cả hai. So sánh dây dẫn, chất lượng hình, nâng cấp, và loại nào xem được trên máy tính qua RTSP.',
      h1: 'Đầu ghi NVR, DVR, XVR khác nhau thế nào?',
      lead: 'Tên gọi na ná nhau nhưng mỗi loại đầu ghi đi với một kiểu camera. Chọn sai là phải thay cả hệ thống khi muốn nâng cấp.',
      secs: [
        { h: 'Ba loại đầu ghi', ul: [
          'NVR (Network Video Recorder): ghi camera IP qua mạng (dây mạng / PoE / wifi). Hình nét, dễ mở rộng, nhiều tính năng AI.',
          'DVR (Digital Video Recorder): ghi camera analog qua cáp đồng trục (HD-TVI, HD-CVI, AHD). Rẻ, tận dụng dây cũ.',
          'XVR / HVR (lai): nhận cả camera analog và một số camera IP – hợp khi nâng cấp dần.'] },
        { h: 'Nên chọn loại nào?', ul: [
          'Lắp mới: NVR + camera IP PoE – một dây cho hình và nguồn, nâng cấp từng camera dễ dàng.',
          'Đã có sẵn dây đồng trục: XVR / DVR + camera analog HD để đỡ đi dây lại.',
          'Cần nhận dạng người / xe, biển số: camera IP AI + NVR đời mới.'] },
        { h: 'Xem trên máy tính', ul: [
          'NVR, XVR, DVR Hikvision, Dahua đều có RTSP / ONVIF – xem được bằng phần mềm chung.',
          'Mỗi kênh của đầu ghi là một đường dẫn RTSP riêng (kênh 1, 2, 3…).',
          'Bật RTSP / ONVIF trong cấu hình mạng của đầu ghi nếu đang tắt.'] },
      ],
      app: 'tCamKit thêm đầu ghi (NVR / XVR / DVR) một lần rồi Dò kênh tự đọc số kênh và tên kênh (Hikvision ISAPI, Dahua CGI, ONVIF); mỗi kênh thành một ô trên lưới. Sức khoẻ thiết bị đọc ổ cứng, giờ và kênh mất kết nối của đầu ghi.',
      faq: [
        ['Camera IP cắm vào DVR được không?', 'DVR thuần analog thì không. XVR nhận được một số kênh IP (thường 2–8 kênh tuỳ đời).'],
        ['Camera analog có xem được trên máy tính không?', 'Qua đầu ghi DVR / XVR thì được (RTSP của đầu ghi). Camera analog không đầu ghi thì không.'],
      ],
    },
    en: {
      slug: 'nvr-vs-dvr-vs-xvr', name: 'NVR vs DVR vs XVR: what’s the difference?',
      title: 'NVR vs DVR vs XVR recorders: which one for IP cameras, analog cameras or hybrid systems | tCamKit',
      desc: 'NVRs record IP cameras, DVRs record analog (coax) cameras, XVR / HVR take both. Compare cabling, image quality, upgrades, and which can be viewed on a PC over RTSP.',
      h1: 'NVR vs DVR vs XVR: what’s the difference?',
      lead: 'The names sound alike, but each recorder type goes with one kind of camera. Pick wrong and you replace the whole system when you upgrade.',
      secs: [
        { h: 'Three recorder types', ul: [
          'NVR (Network Video Recorder): records IP cameras over the network (cable / PoE / Wi-Fi). Sharp video, easy to expand, rich AI features.',
          'DVR (Digital Video Recorder): records analog cameras over coax (HD-TVI, HD-CVI, AHD). Cheap, reuses existing cable.',
          'XVR / HVR (hybrid): takes analog cameras and some IP cameras – good for gradual upgrades.'] },
        { h: 'Which to choose', ul: [
          'New install: NVR + PoE IP cameras – one cable for video and power, cameras upgrade one by one.',
          'Existing coax: XVR / DVR + HD analog cameras to avoid re-cabling.',
          'Person / vehicle or plate recognition: AI IP cameras + a recent NVR.'] },
        { h: 'Viewing on a PC', ul: [
          'Hikvision and Dahua NVRs, XVRs and DVRs all offer RTSP / ONVIF – viewable with brand-independent software.',
          'Each recorder channel is its own RTSP URL (channel 1, 2, 3…).',
          'Enable RTSP / ONVIF in the recorder’s network settings if it is off.'] },
      ],
      app: 'tCamKit adds a recorder (NVR / XVR / DVR) once, then Detect channels reads the channel count and names (Hikvision ISAPI, Dahua CGI, ONVIF); every channel becomes a tile. Device health reads the recorder’s drives, clock and offline channels.',
      faq: [
        ['Can an IP camera plug into a DVR?', 'Not a pure analog DVR. An XVR accepts a few IP channels (typically 2–8 depending on model).'],
        ['Can analog cameras be viewed on a PC?', 'Yes, through a DVR / XVR (its RTSP). An analog camera without a recorder cannot.'],
      ],
    },
  },
  {
    id: 'placement', topic: 'xem-camera', icon: 'camera', date: '2026-12-25', tools: [], related: ['floor-plan', 'lens', 'night-vision'],
    vi: {
      slug: 'lap-camera-o-dau-goc-nao', name: 'Lắp camera ở đâu, góc nào cho hiệu quả?',
      title: 'Lắp camera ở đâu, góc nào: cửa ra vào, quầy thu ngân, bãi xe, cổng – độ cao, hướng sáng, lỗi hay gặp | tCamKit',
      desc: 'Vị trí và góc lắp quyết định camera có nhìn rõ mặt người, biển số hay không. Gợi ý cho cửa ra vào, quầy thu ngân, bãi xe, cổng, hành lang; độ cao, hướng sáng và các lỗi hay gặp.',
      h1: 'Lắp camera ở đâu, góc nào cho hiệu quả?',
      lead: 'Camera đắt nhưng lắp sai chỗ vẫn chỉ thấy đỉnh đầu và bóng lưng. Nguyên tắc chung: mỗi camera một nhiệm vụ rõ ràng – bao quát, nhận diện mặt, hay đọc biển số.',
      secs: [
        { h: 'Các vị trí quan trọng', ul: [
          'Cửa ra vào: camera nhìn vào trong cửa, ngang tầm 2–2,5 m để thấy rõ mặt người bước vào.',
          'Quầy thu ngân: phía trên-sau quầy, thấy tay, tiền và màn hình máy tính tiền.',
          'Cổng, bãi xe: góc hẹp vào làn xe để đọc biển số; camera thứ hai bao quát toàn bãi.',
          'Hành lang, cầu thang: camera dọc theo chiều dài, thấy người đi tới.'] },
        { h: 'Độ cao và hướng sáng', ul: [
          'Quá cao (trên 3 m) chỉ thấy đỉnh đầu; quá thấp dễ bị phá.',
          'Tránh quay thẳng vào nắng, cửa kính sáng – dùng WDR hoặc đổi hướng.',
          'Ngoài trời: có mái che, ống kính không hứng mưa trực tiếp.'] },
        { h: 'Lỗi hay gặp', ul: [
          'Một camera góc rộng cố "bao" cả nhà – thấy hết nhưng không nhận ra ai.',
          'Bỏ quên điểm mù: cửa sau, cửa sổ tầng trệt, cầu thang lên sân thượng.',
          'Quay vào nhà / phòng riêng của người khác – vi phạm quyền riêng tư.'] },
      ],
      app: 'Sơ đồ mặt bằng của tCamKit giúp nhìn lại vị trí từng camera trên bản vẽ để thấy vùng chưa có camera; đặt tên kênh theo vị trí (Cổng, Quầy, Kho…) để dễ nhận ra trên lưới và trong báo cáo bàn giao.',
      faq: [
        ['Camera nhận diện mặt cần đặt cách bao xa?', 'Với 2MP ống kính 2.8 mm, khoảng 3–4 m là thấy rõ mặt. Xa hơn cần độ phân giải cao hơn hoặc ống kính tele.'],
        ['Có nên lắp camera giả?', 'Camera giả chỉ răn đe lúc đầu; kẻ gian quen mắt dễ nhận ra. Một camera thật đúng chỗ hiệu quả hơn nhiều camera giả.'],
      ],
    },
    en: {
      slug: 'where-to-mount-security-cameras', name: 'Where and at what angle to mount cameras',
      title: 'Where to mount security cameras and at what angle: entrances, tills, car parks, gates – height, light, common mistakes | tCamKit',
      desc: 'Placement and angle decide whether a camera sees faces or number plates. Tips for entrances, tills, car parks, gates and corridors; mounting height, light direction and common mistakes.',
      h1: 'Where and at what angle to mount cameras',
      lead: 'An expensive camera in the wrong place still only sees the tops of heads. Rule of thumb: give each camera one clear job – overview, face identification or plate reading.',
      secs: [
        { h: 'Key positions', ul: [
          'Entrances: looking inwards at 2–2.5 m to see faces of people walking in.',
          'Tills: above and behind the counter, seeing hands, cash and the POS screen.',
          'Gates, car parks: a narrow view onto the lane for plates; a second camera for the whole lot.',
          'Corridors, stairs: along the length, seeing people approach.'] },
        { h: 'Height and light', ul: [
          'Too high (over 3 m) shows only heads; too low invites vandalism.',
          'Avoid facing the sun or bright glass doors – use WDR or change the angle.',
          'Outdoors: under cover, lens out of direct rain.'] },
        { h: 'Common mistakes', ul: [
          'One wide camera trying to “cover” the whole house – sees everything, identifies no one.',
          'Forgotten blind spots: back doors, ground-floor windows, roof stairs.',
          'Pointing into neighbours’ homes or private rooms – a privacy violation.'] },
      ],
      app: 'tCamKit’s floor plan shows every camera’s position on a drawing so gaps in coverage stand out; name channels after locations (Gate, Till, Warehouse…) so they are obvious in the grid and in the handover report.',
      faq: [
        ['How far for face identification?', 'With 2MP and a 2.8 mm lens, about 3–4 m shows clear faces. Further needs higher resolution or a longer lens.'],
        ['Are dummy cameras worth it?', 'Dummies only deter at first; regulars learn to spot them. One real camera in the right place beats several fakes.'],
      ],
    },
  },
  {
    id: 'resolution', topic: 'xem-camera', icon: 'monitor-play', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['lens', 'stream-settings', 'storage'],
    vi: {
      slug: 'chon-camera-2mp-4mp-8mp', name: 'Camera 2MP, 4MP, 5MP, 8MP (4K): chọn độ phân giải nào?',
      title: 'Camera 2MP, 4MP, 5MP hay 8MP (4K)? Chọn độ phân giải theo nhu cầu, ổ cứng và băng thông | tCamKit',
      desc: 'Độ phân giải cao hơn không phải lúc nào cũng tốt hơn. So sánh 2MP, 4MP, 5MP, 8MP về độ chi tiết, ban đêm, dung lượng ổ cứng và băng thông, kèm gợi ý cho nhà ở, cửa hàng, bãi xe.',
      h1: 'Camera 2MP, 4MP, 5MP, 8MP: chọn độ phân giải nào?',
      lead: 'Nhiều người nghĩ cứ 4K là nét nhất. Nhưng độ phân giải cao tốn ổ cứng, băng thông và thường kém hơn ban đêm nếu cảm biến nhỏ. Chọn đúng theo nhiệm vụ của từng camera.',
      secs: [
        { h: 'So sánh nhanh', ul: [
          '2MP (1080p): đủ cho phòng, hành lang, quầy gần; nhẹ ổ, nhẹ mạng.',
          '4MP (1440p): cân bằng tốt nhất hiện nay – chi tiết hơn rõ rệt, dung lượng tăng vừa phải.',
          '5MP: nhỉnh hơn 4MP, hay gặp ở camera analog / XVR.',
          '8MP (4K): bao quát sân, bãi xe rộng và vẫn phóng to được; tốn ổ gấp ~2 lần 4MP.'] },
        { h: 'Đừng chỉ nhìn số MP', ul: [
          'Cảm biến lớn (1/1.8") cho ban đêm tốt hơn nhiều so với 8MP cảm biến nhỏ.',
          'Ống kính quyết định góc nhìn và khoảng cách nhận diện ngang với độ phân giải.',
          'Bitrate thấp làm hình 8MP chẳng khác gì 4MP.'] },
        { h: 'Gợi ý', ul: [
          'Nhà ở, cửa hàng nhỏ: 2–4MP H.265.',
          'Sân rộng, bãi xe, nhà xưởng: 4–8MP.',
          'Đọc biển số: độ phân giải không cần quá cao nhưng phải đúng góc, ống kính tele và tốc độ màn trập nhanh.'] },
      ],
      app: 'Công cụ Tính ổ cứng camera ước tính bitrate và dung lượng theo độ phân giải 1MP – 8MP, chuẩn nén và số ngày lưu. Trong tCamKit, mỗi ô hiện độ phân giải, chuẩn nén, FPS của luồng gốc; lưới tự dùng luồng phụ nên camera 8MP vẫn xem mượt nhiều ô.',
      faq: [
        ['Màn hình xem 1080p có cần camera 4K?', 'Có ích khi phóng to vùng nhỏ (biển số, mặt người ở xa) khi xem lại. Xem lưới thì không khác biệt.'],
        ['Đầu ghi có ghi được camera 8MP không?', 'Xem thông số đầu ghi: độ phân giải ghi tối đa mỗi kênh và băng thông vào tổng.'],
      ],
    },
    en: {
      slug: 'choose-2mp-4mp-8mp-camera', name: '2MP, 4MP, 5MP or 8MP (4K) camera: which resolution?',
      title: '2MP, 4MP, 5MP or 8MP (4K) camera? Choose resolution by need, storage and bandwidth | tCamKit',
      desc: 'Higher resolution isn’t always better. Compare 2MP, 4MP, 5MP and 8MP for detail, night performance, storage and bandwidth, with suggestions for homes, shops and car parks.',
      h1: '2MP, 4MP, 5MP or 8MP: which resolution?',
      lead: 'Many assume 4K is always sharpest. But high resolution costs storage and bandwidth, and is often worse at night if the sensor is small. Choose per camera job.',
      secs: [
        { h: 'Quick comparison', ul: [
          '2MP (1080p): enough for rooms, corridors, close tills; light on storage and network.',
          '4MP (1440p): today’s best balance – clearly more detail, moderate extra storage.',
          '5MP: a bit above 4MP, common on analog / XVR cameras.',
          '8MP (4K): covers large yards and car parks and still zooms in; about 2× the storage of 4MP.'] },
        { h: 'Don’t look at MP alone', ul: [
          'A large sensor (1/1.8") beats an 8MP small sensor at night by far.',
          'The lens decides field of view and identification distance as much as resolution.',
          'Low bitrate makes 8MP look no better than 4MP.'] },
        { h: 'Suggestions', ul: [
          'Homes, small shops: 2–4MP H.265.',
          'Large yards, car parks, plants: 4–8MP.',
          'Plate reading: resolution needn’t be huge, but the angle, a tele lens and a fast shutter matter.'] },
      ],
      app: 'The CCTV storage calculator estimates bitrate and storage for 1MP – 8MP, codec and days kept. In tCamKit every tile shows the source resolution, codec and FPS; grids use sub streams, so 8MP cameras still play smoothly in many tiles.',
      faq: [
        ['Does a 1080p monitor need 4K cameras?', 'It helps when zooming into small areas (plates, distant faces) during playback. In a grid there’s no difference.'],
        ['Can my NVR record 8MP?', 'Check the NVR specs: maximum recording resolution per channel and total incoming bandwidth.'],
      ],
    },
  },
  {
    id: 'lens', topic: 'xem-camera', icon: 'cctv', date: '2026-12-25', tools: ['tinh-khoang-cach-camera'], related: ['resolution', 'placement', 'ptz'],
    vi: {
      slug: 'ong-kinh-camera-2-8mm-4mm-6mm', name: 'Ống kính camera 2.8 mm, 4 mm, 6 mm: góc nhìn và khoảng cách',
      title: 'Ống kính camera 2.8 mm, 4 mm, 6 mm, varifocal: góc nhìn rộng hay hẹp, nhìn rõ mặt người ở bao xa | tCamKit',
      desc: 'Số mm của ống kính quyết định camera nhìn rộng hay nhìn xa. So sánh 2.8 mm, 4 mm, 6 mm, 8–12 mm và ống kính zoom (varifocal), cách chọn để vừa bao quát vừa nhận diện được người.',
      h1: 'Ống kính camera 2.8 mm, 4 mm, 6 mm',
      lead: 'Cùng một camera 4MP, ống kính 2.8 mm thấy cả căn phòng còn 6 mm chỉ thấy cái cửa – nhưng rõ mặt người ở xa hơn gấp đôi. Chọn ống kính là chọn giữa "rộng" và "xa".',
      secs: [
        { h: 'Góc nhìn theo tiêu cự (tham khảo)', ul: [
          '2.8 mm: ~100–110° – phòng, cửa hàng nhỏ, sân hẹp.',
          '4 mm: ~80–90° – cửa ra vào, hành lang, sân vừa.',
          '6 mm: ~50–60° – cổng, lối vào ở xa.',
          '8–12 mm trở lên: ~25–35° – biển số, điểm cố định ở rất xa.'] },
        { h: 'Rộng hay xa?', ul: [
          'Ống kính rộng: bao quát nhưng người ở xa chỉ còn vài điểm ảnh.',
          'Ống kính hẹp: nhận diện tốt ở xa nhưng bỏ sót hai bên.',
          'Kết hợp: một camera rộng bao quát + một camera hẹp nhìn vào lối đi.'] },
        { h: 'Varifocal và PTZ', ul: [
          'Varifocal (2.8–12 mm): chỉnh góc khi lắp, rất tiện khi chưa chắc vị trí.',
          'Camera xoay PTZ có zoom quang: nhìn xa linh hoạt, nhưng chỉ nhìn một hướng tại một thời điểm.'] },
      ],
      app: 'tCamKit điều khiển camera PTZ qua ONVIF (8 hướng, zoom, vị trí đặt trước) cho camera zoom; dùng sơ đồ mặt bằng để đánh giá vùng phủ của từng ống kính. Xem lại đoạn ghi ở luồng chính và từng khung hình để kiểm tra camera có đủ chi tiết nhận diện.',
      faq: [
        ['Camera 4MP 2.8 mm nhìn rõ mặt ở bao xa?', 'Khoảng 4–5 m. Muốn xa hơn tăng tiêu cự (4–6 mm) hoặc độ phân giải.'],
        ['Ống kính góc rộng có làm méo hình?', 'Có méo cong nhẹ ở rìa (hiệu ứng mắt cá) – không ảnh hưởng nhiều khi giám sát.'],
      ],
    },
    en: {
      slug: 'camera-lens-2-8mm-4mm-6mm', name: 'Camera lens 2.8 mm, 4 mm, 6 mm: field of view and distance',
      title: 'Camera lens 2.8 mm, 4 mm, 6 mm or varifocal: wide or narrow view, how far you can identify a face | tCamKit',
      desc: 'A lens’s focal length decides whether a camera sees wide or far. Compare 2.8 mm, 4 mm, 6 mm, 8–12 mm and varifocal lenses, and how to cover an area while still identifying people.',
      h1: 'Camera lens 2.8 mm, 4 mm, 6 mm',
      lead: 'On the same 4MP camera, a 2.8 mm lens sees the whole room while 6 mm only sees the door – but identifies faces twice as far. Choosing a lens means choosing between “wide” and “far”.',
      secs: [
        { h: 'Field of view by focal length (approx.)', ul: [
          '2.8 mm: ~100–110° – rooms, small shops, narrow yards.',
          '4 mm: ~80–90° – entrances, corridors, medium yards.',
          '6 mm: ~50–60° – gates, distant entrances.',
          '8–12 mm and up: ~25–35° – plates, fixed points far away.'] },
        { h: 'Wide or far?', ul: [
          'Wide lens: full coverage, but distant people are only a few pixels.',
          'Narrow lens: good identification at distance but misses the sides.',
          'Combine: one wide camera for overview + one narrow camera on the path.'] },
        { h: 'Varifocal and PTZ', ul: [
          'Varifocal (2.8–12 mm): adjust the angle at installation – handy when unsure.',
          'PTZ cameras with optical zoom: flexible distance, but look one way at a time.'] },
      ],
      app: 'tCamKit controls PTZ cameras over ONVIF (8 directions, zoom, presets) for zoom cameras; use the floor plan to judge each lens’s coverage. Play back footage on the main stream frame by frame to check a camera captures enough detail to identify people.',
      faq: [
        ['How far does a 4MP 2.8 mm camera identify faces?', 'About 4–5 m. Further needs a longer focal length (4–6 mm) or more resolution.'],
        ['Do wide lenses distort the image?', 'Slight barrel distortion at the edges (fisheye) – not a big deal for surveillance.'],
      ],
    },
  },
  {
    id: 'vlc-rtsp', topic: 'ket-noi', icon: 'play', date: '2026-12-25', tools: ['tao-link-rtsp'], related: ['rtsp', 'offline', 'view-pc'],
    vi: {
      slug: 'xem-camera-bang-vlc-rtsp', name: 'Xem camera bằng VLC qua link RTSP',
      title: 'Xem camera bằng VLC qua link RTSP: cách nhập đường dẫn, sửa lỗi không có hình, giảm độ trễ | tCamKit',
      desc: 'VLC là cách nhanh nhất để thử link RTSP của camera. Hướng dẫn mở luồng mạng, ghép tài khoản mật khẩu vào link, xử lý lỗi không phát được, giật, trễ – và khi nào cần phần mềm chuyên camera.',
      h1: 'Xem camera bằng VLC qua link RTSP',
      lead: 'Có link RTSP mà không chắc đúng chưa? Mở thử bằng VLC – miễn phí, có trên mọi máy tính và điện thoại. Lên hình là link đúng; không lên thì thông báo lỗi cũng gợi ý nguyên nhân.',
      secs: [
        { h: 'Mở link trong VLC', ol: [
          'VLC › Phương tiện (Media) › Mở luồng mạng (Open Network Stream), hoặc Ctrl+N.',
          'Dán link dạng rtsp://admin:matkhau@192.168.1.64:554/… (mẫu theo hãng).',
          'Mật khẩu có ký tự đặc biệt (@ # : /) phải mã hoá (VD @ thành %40) hoặc nhập riêng khi VLC hỏi.',
          'Bấm Phát.'] },
        { h: 'Không lên hình?', ul: [
          'Kiểm tra máy tính cùng mạng với camera (ping IP).',
          'Đúng cổng RTSP (thường 554) và RTSP đã bật trên camera.',
          'Đúng mẫu đường dẫn của hãng, đúng số kênh, luồng chính / phụ.',
          'Camera H.265: VLC bản cũ có thể không giải mã – cập nhật VLC.'] },
        { h: 'Giảm độ trễ', ul: [
          'Công cụ › Tuỳ chọn › Hiện tất cả › Đầu vào / Codec › giảm "Network caching" xuống 300–500 ms.',
          'Bật RTSP qua TCP nếu hình hay vỡ trên mạng chập chờn.',
          'VLC chỉ xem từng camera một – nhiều camera, ghi hình, xem lại thì dùng phần mềm chuyên camera.'] },
      ],
      app: 'Công cụ Tạo link RTSP trên trang này cho ra link đúng mẫu từng hãng (kênh, luồng chính / phụ) để thử trong VLC. Trong tCamKit, menu ô › Sao chép đường dẫn (không mật khẩu) cho ra link đã ẩn mật khẩu – thay *** bằng mật khẩu của bạn khi dán vào VLC; tTool › Kiểm tra luồng cho biết chuẩn nén, độ phân giải, FPS.',
      faq: [
        ['VLC trên điện thoại có xem được không?', 'Có – cùng mạng wifi với camera, hoặc qua VPN (Tailscale) khi ở xa.'],
        ['VLC có ghi hình được không?', 'Ghi tay được (Phương tiện › Chuyển đổi / Lưu), nhưng không ghi theo lịch, không tự kết nối lại – không thay được phần mềm ghi hình.'],
      ],
    },
    en: {
      slug: 'view-camera-in-vlc-rtsp', name: 'View a camera in VLC with an RTSP URL',
      title: 'View a camera in VLC with an RTSP URL: entering the address, fixing no video, reducing latency | tCamKit',
      desc: 'VLC is the quickest way to test a camera’s RTSP URL. How to open a network stream, put the username and password in the URL, fix playback errors, stutter and lag – and when you need camera software instead.',
      h1: 'View a camera in VLC with an RTSP URL',
      lead: 'Have an RTSP URL but not sure it’s right? Try it in VLC – free on every computer and phone. Video means the URL is right; no video and the error hints at the cause.',
      secs: [
        { h: 'Open the URL in VLC', ol: [
          'VLC › Media › Open Network Stream, or Ctrl+N.',
          'Paste a URL like rtsp://admin:password@192.168.1.64:554/… (brand pattern).',
          'Passwords with special characters (@ # : /) must be encoded (e.g. @ as %40) or entered when VLC asks.',
          'Click Play.'] },
        { h: 'No video?', ul: [
          'Check the PC is on the same network as the camera (ping the IP).',
          'Right RTSP port (usually 554) and RTSP enabled on the camera.',
          'Right brand URL pattern, channel number, main / sub stream.',
          'H.265 cameras: old VLC may not decode them – update VLC.'] },
        { h: 'Reducing latency', ul: [
          'Tools › Preferences › Show all › Input / Codecs › lower “Network caching” to 300–500 ms.',
          'Use RTSP over TCP if video breaks up on an unstable network.',
          'VLC shows one camera at a time – for many cameras, recording and playback use camera software.'] },
      ],
      app: 'The RTSP URL generator on this site builds the right URL per brand (channel, main / sub) to test in VLC. In tCamKit, tile menu › Copy URL (no password) gives the URL with the password masked – replace *** with your password when pasting into VLC; tTool › Check stream shows codec, resolution and FPS.',
      faq: [
        ['Does VLC on a phone work?', 'Yes – on the same Wi-Fi as the camera, or over a VPN (Tailscale) when away.'],
        ['Can VLC record?', 'Manually (Media › Convert / Save), but without schedules or auto-reconnect – it can’t replace recording software.'],
      ],
    },
  },
  {
    id: 'hik-pc', topic: 'xem-camera', icon: 'monitor-play', date: '2026-12-25', tools: ['tao-link-rtsp'], related: ['view-pc', 'rtsp', 'nvr-channels'],
    vi: {
      slug: 'xem-camera-hikvision-tren-may-tinh', name: 'Xem camera, đầu ghi Hikvision trên máy tính',
      title: 'Xem camera, đầu ghi Hikvision (HiLook, Ezviz) trên máy tính: link RTSP, bật ISAPI / ONVIF, kênh 101 / 102 | tCamKit',
      desc: 'Cách xem camera và đầu ghi Hikvision, HiLook trên máy tính Windows / Linux: đường dẫn RTSP /Streaming/Channels/101, luồng phụ 102, kênh đầu ghi, bật RTSP / ONVIF, thiết bị chưa kích hoạt.',
      h1: 'Xem camera, đầu ghi Hikvision trên máy tính',
      lead: 'Camera và đầu ghi Hikvision (gồm dòng HiLook) hỗ trợ RTSP chuẩn nên xem được bằng phần mềm chung trên máy tính – không bắt buộc dùng phần mềm của hãng. Chỉ cần đúng địa chỉ IP, tài khoản và mẫu đường dẫn.',
      secs: [
        { h: 'Đường dẫn RTSP Hikvision', ul: [
          'Luồng chính kênh 1: rtsp://admin:matkhau@192.168.1.64:554/Streaming/Channels/101',
          'Luồng phụ kênh 1: …/Streaming/Channels/102',
          'Đầu ghi: kênh N → N01 (chính), N02 (phụ) – VD kênh 5: 501 / 502.',
          'Cổng RTSP mặc định 554; cổng web 80; cổng SDK 8000 (không phải RTSP).'] },
        { h: 'Chuẩn bị trên thiết bị', ol: [
          'Kích hoạt thiết bị (đặt mật khẩu lần đầu) nếu mới mua – thiết bị chưa kích hoạt không cho xem.',
          'Cấu hình › Mạng › Cài đặt nâng cao › Tích hợp (Integration Protocol): bật ONVIF nếu cần, tạo tài khoản ONVIF.',
          'Kiểm tra RTSP Authentication để digest hoặc digest/basic.',
          'Nên tạo tài khoản phụ chỉ xem cho phần mềm.'] },
        { h: 'Lỗi hay gặp', ul: [
          '401 – sai tài khoản, hoặc tài khoản bị khoá tạm sau nhiều lần sai (chờ 30 phút hoặc mở khoá trên đầu ghi).',
          '404 / không có luồng – sai số kênh, kênh IP đời cũ đánh số từ 33 (3301, 3401…).',
          'Ezviz bản gia đình: cần bật RTSP trong app / dùng mã xác minh làm mật khẩu tuỳ đời.'] },
      ],
      app: 'tCamKit có sẵn mẫu Hikvision / HiLook / HIKMICRO: chọn hãng, nhập IP, tài khoản là xem; tScan dò thiết bị Hikvision bằng SADP (thấy cả thiết bị chưa kích hoạt, MAC, sê-ri); Dò kênh đọc số kênh và tên kênh qua ISAPI; Sức khoẻ thiết bị đọc ổ cứng, giờ, kênh mất kết nối; cảnh báo người / xe qua ISAPI alertStream.',
      faq: [
        ['Có cần mở cổng 8000?', 'Không – xem trong mạng nội bộ chỉ cần cổng RTSP 554 và cổng web 80. Xem từ xa nên dùng VPN thay vì mở cổng.'],
        ['Camera Hikvision chưa kích hoạt là gì?', 'Thiết bị mới chưa đặt mật khẩu admin. Kích hoạt bằng trang web của thiết bị hoặc công cụ chính thức của hãng rồi mới xem được.'],
      ],
    },
    en: {
      slug: 'view-hikvision-camera-on-pc', name: 'View Hikvision cameras and NVRs on a PC',
      title: 'View Hikvision (HiLook, Ezviz) cameras and NVRs on a PC: RTSP URL, enabling ISAPI / ONVIF, channel 101 / 102 | tCamKit',
      desc: 'How to view Hikvision and HiLook cameras and NVRs on a Windows / Linux PC: RTSP path /Streaming/Channels/101, sub stream 102, NVR channels, enabling RTSP / ONVIF, inactive devices.',
      h1: 'View Hikvision cameras and NVRs on a PC',
      lead: 'Hikvision cameras and NVRs (including HiLook) support standard RTSP, so brand-independent software can show them – the vendor’s own software isn’t required. You only need the IP, an account and the right URL pattern.',
      secs: [
        { h: 'Hikvision RTSP URLs', ul: [
          'Channel 1 main stream: rtsp://admin:password@192.168.1.64:554/Streaming/Channels/101',
          'Channel 1 sub stream: …/Streaming/Channels/102',
          'NVR: channel N → N01 (main), N02 (sub) – e.g. channel 5: 501 / 502.',
          'Default RTSP port 554; web port 80; SDK port 8000 (not RTSP).'] },
        { h: 'Prepare the device', ol: [
          'Activate the device (set the first password) if new – inactive devices can’t be viewed.',
          'Configuration › Network › Advanced › Integration Protocol: enable ONVIF if needed and create an ONVIF user.',
          'Set RTSP Authentication to digest or digest/basic.',
          'Create a view-only secondary account for software.'] },
        { h: 'Common errors', ul: [
          '401 – wrong account, or the account is temporarily locked after failed logins (wait 30 minutes or unlock on the NVR).',
          '404 / no stream – wrong channel number; old NVR IP channels start at 33 (3301, 3401…).',
          'Ezviz consumer models: RTSP must be enabled in the app / the verification code may be the password depending on model.'] },
      ],
      app: 'tCamKit has Hikvision / HiLook / HIKMICRO patterns built in: pick the brand, enter the IP and account and watch; tScan finds Hikvision devices via SADP (including inactive ones, MAC, serial); Detect channels reads channel count and names over ISAPI; Device health reads drives, clock and offline channels; person / vehicle alerts via ISAPI alertStream.',
      faq: [
        ['Do I need port 8000 open?', 'No – on the local network you only need RTSP 554 and web 80. For remote viewing use a VPN rather than port forwarding.'],
        ['What does an inactive Hikvision camera mean?', 'A new device without an admin password. Activate it via its web page or the vendor’s official tool before viewing.'],
      ],
    },
  },
  {
    id: 'dahua-pc', topic: 'xem-camera', icon: 'monitor-play', date: '2026-12-25', tools: ['tao-link-rtsp', 'chuyen-danh-sach-camera'], related: ['view-pc', 'rtsp', 'hik-pc'],
    vi: {
      slug: 'xem-camera-dahua-kbvision-tren-may-tinh', name: 'Xem camera, đầu ghi Dahua, KBVision, Imou trên máy tính',
      title: 'Xem camera, đầu ghi Dahua, KBVision, Imou trên máy tính: link RTSP realmonitor, subtype, kênh, cổng 37777 | tCamKit',
      desc: 'Cách xem camera và đầu ghi Dahua, KBVision, Imou trên máy tính: đường dẫn RTSP /cam/realmonitor?channel=1&subtype=0, luồng phụ subtype=1, cổng 554 và 37777, chuyển danh sách thiết bị.',
      h1: 'Xem camera, đầu ghi Dahua, KBVision, Imou trên máy tính',
      lead: 'Dahua và các dòng dùng chung nền tảng (KBVision, Imou, Amcrest…) đều có RTSP chuẩn. Biết mẫu đường dẫn và cổng đúng là xem được trên máy tính bằng phần mềm chung.',
      secs: [
        { h: 'Đường dẫn RTSP Dahua', ul: [
          'Luồng chính: rtsp://admin:matkhau@192.168.1.64:554/cam/realmonitor?channel=1&subtype=0',
          'Luồng phụ: …&subtype=1',
          'Đầu ghi: đổi channel=1, 2, 3… theo kênh.',
          'Cổng 37777 là cổng SDK của phần mềm hãng – không phải RTSP; RTSP mặc định 554.'] },
        { h: 'Chuẩn bị trên thiết bị', ol: [
          'Khởi tạo thiết bị (đặt mật khẩu lần đầu) nếu mới.',
          'Cài đặt › Mạng › Cổng: kiểm tra cổng RTSP.',
          'Bật ONVIF (Cài đặt › Mạng › Truy cập nền tảng / Integration) nếu cần dò kênh / PTZ.',
          'Imou bản gia đình: bật "Chế độ tương thích" / RTSP trong app tuỳ đời, mật khẩu thường là mã an toàn trên nhãn.'] },
        { h: 'Đã có danh sách trong phần mềm hãng?', p: ['Tệp xuất danh sách thiết bị dạng .xml của phần mềm Dahua có thể chuyển sang danh sách camera chung (tên, địa chỉ, tài khoản). Mật khẩu trong tệp xuất không được đọc – bạn nhập lại mật khẩu sau khi nhập.'] },
      ],
      app: 'tCamKit có mẫu Dahua / KBVision / Amcrest và Imou: chọn hãng, nhập IP là xem; tScan dò thiết bị Dahua bằng DHIP; Dò kênh đọc tên kênh qua CGI; nhập tệp .xml danh sách thiết bị của phần mềm Dahua (không đọc mật khẩu); cảnh báo qua eventManager, Sức khoẻ đọc ổ cứng và giờ đầu ghi. Công cụ Chuyển danh sách camera trên trang này làm việc tương tự ngay trên trình duyệt.',
      faq: [
        ['Dahua báo "user locked"?', 'Đăng nhập sai nhiều lần – chờ khoảng 30 phút hoặc mở khoá trên đầu ghi. Phần mềm dùng mật khẩu sai sẽ khoá lại liên tục, nên sửa mật khẩu trong phần mềm trước.'],
        ['subtype=2 là gì?', 'Luồng thứ ba trên một số camera Dahua (độ phân giải trung bình). Phần lớn chỉ cần 0 (chính) và 1 (phụ).'],
      ],
    },
    en: {
      slug: 'view-dahua-camera-on-pc', name: 'View Dahua, Imou and Amcrest cameras and NVRs on a PC',
      title: 'View Dahua, Imou, Amcrest cameras and NVRs on a PC: realmonitor RTSP URL, subtype, channels, port 37777 | tCamKit',
      desc: 'How to view Dahua, Imou and Amcrest cameras and NVRs on a PC: RTSP path /cam/realmonitor?channel=1&subtype=0, sub stream subtype=1, ports 554 and 37777, converting device lists.',
      h1: 'View Dahua, Imou and Amcrest cameras and NVRs on a PC',
      lead: 'Dahua and the lines built on the same platform (Imou, Amcrest…) all offer standard RTSP. With the right URL pattern and port you can view them on a PC with brand-independent software.',
      secs: [
        { h: 'Dahua RTSP URLs', ul: [
          'Main stream: rtsp://admin:password@192.168.1.64:554/cam/realmonitor?channel=1&subtype=0',
          'Sub stream: …&subtype=1',
          'NVR: change channel=1, 2, 3… per channel.',
          'Port 37777 is the vendor software’s SDK port – not RTSP; RTSP defaults to 554.'] },
        { h: 'Prepare the device', ol: [
          'Initialise the device (set the first password) if new.',
          'Settings › Network › Port: check the RTSP port.',
          'Enable ONVIF (Settings › Network › Platform access / Integration) if you need channel detection / PTZ.',
          'Imou consumer models: enable compatibility mode / RTSP in the app depending on model; the password is often the safety code on the label.'] },
        { h: 'Already have a list in the vendor software?', p: ['The .xml device list exported by Dahua software can be converted to a generic camera list (name, address, account). Passwords in the export are not read – you re-enter them after importing.'] },
      ],
      app: 'tCamKit has Dahua / Amcrest and Imou patterns: pick the brand, enter the IP and watch; tScan finds Dahua devices via DHIP; Detect channels reads channel names over CGI; import the Dahua software’s .xml device list (passwords are not read); alerts via eventManager, Device health reads NVR drives and clock. The camera list converter on this site does the same in the browser.',
      faq: [
        ['Dahua says “user locked”?', 'Too many failed logins – wait about 30 minutes or unlock it on the NVR. Software with a wrong password keeps re-locking it, so fix the password in the software first.'],
        ['What is subtype=2?', 'A third stream on some Dahua cameras (medium resolution). Most setups only need 0 (main) and 1 (sub).'],
      ],
    },
  },
  {
    id: 'hacked', topic: 'an-toan', icon: 'shield-alert', date: '2026-12-25', tools: [], related: ['security', 'viewer-account', 'tailscale'],
    vi: {
      slug: 'camera-bi-hack-dau-hieu-cach-xu-ly', name: 'Camera bị hack: dấu hiệu và cách xử lý',
      title: 'Camera bị hack, bị người lạ xem: dấu hiệu nhận biết và các bước xử lý, phòng tránh | tCamKit',
      desc: 'Camera tự xoay, đèn sáng lạ, mật khẩu bị đổi, xuất hiện tài khoản lạ? Dấu hiệu camera bị xâm nhập, việc cần làm ngay (ngắt mạng, đổi mật khẩu, cập nhật firmware) và cách phòng tránh lâu dài.',
      h1: 'Camera bị hack: dấu hiệu và cách xử lý',
      lead: 'Camera giám sát là thiết bị nối mạng chạy 24/7, thường để mật khẩu yếu và firmware cũ – mục tiêu quen thuộc của kẻ dò quét tự động. Phát hiện sớm và xử lý đúng giúp hạn chế thiệt hại.',
      secs: [
        { h: 'Dấu hiệu đáng ngờ', ul: [
          'Camera PTZ tự xoay khi không ai điều khiển, nghe tiếng lạ từ loa camera.',
          'Không đăng nhập được bằng mật khẩu cũ; xuất hiện tài khoản người dùng lạ.',
          'Cấu hình bị đổi: tắt ghi hình, đổi DNS, mở thêm cổng, xoá bản ghi.',
          'Mạng chậm bất thường, đầu ghi đẩy dữ liệu ra ngoài liên tục.'] },
        { h: 'Việc cần làm ngay', ol: [
          'Ngắt thiết bị khỏi Internet (tắt chuyển tiếp cổng / UPnP trên router).',
          'Đặt lại mật khẩu admin mạnh, xoá mọi tài khoản lạ; không lấy lại được thì khôi phục cài đặt gốc theo hướng dẫn hãng.',
          'Cập nhật firmware mới nhất từ trang chính thức của hãng.',
          'Kiểm tra lại cấu hình: DNS, NTP, email / FTP gửi đi, cổng đã mở.',
          'Đổi mật khẩu wifi / router nếu nghi ngờ mạng nội bộ cũng bị vào.'] },
        { h: 'Phòng tránh lâu dài', ul: [
          'Không mở cổng camera ra Internet; xem từ xa qua VPN.',
          'Mật khẩu riêng cho từng thiết bị, tài khoản phụ chỉ xem cho phần mềm.',
          'Tắt UPnP, P2P nếu không dùng; cập nhật firmware định kỳ.',
          'Tách camera sang mạng / VLAN riêng nếu có thể.'] },
      ],
      app: 'tCamKit chỉ đọc – không đổi cấu hình thiết bị, mật khẩu camera được mã hóa trên máy và không hiện lại. Sức khoẻ thiết bị nhắc firmware cũ hơn 3 năm; tCamKit xem từ xa qua địa chỉ VPN (Tailscale) nên không cần mở cổng. Cảnh báo "che / phá camera" từ đầu ghi được ghi nhật ký.',
      faq: [
        ['Camera chính hãng có bị hack không?', 'Có thể, nếu để mật khẩu yếu, firmware cũ hoặc mở cổng ra Internet. Hãng lớn thường vá lỗi nhanh – cập nhật firmware là việc quan trọng.'],
        ['Có nên dùng tính năng P2P của hãng?', 'P2P của hãng lớn tiện và tương đối an toàn khi mật khẩu mạnh; tắt nếu không dùng. VPN cho bạn kiểm soát hơn.'],
      ],
    },
    en: {
      slug: 'camera-hacked-signs-what-to-do', name: 'Hacked camera: signs and what to do',
      title: 'Security camera hacked or watched by strangers: warning signs and steps to fix and prevent it | tCamKit',
      desc: 'Camera moving on its own, odd lights, password changed, unknown user accounts? Signs of a compromised camera, what to do right away (disconnect, change passwords, update firmware) and long-term prevention.',
      h1: 'Hacked camera: signs and what to do',
      lead: 'Security cameras are always-on networked devices, often with weak passwords and old firmware – a familiar target for automated scanners. Spotting it early and responding properly limits the damage.',
      secs: [
        { h: 'Warning signs', ul: [
          'A PTZ camera moving when nobody controls it, strange sounds from its speaker.',
          'The old password no longer works; unknown user accounts appear.',
          'Settings changed: recording off, DNS changed, ports opened, footage deleted.',
          'Unusually slow network, the NVR constantly sending data out.'] },
        { h: 'Do this now', ol: [
          'Disconnect the device from the Internet (remove port forwards / UPnP on the router).',
          'Set a strong new admin password and delete unknown accounts; if you can’t get in, factory reset following the vendor’s instructions.',
          'Install the latest firmware from the vendor’s official site.',
          'Recheck settings: DNS, NTP, outgoing email / FTP, open ports.',
          'Change the Wi-Fi / router password if the local network may be compromised too.'] },
        { h: 'Long-term prevention', ul: [
          'Never expose camera ports to the Internet; view remotely over a VPN.',
          'A unique password per device, a view-only secondary account for software.',
          'Disable UPnP and P2P if unused; update firmware regularly.',
          'Put cameras on their own network / VLAN where possible.'] },
      ],
      app: 'tCamKit is read-only – it never changes device settings, and camera passwords are encrypted on the PC and never shown again. Device health flags firmware older than 3 years; tCamKit views remotely over a VPN address (Tailscale), so no ports need opening. “Tamper” alerts from the NVR are logged.',
      faq: [
        ['Can genuine-brand cameras be hacked?', 'Yes, with weak passwords, old firmware or open ports. Big vendors patch quickly – updating firmware matters.'],
        ['Should I use the vendor’s P2P feature?', 'A major vendor’s P2P is convenient and reasonably safe with a strong password; turn it off if unused. A VPN gives you more control.'],
      ],
    },
  },
  {
    id: 'forgot-pass', topic: 'an-toan', icon: 'lock-keyhole', date: '2026-12-25', tools: [], related: ['viewer-account', 'hacked', 'find-ip'],
    vi: {
      slug: 'quen-mat-khau-camera-dau-ghi', name: 'Quên mật khẩu camera, đầu ghi: làm gì?',
      title: 'Quên mật khẩu camera, đầu ghi: cách lấy lại đúng quy trình của hãng, phòng tránh lần sau | tCamKit',
      desc: 'Quên mật khẩu admin đầu ghi hoặc camera? Các cách lấy lại chính thức: câu hỏi bảo mật, email khôi phục, tệp khoá, liên hệ hãng / đại lý có xác minh chủ sở hữu, khôi phục cài đặt gốc – và cách ghi nhớ an toàn.',
      h1: 'Quên mật khẩu camera, đầu ghi',
      lead: 'Mật khẩu admin chỉ dùng lúc cài đặt nên rất dễ quên. Các hãng đều có cách lấy lại chính thức – luôn kèm bước xác minh bạn là chủ thiết bị, để kẻ gian không lợi dụng được.',
      secs: [
        { h: 'Cách lấy lại chính thức', ul: [
          'Câu hỏi bảo mật hoặc email khôi phục đã đặt lúc kích hoạt (có trên màn hình đăng nhập đầu ghi).',
          'Tệp khoá / mã khôi phục do công cụ chính thức của hãng tạo, gửi hãng xác minh.',
          'Liên hệ đại lý / bảo hành của hãng, kèm hoá đơn hoặc tem bảo hành để chứng minh sở hữu.',
          'Camera rời: nút reset cứng (giữ 10–30 giây khi đang cấp nguồn) – mất toàn bộ cấu hình.'] },
        { h: 'Sau khi lấy lại', ol: [
          'Đặt mật khẩu mạnh mới, bật email / câu hỏi khôi phục.',
          'Cập nhật mật khẩu trong các phần mềm đang dùng – phần mềm giữ mật khẩu cũ sẽ làm khoá tài khoản liên tục.',
          'Ghi mật khẩu vào trình quản lý mật khẩu hoặc giấy niêm phong cất kỹ.'] },
        { h: 'Cẩn thận', ul: [
          'Tránh dịch vụ "bẻ khoá" không rõ nguồn – có thể cài phần mềm độc vào thiết bị.',
          'Reset cứng đầu ghi đôi khi xoá cấu hình ghi hình, kênh; chụp lại cấu hình trước khi làm nếu còn vào được.'] },
      ],
      app: 'tCamKit không giúp bẻ mật khẩu và không thử mật khẩu (tScan chỉ đọc). Mật khẩu camera lưu trong tCamKit được mã hóa và không hiện lại – kể cả trong app – nên không thay được trình quản lý mật khẩu; sai mật khẩu thì app thử lại thưa để không khoá tài khoản trên thiết bị.',
      faq: [
        ['Có xem lại mật khẩu đã lưu trong phần mềm được không?', 'Phần mềm tốt không cho xem lại mật khẩu đã lưu, để người khác dùng máy không lấy được. Hãy ghi mật khẩu ở nơi an toàn riêng.'],
        ['Reset đầu ghi có mất bản ghi không?', 'Thường không xoá ổ cứng, nhưng mất cấu hình (kênh, lịch ghi, mạng). Định dạng ổ mới mất bản ghi.'],
      ],
    },
    en: {
      slug: 'forgot-camera-nvr-password', name: 'Forgot your camera or NVR password: what to do',
      title: 'Forgot the camera or NVR password: recover it the vendor-approved way and avoid it next time | tCamKit',
      desc: 'Forgot the NVR or camera admin password? Official recovery options: security questions, recovery email, key file, vendor / dealer support with proof of ownership, factory reset – and how to store it safely.',
      h1: 'Forgot your camera or NVR password',
      lead: 'The admin password is only used during setup, so it’s easy to forget. Every vendor has an official recovery path – always with an ownership check so criminals can’t abuse it.',
      secs: [
        { h: 'Official recovery options', ul: [
          'Security questions or recovery email set at activation (offered on the NVR login screen).',
          'A key file / recovery code generated by the vendor’s official tool and sent to the vendor for verification.',
          'Contact the vendor’s dealer / warranty service with an invoice or warranty sticker as proof of ownership.',
          'Standalone cameras: hard reset button (hold 10–30 seconds while powered) – all settings are lost.'] },
        { h: 'After recovering', ol: [
          'Set a strong new password and enable recovery email / questions.',
          'Update the password in every software you use – software holding the old one keeps locking the account.',
          'Store it in a password manager or a sealed note kept safely.'] },
        { h: 'Be careful', ul: [
          'Avoid unknown “unlock” services – they may install malware on the device.',
          'A hard reset may wipe recording schedules and channels; note the settings first if you can still log in.'] },
      ],
      app: 'tCamKit doesn’t crack or try passwords (tScan is read-only). Camera passwords saved in tCamKit are encrypted and never shown again – not even in the app – so it’s no substitute for a password manager; wrong passwords are retried slowly so the device account isn’t locked.',
      faq: [
        ['Can I view a password saved in software?', 'Good software won’t show saved passwords, so someone else using the PC can’t take them. Keep the password somewhere safe of your own.'],
        ['Does resetting an NVR delete recordings?', 'Usually the drive isn’t wiped, but settings (channels, schedules, network) are lost. Formatting the drive deletes footage.'],
      ],
    },
  },
  {
    id: 'privacy-law', topic: 'an-toan', icon: 'shield-check', date: '2026-12-25', tools: [], related: ['placement', 'security', 'audio'],
    vi: {
      slug: 'lap-camera-quyen-rieng-tu-quy-dinh', name: 'Lắp camera và quyền riêng tư: những điều cần biết',
      title: 'Lắp camera giám sát và quyền riêng tư: quay sang nhà hàng xóm, nơi làm việc, ghi âm – những điều cần lưu ý | tCamKit',
      desc: 'Hình ảnh người khác là dữ liệu cá nhân. Lưu ý khi lắp camera ở nhà, cửa hàng, công ty: thông báo có camera, không quay vào nhà hàng xóm / khu vực riêng tư, ghi âm, lưu trữ và chia sẻ video.',
      h1: 'Lắp camera và quyền riêng tư',
      lead: 'Camera bảo vệ tài sản nhưng cũng ghi lại hình ảnh người khác – thứ pháp luật coi là dữ liệu cá nhân. Lắp và dùng đúng cách giúp bạn vừa an toàn, vừa tránh tranh chấp.',
      secs: [
        { h: 'Nguyên tắc chung', ul: [
          'Chỉ quay khu vực của mình; không chĩa vào nhà, cửa sổ, sân của hàng xóm.',
          'Nơi công cộng trong cửa hàng, công ty: đặt biển thông báo "Khu vực có camera giám sát".',
          'Không lắp ở nhà vệ sinh, phòng thay đồ, phòng nghỉ của nhân viên.',
          'Tại Việt Nam, xử lý dữ liệu cá nhân chịu điều chỉnh của quy định về bảo vệ dữ liệu cá nhân – doanh nghiệp nên tham khảo văn bản hiện hành.'] },
        { h: 'Ghi âm', ul: [
          'Ghi âm cuộc nói chuyện của người khác nhạy cảm hơn ghi hình – nhiều nơi có quy định chặt hơn.',
          'Chỉ bật micro khi thật cần và có thông báo rõ ràng.'] },
        { h: 'Lưu trữ và chia sẻ', ul: [
          'Giữ bản ghi vừa đủ thời gian cần (VD 15–30 ngày) rồi xoá tự động.',
          'Giới hạn người được xem: tài khoản riêng, phân quyền theo kênh.',
          'Không đăng video có mặt người khác lên mạng xã hội; đoạn ghi làm bằng chứng thì giao cho cơ quan chức năng.'] },
      ],
      app: 'tCamKit giữ dữ liệu trên máy của bạn: danh sách camera và mật khẩu được mã hóa, không gửi về tinsoftware; tCam Gateway tự xoá bản ghi quá số ngày đặt. Hộp Giới thiệu nhắc chỉ xem / ghi camera bạn sở hữu hoặc được phép truy cập.',
      faq: [
        ['Camera nhà tôi quay ra đường có sao không?', 'Quay lối đi trước cửa nhà để bảo vệ thường chấp nhận được; tránh quay thẳng vào nhà người khác. Có tranh chấp thì xoay camera hoặc che vùng (privacy mask).'],
        ['Privacy mask là gì?', 'Tính năng che một vùng trên hình (cửa sổ nhà bên…) để camera không ghi lại vùng đó – có trên đa số camera IP.'],
      ],
    },
    en: {
      slug: 'security-cameras-privacy-rules', name: 'Security cameras and privacy: what you should know',
      title: 'Security cameras and privacy: pointing at neighbours, workplaces, audio recording – what to keep in mind | tCamKit',
      desc: 'Images of other people are personal data. What to watch when installing cameras at home, in shops and offices: camera notices, not filming neighbours or private areas, audio, storing and sharing footage.',
      h1: 'Security cameras and privacy',
      lead: 'Cameras protect property but also record other people – what the law treats as personal data. Installing and using them properly keeps you safe and out of disputes.',
      secs: [
        { h: 'General principles', ul: [
          'Film only your own area; don’t point at neighbours’ homes, windows or yards.',
          'Public areas of shops and offices: put up a “CCTV in operation” notice.',
          'Never install in toilets, changing rooms or staff rest rooms.',
          'Personal data processing is regulated in most countries (e.g. GDPR in Europe) – businesses should check the rules that apply to them.'] },
        { h: 'Audio recording', ul: [
          'Recording other people’s conversations is more sensitive than video – many places regulate it more strictly.',
          'Only enable microphones when truly needed and clearly signposted.'] },
        { h: 'Storing and sharing', ul: [
          'Keep footage only as long as needed (e.g. 15–30 days), then delete automatically.',
          'Limit who can watch: individual accounts, per-channel permissions.',
          'Don’t post footage showing other people on social media; give evidence clips to the authorities.'] },
      ],
      app: 'tCamKit keeps data on your PC: the camera list and passwords are encrypted and nothing is sent to tinsoftware; tCam Gateway deletes recordings older than the days you set. The About box reminds you to only view / record cameras you own or are allowed to access.',
      faq: [
        ['Is it OK if my camera sees the street?', 'Covering the path in front of your door for protection is usually acceptable; avoid filming straight into other homes. In a dispute, turn the camera or use a privacy mask.'],
        ['What is a privacy mask?', 'A feature that blanks an area of the image (a neighbour’s window…) so the camera never records it – available on most IP cameras.'],
      ],
    },
  },
  {
    id: 'shop-setup', topic: 'xem-camera', icon: 'layout-grid', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['placement', 'multi-site', 'resolution'],
    vi: {
      slug: 'lap-camera-cho-cua-hang', name: 'Lắp camera cho cửa hàng: cần bao nhiêu camera, cấu hình thế nào?',
      title: 'Lắp camera cho cửa hàng, quán cà phê, shop: cần bao nhiêu camera, đầu ghi, ổ cứng, xem trên điện thoại | tCamKit',
      desc: 'Gợi ý hệ thống camera cho cửa hàng nhỏ: số camera cho quầy thu ngân, cửa ra vào, kho; chọn đầu ghi và ổ cứng lưu 30 ngày; xem trên máy tính quầy và điện thoại; quản lý nhiều chi nhánh.',
      h1: 'Lắp camera cho cửa hàng',
      lead: 'Cửa hàng nhỏ thường cần 4–8 camera là đủ, nếu đặt đúng chỗ. Quan trọng hơn số lượng là mỗi camera trả lời được một câu hỏi: ai vào, ai lấy gì, tiền đi đâu.',
      secs: [
        { h: 'Camera cần có', ul: [
          'Cửa ra vào: nhìn rõ mặt người vào / ra.',
          'Quầy thu ngân: thấy tay, tiền, màn hình bán hàng.',
          'Khu trưng bày / kệ hàng giá trị cao.',
          'Kho, cửa sau: nơi hay thất thoát nhưng ít người để ý.',
          'Bên ngoài (vỉa hè, chỗ để xe) nếu khách để xe trước cửa.'] },
        { h: 'Cấu hình gợi ý cho 4–8 camera', ul: [
          'Camera IP 2–4MP H.265, có hồng ngoại; quầy thu ngân nên 4MP.',
          'Đầu ghi PoE 8 kênh – một dây cho mỗi camera.',
          'Ổ cứng chuyên camera 2–4 TB cho khoảng 30 ngày (tính theo cấu hình thật).',
          'Bộ lưu điện nhỏ cho đầu ghi, switch, router.'] },
        { h: 'Xem và quản lý', ul: [
          'Máy tính ở quầy / văn phòng xem lưới tất cả camera.',
          'Điện thoại xem từ xa qua app hãng hoặc VPN.',
          'Nhiều chi nhánh: gom về một phần mềm, chia theo địa điểm.',
          'Bàn giao: ghi lại vị trí camera, tài khoản (giữ kín), số ngày lưu.'] },
      ],
      app: 'tCamKit gom camera mọi hãng trên một màn hình, chia theo địa điểm (Cửa hàng 1, Cửa hàng 2…), xem lưới 4–36 ô; tRec xem lại theo thanh thời gian; Sức khoẻ thiết bị kiểm tra ổ cứng đầu ghi các chi nhánh; Báo cáo bàn giao tạo biên bản cho chủ cửa hàng (không chứa mật khẩu). Công cụ Tính ổ cứng camera giúp chọn dung lượng.',
      faq: [
        ['Có cần camera có micro ở quầy?', 'Có thể giúp xử lý tranh cãi với khách, nhưng ghi âm nhạy cảm về quyền riêng tư – nếu dùng nên có thông báo rõ.'],
        ['Camera wifi có đủ cho cửa hàng?', 'Dùng được cho 1–3 camera gần router. Từ 4 camera trở lên, đầu ghi PoE ổn định và dễ quản lý hơn.'],
      ],
    },
    en: {
      slug: 'security-cameras-for-small-shop', name: 'Cameras for a small shop: how many and what setup?',
      title: 'Security cameras for a shop, café or small store: how many cameras, NVR, storage, phone viewing | tCamKit',
      desc: 'Camera system suggestions for small shops: how many cameras for the till, entrance and stockroom; choosing an NVR and drive for 30 days; viewing on the counter PC and phone; managing several branches.',
      h1: 'Cameras for a small shop',
      lead: 'A small shop usually needs 4–8 cameras if they are well placed. More important than the number is that each camera answers a question: who came in, who took what, where the money went.',
      secs: [
        { h: 'Cameras you need', ul: [
          'Entrance: clear faces of people coming and going.',
          'Till: hands, cash and the POS screen.',
          'Display areas / high-value shelves.',
          'Stockroom and back door: where losses happen unnoticed.',
          'Outside (pavement, parking) if customers park in front.'] },
        { h: 'Suggested setup for 4–8 cameras', ul: [
          '2–4MP H.265 IP cameras with infrared; 4MP at the till.',
          'An 8-channel PoE NVR – one cable per camera.',
          'A 2–4 TB surveillance drive for about 30 days (size it from your real setup).',
          'A small UPS for the NVR, switch and router.'] },
        { h: 'Viewing and management', ul: [
          'A PC at the counter / office shows the full grid.',
          'Phones view remotely via the vendor app or a VPN.',
          'Several branches: one software, grouped by site.',
          'Handover: record camera positions, accounts (kept private), days kept.'] },
      ],
      app: 'tCamKit puts every brand on one screen, grouped by site (Shop 1, Shop 2…), in 4–36 tile grids; tRec plays back on a timeline; Device health checks NVR drives at every branch; the handover report gives the shop owner a summary (no passwords). The CCTV storage calculator helps choose capacity.',
      faq: [
        ['Do I need a microphone at the till?', 'It can help settle disputes with customers, but audio is privacy-sensitive – if used, post a clear notice.'],
        ['Are Wi-Fi cameras enough for a shop?', 'For 1–3 cameras near the router, yes. From 4 cameras up, a PoE NVR is more stable and easier to manage.'],
      ],
    },
  },
  {
    id: 'ups', topic: 'ghi-hinh', icon: 'triangle-alert', date: '2026-12-25', tools: [], related: ['hdd-choice', 'poe', 'ntp-time'],
    vi: {
      slug: 'bo-luu-dien-ups-cho-camera', name: 'Bộ lưu điện (UPS) cho camera, đầu ghi: chọn thế nào?',
      title: 'Bộ lưu điện UPS cho camera, đầu ghi: tính công suất, thời gian lưu, chống sét, mất điện vẫn ghi hình | tCamKit',
      desc: 'Mất điện là lúc kẻ gian hay ra tay – và cũng là lúc camera tắt. Cách tính công suất UPS cho đầu ghi, switch PoE, router; thời gian lưu cần thiết; chống sét và bảo vệ ổ cứng khi mất điện đột ngột.',
      h1: 'Bộ lưu điện (UPS) cho camera, đầu ghi',
      lead: 'Không có lưu điện, chỉ một lần cúp điện là cả hệ thống camera tắt – đúng lúc cần nhất. Mất điện đột ngột lặp lại còn làm hỏng ổ cứng và đồng hồ đầu ghi.',
      secs: [
        { h: 'Cần lưu điện cho thiết bị nào?', ul: [
          'Đầu ghi (kèm ổ cứng): 15–40 W.',
          'Switch PoE và camera: mỗi camera 4–12 W, camera hồng ngoại / PTZ nhiều hơn.',
          'Router / modem nếu muốn vẫn xem từ xa và nhận cảnh báo khi mất điện.'] },
        { h: 'Tính công suất và thời gian', ol: [
          'Cộng công suất mọi thiết bị (VD đầu ghi 25 W + 6 camera × 6 W + router 10 W ≈ 70 W).',
          'Chọn UPS có công suất thực (W) gấp 1,5–2 lần tổng.',
          'Thời gian lưu phụ thuộc dung lượng ắc quy: UPS gia đình 600–1000 VA thường giữ hệ trên được 20–60 phút.',
          'Cần lâu hơn: UPS online / ắc quy ngoài, hoặc máy phát.'] },
        { h: 'Chống sét và bảo vệ', ul: [
          'Camera ngoài trời dây dài: dùng thiết bị chống sét lan truyền cho đường mạng / PoE.',
          'Nối đất đúng cho tủ thiết bị.',
          'Mất điện quá lâu: UPS có cổng USB có thể báo cho máy tính / NAS tắt an toàn.'] },
      ],
      app: 'tCamKit ghi MP4 phân mảnh: mất điện máy ghi chỉ mất vài giây cuối, tệp vẫn xem được; điện về, ghi hình tLive tự chạy lại khi camera lên mạng. Sức khoẻ thiết bị phát hiện giờ đầu ghi bị lệch sau mất điện (pin CMOS yếu) và ổ cứng lỗi.',
      faq: [
        ['UPS loại nào hợp với camera?', 'UPS line-interactive là đủ cho gia đình / cửa hàng. Nơi điện chập chờn, sụt áp nhiều nên dùng UPS online.'],
        ['Ắc quy UPS dùng được bao lâu?', 'Thường 2–4 năm. Kiểm tra định kỳ bằng cách rút điện thử; ắc quy phồng hoặc giữ điện ngắn hẳn thì thay.'],
      ],
    },
    en: {
      slug: 'ups-for-cameras-and-nvr', name: 'Choosing a UPS for cameras and NVRs',
      title: 'UPS for security cameras and NVRs: sizing power, runtime, surge protection, recording through outages | tCamKit',
      desc: 'Power cuts are when intruders strike – and when cameras switch off. How to size a UPS for the NVR, PoE switch and router; the runtime you need; surge protection and protecting drives from sudden outages.',
      h1: 'Choosing a UPS for cameras and NVRs',
      lead: 'Without backup power, one outage turns the whole camera system off – exactly when you need it. Repeated sudden power loss also damages drives and the NVR clock.',
      secs: [
        { h: 'What needs backup power?', ul: [
          'The NVR (with drives): 15–40 W.',
          'PoE switch and cameras: 4–12 W per camera, more for infrared / PTZ.',
          'Router / modem if you still want remote viewing and alerts during outages.'] },
        { h: 'Sizing power and runtime', ol: [
          'Add up every device (e.g. NVR 25 W + 6 cameras × 6 W + router 10 W ≈ 70 W).',
          'Pick a UPS whose real power (W) is 1.5–2× the total.',
          'Runtime depends on battery capacity: a 600–1000 VA home UPS typically runs the above for 20–60 minutes.',
          'Need longer: an online UPS / external batteries, or a generator.'] },
        { h: 'Surge protection', ul: [
          'Outdoor cameras with long cables: add surge protectors on network / PoE lines.',
          'Ground the equipment cabinet properly.',
          'Long outages: a UPS with USB can tell a PC / NAS to shut down safely.'] },
      ],
      app: 'tCamKit records fragmented MP4: a power cut on the recording PC loses only the last seconds and files still play; when power returns, tLive recording resumes automatically once cameras are back online. Device health spots an NVR clock that drifted after outages (weak CMOS battery) and failed drives.',
      faq: [
        ['Which UPS type suits cameras?', 'Line-interactive is enough for homes / shops. Where power is unstable with frequent sags, use an online UPS.'],
        ['How long do UPS batteries last?', 'Usually 2–4 years. Test by unplugging regularly; replace swollen batteries or ones with much shorter runtime.'],
      ],
    },
  },
  {
    id: 'sd-card', topic: 'ghi-hinh', icon: 'hard-drive', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['storage', 'wifi-weak', 'record-pc'],
    vi: {
      slug: 'the-nho-camera-wifi-chon-loai-nao', name: 'Thẻ nhớ cho camera wifi: chọn loại nào, ghi được bao lâu?',
      title: 'Thẻ nhớ cho camera wifi: 32, 64, 128 GB ghi được bao nhiêu ngày, chọn thẻ High Endurance, lỗi thẻ hay gặp | tCamKit',
      desc: 'Thẻ nhớ 64 GB ghi được mấy ngày? Vì sao thẻ thường hay hỏng trong camera, nên chọn thẻ High Endurance, định dạng thế nào, và khi nào nên ghi lên máy tính / đầu ghi thay vì thẻ nhớ.',
      h1: 'Thẻ nhớ cho camera wifi',
      lead: 'Camera wifi ghi lên thẻ microSD rất tiện nhưng thẻ là điểm yếu: ghi liên tục làm thẻ thường hỏng sau vài tháng, và thẻ nằm ngay trong camera – kẻ gian lấy camera là mất luôn bản ghi.',
      secs: [
        { h: 'Ghi được bao lâu?', ul: [
          'Camera 2MP H.265 ghi liên tục khoảng 10–20 GB / ngày (tuỳ bitrate, cảnh động / tĩnh).',
          '64 GB: khoảng 3–6 ngày; 128 GB: 6–12 ngày; ghi theo chuyển động lâu hơn nhiều.',
          'Thẻ đầy thì camera tự ghi đè đoạn cũ nhất.'] },
        { h: 'Chọn thẻ', ul: [
          'Thẻ "High Endurance" / "chuyên camera" chịu ghi liên tục tốt hơn thẻ điện thoại.',
          'Tốc độ U3 / V30 là thoải mái; dung lượng tối đa theo thông số camera (thường 128–256 GB).',
          'Mua chính hãng – thẻ nhái báo dung lượng ảo, ghi đè hỏng dữ liệu.'] },
        { h: 'Giữ thẻ khoẻ', ul: [
          'Định dạng thẻ bằng chính camera / app khi mới lắp.',
          'Thẻ báo lỗi, bản ghi bị mất đoạn: định dạng lại, vẫn lỗi thì thay.',
          'Muốn lưu lâu và an toàn: ghi song song lên máy tính / đầu ghi qua RTSP.'] },
      ],
      app: 'Nếu camera wifi có RTSP, tCamKit ghi được lên máy tính (tRec) hoặc lên Raspberry Pi bằng tCam Gateway – lưu lâu hơn thẻ nhớ và không mất khi camera bị lấy. Công cụ Tính ổ cứng camera ước tính số ngày lưu theo dung lượng.',
      faq: [
        ['Xem lại bản ghi trên thẻ nhớ bằng máy tính được không?', 'Rút thẻ ra đọc được tệp nếu camera ghi định dạng phổ biến; nhiều hãng dùng định dạng riêng chỉ xem bằng app. Ghi qua RTSP lên máy tính dễ xem hơn.'],
        ['Thẻ 256 GB có dùng được?', 'Chỉ khi camera hỗ trợ – xem thông số. Thẻ vượt mức hỗ trợ có thể không nhận hoặc định dạng sai.'],
      ],
    },
    en: {
      slug: 'sd-card-for-wifi-camera', name: 'SD cards for Wi-Fi cameras: which one, how long does it record?',
      title: 'SD card for a Wi-Fi camera: how many days on 32, 64, 128 GB, High Endurance cards, common card failures | tCamKit',
      desc: 'How many days does a 64 GB card record? Why ordinary cards fail in cameras, why High Endurance cards are better, how to format, and when to record to a PC / NVR instead of the card.',
      h1: 'SD cards for Wi-Fi cameras',
      lead: 'Recording to a microSD card is convenient, but the card is the weak point: constant writing kills ordinary cards within months, and the card sits inside the camera – steal the camera and the footage goes too.',
      secs: [
        { h: 'How long does it record?', ul: [
          'A 2MP H.265 camera recording continuously uses about 10–20 GB per day (depends on bitrate, busy / quiet scene).',
          '64 GB: about 3–6 days; 128 GB: 6–12 days; motion-only recording lasts much longer.',
          'When full, the camera overwrites the oldest footage.'] },
        { h: 'Choosing a card', ul: [
          '“High Endurance” / surveillance cards handle constant writing far better than phone cards.',
          'U3 / V30 speed is plenty; maximum size per the camera spec (often 128–256 GB).',
          'Buy genuine – fake cards report capacity they don’t have and corrupt data when overwritten.'] },
        { h: 'Keep the card healthy', ul: [
          'Format it in the camera / app when installing.',
          'Card errors or missing footage: reformat; if it persists, replace it.',
          'For longer, safer storage: record in parallel to a PC / NVR over RTSP.'] },
      ],
      app: 'If the Wi-Fi camera supports RTSP, tCamKit records to a PC (tRec) or to a Raspberry Pi with tCam Gateway – longer retention than an SD card, and nothing lost if the camera is stolen. The CCTV storage calculator estimates days kept per capacity.',
      faq: [
        ['Can I play the SD card on a PC?', 'If the camera writes a common format, yes; many vendors use proprietary formats viewable only in their app. Recording over RTSP to a PC is easier to review.'],
        ['Will a 256 GB card work?', 'Only if the camera supports it – check the specs. Cards above the supported size may not be recognised or format wrongly.'],
      ],
    },
  },
  {
    id: 'audio', topic: 'ghi-hinh', icon: 'mic-vocal', date: '2026-12-25', tools: [], related: ['privacy-law', 'record-pc', 'playback'],
    vi: {
      slug: 'camera-co-ghi-am-thanh-khong', name: 'Camera có ghi âm thanh không? Bật micro, nghe tiếng',
      title: 'Camera có ghi âm được không: camera có micro, bật âm thanh trên đầu ghi, nghe tiếng trên máy tính, lưu ý pháp lý | tCamKit',
      desc: 'Không phải camera nào cũng có tiếng. Cách biết camera có micro, bật âm thanh trong cấu hình luồng (G.711, AAC), đầu ghi cần bật ghi âm từng kênh, nghe tiếng trên máy tính và lưu ý quyền riêng tư.',
      h1: 'Camera có ghi âm thanh không?',
      lead: 'Nhiều người lắp xong mới thấy video không có tiếng. Có ba điều kiện: camera có micro (hoặc micro rời), âm thanh được bật trong luồng, và đầu ghi / phần mềm ghi cả tiếng.',
      secs: [
        { h: 'Camera có micro không?', ul: [
          'Xem thông số: "Built-in mic", "Audio in" hoặc ký hiệu micro.',
          'Camera wifi gia đình hầu hết có micro và loa (đàm thoại hai chiều).',
          'Camera thân trụ chuyên nghiệp thường không có micro, chỉ có cổng Audio In để gắn micro rời.'] },
        { h: 'Bật âm thanh', ol: [
          'Trang quản trị camera › Video / Audio › luồng chính: chọn "Video & Audio" (thay vì chỉ Video).',
          'Chuẩn âm thanh: G.711, G.726 hoặc AAC.',
          'Đầu ghi: bật ghi âm cho từng kênh trong cấu hình ghi.',
          'Mở luồng thử – không có tiếng thì kiểm tra lại luồng chính đã bật âm thanh chưa.'] },
        { h: 'Lưu ý', ul: [
          'Ghi âm người khác nhạy cảm hơn ghi hình – nên có thông báo rõ ràng.',
          'Âm thanh tăng dung lượng không nhiều (khoảng 64 kbps).'] },
      ],
      app: 'tCamKit ghi cả tiếng nếu luồng có âm thanh (chuyển sang AAC để xem được mọi nơi, hình vẫn chép nguyên); lưới xem trực tiếp không phát tiếng để tránh ồn, mở Toàn màn hình (cửa sổ riêng) để nghe. tTool › Kiểm tra luồng cho biết luồng có âm thanh không và chuẩn nén gì.',
      faq: [
        ['Có tiếng trên app điện thoại mà máy tính không có?', 'App có thể dùng luồng khác. Kiểm tra luồng chính / phụ mà phần mềm máy tính đang mở đã bật âm thanh chưa.'],
        ['Camera analog có ghi âm được không?', 'Một số camera analog HD truyền âm thanh qua cáp đồng trục (Audio over Coax) nếu đầu ghi hỗ trợ; còn lại cần micro rời cắm vào đầu ghi.'],
      ],
    },
    en: {
      slug: 'do-security-cameras-record-audio', name: 'Do cameras record audio? Enabling the microphone',
      title: 'Can security cameras record audio: cameras with microphones, enabling audio on the NVR, listening on a PC, legal notes | tCamKit',
      desc: 'Not every camera has sound. How to tell whether a camera has a microphone, enable audio in the stream settings (G.711, AAC), turn on audio recording per NVR channel, listen on a PC, and privacy considerations.',
      h1: 'Do cameras record audio?',
      lead: 'Many people only notice after installation that the video has no sound. Three things are needed: a microphone (built-in or external), audio enabled in the stream, and an NVR / software that records it.',
      secs: [
        { h: 'Does the camera have a microphone?', ul: [
          'Check the specs: “Built-in mic”, “Audio in” or a microphone symbol.',
          'Most home Wi-Fi cameras have a microphone and speaker (two-way talk).',
          'Professional bullet cameras often have no microphone, just an Audio In port for an external one.'] },
        { h: 'Enable audio', ol: [
          'Camera web page › Video / Audio › main stream: choose “Video & Audio” instead of Video only.',
          'Audio codec: G.711, G.726 or AAC.',
          'NVR: enable audio recording per channel in the recording settings.',
          'Open the stream to test – no sound means checking the main stream audio setting again.'] },
        { h: 'Notes', ul: [
          'Recording other people’s voices is more sensitive than video – post a clear notice.',
          'Audio adds little storage (about 64 kbps).'] },
      ],
      app: 'tCamKit records audio when the stream has it (converted to AAC so it plays everywhere, video still copied as-is); the live grid stays silent to avoid noise – open Full screen (separate window) to listen. tTool › Check stream shows whether a stream has audio and which codec.',
      faq: [
        ['Sound in the phone app but not on the PC?', 'The app may use another stream. Check that the main / sub stream your PC software opens has audio enabled.'],
        ['Can analog cameras record audio?', 'Some HD analog cameras carry audio over coax if the DVR supports it; otherwise plug an external microphone into the recorder.'],
      ],
    },
  },
  {
    id: 'cam-types', topic: 'xem-camera', icon: 'cctv', date: '2026-12-25', tools: [], related: ['lens', 'resolution', 'ptz'],
    vi: {
      slug: 'camera-dome-than-tru-ptz-fisheye', name: 'Camera dome, thân trụ, PTZ, fisheye: chọn loại nào?',
      title: 'Các loại camera: dome (bán cầu), thân trụ (bullet), PTZ, fisheye 360°, mini – ưu nhược điểm, dùng ở đâu | tCamKit',
      desc: 'So sánh camera dome, thân trụ, PTZ xoay, fisheye 360° và camera mini: ưu nhược điểm, vị trí phù hợp trong nhà / ngoài trời, chống phá, tầm nhìn xa – để chọn đúng loại cho từng chỗ.',
      h1: 'Camera dome, thân trụ, PTZ, fisheye',
      lead: 'Hình dáng camera không chỉ là thẩm mỹ: mỗi loại hợp với một vị trí. Chọn đúng giúp camera bền hơn, khó phá hơn và nhìn đúng thứ cần nhìn.',
      secs: [
        { h: 'Các loại phổ biến', ul: [
          'Dome (bán cầu): gắn trần, kín đáo, khó đoán hướng nhìn, chống phá tốt – hợp trong nhà, cửa hàng, hành lang.',
          'Thân trụ (bullet): dễ thấy (răn đe), hồng ngoại xa, dễ chỉnh hướng – hợp ngoài trời, cổng, sân.',
          'Turret (eyeball): giống dome nhưng không có kính che – không bị loá hồng ngoại, dễ lắp.',
          'PTZ (xoay, zoom): theo dõi linh hoạt, nhìn xa – hợp bãi xe, sân rộng; đắt và chỉ nhìn một hướng mỗi lúc.',
          'Fisheye 360°: một camera thấy cả phòng – hợp cửa hàng vuông, sảnh; chi tiết ở rìa kém.'] },
        { h: 'Chọn theo vị trí', ul: [
          'Trong nhà / cửa hàng: dome hoặc turret 2.8 mm.',
          'Cổng, sân, mặt tiền: thân trụ 4–6 mm, có hồng ngoại / màu ban đêm.',
          'Bãi xe rộng: PTZ hoặc thân trụ 4–8MP.',
          'Ngoài trời: chuẩn chống nước IP66 / IP67; nơi dễ bị phá: chuẩn chống va đập IK10.'] },
        { h: 'Đừng quên', ul: [
          'Cùng hình dáng nhưng khác cảm biến, ống kính – xem thông số chứ không chỉ kiểu dáng.',
          'Dome có kính che dễ bị loá hồng ngoại khi kính bẩn / trầy – lau định kỳ.',
          'Trộn nhiều loại trong một hệ thống là bình thường: mỗi chỗ một loại phù hợp.'] },
      ],
      app: 'tCamKit xem được mọi loại camera qua RTSP / ONVIF và điều khiển camera PTZ (8 hướng, zoom, vị trí đặt trước) qua ONVIF; sơ đồ mặt bằng giúp nhìn lại vị trí và vùng phủ của từng camera.',
      faq: [
        ['Camera fisheye có chia góc nhìn được không?', 'Nhiều camera fisheye tự "dàn phẳng" thành nhiều góc trong luồng (dewarp) hoặc để đầu ghi / phần mềm hãng làm; xem qua RTSP chung thường thấy hình tròn gốc.'],
        ['Camera mini / ngụy trang có nên dùng?', 'Chỉ khi có lý do chính đáng và tuân thủ quy định về quyền riêng tư – không lắp ở nơi riêng tư của người khác.'],
      ],
    },
    en: {
      slug: 'dome-bullet-ptz-fisheye-cameras', name: 'Dome, bullet, PTZ or fisheye camera: which type?',
      title: 'Camera types: dome, bullet, turret, PTZ, fisheye 360°, mini – pros, cons and where to use each | tCamKit',
      desc: 'Compare dome, bullet, turret, PTZ, fisheye 360° and mini cameras: pros and cons, indoor / outdoor placement, vandal resistance, range – to choose the right type for each spot.',
      h1: 'Dome, bullet, PTZ or fisheye camera',
      lead: 'A camera’s shape isn’t just looks: each type suits a position. The right choice lasts longer, resists tampering and sees what it should.',
      secs: [
        { h: 'Common types', ul: [
          'Dome: ceiling-mounted, discreet, hard to tell where it looks, vandal-resistant – indoors, shops, corridors.',
          'Bullet: visible (deterrent), long infrared range, easy to aim – outdoors, gates, yards.',
          'Turret (eyeball): like a dome without the bubble – no infrared glare, easy to install.',
          'PTZ (pan, tilt, zoom): flexible tracking, long range – car parks, large yards; costly and looks one way at a time.',
          'Fisheye 360°: one camera sees the whole room – square shops, lobbies; less detail at the edges.'] },
        { h: 'Choose by location', ul: [
          'Indoors / shops: dome or turret 2.8 mm.',
          'Gates, yards, frontage: bullet 4–6 mm with infrared / colour night vision.',
          'Large car parks: PTZ or 4–8MP bullet.',
          'Outdoors: IP66 / IP67 waterproofing; vandal-prone spots: IK10 impact rating.'] },
        { h: 'Don’t forget', ul: [
          'Same shape can hide very different sensors and lenses – read the specs, not just the housing.',
          'Domes with a bubble glare in infrared when the cover is dirty / scratched – clean it regularly.',
          'Mixing types in one system is normal: the right type for each spot.'] },
      ],
      app: 'tCamKit views every camera type over RTSP / ONVIF and controls PTZ cameras (8 directions, zoom, presets) over ONVIF; the floor plan helps review each camera’s position and coverage.',
      faq: [
        ['Can fisheye cameras split the view?', 'Many fisheye cameras dewarp into several views in-stream, or leave it to the NVR / vendor software; generic RTSP viewing usually shows the raw circular image.'],
        ['Should I use mini / hidden cameras?', 'Only with a legitimate reason and in line with privacy rules – never in other people’s private spaces.'],
      ],
    },
  },
  {
    id: 'pre-event', topic: 'ghi-hinh', icon: 'history', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['motion-alert', 'pi-recorder', 'cam-alerts'],
    vi: {
      slug: 'ghi-truoc-su-kien-pre-record', name: 'Ghi trước sự kiện (pre-record): thấy cả lúc người đi tới',
      title: 'Ghi trước sự kiện (pre-record / pre-alarm) cho camera ghi theo chuyển động: là gì, cài thế nào | tCamKit',
      desc: 'Ghi theo chuyển động hay mất vài giây đầu – người đã ở giữa khung hình mới bắt đầu ghi. Ghi trước sự kiện giữ sẵn vài giây gần nhất để bản ghi bắt đầu từ trước lúc có chuyển động.',
      h1: 'Ghi trước sự kiện (pre-record)',
      lead: 'Ghi theo chuyển động tiết kiệm ổ cứng nhưng có một nhược điểm khó chịu: camera cần vài giây để nhận ra chuyển động rồi mới bắt đầu ghi, nên đoạn quan trọng nhất – người đang đi tới – thường bị mất.',
      secs: [
        { h: 'Ghi trước sự kiện hoạt động thế nào?', ul: [
          'Phần mềm / đầu ghi luôn giữ vài giây hình gần nhất trong bộ đệm.',
          'Khi có chuyển động, bộ đệm được giữ lại làm phần đầu bản ghi.',
          'Không có gì xảy ra thì bộ đệm cũ liên tục bị xoá – ổ cứng gần như không tốn thêm.'] },
        { h: 'Nên đặt bao nhiêu giây?', ul: [
          '5–10 giây là đủ cho cửa ra vào, hành lang.',
          'Sân rộng, bãi xe: 10–20 giây để thấy cả lúc người / xe đi vào khung hình.',
          'Kết hợp ghi tiếp sau sự kiện 30–60 giây để có trọn câu chuyện.'] },
        { h: 'Lưu ý', ul: [
          'Ghi trước sự kiện cần kéo luồng chính liên tục – tốn băng thông mạng như ghi liên tục, chỉ tiết kiệm ổ cứng.',
          'Cảnh báo người / xe của camera AI giúp ít báo nhầm hơn phát hiện chuyển động thường.'] },
      ],
      app: 'tCam Gateway (từ 0.8): tCamKit-cli --gateway set --pre 10 – kênh --record motion luôn giữ 10 giây gần nhất, có chuyển động (tự phân tích hình hoặc --source camera theo cảnh báo của camera) thì bản ghi bắt đầu từ trước sự kiện. Ảnh chụp và Telegram chạy nền nên ghi hình bắt đầu ngay, không chờ mạng. Bản ghi xem trên thanh thời gian tRec như bình thường.',
      faq: [
        ['Đầu ghi có sẵn ghi trước sự kiện không?', 'Đa số đầu ghi Hikvision, Dahua có mục Pre-record / Pre-event trong lịch ghi theo sự kiện (thường 5 giây mặc định).'],
        ['Ghi trước sự kiện có tốn ổ cứng không?', 'Rất ít – chỉ giữ vài giây trong bộ đệm, phần không dùng tự xoá.'],
      ],
    },
    en: {
      slug: 'pre-event-recording-pre-record', name: 'Pre-event recording: catch the moment before motion',
      title: 'Pre-event (pre-record / pre-alarm) recording for motion-triggered cameras: what it is and how to set it up | tCamKit',
      desc: 'Motion recording often misses the first seconds – the person is already mid-frame when recording starts. Pre-event recording keeps the last few seconds buffered so footage starts before the motion.',
      h1: 'Pre-event recording',
      lead: 'Motion recording saves disk space but has an annoying flaw: the camera needs a few seconds to detect motion before recording starts, so the most important part – the person approaching – is often lost.',
      secs: [
        { h: 'How pre-event recording works', ul: [
          'The software / NVR always keeps the last few seconds in a buffer.',
          'When motion happens, the buffer becomes the start of the recording.',
          'If nothing happens, old buffer content is constantly deleted – almost no extra disk use.'] },
        { h: 'How many seconds?', ul: [
          '5–10 seconds is enough for doors and corridors.',
          'Large yards, car parks: 10–20 seconds to see people / vehicles enter the frame.',
          'Combine with 30–60 seconds of post-event recording for the whole story.'] },
        { h: 'Notes', ul: [
          'Pre-event recording pulls the main stream continuously – network use like continuous recording, only disk is saved.',
          'AI person / vehicle alerts produce fewer false triggers than plain motion detection.'] },
      ],
      app: 'tCam Gateway (since 0.8): tCamKit-cli --gateway set --pre 10 – --record motion channels always keep the last 10 seconds, and on motion (image analysis, or --source camera using the camera’s own alerts) the recording starts before the event. Snapshots and Telegram run in the background, so recording starts immediately without waiting on the network. Recordings show on the tRec timeline as usual.',
      faq: [
        ['Do NVRs have pre-event recording?', 'Most Hikvision and Dahua NVRs have Pre-record / Pre-event in their event recording schedule (often 5 seconds by default).'],
        ['Does pre-event recording use disk space?', 'Very little – only a few seconds are buffered and unused parts are deleted automatically.'],
      ],
    },
  },
  {
    id: 'auto-record', topic: 'ghi-hinh', icon: 'video', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['cam-alerts', 'record-pc', 'pre-event'],
    vi: {
      slug: 'tu-ghi-hinh-khi-phat-hien-nguoi-xe', name: 'Tự ghi hình khi camera phát hiện người, xe – trên máy tính',
      title: 'Tự ghi hình trên máy tính khi camera AI phát hiện người, xe: tiết kiệm ổ cứng, tự xoá bản ghi cũ | tCamKit',
      desc: 'Không cần ghi 24/7: máy tính chỉ ghi khi camera AI báo có người hoặc xe, ghi vài phút rồi tự dừng, bản ghi cũ tự xoá sau N ngày, ổ sắp đầy thì nhắc. Cách thiết lập.',
      h1: 'Tự ghi hình khi camera phát hiện người, xe',
      lead: 'Ghi liên tục mọi camera lên máy tính thì ổ cứng đầy rất nhanh, mà phần lớn là hình sân trống. Camera AI đời mới tự nhận ra người / xe – tận dụng cảnh báo đó để chỉ ghi khi có chuyện.',
      secs: [
        { h: 'Vì sao dùng cảnh báo của camera?', ul: [
          'Camera / đầu ghi tự phân tích hình nên máy tính không tốn CPU.',
          'Lọc người / xe giảm báo nhầm do lá cây, bóng đổ, côn trùng.',
          'Chỉ ghi lúc có người / xe → ổ cứng lưu được nhiều ngày hơn.'] },
        { h: 'Thiết lập', ol: [
          'Trên camera / đầu ghi: bật phát hiện người / xe, vượt hàng rào hoặc xâm nhập, vẽ vùng cần theo dõi.',
          'Trong phần mềm trên máy tính: bật nhận cảnh báo của camera.',
          'Chọn tự ghi khi có người / xe (hoặc mọi phát hiện) và số phút ghi mỗi lần.',
          'Đặt tự xoá bản ghi cũ hơn N ngày để ổ không bao giờ đầy.'] },
        { h: 'Giữ bằng chứng', ul: [
          'Đoạn quan trọng nên khoá lại để không bị tự xoá cùng bản ghi cũ.',
          'Xuất đoạn ra tệp riêng khi cần gửi cơ quan chức năng.'] },
      ],
      app: 'tCamKit (từ 0.8): Cài đặt › Chung › Ghi hình › Tự ghi khi camera báo – Phát hiện người / xe hoặc Mọi phát hiện, ghi 1–10 phút (báo tiếp thì gia hạn); Tự xoá bản ghi cũ hơn 7–90 ngày; ổ ghi còn dưới 5% thì báo. tRec › Khoá / mở khoá giữ đoạn làm bằng chứng. Hộp thoại Sự kiện lọc theo ngày / thiết bị, Xem lại bản ghi mở đúng giờ, Xuất CSV.',
      faq: [
        ['Camera thường không có AI thì sao?', 'Dùng chuyển động thường của camera (dễ báo nhầm hơn), hoặc tCam Gateway tự phân tích hình.'],
        ['Đóng cửa sổ thì có còn ghi không?', 'tCamKit thu xuống khay hệ thống khi đang ghi (bật trong Cài đặt) và có thể khởi động cùng máy để ghi tiếp.'],
      ],
    },
    en: {
      slug: 'auto-record-on-person-vehicle-detection', name: 'Auto-record on a PC when cameras detect people or vehicles',
      title: 'Record on a PC only when AI cameras detect people or vehicles: save disk space, auto-delete old footage | tCamKit',
      desc: 'No need to record 24/7: the PC records only when an AI camera reports a person or vehicle, for a few minutes, then stops; old footage is deleted after N days and you are warned before the drive fills.',
      h1: 'Auto-record when cameras detect people or vehicles',
      lead: 'Recording every camera continuously to a PC fills the drive fast, mostly with empty yards. Modern AI cameras recognise people and vehicles themselves – use those alerts to record only when something happens.',
      secs: [
        { h: 'Why use the camera’s alerts?', ul: [
          'The camera / NVR does the analysis, so the PC spends no CPU.',
          'Person / vehicle filtering avoids false triggers from leaves, shadows and insects.',
          'Recording only on people / vehicles keeps many more days on the same drive.'] },
        { h: 'Setup', ol: [
          'On the camera / NVR: enable person / vehicle, line crossing or intrusion detection and draw the zones.',
          'In the PC software: enable receiving camera alerts.',
          'Choose auto-record on person / vehicle (or any detection) and the minutes per trigger.',
          'Set auto-delete for recordings older than N days so the drive never fills.'] },
        { h: 'Keeping evidence', ul: [
          'Lock important clips so they aren’t deleted with old footage.',
          'Export clips to separate files when you need to hand them to the authorities.'] },
      ],
      app: 'tCamKit (since 0.8): Settings › General › Recording › Auto-record on camera alerts – Person / vehicle detection or Any detection, 1–10 minutes (extended on further alerts); Delete recordings older than 7–90 days; a warning below 5% free space. tRec › Lock / unlock keeps clips as evidence. The Events dialog filters by date / device, Play back recording jumps to the moment, Export CSV.',
      faq: [
        ['My camera has no AI?', 'Use the camera’s plain motion detection (more false triggers), or let tCam Gateway analyse the image.'],
        ['Does it keep recording if I close the window?', 'tCamKit minimises to the system tray while recording (enable in Settings) and can start with the computer to resume recording.'],
      ],
    },
  },
  {
    id: 'evidence', topic: 'ghi-hinh', icon: 'file-down', date: '2026-12-25', tools: [], related: ['playback', 'ntp-time', 'auto-record'],
    vi: {
      slug: 'trich-xuat-video-camera-lam-bang-chung', name: 'Trích xuất video camera làm bằng chứng: giữ nguyên gốc, đúng giờ',
      title: 'Trích xuất video camera làm bằng chứng gửi công an, bảo hiểm: giữ nguyên gốc, đúng giờ, không bị xoá | tCamKit',
      desc: 'Khi có sự cố, đoạn video phải còn, đúng giờ và nguyên gốc. Cách khoá đoạn ghi trước khi bị ghi đè, xuất đúng khoảng thời gian không nén lại, ghi chú giờ của đầu ghi và giao cho cơ quan chức năng.',
      h1: 'Trích xuất video camera làm bằng chứng',
      lead: 'Sau một vụ mất trộm hay va chạm, việc đầu tiên là giữ lại đoạn video trước khi đầu ghi tự ghi đè. Làm đúng vài bước giúp đoạn ghi có giá trị khi làm việc với công an, bảo hiểm.',
      secs: [
        { h: 'Làm ngay khi có sự cố', ol: [
          'Ghi lại thời điểm xảy ra (theo đồng hồ của đầu ghi, kiểm tra đầu ghi có lệch giờ không).',
          'Khoá đoạn ghi hoặc xuất ra ngay – ổ cứng đầy là đầu ghi ghi đè đoạn cũ nhất.',
          'Xuất rộng hơn sự việc vài phút trước và sau.',
          'Xuất mọi camera liên quan (cửa, quầy, bãi xe) cùng khoảng giờ.'] },
        { h: 'Giữ nguyên gốc', ul: [
          'Xuất kiểu chép nguyên luồng (không nén lại) – chất lượng như bản ghi gốc.',
          'Không cắt ghép, không chèn chữ / làm nét bằng phần mềm chỉnh video.',
          'Giữ thêm bản gốc trên đầu ghi / máy ghi cho tới khi vụ việc xong.'] },
        { h: 'Khi giao nộp', ul: [
          'Ghi rõ: camera nào, vị trí, khoảng giờ, giờ đầu ghi lệch bao nhiêu so với giờ thực.',
          'Chép ra USB / ổ cứng rời; giữ một bản sao cho mình.',
          'Không đăng video có mặt người khác lên mạng xã hội trước khi cơ quan chức năng xử lý.'] },
      ],
      app: 'tCamKit: tRec › Shift + kéo trên thanh thời gian → Xuất đoạn đã chọn (chép nguyên hình, không nén lại); Xuất đoạn ghép cho nhiều camera cùng giờ; Khoá / mở khoá giữ đoạn không bị tự xoá (từ 0.8). Tải đoạn ghi từ đầu ghi Hikvision / Dahua / Uniview về máy (tLive › chuột phải ô). Sức khoẻ thiết bị cho biết giờ đầu ghi lệch bao nhiêu.',
      faq: [
        ['Đầu ghi giữ bản ghi bao lâu?', 'Tuỳ dung lượng ổ: thường 7–30 ngày rồi ghi đè. Sự cố cũ hơn thì không còn – nên xuất ngay.'],
        ['Video mờ có làm nét được không?', 'Phóng to / tăng sáng có thể giúp nhìn, nhưng đoạn giao nộp nên là bản gốc. Chi tiết không có trong hình thì không phần mềm nào "tạo" ra được.'],
      ],
    },
    en: {
      slug: 'export-cctv-footage-as-evidence', name: 'Exporting CCTV footage as evidence: original and correctly timed',
      title: 'Export CCTV footage as evidence for police or insurers: keep it original, correctly timed and safe from deletion | tCamKit',
      desc: 'After an incident the footage must still exist, show the right time and be original. How to lock clips before they are overwritten, export the exact time range without re-encoding, note the NVR clock and hand it over.',
      h1: 'Exporting CCTV footage as evidence',
      lead: 'After a theft or collision the first job is to keep the footage before the NVR overwrites it. A few correct steps make it useful when dealing with police or insurers.',
      secs: [
        { h: 'Do this right away', ol: [
          'Note when it happened (by the NVR clock – check whether the NVR is off).',
          'Lock or export the footage immediately – when the drive is full the NVR overwrites the oldest recordings.',
          'Export a few minutes before and after the incident.',
          'Export every relevant camera (door, till, car park) for the same period.'] },
        { h: 'Keep it original', ul: [
          'Export by copying the stream (no re-encoding) – same quality as the recording.',
          'Don’t edit, add text or “enhance” in video editors.',
          'Keep the original on the NVR / recorder until the case is closed.'] },
        { h: 'When handing it over', ul: [
          'State which camera, its location, the time range and how far the NVR clock is from real time.',
          'Copy to a USB stick / external drive; keep a copy yourself.',
          'Don’t post footage showing other people on social media before the authorities deal with it.'] },
      ],
      app: 'tCamKit: tRec › Shift + drag on the timeline → Export selection (copied as-is, no re-encoding); Export mosaic for several cameras at the same time; Lock / unlock keeps clips from auto-deletion (since 0.8). Download clips from Hikvision / Dahua / Uniview NVRs to the PC (tLive › right-click a tile). Device health shows how far the NVR clock is off.',
      faq: [
        ['How long does an NVR keep footage?', 'It depends on drive size: typically 7–30 days, then it overwrites. Older incidents are gone – export right away.'],
        ['Can blurry video be sharpened?', 'Zooming / brightening can help viewing, but hand over the original. Detail that isn’t in the image can’t be “created” by any software.'],
      ],
    },
  },
  {
    id: 'ddns', topic: 'an-toan', icon: 'globe', date: '2026-12-25', tools: [], related: ['remote', 'tailscale', 'static-ip'],
    vi: {
      slug: 'ddns-la-gi-xem-camera-tu-xa', name: 'DDNS là gì? Có nên dùng để xem camera từ xa?',
      title: 'DDNS là gì, dùng DDNS + mở cổng để xem camera từ xa có an toàn không, nên thay bằng gì | tCamKit',
      desc: 'DDNS cho địa chỉ IP nhà mạng hay đổi một tên miền cố định để xem camera từ xa. Cách hoạt động, rủi ro khi mở cổng camera ra Internet, CGNAT, và vì sao VPN thường an toàn hơn.',
      h1: 'DDNS là gì? Có nên dùng để xem camera từ xa?',
      lead: 'Nhà mạng thường cấp IP công cộng thay đổi theo thời gian. DDNS (Dynamic DNS) gán cho địa chỉ đó một tên miền cố định như cuahang.ddns.net – kết hợp mở cổng trên router là xem được camera từ xa. Tiện, nhưng có cái giá.',
      secs: [
        { h: 'DDNS hoạt động thế nào?', ul: [
          'Router hoặc đầu ghi định kỳ báo IP công cộng hiện tại cho dịch vụ DDNS.',
          'Tên miền luôn trỏ về IP mới nhất của nhà bạn.',
          'Cần mở cổng (port forwarding) trên router để từ ngoài vào được camera / đầu ghi.'] },
        { h: 'Rủi ro', ul: [
          'Cổng camera mở ra Internet bị máy dò quét tự động tìm thấy trong vài giờ.',
          'Mật khẩu yếu, firmware cũ → bị dò mật khẩu hoặc khai thác lỗ hổng.',
          'Nhà mạng dùng CGNAT (nhiều khách chung một IP) thì mở cổng không có tác dụng.'] },
        { h: 'Nếu vẫn dùng DDNS', ul: [
          'Đổi cổng ngoài khác mặc định, chỉ mở đúng cổng cần (RTSP), không mở cổng quản trị web.',
          'Mật khẩu mạnh, tài khoản chỉ xem, cập nhật firmware.',
          'Tốt hơn: VPN (Tailscale, WireGuard) – không cần mở cổng camera.'] },
      ],
      app: 'tCamKit lưu nhiều địa chỉ cho một thiết bị: địa chỉ LAN chính và địa chỉ dự phòng (DDNS kèm cổng, VD cuahang.ddns.net:5541, hoặc IP VPN). Ở nhà dùng LAN, ra ngoài tự chuyển; mỗi ô ghi đường đang dùng (LAN / WAN / VPN).',
      faq: [
        ['DDNS có mất phí không?', 'Nhiều đầu ghi có DDNS miễn phí của hãng; dịch vụ ngoài có gói miễn phí cần gia hạn định kỳ hoặc gói trả phí.'],
        ['Làm sao biết nhà mạng dùng CGNAT?', 'So IP WAN trên router với IP khi tra "what is my IP". Khác nhau (WAN thường 100.64.x.x hoặc 10.x) là CGNAT – dùng VPN thay mở cổng.'],
      ],
    },
    en: {
      slug: 'what-is-ddns-remote-camera-viewing', name: 'What is DDNS? Should you use it for remote camera viewing?',
      title: 'What is DDNS, is DDNS + port forwarding safe for remote camera viewing, and what to use instead | tCamKit',
      desc: 'DDNS gives a changing ISP IP address a fixed hostname for remote camera viewing. How it works, the risks of exposing camera ports to the Internet, CGNAT, and why a VPN is usually safer.',
      h1: 'What is DDNS? Should you use it for remote camera viewing?',
      lead: 'ISPs often hand out a public IP that changes over time. DDNS (Dynamic DNS) maps it to a fixed hostname like myshop.ddns.net – with port forwarding on the router you can view cameras remotely. Convenient, but it has a cost.',
      secs: [
        { h: 'How DDNS works', ul: [
          'The router or NVR regularly reports the current public IP to the DDNS service.',
          'The hostname always points at your latest IP.',
          'You must forward ports on the router so the camera / NVR is reachable from outside.'] },
        { h: 'Risks', ul: [
          'Camera ports open to the Internet are found by automated scanners within hours.',
          'Weak passwords, old firmware → brute-forced or exploited.',
          'If the ISP uses CGNAT (many customers share one IP), port forwarding doesn’t work at all.'] },
        { h: 'If you still use DDNS', ul: [
          'Use a non-default external port, open only what’s needed (RTSP), never the web admin port.',
          'Strong passwords, a view-only account, updated firmware.',
          'Better: a VPN (Tailscale, WireGuard) – no camera ports opened.'] },
      ],
      app: 'tCamKit stores several addresses per device: the main LAN address and backups (DDNS with port, e.g. myshop.ddns.net:5541, or a VPN IP). It uses the LAN at home and switches automatically when away; each tile shows the path in use (LAN / WAN / VPN).',
      faq: [
        ['Is DDNS free?', 'Many NVRs include the vendor’s free DDNS; third-party services have free plans that need periodic renewal, or paid plans.'],
        ['How do I know if my ISP uses CGNAT?', 'Compare the router’s WAN IP with “what is my IP”. If they differ (WAN often 100.64.x.x or 10.x) it’s CGNAT – use a VPN instead of port forwarding.'],
      ],
    },
  },
  {
    id: 'vlan', topic: 'an-toan', icon: 'network', date: '2026-12-25', tools: [], related: ['security', 'hacked', 'static-ip'],
    vi: {
      slug: 'tach-mang-rieng-cho-camera-vlan', name: 'Tách mạng riêng cho camera (VLAN, router thứ hai)',
      title: 'Tách mạng riêng cho camera giám sát: VLAN, router thứ hai, chặn camera ra Internet – vì sao và cách làm | tCamKit',
      desc: 'Camera giá rẻ nằm chung mạng với máy tính, điện thoại là cửa ngõ cho kẻ xâm nhập. Cách tách camera sang mạng riêng bằng VLAN hoặc router thứ hai, chặn camera gọi ra Internet mà vẫn xem được.',
      h1: 'Tách mạng riêng cho camera',
      lead: 'Camera và đầu ghi chạy firmware hiếm khi được cập nhật. Đặt chúng chung mạng với máy tính kế toán, điện thoại gia đình thì một camera bị chiếm là cả mạng gặp nguy. Tách mạng là cách phòng thủ hiệu quả, không quá khó.',
      secs: [
        { h: 'Lợi ích', ul: [
          'Camera bị xâm nhập cũng không vào được máy tính, NAS.',
          'Chặn camera tự gọi ra máy chủ lạ ở nước ngoài (P2P, telemetry) nếu không dùng.',
          'Lưu lượng video nặng không làm chậm wifi của cả nhà.'] },
        { h: 'Các cách tách', ul: [
          'VLAN trên switch / router có hỗ trợ: camera một VLAN, máy tính một VLAN, chỉ cho máy xem / máy ghi vào VLAN camera.',
          'Đầu ghi PoE: camera nằm trong mạng riêng của đầu ghi, chỉ đầu ghi nối ra mạng nhà.',
          'Router thứ hai / mạng khách: đơn giản nhưng khó cho phép máy tính xem camera.'] },
        { h: 'Lưu ý', ul: [
          'Máy chạy phần mềm xem / ghi phải đi được tới mạng camera (định tuyến hoặc nằm trong VLAN đó).',
          'Dò camera bằng broadcast / multicast (ONVIF, SADP) thường không qua VLAN khác – dùng địa chỉ IP trực tiếp.',
          'Ghi sơ đồ mạng để người bảo trì sau hiểu.'] },
      ],
      app: 'tCamKit thêm camera bằng IP trực tiếp nên làm việc tốt qua VLAN / router; tScan dò được trên mọi card mạng của máy (máy có card nối thẳng vào mạng camera). tCam Gateway có thể đặt trong mạng camera và cho điện thoại xem qua VPN.',
      faq: [
        ['Mạng gia đình có cần VLAN không?', 'Không bắt buộc. Tối thiểu: mật khẩu mạnh, không mở cổng, tắt P2P không dùng. VLAN đáng làm khi có nhiều camera giá rẻ không rõ nguồn.'],
        ['Chặn camera ra Internet thì xem từ xa được không?', 'Được, nếu xem qua VPN vào mạng nhà rồi tới camera – camera không cần tự ra Internet.'],
      ],
    },
    en: {
      slug: 'separate-network-for-cameras-vlan', name: 'A separate network for cameras (VLAN, second router)',
      title: 'Put security cameras on their own network: VLAN, second router, blocking cameras from the Internet – why and how | tCamKit',
      desc: 'Cheap cameras on the same network as PCs and phones are a way in for attackers. How to separate cameras with a VLAN or a second router and block them from calling out, while still viewing them.',
      h1: 'A separate network for cameras',
      lead: 'Cameras and NVRs run firmware that rarely gets updated. Put them on the same network as the accounts PC and family phones and one compromised camera endangers everything. Separating them is an effective, not-too-hard defence.',
      secs: [
        { h: 'Benefits', ul: [
          'A compromised camera can’t reach PCs or the NAS.',
          'Stop cameras calling unknown servers abroad (P2P, telemetry) if you don’t use them.',
          'Heavy video traffic doesn’t slow down everyone’s Wi-Fi.'] },
        { h: 'Ways to separate', ul: [
          'VLANs on a capable switch / router: cameras on one VLAN, PCs on another, only the viewing / recording machine allowed into the camera VLAN.',
          'PoE NVR: cameras sit on the NVR’s own network, only the NVR connects to the home network.',
          'Second router / guest network: simple, but harder to let PCs view the cameras.'] },
        { h: 'Notes', ul: [
          'The machine running viewing / recording software must reach the camera network (routing or a port in that VLAN).',
          'Broadcast / multicast discovery (ONVIF, SADP) usually doesn’t cross VLANs – add cameras by IP.',
          'Keep a network diagram for whoever maintains it later.'] },
      ],
      app: 'tCamKit adds cameras by IP, so it works across VLANs / routers; tScan searches every network adapter of the PC (useful when one adapter sits on the camera network). tCam Gateway can live inside the camera network and serve phones over a VPN.',
      faq: [
        ['Does a home network need VLANs?', 'Not necessarily. At minimum: strong passwords, no port forwarding, P2P off if unused. VLANs are worth it with many cheap cameras of unknown origin.'],
        ['If cameras are blocked from the Internet, can I view remotely?', 'Yes, via a VPN into your home network and on to the cameras – the cameras themselves never need Internet access.'],
      ],
    },
  },
  {
    id: 'firmware', topic: 'an-toan', icon: 'refresh-cw', date: '2026-12-25', tools: [], related: ['hacked', 'nvr-health', 'security'],
    vi: {
      slug: 'cap-nhat-firmware-camera-dau-ghi', name: 'Cập nhật firmware camera, đầu ghi an toàn',
      title: 'Cập nhật firmware camera, đầu ghi: khi nào cần, tải ở đâu, các bước an toàn tránh hỏng thiết bị | tCamKit',
      desc: 'Firmware cũ là lý do phổ biến khiến camera bị xâm nhập. Khi nào nên cập nhật, chỉ tải từ trang chính thức đúng model, sao lưu cấu hình, không ngắt điện giữa chừng và kiểm tra lại sau khi cập nhật.',
      h1: 'Cập nhật firmware camera, đầu ghi',
      lead: 'Firmware là phần mềm chạy trong camera / đầu ghi. Hãng vá lỗ hổng bảo mật và lỗi qua các bản firmware mới – nhưng cập nhật sai model hoặc mất điện giữa chừng có thể làm thiết bị không khởi động được.',
      secs: [
        { h: 'Khi nào nên cập nhật?', ul: [
          'Hãng công bố lỗ hổng bảo mật cho model của bạn.',
          'Firmware đã quá 2–3 năm, thiết bị có mở ra Internet.',
          'Gặp lỗi cụ thể mà ghi chú phát hành nói đã sửa (mất kênh, ONVIF lỗi, ổ cứng không nhận…).'] },
        { h: 'Các bước an toàn', ol: [
          'Xem đúng model và phiên bản phần cứng trên nhãn / trang thông tin thiết bị.',
          'Chỉ tải firmware từ trang chính thức của hãng (hoặc đại lý chính hãng) cho đúng khu vực.',
          'Sao lưu cấu hình (Export configuration) trước khi cập nhật.',
          'Cắm dây mạng, dùng lưu điện; không tắt nguồn trong lúc cập nhật.',
          'Sau khi xong: kiểm tra giờ, lịch ghi, kênh, mật khẩu, RTSP / ONVIF còn bật.'] },
        { h: 'Không nên', ul: [
          'Dùng firmware "mod", firmware tiếng Việt / tiếng Anh không rõ nguồn.',
          'Cập nhật đầu ghi đang chạy tốt trong lúc cửa hàng đang hoạt động – chọn giờ vắng.'] },
      ],
      app: 'Sức khoẻ thiết bị trong tCamKit đọc phiên bản và ngày firmware của đầu ghi / camera (Hikvision, Dahua, ONVIF) và gợi ý khi firmware cũ hơn 3 năm. tCamKit chỉ đọc – không tự cập nhật firmware; bạn cập nhật qua trang quản trị của thiết bị.',
      faq: [
        ['Cập nhật firmware có mất bản ghi không?', 'Thường không, nhưng có thể mất cấu hình nếu nhảy nhiều phiên bản – vì vậy cần sao lưu cấu hình trước.'],
        ['Thiết bị không lên sau khi cập nhật?', 'Liên hệ bảo hành của hãng; nhiều model có chế độ khôi phục qua TFTP theo hướng dẫn chính thức.'],
      ],
    },
    en: {
      slug: 'update-camera-nvr-firmware-safely', name: 'Updating camera and NVR firmware safely',
      title: 'Update camera and NVR firmware: when it’s needed, where to download, safe steps to avoid bricking the device | tCamKit',
      desc: 'Old firmware is a common reason cameras get compromised. When to update, downloading only from the official site for your exact model, backing up the configuration, never cutting power mid-update and checking afterwards.',
      h1: 'Updating camera and NVR firmware',
      lead: 'Firmware is the software inside a camera / NVR. Vendors patch security holes and bugs in new firmware – but the wrong model file or a power cut mid-update can leave the device unable to boot.',
      secs: [
        { h: 'When to update', ul: [
          'The vendor announces a vulnerability for your model.',
          'The firmware is 2–3 years old and the device is reachable from the Internet.',
          'You hit a specific bug the release notes say is fixed (lost channels, ONVIF errors, drive not detected…).'] },
        { h: 'Safe steps', ol: [
          'Check the exact model and hardware version on the label / device info page.',
          'Download only from the vendor’s official site (or official distributor) for the right region.',
          'Back up the configuration (Export configuration) first.',
          'Use a wired connection and a UPS; never cut power during the update.',
          'Afterwards: check the clock, schedules, channels, passwords, and that RTSP / ONVIF are still enabled.'] },
        { h: 'Avoid', ul: [
          '“Modded” firmware or language packs of unknown origin.',
          'Updating a working NVR during business hours – pick a quiet time.'] },
      ],
      app: 'tCamKit’s Device health reads the firmware version and date of NVRs / cameras (Hikvision, Dahua, ONVIF) and suggests an update when it is older than 3 years. tCamKit is read-only – it never updates firmware itself; do that from the device’s web page.',
      faq: [
        ['Does a firmware update delete recordings?', 'Usually not, but jumping several versions can reset settings – hence the configuration backup.'],
        ['The device won’t start after updating?', 'Contact the vendor’s support; many models have a TFTP recovery mode described in official guides.'],
      ],
    },
  },
  {
    id: 'false-alarm', topic: 'ghi-hinh', icon: 'triangle-alert', date: '2026-12-25', tools: [], related: ['motion-alert', 'cam-alerts', 'night-vision'],
    vi: {
      slug: 'giam-bao-dong-gia-camera-chuyen-dong', name: 'Giảm báo động giả của camera: lá cây, côn trùng, đèn xe',
      title: 'Camera báo chuyển động liên tục, báo động giả: lá cây, côn trùng, mưa, đèn xe – cách giảm hiệu quả | tCamKit',
      desc: 'Điện thoại rung cả đêm vì lá cây, nhện, mưa, đèn xe? Nguyên nhân báo động giả, cách vẽ vùng phát hiện, chỉnh độ nhạy, dùng lọc người / xe, vượt hàng rào ảo và lịch cảnh báo để chỉ nhận cảnh báo có ích.',
      h1: 'Giảm báo động giả của camera',
      lead: 'Cảnh báo chuyển động vô dụng nếu một đêm có trăm lần báo nhầm – người dùng sẽ tắt luôn. Vài chỉnh sửa trên camera giảm báo giả rất nhiều mà không bỏ sót người thật.',
      secs: [
        { h: 'Nguyên nhân hay gặp', ul: [
          'Lá cây, cờ, rèm lay theo gió; bóng mây đổ.',
          'Côn trùng, mạng nhện trước ống kính (ban đêm hồng ngoại làm chúng sáng rõ).',
          'Đèn pha xe quét qua, đèn bật / tắt, mưa.',
          'Camera chuyển ngày / đêm làm cả khung hình đổi màu.'] },
        { h: 'Cách giảm', ol: [
          'Vẽ vùng phát hiện chỉ ở lối đi, cổng – bỏ cây, đường phố, bầu trời.',
          'Giảm độ nhạy từng bước, thử lại vào ban đêm.',
          'Dùng phát hiện người / xe (camera AI) thay chuyển động thường.',
          'Vượt hàng rào ảo / xâm nhập vùng: chỉ báo khi vật đi qua đường kẻ / vào vùng đủ lâu.',
          'Đặt lịch: chỉ báo ngoài giờ làm việc.'] },
        { h: 'Vệ sinh và vị trí', ul: [
          'Lau ống kính, dọn mạng nhện định kỳ.',
          'Tránh để camera nhìn thẳng ra đường có xe chạy nếu không cần.'] },
      ],
      app: 'tCamKit nhận cảnh báo do chính camera phát hiện (Hikvision, Dahua, ONVIF) – kể cả người / xe, vượt hàng rào, xâm nhập – và có thể chỉ tự ghi khi có người / xe (từ 0.8). Hộp thoại Sự kiện lọc theo loại, ngày, thiết bị để thấy camera nào báo nhầm nhiều. tCam Gateway có --source camera và chỉnh độ nhạy --sensitivity khi tự phân tích hình.',
      faq: [
        ['Camera không có AI thì sao?', 'Vẽ vùng hẹp, giảm độ nhạy, và dùng camera có đèn trắng / hồng ngoại không chiếu vào vật gần. Hoặc nâng cấp camera có lọc người / xe.'],
        ['Báo nhầm vì đèn xe ban đêm?', 'Loại phần đường xe chạy khỏi vùng phát hiện; dùng vượt hàng rào ảo theo hướng (chỉ báo khi đi vào).'],
      ],
    },
    en: {
      slug: 'reduce-camera-false-alarms', name: 'Reducing camera false alarms: leaves, insects, headlights',
      title: 'Camera motion alerts all the time, false alarms: leaves, insects, rain, headlights – how to cut them down | tCamKit',
      desc: 'Phone buzzing all night because of leaves, spiders, rain or headlights? Causes of false alarms, drawing detection zones, tuning sensitivity, using person / vehicle filters, line crossing and alert schedules.',
      h1: 'Reducing camera false alarms',
      lead: 'Motion alerts are useless with a hundred false ones a night – people simply turn them off. A few camera adjustments cut false alarms dramatically without missing real people.',
      secs: [
        { h: 'Common causes', ul: [
          'Leaves, flags, curtains moving in the wind; cloud shadows.',
          'Insects and cobwebs in front of the lens (infrared makes them glow at night).',
          'Headlights sweeping past, lights switching, rain.',
          'Day / night switching changes the whole image.'] },
        { h: 'How to reduce them', ol: [
          'Draw detection zones only over paths and gates – exclude trees, the street, the sky.',
          'Lower sensitivity step by step and retest at night.',
          'Use person / vehicle detection (AI cameras) instead of plain motion.',
          'Line crossing / intrusion: alert only when something crosses the line / stays in the zone long enough.',
          'Schedule alerts: only outside business hours.'] },
        { h: 'Cleaning and placement', ul: [
          'Clean the lens and clear cobwebs regularly.',
          'Avoid pointing cameras at busy roads unless needed.'] },
      ],
      app: 'tCamKit receives alerts detected by the cameras themselves (Hikvision, Dahua, ONVIF) – including person / vehicle, line crossing, intrusion – and can auto-record only on people / vehicles (since 0.8). The Events dialog filters by type, date and device to show which camera false-alarms most. tCam Gateway offers --source camera, and --sensitivity when it analyses the image itself.',
      faq: [
        ['My camera has no AI?', 'Draw narrow zones, lower sensitivity, keep nearby objects out of the infrared beam – or upgrade to a camera with person / vehicle filtering.'],
        ['False alarms from headlights at night?', 'Exclude the roadway from the zone; use directional line crossing (alert only when entering).'],
      ],
    },
  },
  {
    id: 'home-setup', topic: 'xem-camera', icon: 'cctv', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['placement', 'shop-setup', 'privacy-law'],
    vi: {
      slug: 'lap-camera-cho-gia-dinh', name: 'Lắp camera cho gia đình: cần mấy camera, đặt ở đâu?',
      title: 'Lắp camera cho gia đình, nhà phố: cần mấy camera, đặt ở đâu, wifi hay có dây, xem trên điện thoại | tCamKit',
      desc: 'Gợi ý hệ thống camera cho nhà ở: cổng, cửa chính, sân, cầu thang, xe; chọn camera wifi hay PoE, ghi thẻ nhớ hay đầu ghi, xem trên điện thoại an toàn và tôn trọng quyền riêng tư của người nhà.',
      h1: 'Lắp camera cho gia đình',
      lead: 'Nhà phố thường cần 3–6 camera: đủ để biết ai đến cửa, ai vào sân, xe có an toàn – mà không biến nhà thành nơi bị theo dõi.',
      secs: [
        { h: 'Vị trí nên có', ul: [
          'Cổng / cửa chính: nhìn rõ mặt người bấm chuông, giao hàng.',
          'Sân, chỗ để xe máy / ô tô.',
          'Cửa sau, ban công tầng thấp, cầu thang lên sân thượng.',
          'Trong nhà (phòng khách) chỉ khi cần trông trẻ / người già – tránh phòng ngủ, nhà tắm.'] },
        { h: 'Wifi hay có dây?', ul: [
          '1–3 camera gần router: camera wifi lắp nhanh, ghi thẻ nhớ.',
          'Từ 4 camera hoặc ngoài trời xa: camera PoE + đầu ghi – ổn định, không lo thẻ nhớ hỏng.',
          'Chọn camera có RTSP / ONVIF để xem được bằng phần mềm chung, không phụ thuộc một app.'] },
        { h: 'Xem và an toàn', ul: [
          'Đổi mật khẩu mặc định, mỗi người một tài khoản chỉ xem.',
          'Xem từ xa qua app chính hãng hoặc VPN, không mở cổng.',
          'Thoả thuận với người nhà về camera trong nhà.'] },
      ],
      app: 'tCamKit xem mọi camera gia đình (wifi có RTSP, PoE, đầu ghi) trên một màn hình máy tính; tự ghi khi camera báo người / xe và tự xoá bản ghi cũ (từ 0.8). Công cụ Tính ổ cứng camera giúp chọn dung lượng; tCam Gateway trên Raspberry Pi ghi 24/7 tốn rất ít điện.',
      faq: [
        ['Camera chuông cửa có xem được trên máy tính không?', 'Nếu có RTSP / ONVIF thì được. Nhiều chuông cửa chỉ chạy qua cloud của hãng – xem thông số trước khi mua.'],
        ['Có cần ghi 24/7 không?', 'Gia đình thường chỉ cần ghi khi có chuyển động / người, giữ 7–15 ngày.'],
      ],
    },
    en: {
      slug: 'home-security-camera-setup', name: 'Home cameras: how many and where?',
      title: 'Home security camera setup: how many cameras, where to put them, Wi-Fi or wired, phone viewing | tCamKit',
      desc: 'Camera system suggestions for homes: gate, front door, yard, stairs, vehicles; Wi-Fi vs PoE, SD card vs NVR, safe phone viewing and respecting your family’s privacy.',
      h1: 'Home cameras: how many and where?',
      lead: 'A typical house needs 3–6 cameras: enough to know who is at the door, who enters the yard and whether the car is safe – without turning home into a place of surveillance.',
      secs: [
        { h: 'Positions to cover', ul: [
          'Gate / front door: clear faces of visitors and couriers.',
          'Yard and where scooters / cars are parked.',
          'Back door, low balconies, stairs to the roof.',
          'Indoors (living room) only to watch children / elderly – never bedrooms or bathrooms.'] },
        { h: 'Wi-Fi or wired?', ul: [
          '1–3 cameras near the router: Wi-Fi cameras install fast and record to SD cards.',
          '4+ cameras or distant outdoor spots: PoE cameras + NVR – stable, no SD card failures.',
          'Pick cameras with RTSP / ONVIF so any software can show them, not just one app.'] },
        { h: 'Viewing and safety', ul: [
          'Change default passwords; one view-only account per person.',
          'View remotely via the official app or a VPN, not port forwarding.',
          'Agree with your family about indoor cameras.'] },
      ],
      app: 'tCamKit shows every home camera (Wi-Fi with RTSP, PoE, NVR) on one PC screen; it auto-records on person / vehicle alerts and deletes old footage automatically (since 0.8). The CCTV storage calculator helps size the drive; tCam Gateway on a Raspberry Pi records 24/7 on very little power.',
      faq: [
        ['Can video doorbells be viewed on a PC?', 'If they offer RTSP / ONVIF, yes. Many doorbells only work through the vendor cloud – check the specs before buying.'],
        ['Do I need 24/7 recording?', 'Homes usually only need motion / person recording, kept 7–15 days.'],
      ],
    },
  },
  {
    id: 'cable', topic: 'ket-noi', icon: 'link', date: '2026-12-25', tools: ['tinh-nguon-poe'], related: ['poe', 'offline', 'wifi-weak'],
    vi: {
      slug: 'day-mang-cho-camera-cat5e-cat6', name: 'Dây mạng cho camera IP: Cat5e hay Cat6, bấm đầu, khoảng cách',
      title: 'Dây mạng cho camera IP: Cat5e hay Cat6, lõi đồng hay nhôm, ngoài trời, bấm đầu RJ45, tối đa 100 m | tCamKit',
      desc: 'Dây mạng kém là nguyên nhân thầm lặng của camera chập chờn, mất hình ban đêm. Chọn Cat5e / Cat6 lõi đồng, dây ngoài trời, bấm đầu đúng chuẩn, khoảng cách 100 m và cách kiểm tra dây.',
      h1: 'Dây mạng cho camera IP',
      lead: 'Camera PoE nhận cả hình lẫn điện qua một sợi dây mạng. Dây rẻ tiền hay bấm sai đầu là nguồn gốc của rất nhiều lỗi "camera hay mất kết nối" mà ai cũng đổ cho camera.',
      secs: [
        { h: 'Chọn dây', ul: [
          'Cat5e lõi đồng nguyên chất là đủ cho camera (100 Mbps); Cat6 tốt hơn khi kéo xa hoặc cho đường trục.',
          'Tránh dây CCA (nhôm mạ đồng): điện trở cao, sụt áp PoE, dễ gãy.',
          'Ngoài trời: dây có vỏ chống tia UV / chống nước, hoặc luồn ống.'] },
        { h: 'Thi công', ul: [
          'Tối đa 100 m mỗi đoạn từ switch / đầu ghi tới camera.',
          'Bấm đầu theo cùng một chuẩn hai đầu (T568B phổ biến), không tháo xoắn quá dài.',
          'Tránh chạy song song sát dây điện lực dài; đi riêng ống.',
          'Đầu nối ngoài trời bọc chống nước, chừa vòng dây dư để bảo trì.'] },
        { h: 'Kiểm tra', ul: [
          'Dùng máy test dây đơn giản kiểm tra đủ 8 sợi đúng thứ tự.',
          'Camera nhận 10 Mbps thay vì 100 Mbps, hay khởi động lại khi bật hồng ngoại → nghi dây / đầu bấm.'] },
      ],
      app: 'tCamKit cho biết camera nào hay mất kết nối: ô báo lý do và tự nối lại, Tổng quan liệt kê thiết bị không kết nối được, Sức khoẻ đầu ghi liệt kê kênh mất kết nối, cảnh báo "mất tín hiệu" được ghi nhật ký – giúp khoanh vùng dây / nguồn có vấn đề.',
      faq: [
        ['Có cần dây Cat6 cho camera 4K?', 'Không bắt buộc – camera 4K chỉ dùng 8–16 Mbps. Cat6 có ích khi kéo gần 100 m hoặc làm đường trục nhiều camera.'],
        ['Nối dài dây mạng bằng đầu nối giữa có được không?', 'Được nhưng mỗi mối nối là điểm yếu, nhất là ngoài trời. Ưu tiên một sợi liền hoặc dùng switch trung gian.'],
      ],
    },
    en: {
      slug: 'network-cable-for-ip-cameras-cat5e-cat6', name: 'Network cable for IP cameras: Cat5e or Cat6, crimping, distance',
      title: 'Network cable for IP cameras: Cat5e or Cat6, copper or CCA, outdoor cable, RJ45 crimping, the 100 m limit | tCamKit',
      desc: 'Poor cabling is a silent cause of flaky cameras and night-time dropouts. Choose solid-copper Cat5e / Cat6, outdoor-rated cable, crimp to standard, respect 100 m, and test the cable.',
      h1: 'Network cable for IP cameras',
      lead: 'PoE cameras get both video and power over one network cable. Cheap cable or bad crimping is behind many “camera keeps disconnecting” problems that get blamed on the camera.',
      secs: [
        { h: 'Choosing cable', ul: [
          'Solid-copper Cat5e is enough for cameras (100 Mbps); Cat6 helps on long runs or backbones.',
          'Avoid CCA (copper-clad aluminium): higher resistance, PoE voltage drop, brittle.',
          'Outdoors: UV / water-resistant jacket, or run it in conduit.'] },
        { h: 'Installation', ul: [
          'Maximum 100 m per run from switch / NVR to camera.',
          'Crimp both ends to the same standard (T568B is common), keep untwisting short.',
          'Don’t run long distances right next to mains cables; use separate conduit.',
          'Seal outdoor connectors and leave a service loop.'] },
        { h: 'Testing', ul: [
          'Use a basic cable tester to check all 8 wires in order.',
          'A camera linking at 10 instead of 100 Mbps, or rebooting when infrared switches on → suspect the cable / crimp.'] },
      ],
      app: 'tCamKit shows which cameras drop out: tiles state the reason and reconnect automatically, Overview lists unreachable devices, NVR health lists offline channels, and “video loss” alerts are logged – narrowing down bad cable or power.',
      faq: [
        ['Do 4K cameras need Cat6?', 'Not necessarily – a 4K camera uses only 8–16 Mbps. Cat6 helps near 100 m or for backbones carrying many cameras.'],
        ['Can I extend cable with inline couplers?', 'Yes, but each joint is a weak point, especially outdoors. Prefer one continuous run or an intermediate switch.'],
      ],
    },
  },
  {
    id: 'bandwidth', topic: 'ket-noi', icon: 'audio-waveform', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['stream-settings', 'remote', 'many-cams'],
    vi: {
      slug: 'bang-thong-mang-cho-camera', name: 'Camera cần bao nhiêu băng thông? Xem từ xa cần mạng bao nhiêu Mbps',
      title: 'Camera cần bao nhiêu băng thông mạng: tính Mbps cho ghi hình, xem trong nhà, xem từ xa qua 4G / Internet | tCamKit',
      desc: 'Mỗi camera tốn bao nhiêu Mbps, 16 camera có làm nghẽn mạng không, xem từ xa cần tốc độ upload bao nhiêu. Cách tính theo độ phân giải, chuẩn nén, luồng chính / phụ và mẹo để xem mượt trên 4G.',
      h1: 'Camera cần bao nhiêu băng thông?',
      lead: 'Xem camera giật thường không phải do camera mà do mạng. Biết mỗi luồng tốn bao nhiêu giúp chọn đúng gói Internet, switch và cấu hình luồng.',
      secs: [
        { h: 'Mỗi camera tốn bao nhiêu?', ul: [
          'Luồng chính 2MP H.265: khoảng 1–2 Mbps; 4MP: 2–4 Mbps; 8MP: 4–8 Mbps (H.264 gấp đôi).',
          'Luồng phụ: 0,25–1 Mbps.',
          'Ghi hình trong mạng nội bộ: cộng luồng chính mọi camera – 16 camera 4MP ≈ 50 Mbps, switch 100 Mbps vẫn ổn, đường trục nên 1 Gbps.'] },
        { h: 'Xem từ xa', ul: [
          'Phụ thuộc tốc độ UPLOAD của mạng nhà (thường thấp hơn download nhiều).',
          'Xem 4 camera luồng phụ ≈ 2–4 Mbps upload; 1 camera luồng chính 4MP ≈ 3 Mbps.',
          '4G điện thoại thường đủ cho luồng phụ; xem luồng chính nhiều camera sẽ giật.'] },
        { h: 'Mẹo xem mượt', ul: [
          'Xem từ xa bằng luồng phụ, chỉ phóng to camera cần xem chi tiết.',
          'Dùng H.265, giảm FPS luồng phụ xuống 10–15.',
          'Ghi tại chỗ (đầu ghi, máy ghi), chỉ xem từ xa khi cần – không kéo luồng chính về liên tục.'] },
      ],
      app: 'tCamKit tự dùng luồng phụ cho lưới nhiều ô và giảm số hình / giây theo số ô; phóng to một ô mới dùng luồng chính; tạm dừng xem khi cửa sổ thu nhỏ để tiết kiệm mạng. Công cụ Tính ổ cứng camera ước tính bitrate (kbps) theo độ phân giải, chuẩn nén, FPS.',
      faq: [
        ['Gói Internet 100 Mbps có đủ không?', 'Đủ cho xem từ xa vài camera luồng phụ. Quan trọng là upload – kiểm tra tốc độ upload thực tế.'],
        ['Camera wifi có tốn băng thông wifi không?', 'Có – nhiều camera luồng chính qua wifi làm chậm cả mạng nhà; nên dùng dây cho camera cố định.'],
      ],
    },
    en: {
      slug: 'camera-network-bandwidth', name: 'How much bandwidth do cameras need? Mbps for remote viewing',
      title: 'How much network bandwidth do cameras need: Mbps for recording, local viewing and remote viewing over 4G / Internet | tCamKit',
      desc: 'How many Mbps each camera uses, whether 16 cameras will choke the network, and what upload speed remote viewing needs. Calculate by resolution, codec, main / sub stream, plus tips for smooth 4G viewing.',
      h1: 'How much bandwidth do cameras need?',
      lead: 'Choppy camera viewing is usually the network, not the camera. Knowing what each stream costs helps you choose the right Internet plan, switch and stream settings.',
      secs: [
        { h: 'Per camera', ul: [
          'Main stream 2MP H.265: about 1–2 Mbps; 4MP: 2–4 Mbps; 8MP: 4–8 Mbps (H.264 about double).',
          'Sub stream: 0.25–1 Mbps.',
          'Local recording: add up all main streams – 16 × 4MP ≈ 50 Mbps; a 100 Mbps switch copes, the backbone should be 1 Gbps.'] },
        { h: 'Remote viewing', ul: [
          'Depends on your home connection’s UPLOAD speed (usually much lower than download).',
          '4 cameras on sub streams ≈ 2–4 Mbps upload; one 4MP main stream ≈ 3 Mbps.',
          'Mobile 4G usually handles sub streams; many main streams will stutter.'] },
        { h: 'Tips for smooth viewing', ul: [
          'View remotely on sub streams; enlarge only the camera you need in detail.',
          'Use H.265 and lower sub-stream FPS to 10–15.',
          'Record on site (NVR, recorder) and view remotely only when needed – don’t pull main streams continuously.'] },
      ],
      app: 'tCamKit automatically uses sub streams in multi-tile grids and lowers frames per second by tile count; only an enlarged tile uses the main stream; viewing pauses when the window is minimised to save bandwidth. The CCTV storage calculator estimates bitrate (kbps) from resolution, codec and FPS.',
      faq: [
        ['Is a 100 Mbps plan enough?', 'Enough to view a few cameras remotely on sub streams. Upload is what matters – check your real upload speed.'],
        ['Do Wi-Fi cameras eat Wi-Fi bandwidth?', 'Yes – several main streams over Wi-Fi slow the whole home network; wire fixed cameras where possible.'],
      ],
    },
  },
  {
    id: 'tv-monitor', topic: 'xem-camera', icon: 'monitor-play', date: '2026-12-25', tools: [], related: ['many-cams', 'view-pc', 'multi-site'],
    vi: {
      slug: 'xem-camera-tren-tv-man-hinh-lon', name: 'Xem camera trên TV, màn hình lớn ở quầy / phòng bảo vệ',
      title: 'Xem camera trên TV, màn hình lớn ở quầy thu ngân, phòng bảo vệ: nối đầu ghi HDMI hay dùng máy tính mini | tCamKit',
      desc: 'Hai cách đưa hình camera lên TV / màn hình lớn: nối HDMI trực tiếp từ đầu ghi, hoặc máy tính mini chạy phần mềm xem nhiều hãng – toàn màn hình, tự xoay trang, nhớ bố cục, tự chạy khi bật máy.',
      h1: 'Xem camera trên TV, màn hình lớn',
      lead: 'Màn hình lớn ở quầy hay phòng bảo vệ giúp nhân viên thấy ngay chuyện gì đang xảy ra – và cũng nhắc khách rằng khu vực có camera. Có hai cách phổ biến.',
      secs: [
        { h: 'Cách 1: HDMI từ đầu ghi', ul: [
          'Đơn giản nhất: cắm HDMI / VGA từ đầu ghi vào TV, chọn lưới trên menu đầu ghi.',
          'Chỉ xem được camera của đầu ghi đó; nhiều địa điểm / nhiều hãng thì không gom được.',
          'Đầu ghi phải đặt gần TV hoặc kéo dây HDMI dài (dùng bộ kéo dài qua dây mạng).'] },
        { h: 'Cách 2: máy tính mini', ul: [
          'Mini PC / máy cũ nối TV, chạy phần mềm xem mọi hãng, mọi đầu ghi, nhiều chi nhánh.',
          'Toàn màn hình, tự xoay trang giữa các nhóm camera, nhớ bố cục sau khi khởi động lại.',
          'Bật tự chạy cùng máy để mất điện có điện lại là tự lên hình.'] },
        { h: 'Mẹo', ul: [
          'TV 4K vẫn nên xem lưới bằng luồng phụ – đủ nét, nhẹ mạng.',
          'Màn hình hướng về khách chỉ nên hiện camera khu vực công cộng.'] },
      ],
      app: 'tCamKit trên mini PC: bố cục đã lưu (thiết bị / địa điểm + số ô + tự xoay trang) và nhớ bố cục lần trước (từ 0.8), tự xoay trang 10–60 giây, Toàn màn hình, khởi động cùng máy tính; lưới 4–36 ô dùng luồng phụ nên mini PC giá rẻ vẫn chạy được.',
      faq: [
        ['TV thông minh có app xem camera không?', 'Một số hãng có app cho Android TV; nhưng không gom được nhiều hãng. Mini PC linh hoạt hơn.'],
        ['Mini PC cấu hình bao nhiêu là đủ?', 'CPU đời mới có giải mã phần cứng (Intel N100 trở lên) xem tốt 16 camera luồng phụ.'],
      ],
    },
    en: {
      slug: 'view-cameras-on-tv-big-screen', name: 'View cameras on a TV or big screen at the counter / guard room',
      title: 'View cameras on a TV or big screen at the till or guard room: NVR HDMI output or a mini PC | tCamKit',
      desc: 'Two ways to get camera video onto a TV / big screen: HDMI straight from the NVR, or a mini PC running multi-brand software – full screen, auto-tour, remembered layout, auto-start with the PC.',
      h1: 'View cameras on a TV or big screen',
      lead: 'A big screen at the counter or guard room lets staff see what’s happening at a glance – and reminds customers the area is monitored. There are two common ways.',
      secs: [
        { h: 'Option 1: HDMI from the NVR', ul: [
          'Simplest: connect HDMI / VGA from the NVR to the TV and pick a grid in the NVR menu.',
          'Shows only that NVR’s cameras; multiple sites / brands can’t be combined.',
          'The NVR must sit near the TV, or use an HDMI-over-network extender.'] },
        { h: 'Option 2: a mini PC', ul: [
          'A mini PC / old PC on the TV runs software that shows every brand, every NVR, several branches.',
          'Full screen, auto-tour between camera groups, layout remembered after restart.',
          'Enable start with the computer so the screen comes back by itself after a power cut.'] },
        { h: 'Tips', ul: [
          'Even on a 4K TV, use sub streams for grids – sharp enough and light on the network.',
          'Screens facing customers should only show public areas.'] },
      ],
      app: 'tCamKit on a mini PC: saved layouts (device / site + tile count + auto-tour) and the last layout remembered (since 0.8), auto-tour every 10–60 seconds, Full screen, start with the computer; 4–36 tile grids use sub streams so a cheap mini PC copes.',
      faq: [
        ['Do smart TVs have camera apps?', 'Some vendors offer Android TV apps, but they can’t combine brands. A mini PC is more flexible.'],
        ['What mini PC is enough?', 'A recent CPU with hardware decoding (Intel N100 or better) handles 16 sub streams well.'],
      ],
    },
  },
  {
    id: 'warehouse', topic: 'xem-camera', icon: 'layout-grid', date: '2026-12-25', tools: ['tinh-o-cung-camera'], related: ['shop-setup', 'resolution', 'multi-site'],
    vi: {
      slug: 'camera-cho-nha-xuong-kho-bai', name: 'Camera cho nhà xưởng, kho bãi: chọn và bố trí thế nào?',
      title: 'Camera cho nhà xưởng, kho bãi, bãi xe: số lượng, độ phân giải, ống kính, ghi bao lâu, quản lý nhiều khu | tCamKit',
      desc: 'Nhà xưởng, kho bãi rộng cần camera khác cửa hàng: độ phân giải cao, ống kính xa, hồng ngoại mạnh, cảnh báo vượt hàng rào ban đêm, lưu 30–90 ngày và quản lý nhiều khu trên một màn hình.',
      h1: 'Camera cho nhà xưởng, kho bãi',
      lead: 'Không gian rộng, ánh sáng kém ban đêm và hàng hoá giá trị khiến nhà xưởng, kho bãi cần thiết kế camera kỹ hơn cửa hàng: nhìn xa, ghi lâu, cảnh báo đúng lúc.',
      secs: [
        { h: 'Khu vực cần giám sát', ul: [
          'Cổng ra vào xe tải: đọc biển số, ghi giờ ra vào.',
          'Hàng rào, góc khuất: cảnh báo vượt hàng rào ban đêm.',
          'Khu bốc xếp, kệ hàng giá trị, kho vật tư.',
          'Văn phòng kho, khu thu tiền / cân hàng.'] },
        { h: 'Chọn thiết bị', ul: [
          'Camera 4–8MP, ống kính 4–12 mm hoặc varifocal cho khoảng cách xa; PTZ cho bãi rộng.',
          'Hồng ngoại 50 m trở lên hoặc đèn chiếu sáng có cảm biến.',
          'Đầu ghi nhiều ổ, ổ chuyên camera; lưu 30–90 ngày tuỳ quy định nội bộ.',
          'Chống nước IP67, chống sét cho dây ngoài trời.'] },
        { h: 'Vận hành', ul: [
          'Cảnh báo người / xe vượt hàng rào ngoài giờ gửi cho bảo vệ.',
          'Kiểm tra sức khoẻ ổ cứng, kênh định kỳ – phát hiện camera mất hình trước khi cần.',
          'Nhiều khu / nhiều kho: gom về một phần mềm, chia theo địa điểm, sơ đồ mặt bằng.'] },
      ],
      app: 'tCamKit: chia camera theo địa điểm (Kho A, Kho B…), sơ đồ mặt bằng với điểm nháy khi có cảnh báo, nhận cảnh báo vượt hàng rào / người / xe từ camera và tự ghi (từ 0.8), Sức khoẻ thiết bị kiểm tra ổ cứng và kênh của mọi đầu ghi, báo cáo bàn giao cho chủ đầu tư; tCam Gateway gửi cảnh báo Telegram.',
      faq: [
        ['Có nên dùng camera nhiệt?', 'Với hàng rào dài, nơi tối hoàn toàn, camera nhiệt phát hiện người rất tốt nhưng đắt – thường kết hợp với camera thường để nhận dạng.'],
        ['Ghi bao lâu là đủ?', 'Phổ biến 30 ngày; kho hàng giá trị, theo yêu cầu bảo hiểm có thể 60–90 ngày. Dùng công cụ tính ổ cứng để chọn dung lượng.'],
      ],
    },
    en: {
      slug: 'cameras-for-factory-warehouse', name: 'Cameras for factories and warehouses: choosing and placing them',
      title: 'Cameras for factories, warehouses and yards: how many, resolution, lenses, retention, managing many zones | tCamKit',
      desc: 'Factories and warehouses need different cameras than shops: higher resolution, longer lenses, strong infrared, night-time line-crossing alerts, 30–90 days of retention and many zones on one screen.',
      h1: 'Cameras for factories and warehouses',
      lead: 'Large spaces, poor night lighting and valuable stock mean factories and warehouses need more careful camera design than shops: see far, record long, alert at the right time.',
      secs: [
        { h: 'Areas to cover', ul: [
          'Truck gates: read plates and log entry / exit times.',
          'Fences and blind corners: line-crossing alerts at night.',
          'Loading bays, high-value racks, supply stores.',
          'Warehouse office, cash / weighbridge areas.'] },
        { h: 'Choosing equipment', ul: [
          '4–8MP cameras with 4–12 mm or varifocal lenses for distance; PTZ for large yards.',
          'Infrared of 50 m or more, or sensor-triggered floodlights.',
          'Multi-bay NVRs with surveillance drives; 30–90 days of retention depending on policy.',
          'IP67 weatherproofing, surge protection for outdoor cables.'] },
        { h: 'Operations', ul: [
          'Out-of-hours person / vehicle line-crossing alerts sent to security.',
          'Check drive and channel health regularly – find dead cameras before you need them.',
          'Several zones / warehouses: one software, grouped by site, with a floor plan.'] },
      ],
      app: 'tCamKit: group cameras by site (Warehouse A, B…), a floor plan with points that flash on alerts, line-crossing / person / vehicle alerts from the cameras with auto-recording (since 0.8), Device health checking drives and channels on every NVR, and a handover report for the owner; tCam Gateway sends Telegram alerts.',
      faq: [
        ['Are thermal cameras worth it?', 'For long fences in total darkness, thermal cameras detect people very well but cost more – usually paired with regular cameras for identification.'],
        ['How long should I keep footage?', '30 days is common; valuable stock or insurer requirements may mean 60–90 days. Use the storage calculator to size drives.'],
      ],
    },
  },
  {
    id: 'app-lock', topic: 'an-toan', icon: 'lock-keyhole', date: '2026-12-26', tools: [], related: ['viewer-account', 'privacy-law', 'tv-monitor'],
    vi: {
      slug: 'khoa-phan-mem-xem-camera-mat-khau', name: 'Khoá phần mềm xem camera bằng mật khẩu trên máy dùng chung',
      title: 'Khoá phần mềm xem camera bằng mật khẩu trên máy dùng chung: nhân viên chỉ xem trực tiếp, không xem lại, không xoá | tCamKit',
      desc: 'Máy tính ở quầy, lễ tân nhiều người dùng: khoá phần mềm camera để nhân viên chỉ xem trực tiếp, còn xem lại, xoá bản ghi, sửa camera, thoát app cần mật khẩu; ẩn camera riêng tư.',
      h1: 'Khoá phần mềm xem camera bằng mật khẩu',
      lead: 'Máy tính ở quầy thu ngân hay lễ tân thường để mở cả ngày, ai cũng ngồi được. Không khoá thì bất kỳ ai cũng xem lại, xoá đoạn ghi, tắt ghi hình hay xem camera phòng riêng của chủ.',
      secs: [
        { h: 'Nên khoá những gì?', ul: [
          'Xem lại và tải đoạn ghi – tránh xem trộm hoặc xoá dấu vết.',
          'Thêm / sửa / xoá camera, đổi cài đặt.',
          'Dừng ghi hình, thoát phần mềm – nhân viên không tắt được camera.',
          'Camera riêng tư (văn phòng chủ, kho tiền): chỉ hiện khi mở khoá.'] },
        { h: 'Hai mức khoá thường dùng', ul: [
          'Khoá cả phần mềm khi mở: hợp máy cá nhân, laptop mang đi.',
          'Vẫn xem trực tiếp, việc khác cần mật khẩu: hợp máy ở quầy – nhân viên theo dõi lưới camera nhưng không làm gì khác được.',
          'Tự khoá sau vài phút không thao tác, khoá khi mở lại từ khay hệ thống.'] },
        { h: 'Lưu ý khi đặt mật khẩu', ul: [
          'Mật khẩu khoá phần mềm khác mật khẩu camera / đầu ghi.',
          'Phần mềm tốt không có "cửa sau" – quên mật khẩu thì phải đặt lại danh sách camera; ghi nhớ mật khẩu ở nơi an toàn.',
          'Bật nhật ký thao tác để biết ai mở khoá, xoá đoạn ghi lúc nào.'] },
      ],
      app: 'tCamKit (từ 0.9): Cài đặt › Bảo mật › Đặt mật khẩu. Bản miễn phí khoá cả app khi mở; Pro: vẫn xem trực tiếp – việc khác cần mật khẩu, tự khoá sau 5–60 phút, khoá khi mở lại từ khay, thoát chế độ trưng bày cần mật khẩu, kênh riêng tư (chỉ hiện khi mở khoá, trợ lý AI không bao giờ thấy). Ghi hình vẫn chạy khi khoá; nhật ký thao tác không ghi mật khẩu.',
      faq: [
        ['Khoá phần mềm có làm dừng ghi hình không?', 'Không – ghi hình, tự ghi theo cảnh báo vẫn chạy; chỉ giao diện bị khoá.'],
        ['Có thể tắt khoá bằng cách xoá tệp cài đặt?', 'Trong tCamKit cấu hình khoá nằm trong danh sách camera đã mã hóa – xoá đi thì mất luôn danh sách camera, không mở khoá được bằng cách đó.'],
      ],
    },
    en: {
      slug: 'lock-camera-software-with-password', name: 'Lock your camera software with a password on shared PCs',
      title: 'Lock camera viewing software with a password on shared PCs: staff see live view only, no playback, no deleting | tCamKit',
      desc: 'Counter and reception PCs are shared: lock the camera software so staff only see live view, while playback, deleting recordings, editing cameras and quitting need a password; hide private cameras.',
      h1: 'Lock your camera software with a password',
      lead: 'Counter and reception PCs often stay on all day and anyone can sit down. Without a lock, anyone can play back footage, delete clips, stop recording or watch the owner’s private cameras.',
      secs: [
        { h: 'What should be locked?', ul: [
          'Playback and clip downloads – no snooping or covering tracks.',
          'Adding / editing / deleting cameras, changing settings.',
          'Stopping recording and quitting – staff can’t switch cameras off.',
          'Private cameras (owner’s office, cash room): shown only when unlocked.'] },
        { h: 'Two common lock levels', ul: [
          'Lock the whole app at start: suits personal PCs and laptops.',
          'Keep live view, everything else needs the password: suits counter PCs – staff watch the grid but can’t do anything else.',
          'Auto-lock after a few idle minutes, lock when restored from the system tray.'] },
        { h: 'Password tips', ul: [
          'The software lock password is different from camera / NVR passwords.',
          'Good software has no back door – if you forget it you reset the camera list; store the password safely.',
          'Turn on an activity log to see who unlocked or deleted clips and when.'] },
      ],
      app: 'tCamKit (since 0.9): Settings › Security › Set password. The free edition locks the whole app at start; Pro adds keep-live-view locking, auto-lock after 5–60 minutes, lock on tray restore, password to leave kiosk mode, and private channels (shown only when unlocked, never visible to AI assistants). Recording keeps running while locked; the activity log never records passwords.',
      faq: [
        ['Does locking stop recording?', 'No – recording and alert-triggered recording keep running; only the interface is locked.'],
        ['Can the lock be removed by deleting a settings file?', 'In tCamKit the lock lives inside the encrypted camera list – deleting it deletes the camera list too, so that doesn’t unlock anything.'],
      ],
    },
  },
  {
    id: 'region-search', topic: 'ghi-hinh', icon: 'radar', date: '2026-12-27', tools: [], related: ['playback', 'evidence', 'sync-playback'],
    vi: {
      slug: 'tim-nhanh-trong-ban-ghi-camera-theo-vung', name: 'Tìm nhanh trong bản ghi camera theo vùng: ai mở két, ai lấy xe',
      title: 'Tìm nhanh trong bản ghi camera theo vùng: khoanh cửa kho, két tiền – phần mềm tìm mọi lúc có thay đổi | tCamKit',
      desc: 'Không cần tua hàng giờ bản ghi: khoanh vùng cần theo dõi (cửa kho, két tiền, chỗ để xe), phần mềm tìm mọi thời điểm vùng đó thay đổi và đánh dấu trên thanh thời gian.',
      h1: 'Tìm nhanh trong bản ghi camera theo vùng',
      lead: 'Mất đồ trong kho mà không biết lúc nào – tua 24 giờ bản ghi để tìm là việc tốn cả buổi. Cách nhanh hơn: chỉ quan tâm một vùng nhỏ trong khung hình và để máy tìm lúc vùng đó thay đổi.',
      secs: [
        { h: 'Tìm theo vùng hoạt động thế nào?', ul: [
          'Lấy một khung hình của camera, khoanh vùng cần theo dõi (cửa, két, kệ hàng, chỗ để xe).',
          'Phần mềm đọc bản ghi khoảng 2 hình / giây, chỉ so sánh trong vùng đã khoanh – lá cây, người đi ngoài vùng không tính.',
          'Mỗi lần vùng thay đổi rõ được đánh dấu trên thanh thời gian; bấm vào là xem đúng lúc đó.'] },
        { h: 'Mẹo để kết quả chính xác', ul: [
          'Khoanh sát vật cần theo dõi, tránh vùng có màn hình TV, cây lay, bóng đèn nhấp nháy.',
          'Thu hẹp khoảng thời gian (VD 18:00 – 07:00) cho nhanh và ít kết quả thừa.',
          'Ban đêm camera chuyển hồng ngoại – lúc chuyển chế độ có thể tạo một kết quả, bỏ qua là được.'] },
        { h: 'Sau khi tìm thấy', ul: [
          'Xem đồng bộ các camera lân cận cùng giờ để lần theo người đó.',
          'Xuất đoạn, khoá đoạn ghi để không bị tự xoá, tạo gói bằng chứng kèm mã SHA-256 khi cần gửi cơ quan chức năng.'] },
      ],
      app: 'tCamKit (từ 1.0): tRec › Công cụ nâng cao › Tìm theo vùng… – khoanh vùng trên khung hình, chọn đoạn (Shift + kéo) hoặc cả ngày; kết quả là vạch tím trên thanh thời gian, F3 nhảy tới lần kế tiếp. Dòng lệnh: tCamKit-cli --region-search <camera> --from … --to … --rect x,y,w,h.',
      faq: [
        ['Tìm theo vùng có cần camera AI không?', 'Không – chạy trên bản ghi đã lưu trên máy tính, camera loại nào cũng được.'],
        ['Tìm cả ngày mất bao lâu?', 'Tuỳ độ phân giải và máy; thường vài phút cho một ngày ghi của một camera, nhanh hơn nhiều so với tua tay.'],
      ],
    },
    en: {
      slug: 'search-camera-recordings-by-region', name: 'Search camera recordings by region: who opened the safe, who took the bike',
      title: 'Search camera recordings by region: mark the store-room door or safe – the software finds every change | tCamKit',
      desc: 'No more scrubbing through hours of footage: mark the area to watch (store-room door, safe, parking spot) and the software finds every moment that area changes, marked on the timeline.',
      h1: 'Search camera recordings by region',
      lead: 'Something went missing from the store room and nobody knows when – scrubbing 24 hours of footage takes a whole afternoon. Faster: care about one small area of the frame and let the computer find when it changes.',
      secs: [
        { h: 'How does region search work?', ul: [
          'Take a frame from the camera and mark the area to watch (door, safe, shelf, parking spot).',
          'The software reads the recording at about 2 frames per second and compares only inside that area – leaves or people outside it are ignored.',
          'Every clear change is marked on the timeline; click it to watch that exact moment.'] },
        { h: 'Tips for accurate results', ul: [
          'Mark tightly around the object; avoid TVs, moving plants and flickering lights.',
          'Narrow the time range (e.g. 18:00 – 07:00) for speed and fewer false hits.',
          'At night the camera switches to infrared – the switch may produce one hit; just skip it.'] },
        { h: 'Once you find it', ul: [
          'Play nearby cameras in sync at the same time to follow the person.',
          'Export the clip, lock it so it is not auto-deleted, and create an evidence package with a SHA-256 hash when you must send it to the authorities.'] },
      ],
      app: 'tCamKit (since 1.0): tRec › Advanced tools › Region search… – mark the area on a frame, pick a selection (Shift + drag) or the whole day; results are purple ticks on the timeline, F3 jumps to the next. Command line: tCamKit-cli --region-search <camera> --from … --to … --rect x,y,w,h.',
      faq: [
        ['Does region search need an AI camera?', 'No – it runs on recordings stored on the PC, so any camera works.'],
        ['How long does a full day take?', 'It depends on resolution and the PC; usually a few minutes per camera-day, much faster than scrubbing by hand.'],
      ],
    },
  },
  {
    id: 'home-assistant', topic: 'an-toan', icon: 'network', date: '2026-12-27', tools: [], related: ['pi-recorder', 'motion-alert', 'tailscale'],
    vi: {
      slug: 'dua-camera-vao-home-assistant-qua-mqtt', name: 'Đưa camera vào Home Assistant qua MQTT: cảm biến chuyển động + ảnh sự kiện',
      title: 'Đưa camera mọi hãng vào Home Assistant qua MQTT: cảm biến chuyển động, ảnh sự kiện, tự nhận | tCamKit',
      desc: 'Nối camera Hikvision, Dahua, Imou… vào Home Assistant không cần tích hợp riêng từng hãng: máy ghi gửi chuyển động và ảnh sự kiện qua MQTT, Home Assistant tự nhận thiết bị.',
      h1: 'Đưa camera vào Home Assistant qua MQTT',
      lead: 'Home Assistant có tích hợp cho một số hãng camera, nhưng nhà dùng nhiều hãng thì mỗi hãng một kiểu. MQTT là cách chung: máy ghi báo chuyển động và ảnh, Home Assistant dùng để bật đèn, gửi thông báo, chạy kịch bản.',
      secs: [
        { h: 'Cần chuẩn bị', ul: [
          'Một broker MQTT (VD add-on Mosquitto của Home Assistant), tài khoản riêng cho máy ghi.',
          'Máy ghi luôn bật (mini PC, Raspberry Pi) đang ghi / phát hiện chuyển động các camera.',
          'Bật MQTT discovery trong Home Assistant (mặc định đã bật).'] },
        { h: 'Sẽ có gì trong Home Assistant', ul: [
          'Mỗi kênh camera một cảm biến chuyển động (bật khi có chuyển động, tự tắt sau khoảng 30 giây).',
          'Ảnh chụp lúc có sự kiện – dùng trong thẻ giao diện hoặc gửi kèm thông báo điện thoại.',
          'Trạng thái máy ghi trực tuyến / mất kết nối.'] },
        { h: 'Ví dụ kịch bản', ul: [
          'Có chuyển động ở cổng sau 22:00 → bật đèn sân, gửi ảnh vào điện thoại.',
          'Cả nhà đi vắng (theo vị trí điện thoại) → mới gửi thông báo, ở nhà thì chỉ ghi lại.'] },
      ],
      app: 'tCamKit (từ 1.0) – tCam Gateway: tCamKit-cli --gateway mqtt --host <IP broker> --user <tài khoản> (mật khẩu hỏi riêng, lưu mã hóa) rồi --gateway mqtt-test. Home Assistant tự nhận cảm biến chuyển động và ảnh sự kiện của mọi kênh (MQTT discovery); không cần mở cổng ra Internet.',
      faq: [
        ['Có cần tích hợp riêng cho từng hãng camera không?', 'Không – Gateway xem camera qua RTSP / ONVIF, Home Assistant chỉ nhận MQTT nên hãng nào cũng như nhau.'],
        ['Mật khẩu camera có gửi sang Home Assistant không?', 'Không – chỉ gửi trạng thái chuyển động, thông tin sự kiện và ảnh chụp; tài khoản camera nằm trong danh sách đã mã hóa trên máy ghi.'],
      ],
    },
    en: {
      slug: 'add-cameras-to-home-assistant-via-mqtt', name: 'Add cameras to Home Assistant via MQTT: motion sensors + event snapshots',
      title: 'Add any-brand cameras to Home Assistant via MQTT: motion sensors, event snapshots, auto-discovery | tCamKit',
      desc: 'Connect Hikvision, Dahua, Imou… cameras to Home Assistant without a per-brand integration: the recorder publishes motion and event snapshots over MQTT and Home Assistant discovers them.',
      h1: 'Add cameras to Home Assistant via MQTT',
      lead: 'Home Assistant has integrations for some camera brands, but a mixed-brand home means a different setup for each. MQTT is the common route: the recorder reports motion and snapshots, and Home Assistant uses them to switch lights, notify phones and run automations.',
      secs: [
        { h: 'What you need', ul: [
          'An MQTT broker (e.g. the Mosquitto add-on for Home Assistant) with a dedicated account for the recorder.',
          'An always-on recorder (mini PC, Raspberry Pi) recording / detecting motion on the cameras.',
          'MQTT discovery enabled in Home Assistant (on by default).'] },
        { h: 'What shows up in Home Assistant', ul: [
          'One motion sensor per camera channel (on with motion, off again after about 30 seconds).',
          'An event snapshot – for dashboard cards or phone notifications.',
          'The recorder’s online / offline status.'] },
        { h: 'Example automations', ul: [
          'Motion at the back gate after 22:00 → turn on the yard light and send the snapshot to phones.',
          'Notify only when everyone is away (phone location); otherwise just record.'] },
      ],
      app: 'tCamKit (since 1.0) – tCam Gateway: tCamKit-cli --gateway mqtt --host <broker IP> --user <account> (the password is asked separately and stored encrypted), then --gateway mqtt-test. Home Assistant discovers a motion sensor and event snapshot for every channel (MQTT discovery); no ports opened to the Internet.',
      faq: [
        ['Do I need a separate integration for each camera brand?', 'No – the Gateway reads cameras over RTSP / ONVIF and Home Assistant only sees MQTT, so every brand looks the same.'],
        ['Are camera passwords sent to Home Assistant?', 'No – only motion state, event info and snapshots are published; camera accounts stay in the encrypted list on the recorder.'],
      ],
    },
  },
  {
    id: 'auth-fail-correct-pass', topic: 'ket-noi', icon: 'lock-keyhole', date: '2026-12-27', tools: ['tao-link-rtsp'], related: ['forgot-pass', 'onvif', 'ntp-time'],
    vi: {
      slug: 'camera-bao-sai-mat-khau-du-nhap-dung', name: 'Camera báo sai mật khẩu dù nhập đúng: 6 nguyên nhân và cách sửa',
      title: 'Camera báo sai mật khẩu dù nhập đúng: 6 nguyên nhân (lệch giờ ONVIF, ký tự đặc biệt, khoá tài khoản…) và cách sửa | tCamKit',
      desc: 'Mật khẩu đúng mà phần mềm vẫn báo "sai tài khoản"? Thường do giờ camera lệch (ONVIF), ký tự đặc biệt trong đường dẫn RTSP, tài khoản bị khoá tạm hoặc chưa bật RTSP / ONVIF. Cách kiểm tra từng nguyên nhân.',
      h1: 'Camera báo sai mật khẩu dù nhập đúng',
      lead: 'Trả lời ngắn: nếu đăng nhập web của camera được mà phần mềm xem vẫn báo sai mật khẩu, nguyên nhân thường gặp nhất là (1) giờ camera lệch khiến xác thực ONVIF bị từ chối, (2) mật khẩu có ký tự đặc biệt như @ # : chưa được mã hoá trong đường dẫn RTSP, (3) camera tạm khoá tài khoản sau nhiều lần sai, (4) dùng tài khoản phụ chưa được cấp quyền xem luồng.',
      secs: [
        { h: '6 nguyên nhân thường gặp', ol: [
          'Giờ camera lệch vài phút trở lên: ONVIF dùng thời điểm đăng nhập trong mã xác thực (WS-Security) – lệch quá mức camera cho phép thì báo NotAuthorized dù mật khẩu đúng.',
          'Ký tự đặc biệt (@ # : / ?) trong mật khẩu gõ thẳng vào rtsp://user:pass@… làm đường dẫn bị hiểu sai – cần mã hoá (@ thành %40) hoặc nhập mật khẩu ở ô riêng.',
          'Camera tạm khoá tài khoản (thường 30 phút) sau 5 – 7 lần sai liên tiếp – thử lại liên tục chỉ kéo dài thời gian khoá.',
          'Tài khoản phụ chưa được bật quyền "Xem trực tiếp" / "Phát lại" trên camera hoặc đầu ghi.',
          'Đầu ghi dùng mật khẩu riêng cho kênh IP (camera gắn vào đầu ghi) khác mật khẩu đầu ghi.',
          'Chưa bật RTSP hoặc ONVIF, hoặc ONVIF dùng tài khoản riêng (một số hãng tách tài khoản ONVIF khỏi tài khoản web).'] },
        { h: 'Kiểm tra nhanh theo thứ tự', ol: [
          'Đăng nhập trang web của camera bằng trình duyệt – được thì mật khẩu đúng.',
          'Xem giờ của camera, bật đồng bộ NTP để giờ luôn chuẩn.',
          'Đổi mật khẩu tạm sang chữ và số (không ký tự đặc biệt) để loại trừ lỗi mã hoá đường dẫn.',
          'Chờ 30 phút nếu nghi tài khoản bị khoá, rồi thử lại một lần.',
          'Kiểm tra quyền của tài khoản và mục ONVIF / RTSP trong cài đặt mạng của camera.'] },
        { h: 'Phân biệt với lỗi kết nối', ul: [
          '"Sai tài khoản" (401) nghĩa là camera đã trả lời – mạng thông, chỉ sai xác thực.',
          '"Không kết nối được" / "từ chối kết nối" là lỗi mạng, cổng hoặc RTSP chưa bật – không liên quan mật khẩu.'] },
      ],
      app: 'tCamKit tự xử lý hai nguyên nhân khó nhất: mật khẩu nhập ở ô riêng nên ký tự đặc biệt không làm hỏng đường dẫn; khi camera từ chối xác thực ONVIF, app đọc giờ của camera (lệnh không cần đăng nhập) rồi đăng nhập lại một lần theo giờ đó. Sai mật khẩu thật thì app chờ lâu hơn trước khi thử lại để không làm camera khoá tài khoản.',
      faq: [
        ['Vì sao web của camera vào được mà phần mềm không xem được?', 'Web và RTSP / ONVIF là các dịch vụ khác nhau: ONVIF nhạy với giờ lệch, RTSP nhạy với ký tự đặc biệt trong đường dẫn, và có hãng dùng tài khoản ONVIF riêng.'],
        ['Camera bị khoá tài khoản bao lâu?', 'Tuỳ hãng, thường 30 phút sau 5 – 7 lần sai; khởi động lại camera cũng mở khoá ở nhiều dòng.'],
        ['Có nên tắt khoá tài khoản trên camera không?', 'Không – đó là lớp chống dò mật khẩu. Nên sửa nguyên nhân gốc (giờ, ký tự, quyền).'],
      ],
    },
    en: {
      slug: 'camera-says-wrong-password-but-it-is-correct', name: 'Camera says wrong password even though it is correct: 6 causes and fixes',
      title: 'Camera says wrong password even though it is correct: 6 causes (ONVIF clock skew, special characters, lockout…) and fixes | tCamKit',
      desc: 'Password works on the camera web page but the viewer says "unauthorized"? Usually camera clock skew (ONVIF), special characters in the RTSP URL, a temporary account lockout or RTSP / ONVIF not enabled. How to check each.',
      h1: 'Camera says wrong password even though it is correct',
      lead: 'Short answer: if you can log in to the camera web page but the viewer still says wrong password, the usual causes are (1) camera clock skew making ONVIF authentication fail, (2) special characters such as @ # : in the password not encoded in the RTSP URL, (3) a temporary lockout after several failures, (4) a secondary account without live-view permission.',
      secs: [
        { h: '6 common causes', ol: [
          'Camera clock off by a few minutes or more: ONVIF puts the login time into the WS-Security digest – beyond the allowed window the camera answers NotAuthorized even with the right password.',
          'Special characters (@ # : / ?) typed into rtsp://user:pass@… break the URL – they must be encoded (@ becomes %40) or entered in a separate password field.',
          'The camera temporarily locks the account (often 30 minutes) after 5–7 failures – retrying only extends it.',
          'A secondary account lacks "Live view" / "Playback" permission on the camera or NVR.',
          'The NVR uses a separate password for IP channels (cameras attached to it).',
          'RTSP or ONVIF is not enabled, or ONVIF uses its own user list (some brands separate ONVIF users from web users).'] },
        { h: 'Quick checks in order', ol: [
          'Log in to the camera web page in a browser – if it works, the password is right.',
          'Check the camera time and enable NTP sync.',
          'Temporarily change the password to letters and digits only to rule out URL encoding.',
          'Wait 30 minutes if you suspect a lockout, then try once.',
          'Check the account permissions and the ONVIF / RTSP settings in the camera network menu.'] },
        { h: 'Auth error vs connection error', ul: [
          '"Unauthorized" (401) means the camera answered – the network is fine, only authentication failed.',
          '"Cannot connect" / "connection refused" is a network, port or RTSP-disabled problem – not the password.'] },
      ],
      app: 'tCamKit handles the two hardest causes for you: the password goes in a separate field so special characters never break the URL, and when ONVIF authentication is rejected the app reads the camera clock (a request that needs no login) and retries once using the camera time. With a genuinely wrong password it waits longer before retrying so the camera does not lock the account.',
      faq: [
        ['Why does the camera web page work but the viewer does not?', 'Web and RTSP / ONVIF are different services: ONVIF is sensitive to clock skew, RTSP to special characters in the URL, and some brands use separate ONVIF accounts.'],
        ['How long does a camera lockout last?', 'Depends on the brand, typically 30 minutes after 5–7 failures; rebooting the camera also clears it on many models.'],
        ['Should I disable account lockout on the camera?', 'No – it protects against password guessing. Fix the root cause (clock, characters, permissions) instead.'],
      ],
    },
  },
  {
    id: 'mobile-data-view', topic: 'an-toan', icon: 'monitor-play', date: '2026-12-27', tools: ['tinh-o-cung-camera'], related: ['remote', 'tailscale', 'bandwidth'],
    vi: {
      slug: 'xem-camera-tren-dien-thoai-ton-it-4g', name: 'Xem camera trên điện thoại tốn ít 4G: luồng phụ, HLS và cách ước lượng dữ liệu',
      title: 'Xem camera trên điện thoại tốn ít 4G: dùng luồng phụ, HLS, giảm bitrate – mỗi giờ tốn bao nhiêu MB | tCamKit',
      desc: 'Xem camera từ xa bằng 4G tốn bao nhiêu dữ liệu và làm sao giảm? Dùng luồng phụ 256 – 512 kbps (khoảng 110 – 230 MB / giờ), phát HLS thay ảnh liên tục, chỉ mở luồng chính khi cần soi chi tiết.',
      h1: 'Xem camera trên điện thoại tốn ít 4G',
      lead: 'Trả lời ngắn: dữ liệu tiêu tốn ≈ bitrate × thời gian xem. Luồng chính 4 Mbps tốn khoảng 1,8 GB mỗi giờ, còn luồng phụ 512 kbps chỉ khoảng 230 MB. Muốn tiết kiệm 4G: xem bằng luồng phụ H.264, đặt bitrate luồng phụ 256 – 512 kbps, dùng định dạng video (HLS) thay vì ảnh làm mới liên tục, và chỉ mở luồng chính khi cần nhìn rõ biển số / khuôn mặt.',
      secs: [
        { h: 'Mỗi giờ xem tốn bao nhiêu?', ul: [
          'Luồng phụ 256 kbps: khoảng 115 MB / giờ.',
          'Luồng phụ 512 kbps: khoảng 230 MB / giờ.',
          'Luồng chính 2 Mbps (1080p H.265): khoảng 900 MB / giờ.',
          'Luồng chính 4 Mbps (2K / 4K): khoảng 1,8 GB / giờ.',
          'Công thức: MB / giờ ≈ kbps × 0,45.'] },
        { h: 'Cách giảm dữ liệu', ol: [
          'Đặt luồng phụ của camera: H.264, 640×360 hoặc 704×576, 10 – 15 hình / giây, bitrate 256 – 512 kbps.',
          'Trên điện thoại luôn mở luồng phụ; chỉ chuyển luồng chính khi cần soi chi tiết rồi chuyển lại.',
          'Dùng phát video (HLS / RTSP) thay vì ảnh JPEG làm mới liên tục – video nén giữa các khung hình nên nhẹ hơn nhiều lần.',
          'Xem lại: tải đoạn ngắn đã chọn thay vì phát cả giờ.',
          'Đóng ứng dụng xem khi không theo dõi – nhiều app vẫn tải luồng khi chạy nền.'] },
        { h: 'Xem từ xa an toàn', ul: [
          'Không mở cổng camera ra Internet; dùng VPN (Tailscale, WireGuard) giữa điện thoại và mạng nhà / cửa hàng.',
          'Dùng tài khoản chỉ xem riêng cho điện thoại.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli --gateway) có trang web cho điện thoại: mặc định xem luồng phụ, nút "Xem mượt (HLS, ít dữ liệu)" phát video có tiếng và chỉ chạy khi có người xem (tự dừng sau 60 giây không ai xem). Kết hợp Tailscale để xem từ xa không cần mở cổng. Trong tLive, chuột phải ô › Thông tin & chất lượng luồng đo bitrate thật để ước lượng dữ liệu.',
      faq: [
        ['Xem camera 4G cả ngày tốn bao nhiêu?', 'Luồng phụ 512 kbps xem liên tục 8 giờ khoảng 1,8 GB; luồng chính 4 Mbps khoảng 14 GB.'],
        ['Vì sao luồng phụ H.265 không phát trên trình duyệt điện thoại?', 'Nhiều trình duyệt không giải mã H.265 – đặt luồng phụ là H.264 để xem được ở mọi nơi.'],
        ['Giảm hình / giây có tiết kiệm không?', 'Có, nhưng ít hơn giảm bitrate – camera thường giữ bitrate theo cài đặt; giảm bitrate trần là cách chắc chắn nhất.'],
      ],
    },
    en: {
      slug: 'view-cameras-on-phone-with-less-mobile-data', name: 'View cameras on your phone with less mobile data: sub stream, HLS and data estimates',
      title: 'View cameras on your phone with less mobile data: sub stream, HLS, lower bitrate – MB per hour | tCamKit',
      desc: 'How much mobile data does remote camera viewing use and how to cut it? Use a 256–512 kbps sub stream (about 115–230 MB per hour), play HLS video instead of refreshing images, open the main stream only for detail.',
      h1: 'View cameras on your phone with less mobile data',
      lead: 'Short answer: data used ≈ bitrate × viewing time. A 4 Mbps main stream uses about 1.8 GB per hour; a 512 kbps sub stream only about 230 MB. To save mobile data: watch the H.264 sub stream, set its bitrate to 256–512 kbps, use a video format (HLS) instead of constantly refreshing images, and open the main stream only when you need to read a plate or see a face.',
      secs: [
        { h: 'How much per hour?', ul: [
          'Sub stream 256 kbps: about 115 MB / hour.',
          'Sub stream 512 kbps: about 230 MB / hour.',
          'Main stream 2 Mbps (1080p H.265): about 900 MB / hour.',
          'Main stream 4 Mbps (2K / 4K): about 1.8 GB / hour.',
          'Formula: MB / hour ≈ kbps × 0.45.'] },
        { h: 'How to use less data', ol: [
          'Set the camera sub stream: H.264, 640×360 or 704×576, 10–15 fps, 256–512 kbps.',
          'Always open the sub stream on the phone; switch to the main stream only for detail, then back.',
          'Prefer video playback (HLS / RTSP) over constantly refreshed JPEG images – video compresses between frames and is many times lighter.',
          'For playback, download the short clip you need instead of streaming whole hours.',
          'Close the viewer when not watching – many apps keep streaming in the background.'] },
        { h: 'Safe remote viewing', ul: [
          'Do not open camera ports to the Internet; use a VPN (Tailscale, WireGuard) between the phone and the home / shop network.',
          'Use a separate view-only account for the phone.'] },
      ],
      app: 'tCam Gateway (tCamKit-cli --gateway) has a phone web page: the sub stream by default, and a "Smooth view (HLS, low data)" button that plays video with audio and runs only while someone watches (stops after 60 idle seconds). Combine it with Tailscale for remote viewing without opening ports. In tLive, right-click a tile › Stream info & quality measures the real bitrate to estimate data use.',
      faq: [
        ['How much data does watching all day on 4G use?', 'A 512 kbps sub stream for 8 hours is about 1.8 GB; a 4 Mbps main stream about 14 GB.'],
        ['Why does an H.265 sub stream not play in the phone browser?', 'Many browsers cannot decode H.265 – set the sub stream to H.264 so it plays everywhere.'],
        ['Does lowering fps save data?', 'Yes, but less than lowering bitrate – cameras usually keep the configured bitrate; lowering the max bitrate is the reliable way.'],
      ],
    },
  },
  {
    id: 'day-timelapse', topic: 'ghi-hinh', icon: 'timer', date: '2026-12-27', tools: [], related: ['playback', 'region-search', 'sync-playback'],
    vi: {
      slug: 'xem-lai-ca-ngay-camera-trong-2-phut', name: 'Xem lại cả ngày camera trong 2 phút: tua nhanh (timelapse) đúng cách',
      title: 'Xem lại cả ngày camera trong 2 phút: tua nhanh timelapse từ bản ghi, nhanh mà không bỏ sót | tCamKit',
      desc: 'Không cần tua tay 24 giờ: tạo bản tua nhanh cả ngày (timelapse) từ bản ghi camera chỉ trong vài giây đến vài phút, xem tổng quát trong khoảng 2 phút rồi mở đúng đoạn cần xem kỹ.',
      h1: 'Xem lại cả ngày camera trong 2 phút',
      lead: 'Trả lời ngắn: tua nhanh (timelapse) nén một ngày ghi hình thành video khoảng 2 phút bằng cách chỉ lấy các khung hình khoá (thường 1 – 4 giây / khung). Cách này rất nhanh vì không phải giải mã toàn bộ video, đủ để thấy người / xe ra vào, đèn bật tắt, hàng hoá thay đổi; sau đó mở đúng đoạn bình thường để xem chi tiết.',
      secs: [
        { h: 'Khi nào nên dùng tua nhanh?', ul: [
          'Kiểm tra nhanh cả ngày / cả đêm có gì bất thường.',
          'Theo dõi tiến độ công trình, kho hàng, bãi xe theo ngày.',
          'Tìm khoảng thời gian có sự việc trước khi xem kỹ.'] },
        { h: 'Làm thế nào', ol: [
          'Chọn camera và ngày cần xem.',
          'Tạo bản tua nhanh: phần mềm ghép các đoạn ghi trong ngày, chỉ lấy khung hình khoá, nén thành video khoảng 2 phút.',
          'Xem bản tua nhanh, ghi lại khoảng giờ có sự việc.',
          'Mở bản ghi gốc đúng giờ đó, phát tốc độ thường hoặc ×2 để xem chi tiết; xuất đoạn nếu cần làm bằng chứng.'] },
        { h: 'Lưu ý', ul: [
          'Sự việc diễn ra dưới 1 – 2 giây có thể lọt giữa hai khung hình khoá – với vùng quan trọng nên dùng thêm tìm theo vùng.',
          'Bản tua nhanh là bản xem, không thay bản ghi gốc khi cần làm bằng chứng.',
          'Có thể che vùng riêng tư (cửa sổ nhà bên, khuôn mặt) trong bản tua nhanh trước khi chia sẻ.'] },
      ],
      app: 'tCamKit (từ 1.0): tRec › Công cụ nâng cao › Tua nhanh cả ngày – chọn camera trên thanh thời gian, app tạo tệp tuanhanh_<ngày>.mp4 và phát ngay; vùng che riêng tư của camera được áp dụng. Dòng lệnh: tCamKit-cli --timelapse <camera> <ra.mp4> --date yyyy-mm-dd --minutes 2.',
      faq: [
        ['Tạo bản tua nhanh cả ngày mất bao lâu?', 'Thường vài giây đến vài phút tuỳ độ phân giải và số giờ ghi, vì chỉ giải mã khung hình khoá.'],
        ['Tua nhanh có bỏ sót sự việc không?', 'Sự việc rất ngắn (dưới 1 – 2 giây) có thể lọt; dùng tìm theo vùng cho cửa ra vào, két tiền để không bỏ sót.'],
        ['Bản tua nhanh có tiếng không?', 'Không – chỉ có hình, để file nhỏ và xem nhanh.'],
      ],
    },
    en: {
      slug: 'review-a-whole-day-of-camera-footage-in-2-minutes', name: 'Review a whole day of camera footage in 2 minutes: timelapse done right',
      title: 'Review a whole day of camera footage in 2 minutes: timelapse from recordings, fast without missing much | tCamKit',
      desc: 'No need to scrub 24 hours by hand: build a whole-day timelapse from camera recordings in seconds to minutes, get the overview in about 2 minutes, then open the exact clip to review in detail.',
      h1: 'Review a whole day of camera footage in 2 minutes',
      lead: 'Short answer: a timelapse compresses a day of recording into a video of about 2 minutes by using only keyframes (usually one every 1–4 seconds). It is very fast because the whole video is not decoded, and it is enough to spot people / vehicles coming and going, lights switching, stock changing; then open the normal recording at that time for detail.',
      secs: [
        { h: 'When to use a timelapse', ul: [
          'Quickly check a whole day / night for anything unusual.',
          'Follow construction, warehouse or parking progress day by day.',
          'Find the time window of an incident before reviewing closely.'] },
        { h: 'How', ol: [
          'Pick the camera and day.',
          'Create the timelapse: the software joins the day’s segments, takes only keyframes and encodes about 2 minutes of video.',
          'Watch it and note the time range of interest.',
          'Open the original recording at that time at normal speed or ×2; export the clip if you need evidence.'] },
        { h: 'Notes', ul: [
          'Events shorter than 1–2 seconds can fall between keyframes – for critical areas also use region search.',
          'A timelapse is a viewing copy; keep the original recording as evidence.',
          'You can black out privacy areas (neighbours’ windows, faces) in the timelapse before sharing.'] },
      ],
      app: 'tCamKit (since 1.0): tRec › Advanced tools › Whole-day timelapse – select the camera on the timeline and the app creates tuanhanh_<date>.mp4 and plays it; the camera’s privacy masks are applied. Command line: tCamKit-cli --timelapse <camera> <out.mp4> --date yyyy-mm-dd --minutes 2.',
      faq: [
        ['How long does a whole-day timelapse take?', 'Usually seconds to a few minutes depending on resolution and hours recorded, because only keyframes are decoded.'],
        ['Can a timelapse miss events?', 'Very short events (under 1–2 seconds) can slip through; use region search on doors or safes to be sure.'],
        ['Does the timelapse have sound?', 'No – video only, so the file stays small and quick to watch.'],
      ],
    },
  },
  {
    id: 'privacy-mask-share', topic: 'an-toan', icon: 'shield-check', date: '2026-12-27', tools: [], related: ['privacy-law', 'evidence', 'home-setup'],
    vi: {
      slug: 'che-mat-va-vung-rieng-tu-khi-chia-se-video-camera', name: 'Che mặt và vùng riêng tư khi chia sẻ video camera',
      title: 'Che mặt và vùng riêng tư khi chia sẻ video camera: khi nào cần, che thế nào, giữ bản gốc ra sao | tCamKit',
      desc: 'Đăng video camera lên mạng hay gửi người khác mà lộ mặt người qua đường, cửa sổ nhà hàng xóm? Cách che vùng riêng tư (tô đen) khi xuất đoạn, vẫn giữ bản ghi gốc nguyên vẹn để làm bằng chứng.',
      h1: 'Che mặt và vùng riêng tư khi chia sẻ video camera',
      lead: 'Trả lời ngắn: trước khi chia sẻ video camera ra ngoài (mạng xã hội, nhóm chat, người không liên quan), hãy che những vùng có thể lộ thông tin cá nhân của người khác – khuôn mặt người qua đường, cửa sổ nhà bên, màn hình máy tính, biển số không liên quan. Che bằng cách tô đen vùng đó trên bản xuất; bản ghi gốc giữ nguyên để giao cơ quan chức năng khi cần.',
      secs: [
        { h: 'Khi nào cần che?', ul: [
          'Đăng video lên mạng xã hội, báo chí, nhóm cộng đồng.',
          'Gửi cho bên thứ ba không có trách nhiệm xử lý vụ việc.',
          'Camera nhìn sang không gian riêng của người khác (cửa sổ, sân nhà bên).'] },
        { h: 'Che thế nào cho đúng', ol: [
          'Xác định vùng cần che trên khung hình: cố định (cửa sổ nhà bên, màn hình) hay theo người.',
          'Với vùng cố định: khoanh vùng một lần, phần mềm tô đen ở mọi bản xuất của camera đó.',
          'Xuất đoạn có che vùng (mã hoá lại video – không thể che khi chép nguyên luồng).',
          'Xem lại bản xuất trước khi gửi.'] },
        { h: 'Giữ giá trị bằng chứng', ul: [
          'Không sửa bản ghi gốc – che chỉ áp dụng cho bản xuất.',
          'Khi giao cơ quan chức năng: gửi bản gốc kèm mã SHA-256 để chứng minh chưa bị chỉnh sửa.',
          'Ghi lại ai đã xuất, xuất lúc nào (nhật ký thao tác).'] },
        { h: 'Hạn chế khi lắp camera', ul: [
          'Chỉnh góc để không quay vào nhà, cửa sổ, nhà vệ sinh của người khác.',
          'Nhiều camera có vùng che riêng tư ngay trên camera – dùng thêm để vùng đó không bao giờ được ghi.'] },
      ],
      app: 'tCamKit (từ 1.0): tRec › Công cụ nâng cao › Vùng che riêng tư… – kéo chuột khoanh các vùng trên khung hình (lưu theo camera); Xuất đoạn đã chọn – có che vùng tô đen các vùng đó, tua nhanh cũng áp dụng; bản ghi gốc không đổi. Gói bằng chứng chép nguyên bản gốc kèm SHA-256. Đổi vùng che cần mật khẩu khoá app nếu đã đặt.',
      faq: [
        ['Che vùng có làm hỏng bản ghi gốc không?', 'Không – chỉ bản xuất được tô đen, tệp gốc giữ nguyên.'],
        ['Vì sao xuất có che vùng chậm hơn xuất thường?', 'Xuất thường chép nguyên luồng; muốn tô đen phải mã hoá lại từng khung hình.'],
        ['Có che được khuôn mặt đang di chuyển không?', 'Vùng che là vùng cố định trên khung hình; người di chuyển cần khoanh vùng rộng hơn hoặc dùng công cụ dựng video chuyên dụng.'],
      ],
    },
    en: {
      slug: 'blur-faces-and-private-areas-when-sharing-camera-video', name: 'Hide faces and private areas when sharing camera video',
      title: 'Hide faces and private areas when sharing camera video: when, how, and keeping the original | tCamKit',
      desc: 'Posting camera footage online or sending it to others can expose passers-by or a neighbour’s window. How to black out privacy areas in exported clips while keeping the original recording intact as evidence.',
      h1: 'Hide faces and private areas when sharing camera video',
      lead: 'Short answer: before sharing camera video outside (social media, group chats, unrelated people), hide areas that could expose other people’s personal information – faces of passers-by, a neighbour’s window, computer screens, unrelated licence plates. Black those areas out on the exported copy; keep the original recording untouched for the authorities if needed.',
      secs: [
        { h: 'When to hide areas', ul: [
          'Posting footage on social media, news or community groups.',
          'Sending it to third parties who are not handling the incident.',
          'The camera sees someone else’s private space (windows, yard).'] },
        { h: 'How to do it properly', ol: [
          'Identify the areas to hide: fixed (neighbour’s window, screen) or following a person.',
          'For fixed areas: mark them once; the software blacks them out in every export of that camera.',
          'Export a masked clip (the video is re-encoded – masking is impossible with stream copy).',
          'Review the export before sending.'] },
        { h: 'Keep evidential value', ul: [
          'Never edit the original recording – masking applies only to exports.',
          'For the authorities: send the original with its SHA-256 hash to prove it was not altered.',
          'Keep a record of who exported what and when (activity log).'] },
        { h: 'Limit it at installation', ul: [
          'Aim cameras away from other people’s homes, windows and bathrooms.',
          'Many cameras have built-in privacy masks – use them so those areas are never recorded.'] },
      ],
      app: 'tCamKit (since 1.0): tRec › Advanced tools › Privacy masks… – drag to mark areas on a frame (saved per camera); Export selection – with masks blacks them out, and timelapses apply them too; originals are unchanged. Evidence packages copy the original byte-for-byte with SHA-256. Changing masks needs the app lock password if one is set.',
      faq: [
        ['Does masking damage the original recording?', 'No – only the exported copy is blacked out; the original file stays as is.'],
        ['Why is a masked export slower than a normal export?', 'A normal export copies the stream; blacking out requires re-encoding every frame.'],
        ['Can it hide a moving face?', 'Masks are fixed areas of the frame; for moving people mark a wider area or use dedicated video editing tools.'],
      ],
    },
  },
  {
    id: 'stream-health-check', topic: 'ket-noi', icon: 'monitor-play', date: '2026-12-27', tools: [], related: ['lag', 'stream-settings', 'wifi-weak'],
    vi: {
      slug: 'kiem-tra-chat-luong-luong-camera-giat-lag-vo-hinh', name: 'Kiểm tra chất lượng luồng camera khi hình giật, lag, vỡ hình',
      title: 'Hình camera giật, lag, vỡ: đo FPS thật, bitrate, mất gói để tìm đúng nguyên nhân | tCamKit',
      desc: 'Camera giật hình, vỡ ô vuông, chậm vài giây? Đo FPS thật so với cài đặt, bitrate và số lỗi luồng để biết do mạng (wifi, switch, dây), do camera quá tải hay do máy xem yếu – rồi chỉnh đúng chỗ.',
      h1: 'Kiểm tra chất lượng luồng camera khi hình giật, lag, vỡ hình',
      lead: 'Trả lời ngắn: hãy đo ba số trong khoảng 10 – 15 giây – FPS thật, bitrate và số lỗi luồng. FPS thật thấp hơn cài đặt hoặc có nhiều lỗi (mất gói, khung hỏng) thì nguyên nhân thường là mạng (wifi yếu, dây, switch) hoặc camera quá tải; số liệu ổn mà vẫn giật thì do máy xem giải mã không kịp (nhiều ô luồng chính, H.265 trên máy yếu).',
      secs: [
        { h: 'Ba chỉ số cần đo', ul: [
          'FPS thật: số hình / giây nhận được, so với FPS cài trên camera.',
          'Bitrate (kbps): dữ liệu thực nhận; quá thấp so với độ phân giải → vỡ hình khi chuyển động.',
          'Lỗi luồng: mất gói, khung hỏng, dấu thời gian lộn xộn – dấu hiệu mạng chập chờn.'] },
        { h: 'Đọc kết quả', ol: [
          'FPS thật thấp + nhiều lỗi: kiểm tra wifi / dây mạng / switch PoE, thử cắm dây trực tiếp.',
          'FPS thật thấp, không lỗi: camera quá tải – giảm độ phân giải, tắt bớt phân tích thông minh, giảm số luồng xem cùng lúc.',
          'Số liệu ổn nhưng vẫn giật trên máy: dùng luồng phụ cho lưới nhiều ô, đặt luồng phụ H.264, bật giải mã phần cứng.',
          '2K / 4K mà bitrate dưới khoảng 1,2 Mbps: tăng bitrate trần (VBR) để hình không vỡ khi có chuyển động.'] },
        { h: 'Cài đặt luồng gợi ý', ul: [
          'Luồng phụ (xem lưới, điện thoại): H.264, 640×360 – 704×576, 10 – 15 hình / giây, 256 – 1024 kbps.',
          'Luồng chính (ghi, xem 1 ô): H.265 hoặc H.264, 15 – 25 hình / giây – trên 25 hiếm khi cần cho giám sát.'] },
      ],
      app: 'tCamKit (từ 1.0): trong tLive chuột phải ô camera › Thông tin & chất lượng luồng – app đo thử 10 giây (chép nguyên luồng, không giải mã) và trả về FPS thật, bitrate, số lỗi kèm nhận xét, gợi ý; chỉ đọc, không đổi cấu hình camera. Dòng lệnh: tCamKit-cli --quality <camera> --seconds 15 [--json].',
      faq: [
        ['Hình giật do camera hay do máy tính?', 'Đo FPS thật: thấp hoặc có lỗi luồng → camera / mạng; số liệu tốt mà vẫn giật → máy xem giải mã không kịp.'],
        ['Vì sao hình vỡ ô vuông khi có người đi qua?', 'Bitrate không đủ cho chuyển động – tăng bitrate trần hoặc giảm độ phân giải.'],
        ['Đo chất lượng luồng có ảnh hưởng camera không?', 'Không – chỉ đọc luồng như một người xem thêm trong vài giây.'],
      ],
    },
    en: {
      slug: 'check-camera-stream-quality-stutter-lag-artifacts', name: 'Check camera stream quality when video stutters, lags or breaks up',
      title: 'Camera video stutters, lags or breaks up: measure real FPS, bitrate and packet loss to find the cause | tCamKit',
      desc: 'Camera video stuttering, blocky or lagging? Measure real FPS against the setting, bitrate and stream errors to tell network problems (Wi-Fi, switch, cable) from an overloaded camera or a slow viewing PC.',
      h1: 'Check camera stream quality when video stutters, lags or breaks up',
      lead: 'Short answer: measure three numbers over 10–15 seconds – real FPS, bitrate and stream errors. Real FPS below the setting or many errors (packet loss, broken frames) usually means the network (weak Wi-Fi, cable, switch) or an overloaded camera; good numbers but still stuttering means the viewing PC cannot decode fast enough (many main-stream tiles, H.265 on a weak PC).',
      secs: [
        { h: 'Three numbers to measure', ul: [
          'Real FPS: frames per second actually received, compared with the camera setting.',
          'Bitrate (kbps): real data received; too low for the resolution → blocky video on motion.',
          'Stream errors: lost packets, broken frames, jumbled timestamps – signs of an unstable network.'] },
        { h: 'Reading the results', ol: [
          'Low real FPS + many errors: check Wi-Fi / cabling / PoE switch, try a direct cable.',
          'Low real FPS, no errors: overloaded camera – lower resolution, disable some smart analytics, reduce simultaneous viewers.',
          'Good numbers but stuttering on the PC: use the sub stream for multi-tile grids, set the sub stream to H.264, enable hardware decoding.',
          '2K / 4K with bitrate below about 1.2 Mbps: raise the max bitrate (VBR) so motion does not break up.'] },
        { h: 'Suggested stream settings', ul: [
          'Sub stream (grid, phone): H.264, 640×360 – 704×576, 10–15 fps, 256–1024 kbps.',
          'Main stream (recording, single view): H.265 or H.264, 15–25 fps – above 25 is rarely needed for surveillance.'] },
      ],
      app: 'tCamKit (since 1.0): in tLive right-click a camera tile › Stream info & quality – the app tests for 10 seconds (stream copy, no decoding) and returns real FPS, bitrate and error count with findings and tips; read-only, it never changes the camera. Command line: tCamKit-cli --quality <camera> --seconds 15 [--json].',
      faq: [
        ['Is the stutter caused by the camera or the PC?', 'Measure real FPS: low or with stream errors → camera / network; good numbers but still stuttering → the viewing PC cannot keep up.'],
        ['Why does the picture turn blocky when someone walks past?', 'Not enough bitrate for motion – raise the max bitrate or lower the resolution.'],
        ['Does measuring stream quality affect the camera?', 'No – it just reads the stream like one extra viewer for a few seconds.'],
      ],
    },
  },
  {
    id: 'dori', topic: 'xem-camera', icon: 'radar', date: '2026-12-29', tools: ['tinh-khoang-cach-camera'], related: ['lens', 'resolution', 'placement'],
    vi: {
      slug: 'dori-khoang-cach-nhan-dien-camera', name: 'DORI là gì? Tính khoảng cách camera phát hiện, nhận biết, nhận dạng người',
      title: 'DORI là gì? Cách tính khoảng cách camera phát hiện, quan sát, nhận biết, nhận dạng (IEC 62676-4) | tCamKit',
      desc: 'DORI (IEC 62676-4) quy định mật độ điểm ảnh để phát hiện (25 px/m), quan sát (62,5), nhận biết (125) và nhận dạng người (250 px/m). Công thức, bảng ví dụ 2MP / 4MP với ống kính góc rộng và hẹp.',
      h1: 'DORI: tính khoảng cách camera nhận diện được người',
      lead: 'Trả lời ngắn: DORI là bốn mức theo tiêu chuẩn IEC 62676-4 – Phát hiện (Detection) 25 điểm ảnh / mét, Quan sát (Observation) 62,5, Nhận biết (Recognition) 125 và Nhận dạng (Identification) 250 điểm ảnh / mét. Khoảng cách tối đa = số điểm ảnh ngang ÷ (mật độ cần × 2 × tan(góc nhìn ngang ÷ 2)). Ví dụ camera 1920 điểm ảnh ngang, góc nhìn 90° nhận dạng được người trong khoảng 3,8 m.',
      secs: [
        { h: 'Bốn mức DORI nghĩa là gì?', ul: [
          'Phát hiện – 25 px/m: biết có người / xe xuất hiện.',
          'Quan sát – 62,5 px/m: thấy hành động, trang phục, hướng đi.',
          'Nhận biết – 125 px/m: nhận ra người quen với độ chắc chắn cao.',
          'Nhận dạng – 250 px/m: đủ chi tiết để xác định danh tính người lạ (bằng chứng).'] },
        { h: 'Công thức', ol: [
          'Bề rộng cảnh ở khoảng cách d (m) = 2 × d × tan(góc nhìn ngang ÷ 2).',
          'Mật độ điểm ảnh (px/m) = số điểm ảnh ngang ÷ bề rộng cảnh.',
          'Khoảng cách tối đa cho một mức = số điểm ảnh ngang ÷ (mật độ của mức × 2 × tan(góc ÷ 2)).'] },
        { h: 'Bảng ví dụ (nhận dạng / nhận biết / quan sát / phát hiện)', ul: [
          '2MP (1920 px), ống 2,8 mm (≈ 90°): 3,8 m / 7,7 m / 15,4 m / 38 m.',
          '2MP (1920 px), ống 6 mm (≈ 50°): 8,2 m / 16,5 m / 33 m / 82 m.',
          '4MP (2560 px), ống 2,8 mm (≈ 90°): 5,1 m / 10,2 m / 20,5 m / 51 m.',
          '4MP (2560 px), ống 6 mm (≈ 50°): 11 m / 22 m / 44 m / 110 m.'] },
        { h: 'Áp dụng khi lắp đặt', ul: [
          'Cửa ra vào, quầy thu ngân cần nhận dạng: đặt camera trong khoảng cách nhận dạng, ngang tầm mặt, không ngược sáng.',
          'Bãi xe, sân rộng chỉ cần quan sát / phát hiện: ống góc rộng, đặt cao.',
          'Ban đêm, nén mạnh, ống kính bẩn làm giảm chi tiết – nên để dư 20 – 30 % so với bảng.'] },
      ],
      app: 'Tính ngay bằng công cụ Tính khoảng cách nhận diện camera (DORI) trên trang này. Trong tCamKit, chuột phải ô camera › Thông tin & chất lượng luồng cho biết độ phân giải và bitrate thật của luồng – dùng số điểm ảnh ngang thật để tính DORI; tLive phóng to số (lăn chuột trên ô) giúp kiểm tra nhanh có nhìn rõ mặt ở cửa ra vào hay không.',
      faq: [
        ['Camera 4MP có nhận dạng được người ở 10 m không?', 'Với ống 2,8 mm (≈ 90°) thì không – chỉ khoảng 5 m; cần ống 6 – 8 mm hoặc camera đặt gần hơn.'],
        ['Mật độ 250 px/m có đủ đọc biển số không?', 'Thường cần khoảng 200 – 300 px/m tuỳ cỡ chữ và góc; camera chuyên đọc biển số còn cần tốc độ màn trập nhanh.'],
        ['DORI có tính ban đêm không?', 'Tiêu chuẩn tính trong điều kiện tốt; ban đêm hồng ngoại và nhiễu làm giảm chi tiết nên cần dư khoảng cách.'],
      ],
    },
    en: {
      slug: 'dori-camera-detection-recognition-distance', name: 'What is DORI? Calculate camera detection, recognition and identification distance',
      title: 'What is DORI? How to calculate camera detection, observation, recognition and identification distance (IEC 62676-4) | tCamKit',
      desc: 'DORI (IEC 62676-4) defines pixel density for detection (25 px/m), observation (62.5), recognition (125) and identification (250 px/m). Formula and examples for 2MP / 4MP with wide and narrow lenses.',
      h1: 'DORI: how far can a camera identify a person?',
      lead: 'Short answer: DORI is four levels from IEC 62676-4 – Detection 25 pixels per metre, Observation 62.5, Recognition 125 and Identification 250 pixels per metre. Maximum distance = horizontal pixels ÷ (required density × 2 × tan(horizontal FOV ÷ 2)). For example a camera with 1920 horizontal pixels and a 90° field of view identifies people up to about 3.8 m.',
      secs: [
        { h: 'What the four DORI levels mean', ul: [
          'Detection – 25 px/m: you can tell a person / vehicle is present.',
          'Observation – 62.5 px/m: you see actions, clothing, direction.',
          'Recognition – 125 px/m: you can recognise someone you know with high certainty.',
          'Identification – 250 px/m: enough detail to establish a stranger’s identity (evidence).'] },
        { h: 'Formula', ol: [
          'Scene width at distance d (m) = 2 × d × tan(horizontal FOV ÷ 2).',
          'Pixel density (px/m) = horizontal pixels ÷ scene width.',
          'Maximum distance for a level = horizontal pixels ÷ (level density × 2 × tan(FOV ÷ 2)).'] },
        { h: 'Examples (identify / recognise / observe / detect)', ul: [
          '2MP (1920 px), 2.8 mm lens (≈ 90°): 3.8 m / 7.7 m / 15.4 m / 38 m.',
          '2MP (1920 px), 6 mm lens (≈ 50°): 8.2 m / 16.5 m / 33 m / 82 m.',
          '4MP (2560 px), 2.8 mm lens (≈ 90°): 5.1 m / 10.2 m / 20.5 m / 51 m.',
          '4MP (2560 px), 6 mm lens (≈ 50°): 11 m / 22 m / 44 m / 110 m.'] },
        { h: 'Applying it on site', ul: [
          'Entrances and tills that need identification: mount within identification distance, near face height, not against the light.',
          'Car parks and yards needing observation / detection: wide lens, mounted high.',
          'Night, heavy compression and dirty lenses reduce detail – leave a 20–30 % margin.'] },
      ],
      app: 'Calculate it right away with the Camera identification distance (DORI) tool on this site. In tCamKit, right-click a camera tile › Stream info & quality shows the real resolution and bitrate – use the real horizontal pixel count for DORI; digital zoom in tLive (scroll on a tile) quickly checks whether faces at the entrance are clear.',
      faq: [
        ['Can a 4MP camera identify a person at 10 m?', 'Not with a 2.8 mm (≈ 90°) lens – only about 5 m; use a 6–8 mm lens or mount it closer.'],
        ['Is 250 px/m enough to read licence plates?', 'Usually about 200–300 px/m depending on character size and angle; dedicated plate cameras also need a fast shutter.'],
        ['Does DORI account for night time?', 'The standard assumes good conditions; infrared and noise at night reduce detail, so allow extra margin.'],
      ],
    },
  },
  {
    id: 'onvif-profiles', topic: 'ket-noi', icon: 'network', date: '2026-12-29', tools: [], related: ['onvif', 'nvr-dvr', 'cam-alerts'],
    vi: {
      slug: 'onvif-profile-s-g-t-m-khac-nhau', name: 'ONVIF Profile S, G, T, M khác nhau thế nào? Chọn camera, đầu ghi tương thích',
      title: 'ONVIF Profile S, G, T, M khác nhau thế nào? Chọn camera, đầu ghi khác hãng tương thích | tCamKit',
      desc: 'ONVIF Profile S (xem luồng, PTZ), T (H.265, sự kiện, hình ảnh nâng cao), G (ghi và xem lại trên thiết bị), M (dữ liệu phân tích, nhận dạng đối tượng). Profile nào cần cho đầu ghi khác hãng, phần mềm xem, AI.',
      h1: 'ONVIF Profile S, G, T, M khác nhau thế nào?',
      lead: 'Trả lời ngắn: "hỗ trợ ONVIF" chưa đủ – phải xem Profile. Profile S: xem luồng, PTZ, âm thanh cơ bản. Profile T: thay thế dần S, thêm H.265, sự kiện chuyển động / che camera, chỉnh hình ảnh. Profile G: ghi và tìm / xem lại bản ghi lưu trên thiết bị. Profile M: dữ liệu phân tích (người, xe, đối tượng). Camera và đầu ghi / phần mềm phải cùng hỗ trợ Profile của tính năng bạn cần.',
      secs: [
        { h: 'Các Profile thường gặp', ul: [
          'Profile S: luồng video (RTSP), PTZ, âm thanh, cấu hình cơ bản – mức tối thiểu để đầu ghi khác hãng xem được camera.',
          'Profile T: H.264 / H.265, luồng qua HTTPS, sự kiện (chuyển động, che camera), chỉnh hình ảnh (độ sáng, ngày / đêm) – nên chọn cho camera mới.',
          'Profile G: thiết bị có lưu trữ (thẻ nhớ, ổ cứng) cho phép tìm và phát lại bản ghi qua ONVIF.',
          'Profile M: siêu dữ liệu và sự kiện phân tích – phân loại người / xe, đếm, dùng cho hệ thống AI.',
          'Profile A, C, D: kiểm soát ra vào (cửa, thẻ) – không liên quan xem camera.'] },
        { h: 'Chọn thiết bị theo nhu cầu', ol: [
          'Chỉ cần xem và ghi trên đầu ghi khác hãng: camera Profile S hoặc T.',
          'Muốn đầu ghi nhận cảnh báo chuyển động của camera: Profile T (hoặc S có sự kiện).',
          'Muốn xem lại bản ghi trên thẻ nhớ camera từ phần mềm khác: Profile G.',
          'Muốn đưa nhận dạng người / xe của camera sang hệ thống khác: Profile M.',
          'Kiểm tra trên trang conformance của ONVIF theo đúng mã sản phẩm, không chỉ dựa vào tờ rơi.'] },
        { h: 'Lưu ý thực tế', ul: [
          'Nhiều hãng phải bật ONVIF và tạo tài khoản ONVIF riêng trong cài đặt mạng.',
          'Tính năng thông minh độc quyền (vượt hàng rào, đếm người) thường chỉ đầy đủ khi dùng đầu ghi cùng hãng.',
          'ONVIF dùng giờ trong xác thực – giờ camera lệch nhiều có thể bị từ chối.'] },
      ],
      app: 'tCamKit dùng ONVIF chuẩn: lấy đường dẫn luồng (GetStreamUri), dò kênh, điều khiển PTZ và vị trí đặt trước, nhận sự kiện qua PullPoint, đọc thông tin và giờ thiết bị cho kiểm tra sức khoẻ; tự xử lý giờ camera lệch. Thiết bị chưa bật ONVIF vẫn xem được qua RTSP theo mẫu đường dẫn của hãng.',
      faq: [
        ['Camera có ONVIF có chắc gắn được đầu ghi khác hãng không?', 'Thường xem được hình (Profile S / T), nhưng sự kiện thông minh và xem lại có thể thiếu – kiểm tra Profile và thử trước.'],
        ['Profile S có bị bỏ không?', 'Profile T được xem là bản kế tiếp; nhiều thiết bị mới hỗ trợ cả hai. Chọn T cho thiết bị mới.'],
        ['RTSP và ONVIF khác gì?', 'RTSP là giao thức truyền luồng; ONVIF là bộ chuẩn để tìm, cấu hình, lấy đường dẫn RTSP, PTZ, sự kiện.'],
      ],
    },
    en: {
      slug: 'onvif-profile-s-g-t-m-differences', name: 'ONVIF Profile S, G, T and M: what is the difference? Choosing compatible cameras and NVRs',
      title: 'ONVIF Profile S, G, T and M: what is the difference? Choosing compatible multi-brand cameras and NVRs | tCamKit',
      desc: 'ONVIF Profile S (streaming, PTZ), T (H.265, events, advanced imaging), G (on-device recording and playback), M (analytics metadata, object classification). Which profile you need for mixed-brand NVRs, viewers and AI.',
      h1: 'ONVIF Profile S, G, T and M: what is the difference?',
      lead: 'Short answer: "ONVIF support" is not enough – check the Profile. Profile S: streaming, PTZ, basic audio. Profile T: gradually replacing S, adds H.265, motion / tampering events and imaging settings. Profile G: recording and searching / playing back footage stored on the device. Profile M: analytics metadata (people, vehicles, objects). The camera and the NVR / software must both support the profile for the feature you need.',
      secs: [
        { h: 'Common profiles', ul: [
          'Profile S: video streaming (RTSP), PTZ, audio, basic configuration – the minimum for a third-party NVR to show the camera.',
          'Profile T: H.264 / H.265, HTTPS streaming, events (motion, tampering), imaging (brightness, day / night) – the one to choose for new cameras.',
          'Profile G: devices with storage (SD card, disk) let you search and play back recordings over ONVIF.',
          'Profile M: metadata and analytics events – person / vehicle classification, counting, for AI systems.',
          'Profiles A, C, D: access control (doors, cards) – unrelated to viewing.'] },
        { h: 'Choose by need', ol: [
          'Just view and record on another brand’s NVR: camera with Profile S or T.',
          'NVR should receive the camera’s motion alerts: Profile T (or S with events).',
          'Play back the camera’s SD-card recordings from other software: Profile G.',
          'Send the camera’s person / vehicle detection to another system: Profile M.',
          'Check the ONVIF conformant products list for the exact model, not just the brochure.'] },
        { h: 'Practical notes', ul: [
          'Many brands need ONVIF enabled and a separate ONVIF account in the network settings.',
          'Proprietary smart features (line crossing, people counting) are often complete only with the same brand’s NVR.',
          'ONVIF uses time in authentication – a badly skewed camera clock can be rejected.'] },
      ],
      app: 'tCamKit uses standard ONVIF: stream URIs (GetStreamUri), channel detection, PTZ and presets, events via PullPoint, device info and time for health checks; camera clock skew is handled automatically. Devices without ONVIF still work over RTSP using the brand’s URL pattern.',
      faq: [
        ['Will any ONVIF camera work with another brand’s NVR?', 'Video usually works (Profile S / T), but smart events and playback may be missing – check the profile and test first.'],
        ['Is Profile S being retired?', 'Profile T is considered its successor; many new devices support both. Choose T for new equipment.'],
        ['What is the difference between RTSP and ONVIF?', 'RTSP is the streaming protocol; ONVIF is the standard suite to discover, configure, get RTSP URLs, PTZ and events.'],
      ],
    },
  },
  {
    id: 'maintenance', topic: 'an-toan', icon: 'list', date: '2026-12-29', tools: [], related: ['nvr-health', 'firmware', 'ntp-time'],
    vi: {
      slug: 'bao-tri-he-thong-camera-dinh-ky-checklist', name: 'Bảo trì hệ thống camera định kỳ: checklist hằng tháng, quý, năm',
      title: 'Bảo trì hệ thống camera định kỳ: checklist hằng tháng, hằng quý, hằng năm cho gia đình, cửa hàng | tCamKit',
      desc: 'Checklist bảo trì camera giám sát: kiểm tra bản ghi và ổ cứng hằng tháng, giờ hệ thống, ống kính, dây và nguồn hằng quý, firmware, mật khẩu, UPS hằng năm – để không phát hiện mất bản ghi khi cần nhất.',
      h1: 'Bảo trì hệ thống camera định kỳ',
      lead: 'Trả lời ngắn: lỗi thường gặp nhất của hệ thống camera là "tưởng đang ghi mà không ghi" – ổ cứng hỏng, kênh mất kết nối, giờ lệch. Mỗi tháng nên mở xem lại một đoạn của từng camera và kiểm tra tình trạng ổ cứng; mỗi quý lau ống kính, kiểm tra dây, nguồn, giờ; mỗi năm cập nhật firmware, đổi mật khẩu, kiểm tra pin UPS.',
      secs: [
        { h: 'Hằng tháng (10 phút)', ol: [
          'Xem lại một đoạn của từng camera ở ngày gần nhất – có hình, đúng giờ, không có khoảng trống lạ.',
          'Kiểm tra trạng thái ổ cứng đầu ghi (Bình thường / Lỗi) và số ngày lưu còn đủ.',
          'Kiểm tra kênh nào báo mất kết nối, mất hình.',
          'Thử nhận một cảnh báo (chuyển động / người) xem còn hoạt động.'] },
        { h: 'Hằng quý', ol: [
          'Lau ống kính, vòm che (bụi, mạng nhện làm hồng ngoại loá ban đêm).',
          'Kiểm tra giờ đầu ghi / camera, bật đồng bộ NTP.',
          'Kiểm tra dây, đầu nối ngoài trời, nguồn PoE, nhiệt độ tủ đầu ghi.',
          'Xem ban đêm từng camera: đèn hồng ngoại, độ rõ.'] },
        { h: 'Hằng năm', ol: [
          'Cập nhật firmware từ trang chính thức của hãng (sao lưu cấu hình trước).',
          'Đổi mật khẩu quản trị, rà soát tài khoản người dùng, xoá tài khoản không còn dùng.',
          'Kiểm tra pin UPS, thời gian lưu điện thực tế.',
          'Đánh giá lại góc lắp: cây mọc, biển hiệu mới che khuất.',
          'Lập lại biên bản tình trạng hệ thống (ảnh từng kênh, số ngày lưu).'] },
      ],
      app: 'tCamKit giúp tự động phần lớn checklist: Sức khoẻ & bàn giao đọc tình trạng ổ cứng, giờ lệch, kênh mất kết nối, firmware cũ (chỉ đọc, qua API chính thức / ONVIF) và tạo báo cáo HTML có ảnh từng kênh, không chứa mật khẩu; tCam Gateway tự kiểm tra sức khoẻ mỗi 6 giờ và báo Telegram khi có vấn đề mới; tRec cho thấy khoảng trống bản ghi ngay trên thanh thời gian.',
      faq: [
        ['Bao lâu nên thay ổ cứng đầu ghi?', 'Ổ chuyên dụng giám sát thường dùng 3 – 5 năm; thay sớm khi báo lỗi, có khoảng trống bản ghi hoặc tiếng kêu lạ.'],
        ['Có cần khởi động lại đầu ghi định kỳ không?', 'Không bắt buộc; nhiều đầu ghi có lịch tự khởi động lại hằng tuần – có thể bật nếu thiết bị hay treo.'],
        ['Kiểm tra camera ban đêm thế nào cho nhanh?', 'Xem lại một đoạn lúc 2 – 3 giờ sáng của từng camera thay vì phải ra hiện trường.'],
      ],
    },
    en: {
      slug: 'cctv-system-maintenance-checklist', name: 'CCTV system maintenance: monthly, quarterly and yearly checklist',
      title: 'CCTV system maintenance: monthly, quarterly and yearly checklist for homes and shops | tCamKit',
      desc: 'CCTV maintenance checklist: check recordings and disks monthly; system time, lenses, cables and power quarterly; firmware, passwords and UPS yearly – so you don’t discover missing footage when you need it most.',
      h1: 'CCTV system maintenance checklist',
      lead: 'Short answer: the most common CCTV failure is "we thought it was recording but it wasn’t" – a failed disk, a disconnected channel, a skewed clock. Every month play back a clip from each camera and check the disk status; every quarter clean lenses and check cables, power and time; every year update firmware, change passwords and test the UPS battery.',
      secs: [
        { h: 'Monthly (10 minutes)', ol: [
          'Play back a clip from each camera on a recent day – picture present, correct time, no odd gaps.',
          'Check the NVR disk status (Normal / Error) and that retention days are still enough.',
          'Check which channels report disconnection or video loss.',
          'Trigger one alert (motion / person) to confirm it still works.'] },
        { h: 'Quarterly', ol: [
          'Clean lenses and domes (dust and cobwebs cause infrared glare at night).',
          'Check NVR / camera time and enable NTP sync.',
          'Check cables, outdoor connectors, PoE power and NVR cabinet temperature.',
          'Review each camera at night: IR illuminators and clarity.'] },
        { h: 'Yearly', ol: [
          'Update firmware from the vendor’s official site (back up the configuration first).',
          'Change admin passwords, review user accounts, remove unused ones.',
          'Test the UPS battery and real runtime.',
          'Re-check camera angles: grown trees or new signs blocking the view.',
          'Redo a system status report (snapshot per channel, retention days).'] },
      ],
      app: 'tCamKit automates most of the checklist: Health & handover reads disk status, clock skew, disconnected channels and old firmware (read-only, official APIs / ONVIF) and produces an HTML report with a snapshot per channel and no passwords; tCam Gateway runs a health check every 6 hours and sends a Telegram alert on new problems; tRec shows recording gaps right on the timeline.',
      faq: [
        ['How often should NVR disks be replaced?', 'Surveillance drives usually last 3–5 years; replace earlier on errors, recording gaps or unusual noise.'],
        ['Should the NVR be rebooted regularly?', 'Not required; many NVRs offer a weekly auto-reboot – enable it if the device tends to hang.'],
        ['How can I check cameras at night quickly?', 'Play back a clip around 2–3 a.m. from each camera instead of going on site.'],
      ],
    },
  },
  {
    id: 'record-mode', topic: 'ghi-hinh', icon: 'hard-drive', date: '2026-12-29', tools: ['tinh-o-cung-camera'], related: ['storage', 'pre-event', 'auto-record'],
    vi: {
      slug: 'ghi-lien-tuc-hay-ghi-theo-chuyen-dong', name: 'Ghi liên tục, theo lịch hay theo chuyển động: chọn kiểu ghi nào?',
      title: 'Ghi liên tục, theo lịch hay theo chuyển động: so sánh dung lượng, rủi ro mất hình, cách chọn | tCamKit',
      desc: 'So sánh 4 kiểu ghi camera: liên tục 24/7 (4MP H.265 ≈ 43 GB / ngày ở 4 Mbps), theo lịch, theo chuyển động và theo cảnh báo AI của camera – tiết kiệm ổ cứng bao nhiêu, rủi ro bỏ sót và cách kết hợp an toàn.',
      h1: 'Ghi liên tục, theo lịch hay theo chuyển động?',
      lead: 'Trả lời ngắn: ghi liên tục an toàn nhất nhưng tốn ổ nhất (luồng 4 Mbps ≈ 43 GB mỗi ngày). Ghi theo chuyển động tiết kiệm 50 – 80 % ổ nhưng có thể bỏ sót khi phát hiện không nhạy hoặc thiếu vài giây đầu. Cách cân bằng phổ biến: ghi liên tục ở cửa ra vào, quầy tiền; ghi theo chuyển động (có ghi trước sự kiện 5 – 10 giây) ở các góc ít quan trọng; ghi theo lịch cho giờ đóng cửa.',
      secs: [
        { h: '4 kiểu ghi', ul: [
          'Liên tục 24/7: không bỏ sót, dễ tra cứu; tốn ổ nhất.',
          'Theo lịch: chỉ ghi giờ cần (VD ngoài giờ làm việc) – hợp văn phòng.',
          'Theo chuyển động (phân tích hình): tiết kiệm, nhưng lá cây, đèn xe gây ghi thừa; phát hiện kém thì bỏ sót.',
          'Theo cảnh báo của camera (người / xe, vượt hàng rào): ít ghi nhầm hơn chuyển động thường, cần camera có AI.'] },
        { h: 'Dung lượng tham khảo (một camera)', ul: [
          '2 Mbps (1080p H.265): ≈ 21,6 GB / ngày ghi liên tục.',
          '4 Mbps (4MP H.265): ≈ 43 GB / ngày ghi liên tục.',
          'Ghi theo chuyển động: thường 20 – 50 % con số trên, tuỳ độ đông người.'] },
        { h: 'Kết hợp an toàn', ol: [
          'Camera quan trọng (cửa, quầy tiền, kho): ghi liên tục.',
          'Camera phụ: ghi theo chuyển động / cảnh báo, bật ghi trước sự kiện 5 – 10 giây và ghi tiếp sau sự kiện 30 – 60 giây.',
          'Đặt số ngày lưu tối thiểu (VD 30 ngày) và kiểm tra lại sau một tuần chạy thực tế.',
          'Định kỳ xem lại khoảng trống bản ghi để chắc kiểu ghi đang hoạt động đúng.'] },
      ],
      app: 'tCam Gateway hỗ trợ cả bốn kiểu cho từng kênh: --record always / schedule (VD "1-5 08:00-18:00") / motion, ghi trước sự kiện --pre 10, và --source camera để ghi theo cảnh báo người / xe của chính camera; tự xoá bản ghi cũ theo số ngày hoặc % ổ. Trong tLive có tự ghi khi camera báo người / xe. Công cụ tính ổ cứng trên web ước lượng dung lượng theo kiểu ghi.',
      faq: [
        ['Ghi theo chuyển động có bị mất vài giây đầu không?', 'Có thể – bật ghi trước sự kiện (pre-record) để bản ghi bắt đầu trước lúc phát hiện vài giây.'],
        ['Ghi liên tục có làm ổ cứng nhanh hỏng hơn không?', 'Ổ chuyên dụng giám sát được thiết kế ghi 24/7; ghi liên tục không đáng lo nếu dùng đúng loại ổ.'],
        ['Nên chọn số ngày lưu bao nhiêu?', 'Cửa hàng, văn phòng thường 15 – 30 ngày; nơi có yêu cầu riêng theo ngành / hợp đồng thì theo quy định đó.'],
      ],
    },
    en: {
      slug: 'continuous-vs-motion-vs-scheduled-recording', name: 'Continuous, scheduled or motion recording: which mode to choose?',
      title: 'Continuous, scheduled or motion recording: storage, risk of missing footage and how to choose | tCamKit',
      desc: 'Compare 4 camera recording modes: continuous 24/7 (4MP H.265 ≈ 43 GB per day at 4 Mbps), scheduled, motion and camera AI alerts – how much disk you save, the risk of missing events and how to combine them safely.',
      h1: 'Continuous, scheduled or motion recording?',
      lead: 'Short answer: continuous recording is safest but uses the most disk (a 4 Mbps stream ≈ 43 GB per day). Motion recording saves 50–80 % of disk but can miss events when detection is weak or lose the first seconds. A common balance: continuous at entrances and tills; motion recording (with 5–10 s pre-record) on less important views; scheduled recording for closed hours.',
      secs: [
        { h: '4 recording modes', ul: [
          'Continuous 24/7: nothing missed, easy to search; uses the most disk.',
          'Scheduled: records only the hours you need (e.g. outside business hours) – good for offices.',
          'Motion (image analysis): saves space, but leaves and headlights cause extra recording; weak detection misses events.',
          'Camera alerts (person / vehicle, line crossing): fewer false recordings than plain motion, needs an AI camera.'] },
        { h: 'Storage per camera (reference)', ul: [
          '2 Mbps (1080p H.265): ≈ 21.6 GB per day continuous.',
          '4 Mbps (4MP H.265): ≈ 43 GB per day continuous.',
          'Motion recording: typically 20–50 % of that, depending on activity.'] },
        { h: 'Combine safely', ol: [
          'Important cameras (entrance, till, storeroom): continuous.',
          'Secondary cameras: motion / alert recording with 5–10 s pre-record and 30–60 s post-record.',
          'Set a minimum retention (e.g. 30 days) and re-check after a week of real use.',
          'Periodically review recording gaps to confirm the mode works as intended.'] },
      ],
      app: 'tCam Gateway supports all four per channel: --record always / schedule (e.g. "1-5 08:00-18:00") / motion, pre-record --pre 10, and --source camera to record on the camera’s own person / vehicle alerts; old recordings are deleted by days or disk %. tLive can auto-record when a camera reports people / vehicles. The web storage calculator estimates disk use by mode.',
      faq: [
        ['Does motion recording lose the first seconds?', 'It can – enable pre-record so the recording starts a few seconds before detection.'],
        ['Does continuous recording wear disks out faster?', 'Surveillance drives are designed for 24/7 writing; continuous recording is fine with the right drive.'],
        ['How many days should I keep?', 'Shops and offices typically 15–30 days; follow industry or contract requirements where they apply.'],
      ],
    },
  },
  {
    id: 'recording-gaps', topic: 'ghi-hinh', icon: 'history', date: '2026-12-29', tools: [], related: ['nvr-health', 'hdd-choice', 'ups'],
    vi: {
      slug: 'ban-ghi-camera-bi-mat-doan-nguyen-nhan', name: 'Bản ghi camera bị mất đoạn, có khoảng trống: nguyên nhân và cách kiểm tra',
      title: 'Bản ghi camera bị mất đoạn, có khoảng trống: 8 nguyên nhân (ổ cứng, mạng, mất điện, ghi theo chuyển động…) và cách kiểm tra | tCamKit',
      desc: 'Xem lại thì thiếu vài phút / vài giờ? Nguyên nhân thường là ổ cứng lỗi hoặc đầy, camera mất kết nối, mất điện, kiểu ghi theo chuyển động / lịch, giờ bị chỉnh, đầu ghi quá tải. Cách tìm đúng nguyên nhân.',
      h1: 'Bản ghi camera bị mất đoạn: nguyên nhân và cách kiểm tra',
      lead: 'Trả lời ngắn: khoảng trống trong bản ghi gần như luôn do một trong tám nguyên nhân – kiểu ghi theo chuyển động / lịch (không phải lỗi), camera mất kết nối với đầu ghi, mất điện, ổ cứng lỗi hoặc ghi đè vì đầy, đầu ghi khởi động lại / treo, giờ hệ thống bị chỉnh nhảy, băng thông đầu ghi quá tải, hoặc thẻ nhớ camera hỏng. Xem nhật ký đầu ghi đúng thời điểm có khoảng trống là cách nhanh nhất để biết nguyên nhân.',
      secs: [
        { h: '8 nguyên nhân thường gặp', ol: [
          'Kiểu ghi theo chuyển động / theo lịch: khoảng trống là bình thường khi không có chuyển động / ngoài lịch.',
          'Camera mất kết nối (dây, switch PoE, wifi, camera khởi động lại).',
          'Mất điện đầu ghi / switch, không có UPS.',
          'Ổ cứng lỗi, có sector hỏng, hoặc bị tháo ra.',
          'Ổ đầy và ghi đè – đoạn cũ bị xoá sớm hơn mong đợi (bitrate cao hơn tính toán).',
          'Đầu ghi treo / tự khởi động lại (nhiệt độ cao, firmware lỗi).',
          'Giờ hệ thống bị chỉnh nhảy (đổi giờ tay, NTP sai) làm đoạn ghi nằm sai chỗ trên thanh thời gian.',
          'Băng thông vào đầu ghi vượt giới hạn khi thêm camera độ phân giải cao.'] },
        { h: 'Cách kiểm tra', ol: [
          'Ghi lại chính xác giờ bắt đầu và kết thúc khoảng trống, kênh nào bị.',
          'Mở nhật ký (log) đầu ghi đúng thời điểm: mất kết nối camera, lỗi ổ cứng, mất điện, khởi động lại.',
          'Nhiều kênh cùng mất một lúc → đầu ghi / nguồn / ổ cứng; một kênh → camera / dây của kênh đó.',
          'Kiểm tra tình trạng ổ cứng và số ngày thực lưu so với thiết lập.',
          'Kiểm tra kiểu ghi và lịch ghi của kênh.'] },
        { h: 'Phòng ngừa', ul: [
          'UPS cho đầu ghi và switch PoE.',
          'Ổ cứng chuyên dụng giám sát, theo dõi tình trạng định kỳ.',
          'Đồng bộ giờ NTP; không chỉnh giờ tay trên đầu ghi đang ghi.',
          'Bật cảnh báo "mất kết nối camera" / "lỗi ổ cứng" gửi về điện thoại.'] },
      ],
      app: 'tRec của tCamKit hiện mỗi camera một hàng trên thanh thời gian 24 giờ – khoảng trống thấy ngay, vạch đỏ là cảnh báo do camera phát hiện; Sức khoẻ & bàn giao đọc tình trạng ổ cứng, giờ lệch và kênh mất kết nối của đầu ghi (chỉ đọc). Khi tCamKit / tCam Gateway tự ghi, đoạn ghi dạng MP4 phân mảnh không hỏng khi mất điện, ffmpeg rớt mạng hay treo được tự chạy lại.',
      faq: [
        ['Mất đoạn ghi có khôi phục được không?', 'Nếu đầu ghi không ghi (mất kết nối, mất điện) thì không có dữ liệu để khôi phục; ổ hỏng thì có thể nhờ dịch vụ cứu dữ liệu nhưng tốn kém.'],
        ['Vì sao chỉ giữ được ít ngày hơn tính toán?', 'Bitrate thực cao hơn cài đặt (ban đêm nhiễu, cảnh nhiều chuyển động) hoặc ổ có phân vùng hỏng – đo bitrate thật và kiểm tra ổ.'],
        ['Khoảng trống đúng vào giờ đổi giờ hệ thống thì sao?', 'Đoạn ghi có thể nằm sai vị trí trên thanh thời gian chứ không mất – tìm ở ngày / giờ lân cận.'],
      ],
    },
    en: {
      slug: 'camera-recording-gaps-missing-footage-causes', name: 'Camera recordings have gaps: causes and how to check',
      title: 'Camera recordings have gaps or missing footage: 8 causes (disk, network, power, motion mode…) and how to check | tCamKit',
      desc: 'Playback missing minutes or hours? Usually a failing or full disk, camera disconnection, power loss, motion / scheduled recording, clock changes or an overloaded NVR. How to find the real cause.',
      h1: 'Camera recordings have gaps: causes and how to check',
      lead: 'Short answer: recording gaps almost always come from one of eight causes – motion / scheduled recording (not a fault), camera disconnected from the NVR, power loss, a failing disk or overwrite because it is full, the NVR rebooting / hanging, the system clock jumping, NVR bandwidth overload, or a failed camera SD card. Reading the NVR log at the exact time of the gap is the fastest way to find out which.',
      secs: [
        { h: '8 common causes', ol: [
          'Motion / scheduled recording: gaps are normal with no motion / outside the schedule.',
          'Camera disconnected (cable, PoE switch, Wi-Fi, camera reboot).',
          'Power loss at the NVR / switch without a UPS.',
          'Disk failing, bad sectors, or removed.',
          'Disk full and overwriting – old footage deleted sooner than expected (higher bitrate than planned).',
          'NVR hanging / rebooting (overheating, faulty firmware).',
          'System clock jumped (manual change, wrong NTP) so segments sit in the wrong place on the timeline.',
          'Incoming bandwidth over the NVR limit after adding high-resolution cameras.'] },
        { h: 'How to check', ol: [
          'Note the exact start and end of the gap and which channels.',
          'Open the NVR log at that time: camera disconnection, disk errors, power loss, reboot.',
          'Many channels at once → NVR / power / disk; one channel → that camera / cable.',
          'Check disk status and real retention days against the setting.',
          'Check the channel’s recording mode and schedule.'] },
        { h: 'Prevention', ul: [
          'UPS for the NVR and PoE switch.',
          'Surveillance-grade disks, checked regularly.',
          'NTP time sync; never change the clock manually on a recording NVR.',
          'Enable "camera disconnected" / "disk error" alerts to your phone.'] },
      ],
      app: 'tCamKit tRec shows each camera as a row on a 24-hour timeline – gaps are visible at a glance and red ticks are camera-detected alerts; Health & handover reads the NVR disk status, clock skew and disconnected channels (read-only). When tCamKit / tCam Gateway records, segments are fragmented MP4 that survive power loss, and ffmpeg is restarted automatically after network drops or stalls.',
      faq: [
        ['Can missing footage be recovered?', 'If the NVR was not recording (disconnection, power loss) there is no data; for a failed disk a data recovery service may help but is costly.'],
        ['Why are fewer days kept than planned?', 'The real bitrate is higher than configured (night noise, busy scenes) or the disk has bad areas – measure the real bitrate and check the disk.'],
        ['What if the gap is exactly when the clock was changed?', 'The footage may just be in the wrong place on the timeline rather than lost – look at nearby hours / days.'],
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
