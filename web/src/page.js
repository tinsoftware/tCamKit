// tCamKit web – trang HTML dựng sẵn (SEO): trang chủ + trang riêng từng công cụ, tiếng Việt (/) và tiếng Anh (/en).
// Công cụ chạy hoàn toàn trên trình duyệt (public/js/*.js) – file của người dùng không gửi lên máy chủ.
// Khuôn theo web/src/page.js của tVideoAuto (thanh đầu, sáng / tối, phông hệ sinh thái, JSON-LD, Hỏi đáp, khu vực chèn <!--z:…-->).
import { ic } from './icons.js';
import { BRANDS, buildUrl } from '../public/js/cam-core.js';
import { CAM_FAQ, CAM_TIPS, CAM_LINES, affLinks } from './guides.js';
import { ARTICLES, ARTICLE_HUB, TOPICS, artPath, articleById, topicById, topicPath } from './articles.js';

export const SITE = 'https://tcamkit.tinsoftware.net';
export const INTRO_URL = 'https://tinsoftware.net/app/tcamkit';
export const INTRO_URL_EN = 'https://tinsoftware.net/en/app/tcamkit';
export const DOWNLOAD_URL = 'https://github.com/tinsoftware/tCamKit-releases/releases/latest';

/** công cụ: slug (giống nhau ở /vi và /en), biểu tượng, file JS, nội dung từng ngôn ngữ */
export const TOOLS = [
  {
    slug: 'tao-link-rtsp', icon: 'link', js: 'rtsp',
    vi: {
      name: 'Tạo link RTSP camera',
      title: 'Tạo link RTSP camera Hikvision, Dahua, KBVision, Imou, Ezviz, Tapo… | tCamKit',
      desc: 'Tạo đường dẫn RTSP xem camera bằng VLC, NVR, phần mềm giám sát: chọn hãng (Hikvision, Dahua, KBVision, Imou, Ezviz, Tapo, Uniview, Reolink, XMeye, Yoosee…), nhập IP, kênh, tài khoản – có luồng chính và luồng phụ. Miễn phí, chạy trên trình duyệt.',
      h1: 'Tạo link RTSP camera theo hãng',
      lead: 'Chọn hãng camera hoặc đầu ghi, nhập địa chỉ IP, kênh và tài khoản – nhận ngay đường dẫn RTSP luồng chính (nét) và luồng phụ (nhẹ) để mở bằng VLC, tCamKit hay phần mềm ghi hình.',
      steps: ['Chọn hãng camera / đầu ghi.', 'Nhập địa chỉ IP trong mạng nội bộ (xem trong app của hãng hoặc trang quản trị router), kênh (đầu ghi: số thứ tự camera).', 'Nhập tài khoản, mật khẩu – mật khẩu chỉ dùng để ghép đường dẫn, không gửi đi đâu.', 'Bấm Sao chép rồi dán vào VLC (Media › Open Network Stream) hoặc tCamKit.'],
      faq: [
        ['RTSP là gì?', 'RTSP (Real Time Streaming Protocol) là giao thức gần như mọi camera IP và đầu ghi hỗ trợ để phát hình trực tiếp, thường ở cổng 554. Có đường dẫn RTSP là xem được camera bằng VLC, NVR hãng khác hoặc tCamKit mà không cần app của hãng.'],
        ['Luồng chính và luồng phụ khác gì?', 'Luồng chính (main stream) là độ phân giải đầy đủ để ghi hình, xem toàn màn hình. Luồng phụ (sub stream) độ phân giải thấp, nhẹ – dùng khi xem nhiều camera cùng lúc hoặc mạng chậm.'],
        ['Mở link RTSP bị lỗi 401?', 'Sai tài khoản hoặc mật khẩu. Camera Ezviz dùng mã xác minh trên tem, Imou dùng mã an toàn (Safety Code), Tapo cần tạo Tài khoản camera trong app Tapo.'],
        ['Xem RTSP từ ngoài mạng được không?', 'RTSP chỉ chạy trong mạng nội bộ nếu không mở cổng trên router. Mở cổng ra Internet rất dễ bị dò mật khẩu – nên dùng VPN hoặc app của hãng khi ở xa.'],
      ],
      cta: 'tCamKit bản máy tính: xem nhiều camera mọi hãng trên một lưới, tự dò camera trong mạng (ONVIF), ghi hình, chụp ảnh.',
    },
    en: {
      name: 'RTSP URL generator',
      title: 'RTSP URL generator for Hikvision, Dahua, Reolink, Tapo, Uniview, Axis… | tCamKit',
      desc: 'Build the RTSP URL of your IP camera or NVR for VLC, NVRs and video management software: pick the brand, enter IP, channel and login – main and sub stream. Free, runs in your browser.',
      h1: 'RTSP URL generator for IP cameras',
      lead: 'Pick the camera / NVR brand, enter the IP address, channel and login, and get the main (full quality) and sub (light) RTSP stream URLs for VLC, tCamKit or any recorder.',
      steps: ['Choose the camera / NVR brand.', 'Enter the local IP address and the channel (NVR: camera number).', 'Enter the username and password – used only to build the URL, never sent anywhere.', 'Click Copy and paste into VLC (Media › Open Network Stream) or tCamKit.'],
      faq: [
        ['What is RTSP?', 'RTSP (Real Time Streaming Protocol) is the live streaming protocol supported by almost every IP camera and NVR, usually on port 554. With the RTSP URL you can watch a camera in VLC, another NVR or tCamKit without the vendor app.'],
        ['Main stream vs sub stream?', 'The main stream is full resolution for recording and full screen. The sub stream is low resolution and light – for multi-camera grids or slow networks.'],
        ['RTSP returns 401?', 'Wrong username or password. Ezviz uses the verification code on the label, Imou the Safety Code, Tapo needs a Camera Account created in the Tapo app.'],
        ['Can I watch RTSP from outside?', 'Only on the local network unless you forward ports. Exposing cameras to the Internet invites password attacks – use a VPN or the vendor app remotely.'],
      ],
      cta: 'tCamKit for desktop: a multi-brand camera grid, ONVIF network discovery, recording and snapshots.',
    },
  },
  {
    slug: 'tinh-o-cung-camera', icon: 'hard-drive', js: 'storage',
    vi: {
      name: 'Tính dung lượng ổ cứng camera',
      title: 'Tính dung lượng ổ cứng camera, đầu ghi lưu được bao nhiêu ngày | tCamKit',
      desc: 'Tính ổ cứng cần cho đầu ghi camera theo số camera, độ phân giải (1080p, 2K, 4K), chuẩn nén H.264 / H.265 / H.265+, FPS, số ngày lưu – hoặc ổ 1, 2, 4, 8 TB lưu được bao nhiêu ngày. Miễn phí.',
      h1: 'Tính dung lượng ổ cứng ghi hình camera',
      lead: 'Nhập số camera, độ phân giải, chuẩn nén, số khung hình / giây và số ngày cần lưu – biết ngay cần ổ bao nhiêu TB, hoặc ổ đang có lưu được bao nhiêu ngày.',
      steps: ['Chọn độ phân giải và chuẩn nén đang cài trên đầu ghi (xem trong Cấu hình › Ghi hình / Mã hóa).', 'Nhập số khung hình / giây, số camera, số giờ ghi mỗi ngày.', 'Ghi theo chuyển động: giảm % thời gian có ghi (thường 30–60%).', 'Đọc dung lượng cần và cỡ ổ gợi ý; hoặc nhập cỡ ổ đang có để biết số ngày lưu.'],
      faq: [
        ['Camera 1080p ghi 1 ngày tốn bao nhiêu?', 'Khoảng 10–22 GB / ngày mỗi camera với H.264 25 khung hình / giây; H.265 giảm gần một nửa, H.265+ còn khoảng 1/3. Cảnh nhiều chuyển động, ban đêm nhiễu thì tốn hơn.'],
        ['H.265+ là gì?', 'H.265+ (Hikvision) / Smart H.265 (Dahua) là chế độ nén thông minh: phần nền đứng yên được nén mạnh, giảm dung lượng thêm 30–50% so với H.265 thường.'],
        ['Vì sao đầu ghi lưu ít ngày hơn kết quả?', 'Bitrate thực tế phụ thuộc cảnh quay. Xem bitrate đang dùng trên đầu ghi (Cấu hình › Mã hóa) và nhập vào ô Bitrate tự nhập để tính sát hơn.'],
      ],
      cta: 'tCamKit bản máy tính có cùng công cụ, kèm kiểm tra luồng thật (độ phân giải, FPS, chuẩn nén) của từng camera.',
    },
    en: {
      name: 'CCTV storage calculator',
      title: 'CCTV / NVR storage calculator – how many days a hard drive records | tCamKit',
      desc: 'Calculate the hard drive needed for an NVR / DVR by number of cameras, resolution (1080p, 2K, 4K), codec (H.264, H.265, H.265+), FPS and retention days – or how many days 1, 2, 4, 8 TB records. Free.',
      h1: 'CCTV storage calculator',
      lead: 'Enter cameras, resolution, codec, frames per second and retention days to see the hard drive size you need – or how many days your drive keeps.',
      steps: ['Pick the resolution and codec configured on the recorder.', 'Enter FPS, number of cameras and recording hours per day.', 'Motion-only recording: lower the % of time recorded (often 30–60%).', 'Read the storage needed and suggested drive, or enter your drive size to get retention days.'],
      faq: [
        ['How much does a 1080p camera use per day?', 'About 10–22 GB per day per camera with H.264 at 25 fps; H.265 roughly halves it and H.265+ cuts it to about a third. Busy scenes and noisy night images need more.'],
        ['What is H.265+?', 'H.265+ (Hikvision) / Smart H.265 (Dahua) compresses the static background harder, saving another 30–50% over plain H.265.'],
        ['My NVR keeps fewer days than this?', 'Real bitrate depends on the scene. Check the bitrate on the recorder and type it into Custom bitrate for an exact figure.'],
      ],
      cta: 'tCamKit for desktop has the same calculator plus a live stream check (resolution, FPS, codec) for each camera.',
    },
  },
  {
    slug: 'kiem-tra-webcam', icon: 'webcam', js: 'webcam',
    vi: {
      name: 'Kiểm tra webcam',
      title: 'Kiểm tra webcam online – test camera laptop, camera USB, độ phân giải, FPS | tCamKit',
      desc: 'Kiểm tra webcam, camera laptop, camera USB ngay trên trình duyệt: xem hình, độ phân giải thật, số khung hình / giây, chọn camera, chụp ảnh. Không ghi lại, không gửi hình đi đâu.',
      h1: 'Kiểm tra webcam, camera USB online',
      lead: 'Bấm Bật camera, cho phép trình duyệt dùng camera – xem hình, độ phân giải thật và FPS. Hình chỉ hiện trên máy bạn, không ghi lại, không gửi lên mạng.',
      steps: ['Bấm Bật camera rồi bấm Cho phép khi trình duyệt hỏi.', 'Có nhiều camera thì chọn trong danh sách, chọn độ phân giải muốn thử.', 'Xem độ phân giải thật và FPS bên dưới hình.', 'Bấm Chụp ảnh để lưu một ảnh JPG, Tắt camera khi xong.'],
      faq: [
        ['Webcam không lên hình?', 'Kiểm tra đã bấm Cho phép, không có ứng dụng khác (Zoom, Teams, Zalo) đang giữ camera, và quyền Camera trong Cài đặt Windows › Quyền riêng tư đã bật.'],
        ['Vì sao độ phân giải thấp hơn quảng cáo?', 'Trình duyệt chỉ nhận độ phân giải camera hỗ trợ qua chuẩn UVC; một số camera chỉ đạt 1080p ở chuẩn nén MJPEG trong phần mềm riêng.'],
        ['Hình có bị lưu lại không?', 'Không. Trang này không ghi hình và không gửi hình đi đâu; ảnh chụp chỉ lưu khi bạn bấm Chụp ảnh.'],
      ],
      cta: 'Cần xem camera IP, đầu ghi? tCamKit bản máy tính xem nhiều camera mọi hãng trên một màn hình.',
    },
    en: {
      name: 'Webcam test',
      title: 'Webcam test online – check laptop & USB camera, resolution, FPS | tCamKit',
      desc: 'Test your webcam, laptop or USB camera in the browser: live image, real resolution, frames per second, camera picker and snapshot. Nothing is recorded or uploaded.',
      h1: 'Webcam & USB camera test',
      lead: 'Click Start camera and allow access – see the image, real resolution and FPS. The video stays on your computer, nothing is recorded or uploaded.',
      steps: ['Click Start camera and Allow when the browser asks.', 'With several cameras, pick one and the resolution to try.', 'Read the real resolution and FPS below the image.', 'Click Snapshot to save a JPG, Stop when done.'],
      faq: [
        ['No image?', 'Make sure you clicked Allow, no other app (Zoom, Teams…) holds the camera, and camera access is on in your OS privacy settings.'],
        ['Lower resolution than advertised?', 'Browsers only get what the camera offers over UVC; some cameras reach 1080p only with MJPEG in their own software.'],
        ['Is anything saved?', 'No. Nothing is recorded or uploaded; a picture is saved only when you click Snapshot.'],
      ],
      cta: 'Watching IP cameras or an NVR? tCamKit for desktop shows every brand on one screen.',
    },
  },
  {
    slug: 'chuyen-danh-sach-camera', icon: 'list', js: 'list',
    vi: {
      name: 'Chuyển danh sách camera',
      title: 'Xuất danh sách camera Dahua SmartPSS / KBiVMS sang link RTSP, M3U cho VLC | tCamKit',
      desc: 'Mở tệp xuất thiết bị của SmartPSS, DSS, KBiVMS (Dahua, KBVision), danh sách M3U hoặc CSV – nhận danh sách đường dẫn RTSP, tải M3U mở bằng VLC hoặc tệp nhập vào tCamKit. Chạy trên trình duyệt.',
      h1: 'Chuyển danh sách camera sang link RTSP',
      lead: 'Mở tệp xuất thiết bị (.xml) của SmartPSS / DSS / KBiVMS, hoặc M3U, CSV – xem từng thiết bị, đường dẫn RTSP, rồi tải M3U cho VLC hoặc tệp .tcc nhập vào tCamKit.',
      steps: ['Trong SmartPSS / KBiVMS: Thiết bị › Xuất (Export) ra tệp .xml; hoặc chuẩn bị tệp M3U / CSV (tên, đường dẫn).', 'Bấm Mở tệp danh sách (hoặc kéo thả tệp vào khung).', 'Xem danh sách: thiết bị có IP được tạo đường dẫn RTSP; thiết bị P2P (số sê-ri) cần nhập IP trong tCamKit.', 'Tải M3U (VLC) hoặc .tcc (tCamKit) – mật khẩu không kèm theo, nhập lại trong app.'],
      faq: [
        ['Vì sao không lấy được mật khẩu từ tệp Dahua?', 'Mật khẩu trong tệp xuất đã được phần mềm Dahua mã hóa riêng. tCamKit không giải mã – bạn nhập lại mật khẩu một lần trong app, app mã hóa và chỉ lưu trên máy bạn.'],
        ['Thiết bị P2P là gì?', 'Thiết bị thêm bằng số sê-ri (P2P / cloud) chỉ xem được qua máy chủ của hãng. Để xem bằng RTSP cần địa chỉ IP trong mạng nội bộ – dùng tScan của tCamKit để dò.'],
        ['Tệp có bị gửi lên mạng không?', 'Không. Tệp được đọc ngay trên trình duyệt của bạn.'],
      ],
      cta: 'tCamKit bản máy tính nhập thẳng tệp .xml của Dahua, nhắc nhập lại mật khẩu, rồi xem tất cả trên một lưới.',
    },
    en: {
      name: 'Camera list converter',
      title: 'Convert Dahua SmartPSS / DSS device export to RTSP URLs, M3U for VLC | tCamKit',
      desc: 'Open a SmartPSS / DSS (Dahua) device export, an M3U or a CSV and get the RTSP URL list, an M3U playlist for VLC or a file to import into tCamKit. Runs in your browser.',
      h1: 'Convert a camera list to RTSP URLs',
      lead: 'Open a SmartPSS / DSS device export (.xml), an M3U or a CSV – review each device and RTSP URL, then download an M3U for VLC or a .tcc for tCamKit.',
      steps: ['In SmartPSS / DSS: Devices › Export to an .xml file; or prepare an M3U / CSV (name, URL).', 'Click Open list file (or drop it on the box).', 'Devices with an IP get an RTSP URL; P2P devices (serial number) need their local IP in tCamKit.', 'Download M3U (VLC) or .tcc (tCamKit) – passwords are not included, enter them in the app.'],
      faq: [
        ['Why are Dahua passwords not imported?', 'They are encrypted by the Dahua software with its own key. tCamKit does not decrypt them – enter each password once in the app, which encrypts and keeps it on your computer only.'],
        ['What is a P2P device?', 'A device added by serial number (P2P / cloud) only streams through the vendor servers. RTSP needs its local IP – use tScan in tCamKit to find it.'],
        ['Is the file uploaded?', 'No. It is read in your browser.'],
      ],
      cta: 'tCamKit for desktop imports the Dahua .xml directly, asks for passwords once and shows everything on one grid.',
    },
  },
  {
    slug: 'tinh-khoang-cach-camera', icon: 'radar', js: 'dori',
    vi: {
      name: 'Tính khoảng cách nhận diện camera (DORI)',
      title: 'Tính khoảng cách camera nhận diện người (DORI, IEC 62676-4) theo độ phân giải và ống kính | tCamKit',
      desc: 'Nhập độ phân giải và ống kính (2,8 – 12 mm) để biết camera phát hiện, quan sát, nhận biết, nhận dạng người tới bao nhiêu mét theo chuẩn DORI IEC 62676-4.',
      h1: 'Tính khoảng cách nhận diện camera (DORI)',
      lead: 'Camera 4MP ống 2,8 mm nhận rõ mặt người ở bao xa? Chọn độ phân giải và ống kính – biết ngay khoảng cách phát hiện, quan sát, nhận biết, nhận dạng theo tiêu chuẩn IEC 62676-4.',
      steps: ['Chọn độ phân giải (số điểm ảnh ngang) của camera.', 'Chọn tiêu cự ống kính, hoặc nhập góc nhìn ngang ghi trong thông số camera.', 'Đọc bảng khoảng cách tối đa cho 4 mức DORI.', 'Nhập khoảng cách cần quan sát (VD cửa ra vào cách 6 m) để biết đạt mức nào.'],
      faq: [
        ['DORI là gì?', 'Bốn mức chi tiết theo IEC 62676-4: Phát hiện 25 điểm ảnh / mét, Quan sát 62,5, Nhận biết 125, Nhận dạng 250 điểm ảnh / mét.'],
        ['Góc nhìn tính thế nào khi chỉ biết tiêu cự?', 'Công cụ ước theo cảm biến 1/2,8" phổ biến: 2,8 mm ≈ 90°, 4 mm ≈ 70°, 6 mm ≈ 50°. Thông số hãng có góc nhìn thì nhập trực tiếp cho chính xác.'],
        ['Kết quả có đúng ban đêm không?', 'Tiêu chuẩn tính trong điều kiện tốt; ban đêm, nén mạnh, ống bẩn làm giảm chi tiết – nên để dư 20 – 30 %.'],
      ],
      cta: 'tCamKit bản máy tính đo độ phân giải và bitrate thật của từng luồng (Thông tin & chất lượng luồng) và phóng to số để kiểm tra mặt người ở cửa ra vào.',
    },
    en: {
      name: 'Camera identification distance (DORI)',
      title: 'Camera detection and identification distance calculator (DORI, IEC 62676-4) by resolution and lens | tCamKit',
      desc: 'Enter resolution and lens (2.8–12 mm) to see how far a camera detects, observes, recognises and identifies people under the DORI standard IEC 62676-4.',
      h1: 'Camera identification distance calculator (DORI)',
      lead: 'How far can a 4MP camera with a 2.8 mm lens identify a face? Pick resolution and lens to get detection, observation, recognition and identification distances per IEC 62676-4.',
      steps: ['Pick the camera resolution (horizontal pixels).', 'Pick the lens focal length, or type the horizontal field of view from the datasheet.', 'Read the maximum distance for the 4 DORI levels.', 'Enter the distance you need to cover (e.g. a door 6 m away) to see which level you get.'],
      faq: [
        ['What is DORI?', 'Four detail levels from IEC 62676-4: Detection 25 pixels per metre, Observation 62.5, Recognition 125, Identification 250 pixels per metre.'],
        ['How is the field of view estimated from the focal length?', 'Based on the common 1/2.8" sensor: 2.8 mm ≈ 90°, 4 mm ≈ 70°, 6 mm ≈ 50°. If the datasheet gives the angle, type it for accuracy.'],
        ['Is it valid at night?', 'The standard assumes good conditions; night, heavy compression and dirty lenses reduce detail – leave a 20–30 % margin.'],
      ],
      cta: 'tCamKit for desktop measures the real resolution and bitrate of each stream (Stream info & quality) and digital zoom checks faces at the entrance.',
    },
  },
  {
    slug: 'tinh-nguon-poe', icon: 'network', js: 'poe',
    vi: {
      name: 'Tính nguồn PoE và switch cho camera',
      title: 'Tính nguồn PoE và chọn switch cho camera IP: công suất, chuẩn af / at / bt, băng thông | tCamKit',
      desc: 'Nhập số camera thường, camera xoay PTZ và thiết bị khác – biết tổng công suất PoE (có dự phòng), chuẩn PoE af / at / bt cần, số cổng switch và băng thông cổng uplink.',
      h1: 'Tính nguồn PoE và chọn switch cho camera',
      lead: 'Switch PoE 8 cổng 120 W có đủ cho 6 camera và 1 PTZ? Nhập số thiết bị và công suất – biết tổng nguồn cần (dự phòng 25 %), chuẩn PoE từng cổng, số cổng và băng thông uplink.',
      steps: ['Nhập số camera thường và công suất mỗi camera (xem thông số, thường 4 – 8 W; có đèn hồng ngoại / đèn màu 8 – 12 W).', 'Nhập số camera xoay PTZ và công suất (thường 25 – 60 W).', 'Nhập thiết bị PoE khác (điểm phát wifi, chuông cửa…) nếu có.', 'Nhập bitrate trung bình mỗi camera để tính băng thông cổng uplink tới đầu ghi.'],
      faq: [
        ['PoE af, at, bt khác nhau thế nào?', '802.3af cấp tối đa 15,4 W ở switch (12,95 W tới thiết bị), 802.3at (PoE+) 30 W (25,5 W), 802.3bt loại 3 là 60 W (51 W), loại 4 là 90 W (71,3 W).'],
        ['Vì sao cần dự phòng công suất?', 'Camera hồng ngoại, sưởi kính, PTZ khi quay tiêu thụ cao hơn lúc bình thường; switch chạy sát công suất dễ ngắt cổng. Dự phòng 20 – 30 % là thông lệ.'],
        ['Dây mạng PoE dài tối đa bao nhiêu?', '100 m mỗi đoạn (Ethernet); xa hơn cần bộ kéo dài PoE hoặc switch trung gian.'],
      ],
      cta: 'tCamKit bản máy tính xem mọi camera trên switch PoE / đầu ghi bất kể hãng, dò camera trong mạng và kiểm tra sức khoẻ đầu ghi.',
    },
    en: {
      name: 'PoE budget and switch calculator',
      title: 'PoE budget and switch calculator for IP cameras: power, af / at / bt, uplink bandwidth | tCamKit',
      desc: 'Enter fixed cameras, PTZ cameras and other devices to get the total PoE budget (with headroom), the PoE standard needed (af / at / bt), switch ports and uplink bandwidth.',
      h1: 'PoE budget and switch calculator for cameras',
      lead: 'Is an 8-port 120 W PoE switch enough for 6 cameras and 1 PTZ? Enter devices and wattage to get the power you need (25 % headroom), the PoE class per port, port count and uplink bandwidth.',
      steps: ['Enter the number of fixed cameras and their wattage (datasheet; usually 4–8 W, 8–12 W with IR / colour LEDs).', 'Enter PTZ cameras and their wattage (usually 25–60 W).', 'Enter other PoE devices (access points, door stations…) if any.', 'Enter the average bitrate per camera to size the uplink to the NVR.'],
      faq: [
        ['What is the difference between PoE af, at and bt?', '802.3af supplies up to 15.4 W at the switch (12.95 W at the device), 802.3at (PoE+) 30 W (25.5 W), 802.3bt type 3 is 60 W (51 W) and type 4 is 90 W (71.3 W).'],
        ['Why add power headroom?', 'IR illuminators, heaters and moving PTZ cameras draw more than average; a switch run near its limit can shut ports down. 20–30 % headroom is common practice.'],
        ['How long can a PoE cable be?', '100 m per segment (Ethernet); beyond that use a PoE extender or an intermediate switch.'],
      ],
      cta: 'tCamKit for desktop views every camera on a PoE switch / NVR regardless of brand, finds cameras on the network and checks NVR health.',
    },
  },
];


/** trang nội dung (không phải công cụ) – nội dung trong guides.js */
export const PAGES = [
  {
    slug: 'meo-xem-camera', icon: 'circle-help', kind: 'faq',
    vi: { name: 'Mẹo & hỏi đáp xem camera', title: 'Mẹo xem camera, hỏi đáp: xem camera trên máy tính, từ xa, camera mất kết nối | tCamKit',
      desc: 'Hỏi đáp và thủ thuật xem camera giám sát: xem camera trên máy tính, xem nhiều hãng một màn hình, lấy IP camera, xem từ xa an toàn, camera giật / mất wifi, thẻ nhớ bao nhiêu GB, bảo mật camera.',
      h1: 'Mẹo & hỏi đáp xem camera', lead: 'Những câu hỏi hay gặp khi xem camera Hikvision, Dahua, KBVision, Ezviz, Imou, Tapo… trên điện thoại và máy tính, cùng các mẹo để camera ổn định, an toàn.', tipsH: 'Thủ thuật nhanh' },
    en: { name: 'Camera viewing tips & FAQ', title: 'Security camera tips & FAQ: view on PC, remote viewing, Wi-Fi drops | tCamKit',
      desc: 'Answers and tips for viewing security cameras: on a computer, several brands on one screen, finding the camera IP, safe remote viewing, choppy video / Wi-Fi drops, memory card size, camera security.',
      h1: 'Camera viewing tips & FAQ', lead: 'Common questions about viewing Hikvision, Dahua, Ezviz, Imou, Tapo… cameras on phones and computers, plus tips for stable, secure cameras.', tipsH: 'Quick tips' },
  },
  {
    slug: 'goi-y-camera', icon: 'cctv', kind: 'products',
    vi: { name: 'Gợi ý chọn camera', title: 'Nên mua camera nào? Gợi ý camera wifi, camera ngoài trời, bộ đầu ghi theo nhu cầu | tCamKit',
      desc: 'Gợi ý chọn camera giám sát theo nhu cầu: camera wifi trong nhà xoay 360°, camera ngoài trời, bộ đầu ghi có dây, camera PoE, camera 4G / năng lượng mặt trời – kèm lưu ý xem được bằng RTSP / ONVIF.',
      h1: 'Gợi ý chọn camera theo nhu cầu', lead: 'Chọn loại camera hợp với chỗ lắp và cách xem. Ưu tiên dòng có RTSP / ONVIF để xem chung mọi hãng trên một màn hình bằng tCamKit.',
      buy: 'Xem giá', site: 'Trang hãng', forL: 'Hợp với', aff: 'Một số liên kết trên trang là liên kết tiếp thị: tinsoftware có thể nhận hoa hồng khi bạn mua qua liên kết, giá bạn trả không đổi.', neutral: 'Gợi ý theo loại camera và tính năng phổ biến, không phải bài đánh giá; tên dòng chỉ là ví dụ – kiểm tra thông số và chính sách bảo hành trước khi mua.' },
    en: { name: 'Camera buying guide', title: 'Which security camera to buy? Indoor Wi-Fi, outdoor, NVR kits, PoE, 4G | tCamKit',
      desc: 'Pick a security camera by need: indoor Wi-Fi pan / tilt, outdoor Wi-Fi, wired NVR kits, PoE IP cameras, 4G / solar – with notes on RTSP / ONVIF compatibility.',
      h1: 'Camera buying guide by need', lead: 'Choose the camera type that fits the spot and how you watch. Prefer models with RTSP / ONVIF so every brand shows on one screen in tCamKit.',
      buy: 'See price', site: 'Brand site', forL: 'Good for', aff: 'Some links on this page are affiliate links: tinsoftware may earn a commission if you buy through them, at no extra cost to you.', neutral: 'Suggestions by camera type and common features, not reviews; model names are examples – check specs and warranty before buying.' },
  },
];

export const SLUGS = [...TOOLS.map((x) => x.slug), ...PAGES.map((x) => x.slug)];

export const T = {
  vi: {
    lang: 'vi', sub: 'Xem camera mọi hãng trên một màn hình',
    title: 'tCamKit – Tạo link RTSP, tính ổ cứng camera, kiểm tra webcam & phần mềm xem camera mọi hãng | tinsoftware',
    desc: 'Công cụ camera miễn phí trên trình duyệt: tạo link RTSP Hikvision, Dahua, KBVision, Imou, Ezviz, Tapo…, tính dung lượng ổ cứng đầu ghi, kiểm tra webcam, chuyển danh sách camera SmartPSS. Tải tCamKit cho Windows: xem nhiều camera mọi hãng trên một lưới, dò camera ONVIF, ghi hình.',
    h1: 'Công cụ camera giám sát', lead: 'Công cụ chạy ngay trên trình duyệt, miễn phí, không gửi mật khẩu hay hình ảnh của bạn đi đâu. Cần xem nhiều camera mọi hãng trên một màn hình? Tải tCamKit bản máy tính.',
    toolsH: 'Công cụ & hướng dẫn', open: 'Mở công cụ', howH: 'Cách dùng', faqH: 'Câu hỏi thường gặp', brandsH: 'Đường dẫn RTSP theo hãng',
    brandCols: ['Hãng', 'Luồng chính', 'Luồng phụ'],
    deskH: 'tCamKit bản máy tính (Windows, Linux)', deskBtn: 'Tải tCamKit miễn phí', deskNote: 'Windows 10/11 64-bit, chạy luôn không cần cài.', about: 'Giới thiệu tCamKit',
    desk: ['tLive – xem trực tiếp: camera và đầu ghi Hikvision, Dahua, KBVision, Imou, Ezviz, Tapo, Uniview, Reolink, ONVIF trên một lưới 1 – 36 ô; nhiều địa điểm, tự chuyển LAN / DDNS / VPN, điều khiển PTZ, chụp ảnh, ghi hình một chạm.', 'tScan – tìm camera: dò ONVIF, Hikvision SADP, Dahua DHIP và cổng RTSP trên mọi card mạng; hãng, model, MAC, số sê-ri.', 'tRec – xem lại: thanh thời gian 24 giờ, tua nhanh, từng khung hình, xuất đoạn MP4; tải đoạn ghi từ đầu ghi; mở .dav, .264.', 'tTool & tCam Gateway – tạo link RTSP, kiểm tra luồng, tính ổ cứng; máy luôn bật (cả Raspberry Pi) ghi theo lịch, cảnh báo chuyển động qua Telegram, web xem trên điện thoại.'],
    rights: 'Chỉ xem camera bạn sở hữu hoặc được phép truy cập.', local: 'Chạy ngay trên trình duyệt – không gửi mật khẩu, hình ảnh hay tệp lên máy chủ.',
    theme: 'Giao diện sáng / tối', langBtn: 'English', privacy: 'Quyền riêng tư', terms: 'Điều khoản', home: 'Tất cả công cụ',
    faq: [
      ['tCamKit web có miễn phí không?', 'Có. Các công cụ trên trang này miễn phí, không cần tài khoản.'],
      ['Mật khẩu camera có bị gửi lên mạng không?', 'Không. Mọi công cụ chạy trên trình duyệt; mật khẩu chỉ dùng để ghép đường dẫn trên máy bạn.'],
      ['Bản web khác gì bản máy tính?', 'Trình duyệt không mở được luồng RTSP nên bản web gồm công cụ chuẩn bị (link RTSP, tính ổ cứng, danh sách). Bản máy tính tCamKit xem trực tiếp nhiều camera mọi hãng, dò camera trong mạng, chụp ảnh, ghi hình.'],
    ],
  },
  en: {
    lang: 'en', sub: 'Every camera brand on one screen',
    title: 'tCamKit – RTSP URL generator, CCTV storage calculator, webcam test & multi-brand camera viewer | tinsoftware',
    desc: 'Free camera tools in your browser: RTSP URLs for Hikvision, Dahua, Reolink, Tapo, Uniview, Axis…, NVR storage calculator, webcam test, SmartPSS / DSS camera list converter. Get tCamKit for Windows: every camera brand on one grid, ONVIF discovery, recording.',
    h1: 'Security camera tools', lead: 'These tools run in your browser, free, and never send your passwords or images anywhere. Want every camera brand on one screen? Get tCamKit for desktop.',
    toolsH: 'Tools & guides', open: 'Open tool', howH: 'How to use', faqH: 'FAQ', brandsH: 'RTSP URL by brand',
    brandCols: ['Brand', 'Main stream', 'Sub stream'],
    deskH: 'tCamKit for desktop (Windows, Linux)', deskBtn: 'Download tCamKit free', deskNote: 'Windows 10/11 64-bit, portable – no installer.', about: 'About tCamKit',
    desk: ['tLive – live view: Hikvision, Dahua, Imou, Ezviz, Tapo, Uniview, Reolink, ONVIF cameras and NVRs on one 1 – 36 tile grid; multiple sites, automatic LAN / DDNS / VPN failover, PTZ control, one-click snapshot and recording.', 'tScan – find cameras: ONVIF, Hikvision SADP, Dahua DHIP and RTSP-port discovery on every network adapter; brand, model, MAC, serial.', 'tRec – playback: 24-hour timeline, fast-forward, frame by frame, MP4 clip export; download clips from NVRs; opens .dav and .264.', 'tTool & tCam Gateway – RTSP URL builder, stream check, storage calculator; an always-on box (even a Raspberry Pi) records on schedule, sends motion alerts to Telegram, phone web view.'],
    rights: 'Only view cameras you own or are allowed to access.', local: 'Runs in your browser – passwords, images and files are never uploaded.',
    theme: 'Light / dark', langBtn: 'Tiếng Việt', privacy: 'Privacy', terms: 'Terms', home: 'All tools',
    faq: [
      ['Is tCamKit web free?', 'Yes. The tools on this site are free and need no account.'],
      ['Is my camera password uploaded?', 'No. Every tool runs in your browser; passwords are only used to build URLs on your computer.'],
      ['Web vs desktop?', 'Browsers cannot open RTSP streams, so the web has preparation tools (RTSP URLs, storage, lists). tCamKit for desktop shows live cameras of every brand, discovers cameras, takes snapshots and records.'],
    ],
  },
};

/** chữ giao diện của từng công cụ (gửi cho JS trên trình duyệt qua <script type="application/json">) */
export const UI = {
  vi: {
    brand: 'Hãng', host: 'Địa chỉ IP / tên miền', port: 'Cổng (để trống = mặc định)', ch: 'Kênh', user: 'Tài khoản', pass: 'Mật khẩu',
    main: 'Luồng chính (nét)', sub: 'Luồng phụ (nhẹ)', copy: 'Sao chép', copied: 'Đã sao chép – đường dẫn có mật khẩu, cẩn thận khi gửi cho người khác.', needIp: 'Nhập địa chỉ IP.',
    notes: {
      hikvision: 'Tài khoản đăng nhập đầu ghi / camera (thường là admin). Kênh 1 = camera 1 của đầu ghi.',
      ezviz: 'Tài khoản admin, mật khẩu là mã xác minh 6 chữ in trên tem camera. Một số dòng cần bật Dịch vụ cục bộ (RTSP) trong app Ezviz.',
      dahua: 'Tài khoản đăng nhập đầu ghi / camera (thường là admin). KBVision, Amcrest dùng cùng đường dẫn với Dahua.',
      imou: 'Tài khoản admin, mật khẩu là mã an toàn (Safety Code) in trên tem camera.',
      tapo: 'Tạo Tài khoản camera trong app Tapo › Camera › Cài đặt nâng cao › Tài khoản camera, rồi dùng tài khoản đó (không phải tài khoản TP-Link).',
      vigi: 'Tài khoản đăng nhập camera VIGI (đặt lúc kích hoạt).', uniview: 'Tài khoản đăng nhập đầu ghi / camera (thường là admin).',
      reolink: 'Bật RTSP trong Cài đặt › Mạng › Dịch vụ của camera. Camera H.265 đời mới dùng thêm đường dẫn Preview_01_main.',
      xmeye: 'Đầu ghi / camera dùng app XMeye, iCSee (một số dòng Vantech, Questek…). Tài khoản nằm trong đường dẫn.',
      yoosee: 'Mật khẩu là mật khẩu thiết bị đặt trong app Yoosee. Camera phải cùng mạng với máy tính.', camhi: 'Tài khoản mặc định admin / admin nếu chưa đổi trong app CamHi.',
      phone: 'Cài app IP Webcam trên điện thoại Android, bấm Start server rồi nhập địa chỉ IP hiện trên màn hình.',
    },
    res: 'Độ phân giải', codec: 'Chuẩn nén', fps: 'Khung hình / giây', cams: 'Số camera', hours: 'Giờ ghi / ngày', motion: '% thời gian có ghi', days: 'Số ngày lưu', kbps: 'Bitrate tự nhập (kbps)', hdd: 'Ổ cứng có sẵn (TB)',
    need: 'Mỗi camera khoảng %1 kbps. Cần %2 cho %3 camera trong %4 ngày → nên dùng ổ %5.', daysOut: 'Lưu được khoảng %1 ngày.', storeNote: 'Ước lượng theo bitrate trung bình; đầu ghi giữ lại khoảng 7% ổ cho hệ thống.',
    dRes: 'Độ phân giải', dLens: 'Ống kính', dCustom: 'Tự nhập góc nhìn', dFov: 'Góc nhìn ngang (°)', dDist: 'Khoảng cách cần quan sát (m)', dLevel: 'Mức', dMax: 'Xa tối đa',
    dLevels: ['Nhận dạng (danh tính)', 'Nhận biết (người quen)', 'Quan sát (hành động)', 'Phát hiện (có người / xe)'],
    dAt: 'Ở %1 m: %2 điểm ảnh / mét · bề rộng cảnh %3 m → %4', dNone: 'chưa đạt mức Phát hiện', dNote: 'Theo IEC 62676-4. Góc nhìn ước theo cảm biến 1/2,8" khi chỉ chọn tiêu cự; ban đêm / nén mạnh nên để dư 20 – 30 %.',
    pCams: 'Camera thường', pCamW: 'W mỗi camera', pPtz: 'Camera xoay PTZ', pPtzW: 'W mỗi PTZ', pOther: 'Thiết bị PoE khác', pOtherW: 'W mỗi thiết bị', pKbps: 'Bitrate mỗi camera (kbps)', pHead: 'Dự phòng (%)',
    pOut: 'Tổng %1 W → cần nguồn PoE ít nhất %2 W cho %3 cổng.', pStd: 'Chuẩn PoE cổng cao nhất: %1.', pPorts: 'Switch gợi ý: %1 cổng PoE (còn %2 cổng trống để mở rộng).', pUp: 'Băng thông về đầu ghi: %1 Mbps → %2.',
    pUp100: 'cổng 100 Mbps đủ', pUp1g: 'cần cổng uplink 1 Gbps', pUp10g: 'cần uplink 10 Gbps hoặc chia nhiều switch', pNote: 'af 15,4 W · at 30 W · bt loại 3 60 W · bt loại 4 90 W (công suất ở switch). Dây mạng tối đa 100 m.',
    start: 'Bật camera', stopCam: 'Tắt camera', snap: 'Chụp ảnh', resTry: 'Độ phân giải thử', cam: 'Camera',
    info: '%1 × %2 · %3 khung hình/giây · %4', low: 'độ phân giải thấp', ok: 'Camera đang chạy.', denied: 'Bạn chưa cho phép dùng camera – bấm biểu tượng camera trên thanh địa chỉ để cho phép.', none: 'Không thấy camera nào.', noApi: 'Trình duyệt không hỗ trợ camera (cần HTTPS và trình duyệt mới).',
    openList: 'Mở tệp danh sách', paste: 'Hoặc dán M3U / CSV (tên, đường dẫn) vào đây', readPaste: 'Đọc nội dung dán', dlM3u: 'Tải M3U (VLC)', dlTcc: 'Tải .tcc (tCamKit)',
    cols: ['Tên', 'Địa chỉ', 'Tài khoản', 'Đường dẫn RTSP'], found: '%1 thiết bị, %2 thiết bị P2P cần nhập IP. Mật khẩu không đọc từ tệp – nhập lại trong tCamKit.', nothing: 'Không đọc được thiết bị nào.', p2p: 'P2P – sê-ri %1 (cần IP nội bộ)',
  },
  en: {
    brand: 'Brand', host: 'IP address / host', port: 'Port (blank = default)', ch: 'Channel', user: 'Username', pass: 'Password',
    main: 'Main stream (full)', sub: 'Sub stream (light)', copy: 'Copy', copied: 'Copied – the URL contains your password, be careful sharing it.', needIp: 'Enter the IP address.',
    notes: {
      hikvision: 'NVR / camera login (usually admin). Channel 1 = camera 1 of the NVR.',
      ezviz: 'User admin, password is the 6-letter verification code on the camera label. Some models need Local Service (RTSP) enabled in the Ezviz app.',
      dahua: 'NVR / camera login (usually admin). Amcrest and other Dahua OEMs use the same URL.',
      imou: 'User admin, password is the Safety Code on the camera label.',
      tapo: 'Create a Camera Account in the Tapo app › Camera › Advanced Settings › Camera Account and use it (not your TP-Link ID).',
      vigi: 'VIGI camera login (set at activation).', uniview: 'NVR / camera login (usually admin).',
      reolink: 'Enable RTSP in Settings › Network › Advanced › Server Settings. Newer H.265 models also accept Preview_01_main.',
      xmeye: 'Recorders / cameras using the XMeye or iCSee app. The login is part of the URL.',
      yoosee: 'Password is the device password set in the Yoosee app. The camera must be on the same network.', camhi: 'Default admin / admin unless changed in the CamHi app.',
      phone: 'Install IP Webcam on Android, tap Start server and enter the IP shown on screen.',
    },
    res: 'Resolution', codec: 'Codec', fps: 'Frames per second', cams: 'Cameras', hours: 'Hours per day', motion: '% of time recorded', days: 'Retention days', kbps: 'Custom bitrate (kbps)', hdd: 'Drive you have (TB)',
    need: 'About %1 kbps per camera. You need %2 for %3 cameras over %4 days → use a %5 drive.', daysOut: 'Keeps about %1 days.', storeNote: 'Estimate from average bitrate; recorders reserve about 7% of the drive.',
    dRes: 'Resolution', dLens: 'Lens', dCustom: 'Custom field of view', dFov: 'Horizontal FOV (°)', dDist: 'Distance to cover (m)', dLevel: 'Level', dMax: 'Max distance',
    dLevels: ['Identification (identity)', 'Recognition (known person)', 'Observation (actions)', 'Detection (presence)'],
    dAt: 'At %1 m: %2 pixels per metre · scene width %3 m → %4', dNone: 'below Detection', dNote: 'Per IEC 62676-4. FOV is estimated for a 1/2.8" sensor when only the focal length is chosen; allow 20–30 % margin at night / with heavy compression.',
    pCams: 'Fixed cameras', pCamW: 'W per camera', pPtz: 'PTZ cameras', pPtzW: 'W per PTZ', pOther: 'Other PoE devices', pOtherW: 'W per device', pKbps: 'Bitrate per camera (kbps)', pHead: 'Headroom (%)',
    pOut: 'Total %1 W → you need a PoE budget of at least %2 W for %3 ports.', pStd: 'Highest port class: %1.', pPorts: 'Suggested switch: %1 PoE ports (%2 spare for growth).', pUp: 'Bandwidth to the NVR: %1 Mbps → %2.',
    pUp100: '100 Mbps port is enough', pUp1g: 'needs a 1 Gbps uplink', pUp10g: 'needs 10 Gbps uplink or several switches', pNote: 'af 15.4 W · at 30 W · bt type 3 60 W · bt type 4 90 W (at the switch). Ethernet cable max 100 m.',
    start: 'Start camera', stopCam: 'Stop', snap: 'Snapshot', resTry: 'Resolution to try', cam: 'Camera',
    info: '%1 × %2 · %3 fps · %4', low: 'low resolution', ok: 'Camera is running.', denied: 'Camera access was blocked – click the camera icon in the address bar to allow it.', none: 'No camera found.', noApi: 'This browser cannot use cameras (HTTPS and a modern browser are required).',
    openList: 'Open list file', paste: 'Or paste an M3U / CSV (name, URL) here', readPaste: 'Read pasted text', dlM3u: 'Download M3U (VLC)', dlTcc: 'Download .tcc (tCamKit)',
    cols: ['Name', 'Address', 'User', 'RTSP URL'], found: '%1 devices, %2 P2P devices need their IP. Passwords are not read from the file – enter them in tCamKit.', nothing: 'No devices found.', p2p: 'P2P – serial %1 (needs local IP)',
  },
};

const esc = (x) => String(x).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
export const pathOf = (lang, slug) => (lang === 'en' ? '/en' : '') + (slug ? '/' + slug : '') || '/';
export const abs = (lang, slug) => SITE + pathOf(lang, slug);
const ldj = (o) => JSON.stringify(o).replace(/</g, '\\u003c');

const CSS = `:root{--c:#2563eb;--bg:#f6f8fb;--card:#fff;--ink:#0f172a;--muted:#5b6474;--line:#dfe5ee;--ok:#3E8C66;--err:#c81e1e;--t:#F87171;--brand:#3d9bff;--sung:#d97706;color-scheme:light}
:root[data-theme=dark]{--c:#60a5fa;--bg:#0b1220;--card:#121a2b;--ink:#e6ecf5;--muted:#9aa6b8;--line:#243049;--ok:#5fbf8f;--err:#f87171;--t:#FDE047;--sung:#FDE047;color-scheme:dark}
*{box-sizing:border-box}html{-webkit-text-size-adjust:100%}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 "Exo 2",system-ui,-apple-system,"Segoe UI",Roboto,sans-serif}
h1,h2,h3,.brand,.btn{font-family:"Chakra Petch","Exo 2",system-ui,sans-serif}a{color:var(--c)}
.ic{width:1.15em;height:1.15em;vertical-align:-.2em;flex:none}
header{display:flex;align-items:center;justify-content:space-between;gap:12px;max-width:1040px;margin:0 auto;padding:14px 18px}
.brand{display:flex;align-items:center;gap:10px;text-decoration:none;color:var(--ink)}.brand b{color:var(--t);font-size:22px}.brand i{font-style:normal;color:var(--brand);font-size:22px;font-weight:700}.brand small{display:block;color:var(--muted);font:12px "Exo 2",sans-serif}
.eco-ics{display:flex;gap:6px}.eco-ic{display:inline-flex;align-items:center;justify-content:center;width:38px;height:38px;border-radius:10px;border:1px solid var(--line);background:var(--card);color:var(--ink);cursor:pointer}
main{max-width:1040px;margin:0 auto;padding:0 18px 30px}h1{font-size:clamp(24px,4vw,34px);line-height:1.2;margin:10px 0 8px}h1 .app b{color:var(--t)}h1 .app{color:var(--brand)}
.lead{color:var(--muted);margin:0 0 18px;max-width:780px}.crumb{font-size:14px;color:var(--muted);margin-top:4px}.crumb a{text-decoration:none}
.box{background:var(--card);border:1px solid var(--line);border-radius:16px;padding:18px;margin:16px 0}.box h2{display:flex;gap:8px;align-items:center;font-size:20px;margin:0 0 12px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(220px,1fr));gap:14px}.card{display:block;text-decoration:none;color:var(--ink);border:1px solid var(--line);border-radius:14px;padding:16px;background:var(--card)}.card:hover{border-color:var(--c)}.card h3{display:flex;gap:8px;align-items:center;margin:0 0 6px;font-size:18px}.card p{margin:0;color:var(--muted);font-size:14px}
.btn{display:inline-flex;align-items:center;gap:8px;border:1px solid var(--line);background:var(--card);color:var(--ink);border-radius:10px;padding:9px 14px;font-size:15px;font-weight:600;cursor:pointer;text-decoration:none}
.btn.pri{background:var(--c);border-color:var(--c);color:#fff}.btn.ok{background:var(--ok);border-color:var(--ok);color:#fff}.btn:disabled{opacity:.5;cursor:default}
.row{display:flex;flex-wrap:wrap;gap:10px;align-items:center;margin:10px 0}.row label.f{display:flex;flex-direction:column;gap:4px;font-size:13px;color:var(--muted)}
input[type=text],input[type=number],input[type=password],select,textarea{font:inherit;color:var(--ink);background:var(--bg);border:1px solid var(--line);border-radius:10px;padding:8px 10px}input[type=number]{width:110px}
textarea{width:100%;min-height:260px;resize:vertical;font-size:15px}.two{display:grid;grid-template-columns:1fr 1fr;gap:14px}@media(max-width:760px){.two{grid-template-columns:1fr}}
.lines{margin:0;padding:0 0 0 34px;max-height:300px;overflow:auto;border:1px solid var(--line);border-radius:10px;font-size:15px}.lines li{padding:3px 6px;cursor:pointer}.lines li.cur{background:color-mix(in srgb,var(--c) 15%,transparent)}.lines .t{color:var(--muted);font-variant-numeric:tabular-nums;margin-right:8px}
.kview{background:#0f172a;border-radius:14px;padding:22px 18px;min-height:130px;text-align:center;font:700 clamp(18px,3.2vw,30px) "Exo 2",sans-serif;color:#fff}.kview p{margin:6px 0}.kview .s{color:#FDE047}
audio{width:100%;margin:8px 0}.msg{min-height:1.4em;color:var(--muted);margin:6px 0}.msg.err{color:var(--err)}
canvas.wave{width:100%;height:160px;border:1px solid var(--line);border-radius:10px;background:var(--bg);cursor:crosshair;touch-action:none}
.imgs{list-style:none;padding:0;margin:10px 0;display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:12px}.imgs li{border:1px solid var(--line);border-radius:12px;padding:8px;font-size:13px;color:var(--muted)}.imgs img{width:100%;height:120px;object-fit:contain;background:var(--bg);border-radius:8px}
.steps{padding-left:22px}.steps li{margin:4px 0}details{border-top:1px solid var(--line);padding:10px 0}summary{cursor:pointer;font-weight:600;list-style:none;display:flex;justify-content:space-between;gap:10px}details p{color:var(--muted);margin:8px 0 0}
.desk ul{padding-left:20px}.note{color:var(--muted);font-size:14px}.rights{color:var(--muted);font-size:14px;display:flex;gap:8px;align-items:center}
label.f.wide{display:flex;flex-direction:column;gap:4px;font-size:13px;color:var(--muted);margin:12px 0}.urlrow{display:flex;gap:8px}.urlrow input{flex:1;min-width:0;font-family:ui-monospace,Consolas,monospace;font-size:14px}
.big{font-size:18px;font-weight:600;margin:10px 0}video.cam{width:100%;max-height:520px;background:#0f172a;border-radius:14px}
.tbl{overflow-x:auto}table{border-collapse:collapse;width:100%;font-size:14px}th,td{text-align:left;padding:7px 8px;border-bottom:1px solid var(--line);vertical-align:top}th{color:var(--muted);font-weight:600}td code{font-size:13px;word-break:break-all}
.tips{padding-left:22px}.tips li{margin:5px 0}
.art h2{margin-top:0}.art p{margin:8px 0}.art pre{background:var(--bg);border:1px solid var(--line);border-radius:10px;padding:10px 12px;overflow-x:auto;margin:8px 0}.art pre code{word-break:break-all;white-space:pre-wrap}
.meta{display:flex;gap:6px;align-items:center;color:var(--muted);font-size:14px;margin:-4px 0 8px}.toc h2{font-size:17px;margin:0 0 6px}.toc ol{margin:0;padding-left:22px}.toc li{margin:3px 0}
.appbox{border-color:var(--c)}.tchips{display:flex;flex-wrap:wrap;gap:8px;margin:0 0 16px}.tchips a{display:inline-flex;gap:6px;align-items:center;border:1px solid var(--line);border-radius:999px;padding:6px 12px;text-decoration:none;color:var(--ink);background:var(--card);font-size:14px}.tchips a[aria-current]{border-color:var(--c);color:var(--c)}.box h2 a{text-decoration:none;color:inherit}.more{margin:10px 0 0;text-align:right}.prods{display:grid;grid-template-columns:repeat(auto-fit,minmax(290px,1fr));gap:14px}.prod{border:1px solid var(--line);border-radius:14px;padding:16px}.prod h3{display:flex;gap:8px;align-items:center;margin:0 0 4px;font-size:18px}.prod ul{padding-left:20px;margin:8px 0}.prod .ex{font-weight:600;margin:6px 0}.disc{border-top:1px solid var(--line);padding-top:10px}
footer{max-width:1040px;margin:0 auto;padding:20px 18px 40px;color:var(--muted);font-size:14px}footer a{color:var(--muted)}.zone{margin:16px 0}`;

/** khung công cụ: các ô có id cố định – public/js/<tool>.js gắn xử lý */
function toolBox(tool, u) {
  const fld = (id, label, attrs = '') => `<label class="f">${esc(label)}<input ${attrs} id="${id}"></label>`;
  switch (tool.js) {
    case 'rtsp':
      return `<div class="row"><label class="f">${esc(u.brand)}<select id="rb">${BRANDS.map((b) => `<option value="${b.key}">${esc(b.name)}</option>`).join('')}</select></label>
${fld('rh', u.host, 'type="text" placeholder="192.168.1.64" autocomplete="off"')}${fld('rp', u.port, 'type="number" min="0" max="65535" placeholder="554"')}${fld('rc', u.ch, 'type="number" min="1" max="256" value="1"')}</div>
<div class="row">${fld('ru', u.user, 'type="text" autocomplete="off"')}${fld('rw', u.pass, 'type="password" autocomplete="new-password"')}</div>
<p class="note" id="rn"></p>
<label class="f wide">${esc(u.main)}<span class="urlrow"><input type="text" id="rm" readonly><button class="btn" id="rcm" type="button">${ic('copy')}<span>${esc(u.copy)}</span></button></span></label>
<label class="f wide">${esc(u.sub)}<span class="urlrow"><input type="text" id="rs" readonly><button class="btn" id="rcs" type="button">${ic('copy')}<span>${esc(u.copy)}</span></button></span></label>
<p class="msg" id="rmask"></p><p class="msg" id="rmsg" role="status"></p>`;
    case 'storage':
      return `<div class="row"><label class="f">${esc(u.res)}<select id="sr"></select></label><label class="f">${esc(u.codec)}<select id="sc"></select></label>
${fld('sf', u.fps, 'type="number" min="1" max="60" value="15"')}${fld('sn', u.cams, 'type="number" min="1" max="512" value="8"')}${fld('sh', u.hours, 'type="number" min="1" max="24" value="24"')}</div>
<div class="row">${fld('sm', u.motion, 'type="number" min="1" max="100" value="100"')}${fld('sd', u.days, 'type="number" min="1" max="3650" value="30"')}${fld('sk', u.kbps, 'type="number" min="0" max="100000" placeholder="auto"')}</div>
<p class="big" id="so" role="status"></p>
<div class="row">${fld('st', u.hdd, 'type="number" min="0.5" max="500" step="0.5" value="4"')}<p class="big" id="sdays"></p></div><p class="note">${esc(u.storeNote)}</p>`;
    case 'webcam':
      return `<div class="row"><button class="btn pri" id="wg" type="button">${ic('camera')}<span>${esc(u.start)}</span></button>
<label class="f">${esc(u.cam)}<select id="wd"></select></label><label class="f">${esc(u.resTry)}<select id="wr"><option value="2160">2160p (4K)</option><option value="1440">1440p</option><option value="1080" selected>1080p</option><option value="720">720p</option><option value="480">480p</option></select></label>
<button class="btn ok" id="ws" type="button" disabled>${ic('download')}<span>${esc(u.snap)}</span></button><button class="btn" id="wx" type="button" disabled>${ic('square')}<span>${esc(u.stopCam)}</span></button></div>
<video id="wv" class="cam" playsinline muted></video><p class="big" id="wi"></p><p class="msg" id="wm" role="status"></p>`;
    case 'dori':
      return `<div class="row"><label class="f">${esc(u.dRes)}<select id="dr"><option value="1280">1MP · 1280</option><option value="1920" selected>2MP · 1920</option><option value="2304">3MP · 2304</option><option value="2560">4MP · 2560</option><option value="2880">5MP · 2880</option><option value="3200">6MP · 3200</option><option value="3840">8MP (4K) · 3840</option></select></label>
<label class="f">${esc(u.dLens)}<select id="dl"><option value="2.8" selected>2.8 mm</option><option value="3.6">3.6 mm</option><option value="4">4 mm</option><option value="6">6 mm</option><option value="8">8 mm</option><option value="12">12 mm</option><option value="0">${esc(u.dCustom)}</option></select></label>
${fld('dh', u.dFov, 'type="number" min="5" max="180" step="1" placeholder="90"')}${fld('dd', u.dDist, 'type="number" min="0.5" max="500" step="0.5" value="6"')}</div>
<div class="tbl"><table><thead><tr><th>${esc(u.dLevel)}</th><th>px/m</th><th>${esc(u.dMax)}</th></tr></thead><tbody id="dt"></tbody></table></div><p class="big" id="do" role="status"></p><p class="note">${esc(u.dNote)}</p>`;
    case 'poe':
      return `<div class="row">${fld('pc', u.pCams, 'type="number" min="0" max="512" value="6"')}${fld('pw', u.pCamW, 'type="number" min="1" max="100" step="0.5" value="7"')}${fld('pz', u.pPtz, 'type="number" min="0" max="64" value="1"')}${fld('pzw', u.pPtzW, 'type="number" min="1" max="100" step="0.5" value="25"')}</div>
<div class="row">${fld('po', u.pOther, 'type="number" min="0" max="64" value="0"')}${fld('pow', u.pOtherW, 'type="number" min="1" max="100" step="0.5" value="10"')}${fld('pk', u.pKbps, 'type="number" min="0" max="50000" value="4096"')}${fld('ph', u.pHead, 'type="number" min="0" max="100" value="25"')}</div>
<p class="big" id="pout" role="status"></p><ul class="tips" id="pl"></ul><p class="note">${esc(u.pNote)}</p>`;
    case 'list':
      return `<div class="row"><label class="btn pri">${ic('file-down')}<span>${esc(u.openList)}</span><input type="file" id="lf" accept=".xml,.m3u,.m3u8,.csv,.txt,.tcc" hidden></label>
<button class="btn ok" id="lx" type="button" disabled>${ic('download')}<span>${esc(u.dlM3u)}</span></button><button class="btn" id="lc" type="button" disabled>${ic('download')}<span>${esc(u.dlTcc)}</span></button></div>
<textarea id="la" placeholder="${esc(u.paste)}" aria-label="${esc(u.paste)}" style="min-height:90px"></textarea><div class="row"><button class="btn" id="lp" type="button">${ic('list')}<span>${esc(u.readPaste)}</span></button></div>
<p class="msg" id="lm" role="status"></p><div class="tbl"><table><thead><tr>${u.cols.map((c) => `<th>${esc(c)}</th>`).join('')}</tr></thead><tbody id="lt"></tbody></table></div>`;
  }
  return '';
}

/** trang RTSP riêng từng hãng (/rtsp/<hãng> · /en/rtsp/<hãng>) – từ khoá cụ thể ("link rtsp hikvision"), dựng từ BRANDS (giống công cụ / app) */
export const BRAND_PAGES = BRANDS.filter((b) => b.scheme === 'rtsp');
export const brandPath = (lang, key) => (lang === 'en' ? '/en' : '') + '/rtsp/' + key;
const shortName = (b) => b.name.split(' / ')[0].replace(/ \(.*\)$/, '');
function brandContent(lang, b) {
  const sn = shortName(b), ex = (o) => buildUrl(b.key, '192.168.1.64', { user: b.user || 'user', pass: 'matkhau', ...o });
  const m1 = ex({ main: true }), s1 = ex({ main: false }), m2 = ex({ main: true, ch: 2 });
  if (lang === 'en') return {
    name: `${sn} RTSP URL`, title: `${sn} RTSP URL: main stream, sub stream, channel | tCamKit`,
    desc: `The correct RTSP URL for ${b.name} cameras and NVRs: main and sub stream, channel number, port ${b.port}, default user – with VLC steps and an automatic URL generator.`,
    h1: `${b.name} RTSP URL`,
    lead: `Short answer: main stream ${m1} · sub stream ${s1} (replace IP, user and password). Port ${b.port}${b.user ? `, default user ${b.user}` : ''}.`,
    steps: ['Find the camera / NVR IP address (tScan in tCamKit, or the router client list).', 'Make sure RTSP (and the RTSP port) is enabled in the device network settings.', `Build the URL: ${m1} (channel 2 of an NVR: ${m2}).`, 'In VLC choose Media › Open Network Stream, paste the URL and press Play.', 'For many cameras or recording, add the device in tCamKit – it builds the URL for every channel.'],
    faq: [[`What is the ${sn} sub stream for?`, 'A lower-resolution stream for grids, phones and slow networks; use the main stream for recording and single-camera viewing.'],
      [`How do I open channel 2 of a ${sn} NVR?`, `Change the channel in the URL: ${m2}.`],
      ['The URL does not open – why?', 'Usually RTSP is disabled, the port is wrong, the password has special characters that must be encoded (@ → %40), or the account lacks live-view permission.']],
  };
  return {
    name: `Link RTSP ${sn}`, title: `Link RTSP camera ${sn}: luồng chính, luồng phụ, kênh | tCamKit`,
    desc: `Đường dẫn RTSP đúng cho camera, đầu ghi ${b.name}: luồng chính, luồng phụ, số kênh, cổng ${b.port}, tài khoản mặc định – kèm cách mở bằng VLC và công cụ tạo link tự động.`,
    h1: `Link RTSP camera ${b.name}`,
    lead: `Trả lời ngắn: luồng chính ${m1} · luồng phụ ${s1} (thay IP, tài khoản, mật khẩu của bạn). Cổng ${b.port}${b.user ? `, tài khoản mặc định ${b.user}` : ''}.`,
    steps: ['Tìm địa chỉ IP camera / đầu ghi (tScan của tCamKit, hoặc danh sách thiết bị trong router).', 'Kiểm tra đã bật RTSP (và cổng RTSP) trong cài đặt mạng của thiết bị.', `Ghép đường dẫn: ${m1} (kênh 2 của đầu ghi: ${m2}).`, 'Trong VLC chọn Media › Open Network Stream, dán đường dẫn rồi bấm Play.', 'Nhiều camera / cần ghi hình: thêm thiết bị vào tCamKit – app tự ghép đường dẫn cho mọi kênh.'],
    faq: [[`Luồng phụ ${sn} dùng để làm gì?`, 'Luồng độ phân giải thấp cho lưới nhiều ô, điện thoại, mạng yếu; ghi hình và xem một camera dùng luồng chính.'],
      [`Xem kênh 2 của đầu ghi ${sn} thế nào?`, `Đổi số kênh trong đường dẫn: ${m2}.`],
      ['Dán link mà không xem được?', 'Thường do chưa bật RTSP, sai cổng, mật khẩu có ký tự đặc biệt cần mã hoá (@ thành %40), hoặc tài khoản chưa có quyền xem trực tiếp.']],
  };
}

function brandBody(t, b, home) {
  const u = UI[t.lang], tool = TOOLS.find((x) => x.js === 'rtsp');
  const ex = (o) => buildUrl(b.key, '192.168.1.64', { user: b.user || 'user', pass: 'matkhau', ...o });
  const tc = brandContent(t.lang, b);
  const rows = [[u.main, ex({ main: true })], [u.sub, ex({ main: false })], [u.main + ' · ' + (t.lang === 'en' ? 'channel 2' : 'kênh 2'), ex({ main: true, ch: 2 })]];
  return `<nav class="crumb"><a href="${home}">tCamKit</a> › <a href="${pathOf(t.lang, tool.slug)}">${esc(tool[t.lang].name)}</a> › <span>${esc(shortName(b))}</span></nav><h1>${esc(tc.h1)}</h1><p class="lead">${esc(tc.lead)}</p><!--z:top-->
<section class="box"><div class="tbl"><table><tbody>${rows.map(([k, v]) => `<tr><td>${esc(k)}</td><td><code>${esc(v)}</code></td></tr>`).join('')}
<tr><td>${esc(u.port.replace(/ \(.*\)$/, ''))}</td><td>${b.port}</td></tr>${b.user ? `<tr><td>${esc(u.user)}</td><td>${esc(b.user)}</td></tr>` : ''}</tbody></table></div>
${u.notes[b.key] ? `<p class="note">${esc(u.notes[b.key])}</p>` : ''}<div class="row"><a class="btn pri" href="${pathOf(t.lang, tool.slug)}?hang=${b.key}">${ic('link')}<span>${esc(tool[t.lang].name)}</span></a></div></section>
<section class="box"><h2>${ic('circle-help')}${esc(t.howH)}</h2><ol class="steps">${tc.steps.map((s) => `<li>${esc(s)}</li>`).join('')}</ol></section><!--z:mid-->
<section class="box"><h2>${ic('cctv')}${esc(t.brandsH)}</h2><nav class="tchips">${BRAND_PAGES.filter((x) => x !== b).map((x) => `<a href="${brandPath(t.lang, x.key)}">${esc(shortName(x))}</a>`).join('')}</nav></section>`;
}

/** bảng đường dẫn RTSP theo hãng – nội dung tĩnh cho SEO (trang Tạo link RTSP) */
/** dải chuyên mục (trang Blog, chuyên mục, bài) */
const catChips = (L, cur = null) => `<nav class="tchips">${TOPICS.map((tp) => `<a href="${topicPath(L, tp)}"${tp === cur ? ' aria-current="page"' : ''}>${ic(tp.icon)}<span>${esc(tp[L][0])}</span></a>`).join('')}</nav>`;

/** một bài viết: mục lục, các phần, ô “Làm nhanh bằng tCamKit” (công cụ liên quan + tải app), bài liên quan */
function articleBody(t, art, hx, home) {
  const a = art[t.lang];
  const sec = (s, i) => `<section class="box art" id="s${i + 1}"><h2>${esc(s.h)}</h2>` +
    (s.p || []).map((x) => `<p>${esc(x)}</p>`).join('') +
    (s.code ? s.code.map((x) => `<pre><code>${esc(x)}</code></pre>`).join('') : '') +
    (s.ul ? `<ul class="tips">${s.ul.map((x) => `<li>${esc(x)}</li>`).join('')}</ul>` : '') +
    (s.ol ? `<ol class="steps">${s.ol.map((x) => `<li>${esc(x)}</li>`).join('')}</ol>` : '') + '</section>';
  const tools = art.tools.map((sl) => TOOLS.find((x) => x.slug === sl)).filter(Boolean);
  const rel = art.related.map(articleById).filter(Boolean);
  const tp = topicById(art.topic);
  return `<nav class="crumb"><a href="${home}">tCamKit</a> › <a href="${artPath(t.lang)}">${esc(hx.name)}</a> › <a href="${topicPath(t.lang, tp)}">${esc(tp[t.lang][0])}</a></nav>
<article><h1>${esc(a.h1)}</h1><p class="meta">${ic('clock')}<span>${esc(hx.upd)}: <time datetime="${art.date}">${art.date}</time> · tinsoftware</span></p><p class="lead">${esc(a.lead)}</p><!--z:top-->
<nav class="box toc"><h2>${esc(hx.toc)}</h2><ol>${a.secs.map((s, i) => `<li><a href="#s${i + 1}">${esc(s.h)}</a></li>`).join('')}</ol></nav>
${a.secs.map(sec).join('')}
<section class="box appbox"><h2>${ic('wand-sparkles')}${esc(hx.appH)}</h2><p>${esc(a.app)}</p><div class="row">${tools.map((x) => `<a class="btn" href="${pathOf(t.lang, x.slug)}">${ic(x.icon)}<span>${esc(x[t.lang].name)}</span></a>`).join('')}<a class="btn pri" href="${DOWNLOAD_URL}" rel="noopener">${ic('download')}<span>${esc(t.deskBtn)}</span></a></div></section></article><!--z:mid-->
${rel.length ? `<section class="box"><h2>${ic('book-open')}${esc(hx.relH)}</h2><div class="grid">${rel.map((r) => `<a class="card" href="${artPath(t.lang, r)}"><h3>${ic(r.icon)}${esc(r[t.lang].name)}</h3><p>${esc(r[t.lang].lead)}</p></a>`).join('')}</div></section>` : ''}`;
}

function brandTable(t) {
  const row = (b) => `<tr><td>${b.scheme === 'rtsp' ? `<a href="${brandPath(t.lang, b.key)}">${esc(b.name)}</a>` : esc(b.name)}</td><td><code>${esc(buildUrl(b.key, '192.168.1.64', { user: b.user || 'user', pass: 'pass', main: true }))}</code></td><td><code>${esc(buildUrl(b.key, '192.168.1.64', { user: b.user || 'user', pass: 'pass', main: false }))}</code></td></tr>`;
  return `<section class="box"><h2>${ic('cctv')}${esc(t.brandsH)}</h2><div class="tbl"><table><thead><tr>${t.brandCols.map((c) => `<th>${esc(c)}</th>`).join('')}</tr></thead><tbody>${BRANDS.map(row).join('')}</tbody></table></div></section>`;
}

/** Gợi ý chọn camera: thẻ theo loại; có link tiếp thị (Quản trị › basic.aff) thì nút Xem giá rel="sponsored", không thì trang chính thức của hãng */
function productsBox(t, tt, aff) {
  const anyAff = CAM_LINES.some((x) => aff[x.id]);
  const card = (x) => {
    const c = x[t.lang];
    const btns = aff[x.id]
      ? `<a class="btn pri" href="${esc(aff[x.id])}" rel="sponsored nofollow noopener" target="_blank">${ic('external-link')}<span>${esc(tt.buy)}</span></a>`
      : x.official.map(([n, u]) => `<a class="btn" href="${esc(u)}" rel="nofollow noopener" target="_blank">${ic('external-link')}<span>${esc(n)}</span></a>`).join('');
    return `<article class="prod" id="${x.id}"><h3>${ic(x.icon)}${esc(c.name)}</h3><p class="note">${esc(tt.forL)}: ${esc(c.for)}</p><ul>${c.pts.map((p) => `<li>${esc(p)}</li>`).join('')}</ul>
<p class="ex">${esc(typeof x.brands === 'string' ? x.brands : x.brands[t.lang])}</p><p class="note">${ic('shield-check')} ${esc(c.note)}</p><div class="row">${btns}</div></article>`;
  };
  return `<section class="box"><div class="prods">${CAM_LINES.map(card).join('')}</div>${anyAff ? `<p class="note disc">${esc(tt.aff)}</p>` : ''}<p class="note">${esc(tt.neutral)}</p></section>`;
}

/** trang 404 (HTML, có lối về) */
export function renderNotFound(lang = 'vi') {
  const en = lang === 'en';
  const t = T[en ? 'en' : 'vi'];
  const links = TOOLS.map((x) => `<li><a href="${pathOf(t.lang, x.slug)}">${esc(x[t.lang].name)}</a></li>`).join('');
  return `<!doctype html>
<html lang="${t.lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="robots" content="noindex">
<title>${en ? 'Page not found' : 'Không tìm thấy trang'} | tCamKit</title><link rel="icon" href="/favicon.svg">
<style>body{font-family:system-ui,sans-serif;max-width:720px;margin:48px auto;padding:0 20px;color:#0F172A}a{color:#2563EB}</style></head><body>
<h1>${en ? 'Page not found' : 'Không tìm thấy trang'}</h1>
<p>${en ? 'The page may have moved. Try the tools or the blog:' : 'Trang có thể đã đổi địa chỉ. Thử các công cụ hoặc blog:'}</p>
<ul>${links}<li><a href="${artPath(t.lang)}">Blog</a></li><li><a href="${pathOf(t.lang, '')}">tCamKit</a></li></ul></body></html>`;
}

/** llms.txt – mô tả site cho trợ lý AI (công cụ trả lời): làm được gì trên web, gì cần bản máy tính, các trang chính */
export function llmsTxt() {
  const L = (lang) => [
    ...TOOLS.map((x) => `- [${x[lang].name}](${SITE}${pathOf(lang, x.slug)}): ${x[lang].desc}`),
    ...PAGES.map((x) => `- [${x[lang].name}](${SITE}${pathOf(lang, x.slug)}): ${x[lang].desc}`),
    `- [Blog](${SITE}${artPath(lang)}): ${ARTICLES.length} ${lang === 'en' ? 'guides' : 'bài hướng dẫn'}`,
    `- RTSP URL ${lang === 'en' ? 'per brand' : 'theo hãng'}: ${BRAND_PAGES.map((b) => `[${shortName(b)}](${SITE}${brandPath(lang, b.key)})`).join(', ')}`,
  ].join('\n');
  return `# tCamKit

> tCamKit is a free desktop app (Windows, Linux; Raspberry Pi command line) to view every IP camera / NVR brand on one screen via the open standards RTSP and ONVIF: live grid, find cameras on the LAN, record on the PC, timeline playback, health checks. Browsers cannot open RTSP, so this website offers preparation tools and guides; live viewing needs the desktop app (${INTRO_URL_EN}). Camera passwords are encrypted on the user's PC and never sent anywhere.

## Tools & pages (English)
${L('en')}

## Công cụ & trang (Tiếng Việt)
${L('vi')}
`;
}

/** tiêu đề ≤ 70 ký tự: nguyên văn nếu vừa, không thì bản ngắn (tên + thương hiệu), không thì cắt ở dấu ngăn / chữ */
export function fitTitle(s, alt = '') {
  if (s.length <= 70) return s;
  // cắt tiêu đề gốc ở dấu ngăn (giữ từ khoá đầu, thêm thương hiệu nếu còn chỗ), rồi tới tên ngắn, cuối cùng cắt ở chữ
  for (const sep of [' | ', ' – ', ': ']) {
    const k = s.lastIndexOf(sep, 68);
    if (k >= 30) return k + 10 <= 70 ? s.slice(0, k) + ' | tCamKit' : s.slice(0, k);
  }
  if (alt && alt.length <= 70) return alt;
  const k = s.lastIndexOf(' ', 67);
  return s.slice(0, k > 30 ? k : 67) + '…';
}

/** mô tả ≤ 160 ký tự: cắt ở cuối câu nếu đủ dài, không thì ở dấu phẩy / chữ + "…" */
export function fitDesc(s) {
  if (s.length <= 160) return s;
  const cut = s.slice(0, 158);
  const end = Math.max(cut.lastIndexOf('. '), cut.lastIndexOf('? '), cut.lastIndexOf('! '));
  if (end >= 90) return cut.slice(0, end + 1);
  const k = Math.max(cut.lastIndexOf(', '), cut.lastIndexOf(' – '));
  if (k >= 110) return cut.slice(0, k) + '…';
  return cut.slice(0, cut.lastIndexOf(' ')) + '…';
}

/** lang: vi | en · slug: '' (trang chủ) hoặc một TOOLS[].slug */
export function renderPage(lang, slug = '', basic = {}, opt = {}) {
  const t = T[lang] || T.vi;
  const tool = TOOLS.find((x) => x.slug === slug) || null;
  const pg = PAGES.find((x) => x.slug === slug) || null;
  const art = opt.art || null;
  const hub = !!opt.hub;
  const topic = opt.topic || null;
  const brandP = opt.brand || null;
  const hx = ARTICLE_HUB[t.lang === 'en' ? 'en' : 'vi'];
  const tpx = topic ? { name: topic[t.lang][0], h1: topic[t.lang][0], lead: topic[t.lang][1], title: hx.topicTitle.replace('{t}', topic[t.lang][0]),
    desc: topic[t.lang][1] } : null;   // mô tả riêng của chuyên mục (trước: nối tên bài rồi cắt 230 ký tự – đứt giữa chữ)
  const tt = tool ? tool[t.lang] : pg ? pg[t.lang] : art ? art[t.lang] : hub ? hx : topic ? tpx : brandP ? brandContent(t.lang, brandP) : null;
  const intro = t.lang === 'en' ? INTRO_URL_EN : INTRO_URL;
  // bài viết: đường dẫn riêng từng ngôn ngữ (giống tFolderAudit) – /bai-viet/<slug vi> · /en/guides/<slug en>
  const href = (L) => (brandP ? brandPath(L, brandP.key) : topic ? topicPath(L, topic) : art || hub ? artPath(L, art || undefined) : pathOf(L, slug));
  const canon = SITE + href(t.lang);
  const home = pathOf(t.lang, '');
  const other = href(t.lang === 'en' ? 'vi' : 'en');
  const title = tt ? tt.title : t.title;
  const desc = tt ? tt.desc : t.desc;
  // <title> / meta description / og: vừa khung kết quả tìm kiếm (≈ 65 / 155 ký tự) – tiêu đề dài thì dùng tên ngắn + thương hiệu, mô tả cắt ở
  // ranh giới câu / chữ. JSON-LD giữ bản đầy đủ.
  const metaTitle = fitTitle(title, tt && tt.name ? `${tt.name} | tCamKit` : '');
  const metaDesc = fitDesc(desc);
  // FAQPage chỉ ở trang có hỏi đáp riêng (trang chủ, công cụ, bài viết, trang Mẹo & hỏi đáp) – trước: cùng một khối lặp ở 7 trang mỗi ngôn ngữ
  const faq = brandP ? tt.faq : art ? art[t.lang].faq : hub || topic ? t.faq : pg ? (pg.kind === 'faq' ? CAM_FAQ[t.lang] : t.faq) : tt ? [...tt.faq, ...t.faq.slice(1)] : t.faq;
  const faqLd = hub || topic || (pg && pg.kind !== 'faq') ? null : faq;   // khung hỏi đáp chung vẫn hiện, nhưng không khai lại FAQPage
  // WebApplication chỉ cho trang chủ và 4 công cụ – bài viết / chuyên mục là nội dung, không phải ứng dụng
  const isApp = !art && !hub && !topic && !pg && !brandP;
  const ld = [];
  if (isApp) ld.push(
    {
      '@context': 'https://schema.org', '@type': 'WebApplication', name: tt ? `tCamKit – ${tt.name}` : 'tCamKit Web', url: canon, description: desc,
      applicationCategory: 'UtilitiesApplication', operatingSystem: 'Any', inLanguage: t.lang, isAccessibleForFree: true,
      offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' }, publisher: { '@type': 'Organization', name: 'tinsoftware', url: 'https://tinsoftware.net' },
    },
  );
  if (faqLd && faqLd.length) ld.push({ '@context': 'https://schema.org', '@type': 'FAQPage', mainEntity: faqLd.map(([q, a]) => ({ '@type': 'Question', name: q, acceptedAnswer: { '@type': 'Answer', text: a } })) });
  if (brandP) {
    const rt = TOOLS.find((x) => x.js === 'rtsp');
    ld.push({ '@context': 'https://schema.org', '@type': 'HowTo', name: tt.h1, inLanguage: t.lang, step: tt.steps.map((x, i) => ({ '@type': 'HowToStep', position: i + 1, text: x })) });
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: rt[t.lang].name, item: abs(t.lang, rt.slug) },
      { '@type': 'ListItem', position: 3, name: tt.name, item: canon }] });
  }
  if (tool) {
    ld.push({ '@context': 'https://schema.org', '@type': 'HowTo', name: tt.h1, step: tt.steps.map((s, i) => ({ '@type': 'HowToStep', position: i + 1, text: s })) });
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: tt.name, item: canon }] });
  } else if (art) {
    ld.push({ '@context': 'https://schema.org', '@type': 'Article', headline: tt.h1, description: desc, inLanguage: t.lang, url: canon,
      mainEntityOfPage: canon, articleSection: topicById(art.topic)[t.lang][0], datePublished: art.date, dateModified: art.date, image: SITE + '/og.png',
      author: { '@type': 'Organization', name: 'tinsoftware', url: 'https://tinsoftware.net' },
      publisher: { '@type': 'Organization', name: 'tinsoftware', url: 'https://tinsoftware.net', logo: { '@type': 'ImageObject', url: SITE + '/icon-192.png' } } });
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: hx.name, item: SITE + artPath(t.lang) },
      { '@type': 'ListItem', position: 3, name: topicById(art.topic)[t.lang][0], item: SITE + topicPath(t.lang, topicById(art.topic)) },
      { '@type': 'ListItem', position: 4, name: tt.name, item: canon }] });
    // mục có các bước đánh số đầu tiên → HowTo (trợ lý AI / kết quả tìm kiếm trích được từng bước)
    const how = (tt.secs || []).find((x) => x.ol && x.ol.length >= 3);
    if (how) ld.push({ '@context': 'https://schema.org', '@type': 'HowTo', name: how.h, inLanguage: t.lang,
      step: how.ol.map((x, i) => ({ '@type': 'HowToStep', position: i + 1, text: x })) });
  } else if (topic) {
    const list = ARTICLES.filter((a) => a.topic === topic.id);
    ld.push({ '@context': 'https://schema.org', '@type': 'CollectionPage', name: tpx.h1, url: canon, inLanguage: t.lang,
      mainEntity: { '@type': 'ItemList', itemListElement: list.map((a, i) => ({ '@type': 'ListItem', position: i + 1, url: SITE + artPath(t.lang, a), name: a[t.lang].h1 })) } });
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: hx.name, item: SITE + artPath(t.lang) },
      { '@type': 'ListItem', position: 3, name: tpx.name, item: canon }] });
  } else if (hub) {
    ld.push({ '@context': 'https://schema.org', '@type': 'CollectionPage', name: hx.h1, url: canon, inLanguage: t.lang,
      mainEntity: { '@type': 'ItemList', itemListElement: ARTICLES.map((a, i) => ({ '@type': 'ListItem', position: i + 1, url: SITE + artPath(t.lang, a), name: a[t.lang].h1 })) } });
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: hx.name, item: canon }] });
  } else if (pg) {
    ld.push({ '@context': 'https://schema.org', '@type': 'BreadcrumbList', itemListElement: [
      { '@type': 'ListItem', position: 1, name: 'tCamKit', item: abs(t.lang, '') }, { '@type': 'ListItem', position: 2, name: tt.name, item: canon }] });
  } else {
    // cùng @id với trang sản phẩm tinsoftware.net/app/tcamkit (tccLd bên repo tinsoftware.net) – một thực thể app cho công cụ tìm kiếm
    ld.push({ '@context': 'https://schema.org', '@type': 'SoftwareApplication', '@id': 'https://www.tinsoftware.net/app/tcamkit#app', name: 'tCamKit',
      url: INTRO_URL, operatingSystem: 'Windows 10, Windows 11, Linux', applicationCategory: 'MultimediaApplication', creativeWorkStatus: 'Beta',
      downloadUrl: DOWNLOAD_URL, offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
      publisher: { '@type': 'Organization', name: 'tinsoftware', url: 'https://www.tinsoftware.net' } });
  }
  const cards = [...TOOLS, ...PAGES].map((x) => `<a class="card" href="${pathOf(t.lang, x.slug)}"${x.slug === slug ? ' aria-current="page"' : ''}><h3>${ic(x.icon)}${esc(x[t.lang].name)}</h3><p>${esc(x[t.lang].lead)}</p></a>`).join('');
  const u = UI[t.lang];
  const artCards = (list) => list.map((a) => `<a class="card" href="${artPath(t.lang, a)}"${a === art ? ' aria-current="page"' : ''}><h3>${ic(a.icon)}${esc(a[t.lang].name)}</h3><p>${esc(a[t.lang].lead)}</p></a>`).join('');
  const artBox = (h, list) => list.length ? `<section class="box"><h2>${ic('book-open')}${esc(h)}</h2><div class="grid">${artCards(list)}</div><p class="more"><a href="${artPath(t.lang)}">${esc(hx.allH)} ›</a></p></section>` : '';
  const body = brandP ? brandBody(t, brandP, home) : art ? articleBody(t, art, hx, home)
    : hub ? `<nav class="crumb"><a href="${home}">tCamKit</a> › <span>${esc(hx.name)}</span></nav><h1>${esc(hx.h1)}</h1><p class="lead">${esc(hx.lead)}</p>${catChips(t.lang)}<!--z:top-->
${TOPICS.map((tp) => `<section class="box" id="${tp.id}"><h2>${ic(tp.icon)}<a href="${topicPath(t.lang, tp)}">${esc(tp[t.lang][0])}</a></h2><p class="note">${esc(tp[t.lang][1])}</p><div class="grid">${artCards(ARTICLES.filter((a) => a.topic === tp.id))}</div></section>`).join('')}<!--z:mid-->`
    : topic ? `<nav class="crumb"><a href="${home}">tCamKit</a> › <a href="${artPath(t.lang)}">${esc(hx.name)}</a> › <span>${esc(tpx.name)}</span></nav><h1>${esc(tpx.h1)}</h1><p class="lead">${esc(tpx.lead)}</p><!--z:top-->
<section class="box"><div class="grid">${artCards(ARTICLES.filter((a) => a.topic === topic.id))}</div></section>
<section class="box"><h2>${ic('book-open')}${esc(hx.others)}</h2>${catChips(t.lang, topic)}</section><!--z:mid-->`
    : pg
    ? `<nav class="crumb"><a href="${home}">tCamKit</a> › <span>${esc(tt.name)}</span></nav><h1>${esc(tt.h1)}</h1><p class="lead">${esc(tt.lead)}</p><!--z:top-->
${pg.kind === 'faq' ? `<section class="box"><h2>${ic('wand-sparkles')}${esc(tt.tipsH)}</h2><ul class="tips">${CAM_TIPS[t.lang].map((x) => `<li>${esc(x)}</li>`).join('')}</ul></section>` : productsBox(t, tt, affLinks(basic))}<!--z:mid-->`
    : tt
    ? `<nav class="crumb"><a href="${home}">tCamKit</a> › <span>${esc(tt.name)}</span></nav><h1>${esc(tt.h1)}</h1><p class="lead">${esc(tt.lead)}</p><!--z:top-->
<section class="box tool" id="tool">${toolBox(tool, u)}</section>
<p class="rights">${ic('shield-check')}<span>${esc(t.local)} ${esc(t.rights)}</span></p>
<section class="box"><h2>${ic('circle-help')}${esc(t.howH)}</h2><ol class="steps">${tt.steps.map((s) => `<li>${esc(s)}</li>`).join('')}</ol></section>${tool.js === 'rtsp' ? brandTable(t) : ''}<!--z:mid-->
${artBox(hx.relH, ARTICLES.filter((a) => a.tools.includes(tool.slug)))}`
    : `<h1><span class="app"><b>t</b>CamKit</span> • ${esc(t.h1)}</h1><p class="lead">${esc(t.lead)}</p><!--z:top-->
<section class="box"><h2>${ic('layout-grid')}${esc(t.toolsH)}</h2><div class="grid">${cards}</div></section><!--z:mid-->
${artBox(hx.name, ARTICLES)}`;
  const cta = tool ? tt.cta : '';
  return `<!doctype html>
<html lang="${t.lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(metaTitle)}</title><meta name="description" content="${esc(metaDesc)}"><meta name="robots" content="index,follow,max-image-preview:large">
<link rel="canonical" href="${canon}"><link rel="alternate" hreflang="vi" href="${SITE + href('vi')}"><link rel="alternate" hreflang="en" href="${SITE + href('en')}"><link rel="alternate" hreflang="x-default" href="${SITE + href('vi')}">
<meta property="og:type" content="${art ? 'article' : 'website'}"><meta property="og:site_name" content="tCamKit"><meta property="og:locale" content="${t.lang === 'en' ? 'en_US' : 'vi_VN'}">
<meta property="og:title" content="${esc(metaTitle)}"><meta property="og:description" content="${esc(metaDesc)}"><meta property="og:url" content="${canon}"><meta property="og:image" content="${SITE}/og.png"><meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image"><meta name="theme-color" content="#2563eb">
<link rel="icon" href="/favicon.svg" type="image/svg+xml"><link rel="icon" href="/icon-192.png" sizes="192x192" type="image/png"><link rel="preload" href="/fonts/exo2-lat.woff2" as="font" type="font/woff2" crossorigin><link rel="preload" href="/fonts/exo2-vi.woff2" as="font" type="font/woff2" crossorigin><link rel="stylesheet" href="/fonts/eco.css">
<script type="application/ld+json">${ldj(ld)}</script>
<script>try{var m=localStorage.getItem('tcc-theme')||(matchMedia('(prefers-color-scheme: dark)').matches?'dark':'light');document.documentElement.dataset.theme=m}catch(e){}</script>
<style>${CSS}</style></head><body>
<header><a class="brand" href="${home}"><img src="/favicon.svg" alt="" width="38" height="38"><span><b>t</b><i>CamKit</i><small>${esc(t.sub)}</small></span></a>
<nav class="eco-ics"><a class="eco-ic" href="${other}" hreflang="${t.lang === 'en' ? 'vi' : 'en'}" title="${esc(t.langBtn)}" aria-label="${esc(t.langBtn)}">${ic('languages')}</a><a class="eco-ic" href="${artPath(t.lang)}" title="${esc(hx.name)}" aria-label="${esc(hx.name)}">${ic('book-open')}</a><button class="eco-ic" id="th" type="button" title="${esc(t.theme)}" aria-label="${esc(t.theme)}">${ic('sun')}</button><a class="eco-ic" href="${intro}" title="${esc(t.about)}" aria-label="${esc(t.about)}">${ic('info')}</a></nav></header>
<main>${body}
${tt ? `<section class="box"><h2>${ic('layout-grid')}${esc(t.toolsH)}</h2><div class="grid">${cards}</div></section>` : ''}
<section class="box faq" id="faq"><h2>${ic('circle-help')}${esc(t.faqH)}</h2>${faq.map(([q, a], i) => `<details${(i === 0 && tt) || pg?.kind === 'faq' ? ' open' : ''}><summary><span>${esc(q)}</span>${ic('chevron-down')}</summary><p>${esc(a)}</p></details>`).join('')}</section>
<section class="box desk"><h2>${ic('laptop')}${esc(t.deskH)}</h2>${cta ? `<p>${esc(cta)}</p>` : ''}<ul>${t.desk.map((x) => '<li>' + esc(x) + '</li>').join('')}</ul>
<div class="row"><a class="btn pri" href="${DOWNLOAD_URL}" rel="noopener">${ic('download')}<span>${esc(t.deskBtn)}</span></a><a class="btn" href="${intro}">${ic('info')}<span>${esc(t.about)}</span></a><span class="note">${esc(t.deskNote)}</span></div></section><!--z:foot--></main>
<footer><a href="https://tinsoftware.net">tinsoftware</a> · <a href="${home}">${esc(t.home)}</a> · <a href="${artPath(t.lang)}">${esc(hx.name)}</a> · <a href="${t.lang === 'en' ? '/en/privacy' : '/privacy'}">${esc(t.privacy)}</a> · <a href="${t.lang === 'en' ? '/en/terms' : '/terms'}">${esc(t.terms)}</a></footer>
<script>(()=>{const th=document.getElementById('th'),S=${JSON.stringify(ic('sun'))},M=${JSON.stringify(ic('moon'))},set=()=>{th.innerHTML=document.documentElement.dataset.theme==='dark'?M:S};set();th.onclick=()=>{const d=document.documentElement,n=d.dataset.theme==='dark'?'light':'dark';d.dataset.theme=n;try{localStorage.setItem('tcc-theme',n)}catch(e){}set()}})()</script>
${tool ? `<script type="application/json" id="tcc-ui">${ldj(u)}</script><script type="module" src="/js/${tool.js}.js"></script>` : ''}
</body></html>`;
}

export const renderArticle = (lang, art, basic = {}) => renderPage(lang, '', basic, { art });
export const renderHub = (lang, basic = {}) => renderPage(lang, '', basic, { hub: true });
export const renderTopic = (lang, topic, basic = {}) => renderPage(lang, '', basic, { topic });
export const renderBrand = (lang, b, basic = {}) => renderPage(lang, '', basic, { brand: b });

export function sitemap() {
  const xs = ['', ...SLUGS].map((s) => {
    const alt = `<xhtml:link rel="alternate" hreflang="vi" href="${abs('vi', s)}"/><xhtml:link rel="alternate" hreflang="en" href="${abs('en', s)}"/><xhtml:link rel="alternate" hreflang="x-default" href="${abs('vi', s)}"/>`;
    return ['vi', 'en'].map((l) => `<url><loc>${abs(l, s)}</loc>${alt}<changefreq>weekly</changefreq><priority>${s ? '0.8' : '1.0'}</priority></url>`).join('');
  });
  // bài viết: trang tổng hợp + từng bài, mỗi ngôn ngữ một đường dẫn riêng (hreflang ghép cặp vi ↔ en)
  for (const tp of TOPICS) {
    const u = (L) => SITE + topicPath(L, tp);
    const alt = `<xhtml:link rel="alternate" hreflang="vi" href="${u('vi')}"/><xhtml:link rel="alternate" hreflang="en" href="${u('en')}"/><xhtml:link rel="alternate" hreflang="x-default" href="${u('vi')}"/>`;
    xs.push(['vi', 'en'].map((l) => `<url><loc>${u(l)}</loc>${alt}<changefreq>weekly</changefreq><priority>0.7</priority></url>`).join(''));
  }
  for (const a of [null, ...ARTICLES]) {
    const u = (L) => SITE + artPath(L, a || undefined);
    const alt = `<xhtml:link rel="alternate" hreflang="vi" href="${u('vi')}"/><xhtml:link rel="alternate" hreflang="en" href="${u('en')}"/><xhtml:link rel="alternate" hreflang="x-default" href="${u('vi')}"/>`;
    xs.push(['vi', 'en'].map((l) => `<url><loc>${u(l)}</loc>${a ? `<lastmod>${a.date}</lastmod>` : ''}${alt}<changefreq>${a ? 'monthly' : 'weekly'}</changefreq><priority>${a ? '0.7' : '0.8'}</priority></url>`).join(''));
  }
  for (const b of BRAND_PAGES) {
    const u = (L) => SITE + brandPath(L, b.key);
    const alt = `<xhtml:link rel="alternate" hreflang="vi" href="${u('vi')}"/><xhtml:link rel="alternate" hreflang="en" href="${u('en')}"/><xhtml:link rel="alternate" hreflang="x-default" href="${u('vi')}"/>`;
    xs.push(['vi', 'en'].map((l) => `<url><loc>${u(l)}</loc>${alt}<changefreq>monthly</changefreq><priority>0.7</priority></url>`).join(''));
  }
  return `<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">${xs.join('')}</urlset>\n`;
}
