// tCamKit web – trang nội dung (không phải công cụ): Mẹo & hỏi đáp xem camera, Gợi ý chọn camera.
// Đây là NỘI DUNG CÔNG KHAI hiện cho người dùng. Liên kết tiếp thị (affiliate) KHÔNG ghi ở đây: lấy từ Quản trị
// (tVietCalendar › Quản trị › tCamKit › Thiết lập → basic.aff = { "<id dòng camera>": "<link>" } hoặc [{ id, url }]).
// Chưa có link affiliate thì nút dẫn tới trang chính thức của hãng (không phải liên kết tiếp thị).

/** Mẹo & hỏi đáp – mỗi mục [câu hỏi, trả lời] */
export const CAM_FAQ = {
  vi: [
    ['Xem camera trên máy tính bằng cách nào?', 'Có 3 cách: phần mềm máy tính của hãng (iVMS-4200 của Hikvision, SmartPSS của Dahua, Ezviz Studio, Imou Life PC…), trình phát VLC với đường dẫn RTSP, hoặc một phần mềm xem chung nhiều hãng như tCamKit. Cách 2 và 3 cần máy tính cùng mạng với camera.'],
    ['Nhà có camera nhiều hãng, xem chung một màn hình được không?', 'Được, nếu camera có RTSP hoặc ONVIF – gần như mọi camera IP và đầu ghi đều có. tCamKit dò camera trong mạng, tạo đường dẫn theo từng hãng rồi xếp tất cả lên một lưới 4, 9, 16 ô.'],
    ['Lấy địa chỉ IP của camera ở đâu?', 'Xem trong app của hãng (Cài đặt thiết bị › Thông tin / Mạng), trang quản trị router (danh sách thiết bị đang kết nối), hoặc dùng tính năng tìm camera (ONVIF, quét cổng 554) của tCamKit. Nên đặt IP cố định cho camera trong router để IP không đổi sau khi mất điện.'],
    ['Camera Ezviz, Imou, Tapo có xem bằng VLC được không?', 'Được trong mạng nội bộ: Ezviz dùng tài khoản admin + mã xác minh trên tem, Imou dùng admin + mã an toàn (Safety Code), Tapo cần tạo Tài khoản camera trong app Tapo. Dùng công cụ Tạo link RTSP ở trang này để ra đúng đường dẫn.'],
    ['Xem camera từ xa khi đi vắng có an toàn không?', 'An toàn nhất là dùng app chính thức của hãng (kết nối P2P mã hóa) hoặc VPN về mạng nhà. Không nên mở cổng RTSP / 80 / 8000 / 37777 trên router ra Internet – camera mở cổng là mục tiêu dò mật khẩu hằng ngày.'],
    ['Camera xem bị giật, chậm, trễ vài giây?', 'Xem nhiều camera cùng lúc thì dùng luồng phụ (độ phân giải thấp); bật H.265 nếu máy xem hỗ trợ; camera wifi nên đặt gần bộ phát hoặc dùng bộ kích sóng / mesh; độ trễ 1 – 3 giây qua cloud của hãng là bình thường, xem trong mạng nội bộ qua RTSP thường nhanh hơn.'],
    ['Camera wifi hay mất kết nối?', 'Kiểm tra sóng tại chỗ đặt camera (ít nhất 2 vạch), dùng băng tần 2,4 GHz (đa số camera không có 5 GHz), đặt IP cố định, tắt chế độ tiết kiệm điện của router với camera và cập nhật firmware. Camera ngoài trời xa nhà nên dùng dây mạng / PoE.'],
    ['Xem lại camera ngày hôm qua thế nào?', 'Camera wifi lưu trên thẻ nhớ hoặc cloud của hãng – xem lại trong app (mục Xem lại / Playback). Hệ thống đầu ghi lưu trên ổ cứng – xem trên đầu ghi, phần mềm máy tính của hãng, hoặc xuất đoạn video ra USB. tCamKit mở được video xuất từ đầu ghi (.mp4, .dav, .264).'],
    ['Thẻ nhớ bao nhiêu GB thì đủ?', 'Camera 2MP (1080p) H.265 ghi liên tục tốn khoảng 8 – 15 GB / ngày: thẻ 64 GB lưu được khoảng 4 – 7 ngày, 128 GB khoảng 9 – 14 ngày. Ghi theo chuyển động thì lâu hơn nhiều. Dùng thẻ loại High Endurance dành cho camera, và công cụ Tính dung lượng ổ cứng camera để tính sát hơn.'],
    ['Lắp camera có ghi âm có vi phạm pháp luật không?', 'Camera trong nhà mình để bảo vệ tài sản là bình thường; không quay vào nhà, nhà vệ sinh, phòng ngủ của người khác. Nơi làm việc, cửa hàng nên dán thông báo "Khu vực có camera". Hình ảnh, giọng nói là dữ liệu cá nhân – không đăng lên mạng khi chưa được đồng ý.'],
    ['Làm sao biết camera có bị người lạ truy cập?', 'Dấu hiệu: camera tự xoay, đèn sáng bất thường, có tài khoản lạ trong mục chia sẻ của app, đăng nhập lạ trong nhật ký đầu ghi. Đổi ngay mật khẩu (dài, không dùng lại), bật xác minh 2 bước cho tài khoản app, gỡ chia sẻ lạ, cập nhật firmware và đóng các cổng đã mở trên router.'],
    ['Quên mật khẩu đầu ghi / camera thì làm sao?', 'Mỗi hãng có cách đặt lại riêng: Hikvision / Dahua dùng mã QR hoặc email khôi phục trong mục Quên mật khẩu, camera wifi thường giữ nút Reset 5 – 10 giây rồi thêm lại vào app. Đặt lại sẽ xoá cấu hình (một số dòng xoá cả dữ liệu thẻ nhớ) – liên hệ đơn vị lắp đặt nếu không chắc.'],
  ],
  en: [
    ['How do I view cameras on a computer?', 'Three ways: the vendor desktop software (Hikvision iVMS-4200, Dahua SmartPSS, Ezviz Studio, Imou Life PC…), the VLC player with an RTSP URL, or a multi-brand viewer such as tCamKit. The last two need the computer on the same network as the camera.'],
    ['Can cameras of different brands share one screen?', 'Yes, if they speak RTSP or ONVIF – almost every IP camera and NVR does. tCamKit discovers cameras on the network, builds the URL for each brand and shows them all on one 4, 9 or 16-tile grid.'],
    ['Where do I find the camera IP address?', 'In the vendor app (device settings › Info / Network), the router admin page (connected devices), or with tCamKit camera discovery (ONVIF, port 554 scan). Give the camera a fixed IP in the router so it survives power cuts.'],
    ['Can Ezviz, Imou or Tapo cameras play in VLC?', 'Yes on the local network: Ezviz uses admin + the verification code on the label, Imou admin + the Safety Code, Tapo needs a Camera Account created in the Tapo app. Use the RTSP URL generator on this site for the exact URL.'],
    ['Is remote viewing safe?', 'The safest options are the official vendor app (encrypted P2P) or a VPN into your home network. Do not forward RTSP / 80 / 8000 / 37777 ports to the Internet – exposed cameras face password attacks every day.'],
    ['Video is choppy or seconds behind?', 'Use the sub stream when watching many cameras; enable H.265 if your viewer supports it; keep Wi-Fi cameras near the router or add a mesh / extender. 1 – 3 seconds of delay over vendor clouds is normal; RTSP on the local network is usually faster.'],
    ['My Wi-Fi camera keeps dropping offline?', 'Check signal at the mount point (at least 2 bars), use 2.4 GHz (most cameras lack 5 GHz), set a fixed IP, disable router power saving for the camera and update firmware. Outdoor cameras far from the house are better on cable / PoE.'],
    ['How do I watch yesterday\'s footage?', 'Wi-Fi cameras record to a memory card or the vendor cloud – use Playback in the app. NVR systems record to a hard drive – play back on the NVR, the vendor desktop software, or export clips to USB. tCamKit opens NVR exports (.mp4, .dav, .264).'],
    ['How big a memory card do I need?', 'A 2MP (1080p) H.265 camera recording continuously uses about 8 – 15 GB per day: 64 GB keeps about 4 – 7 days, 128 GB about 9 – 14 days. Motion-only recording lasts much longer. Use High Endurance cards made for cameras, and the CCTV storage calculator for a closer figure.'],
    ['Is recording audio legal?', 'Cameras protecting your own home are normal; do not point them into neighbours\' homes, bathrooms or bedrooms. Workplaces and shops should post a "CCTV in operation" notice. Images and voices are personal data – do not post them online without consent.'],
    ['How can I tell if someone else is accessing my camera?', 'Signs: the camera pans by itself, odd LED activity, unknown accounts in the app\'s sharing list, strange logins in the NVR log. Change the password (long, unique), turn on two-step verification for the app account, remove unknown shares, update firmware and close forwarded router ports.'],
    ['Forgot the NVR / camera password?', 'Each brand has its own reset: Hikvision / Dahua use a QR code or recovery email under Forgot password, Wi-Fi cameras usually need the Reset button held 5 – 10 seconds and re-adding in the app. Resetting wipes settings (some models also the memory card) – ask your installer if unsure.'],
  ],
};

/** Thủ thuật nhanh */
export const CAM_TIPS = {
  vi: ['Đổi mật khẩu mặc định ngay khi lắp; mỗi camera / đầu ghi một mật khẩu dài, không dùng lại mật khẩu email.', 'Cập nhật firmware camera và đầu ghi 3 – 6 tháng một lần.', 'Tắt UPnP trên router và không mở cổng camera ra Internet – xem từ xa bằng app hãng hoặc VPN.', 'Cho camera vào mạng wifi khách / VLAN riêng, tách khỏi máy tính làm việc.', 'Đặt IP cố định cho camera trong router.', 'Bật H.265 / H.265+ để giảm một nửa dung lượng ghi.', 'Xem nhiều camera trên điện thoại / lưới dùng luồng phụ cho mượt.', 'Bật đồng bộ giờ (NTP) – giờ sai làm video ghi khó tra cứu và đăng nhập ONVIF dễ lỗi.', 'Đặt camera tránh ngược sáng (cửa kính, đèn đường); hồng ngoại ban đêm cần khoảng trống trước ống kính.', 'Ghi theo chuyển động + vùng phát hiện để thẻ nhớ / ổ cứng lưu được lâu hơn, ít báo động giả.', 'Dùng thẻ nhớ High Endurance, kiểm tra thẻ còn ghi mỗi tháng.', 'Sao lưu cấu hình đầu ghi sau khi cài đặt xong.'],
  en: ['Change default passwords at install; a long, unique password per camera / NVR, never your email password.', 'Update camera and NVR firmware every 3 – 6 months.', 'Turn off UPnP and never forward camera ports – use the vendor app or a VPN remotely.', 'Put cameras on a guest Wi-Fi / separate VLAN, away from work computers.', 'Give each camera a fixed IP in the router.', 'Enable H.265 / H.265+ to halve recording size.', 'Use the sub stream for grids and phones for smooth viewing.', 'Turn on time sync (NTP) – a wrong clock makes footage hard to find and breaks ONVIF logins.', 'Avoid pointing cameras into backlight (glass doors, street lamps); night infrared needs clear space before the lens.', 'Record on motion with detection zones so storage lasts longer with fewer false alarms.', 'Use High Endurance memory cards and check monthly that they still record.', 'Back up the NVR configuration once set up.'],
};

/**
 * Gợi ý dòng camera theo nhu cầu. id cố định (khoá cho basic.aff). official: trang chính thức của hãng (không phải affiliate).
 * rtsp: xem được bằng tCamKit / VLC (RTSP / ONVIF) – ghi chú điều kiện ở note.
 */
export const CAM_LINES = [
  { id: 'indoor-ptz', icon: 'cctv', brands: 'Ezviz C6N · Imou Ranger 2 · TP-Link Tapo C200 / C210', official: [['Ezviz', 'https://www.ezviz.com'], ['Imou', 'https://www.imoulife.com'], ['Tapo', 'https://www.tapo.com']],
    vi: { name: 'Camera wifi trong nhà xoay 360°', for: 'Trông nhà, trông trẻ, cửa hàng nhỏ', pts: ['Xoay ngang / dọc, theo dõi chuyển động', 'Đàm thoại 2 chiều, ghi thẻ nhớ', 'Lắp nhanh, chỉ cần ổ điện + wifi'], note: 'Xem bằng tCamKit qua RTSP trong mạng nhà (Tapo cần tạo Tài khoản camera, Ezviz dùng mã xác minh).' },
    en: { name: 'Indoor Wi-Fi pan / tilt camera', for: 'Home, kids, small shops', pts: ['Pan / tilt with motion tracking', 'Two-way talk, memory card recording', 'Quick setup – power outlet + Wi-Fi'], note: 'Works in tCamKit over RTSP on the home network (Tapo needs a Camera Account, Ezviz uses the verification code).' } },
  { id: 'outdoor-wifi', icon: 'cctv', brands: 'Ezviz C3TN · Imou Bullet 2 · TP-Link Tapo C310 / C320WS', official: [['Ezviz', 'https://www.ezviz.com'], ['Imou', 'https://www.imoulife.com'], ['Tapo', 'https://www.tapo.com']],
    vi: { name: 'Camera wifi ngoài trời', for: 'Cổng, sân, nhà xe', pts: ['Chống nước bụi (IP66 / IP67)', 'Ban đêm có màu với đèn trợ sáng', 'Còi / đèn cảnh báo trên một số dòng'], note: 'Đặt nơi sóng wifi tốt; xa nhà thì cân nhắc camera PoE.' },
    en: { name: 'Outdoor Wi-Fi camera', for: 'Gates, yards, garages', pts: ['Weatherproof (IP66 / IP67)', 'Color night vision with spotlight', 'Siren / strobe on some models'], note: 'Mount where Wi-Fi is strong; far from the house consider PoE.' } },
  { id: 'nvr-kit', icon: 'hard-drive', brands: 'Hikvision · Dahua · KBVision', official: [['Hikvision', 'https://www.hikvision.com'], ['Dahua', 'https://www.dahuasecurity.com'], ['KBVision', 'https://kbvision.vn']],
    vi: { name: 'Bộ đầu ghi + camera có dây (4 – 8 mắt)', for: 'Nhà nhiều tầng, văn phòng, xưởng, cửa hàng', pts: ['Ghi 24/7 lên ổ cứng, xem lại nhiều ngày', 'Dây mạng / PoE ổn định, không phụ thuộc wifi', 'Mở rộng thêm camera về sau'], note: 'Đầu ghi có RTSP / ONVIF – xem mọi kênh bằng tCamKit, nhập danh sách từ phần mềm của hãng.' },
    en: { name: 'Wired NVR kit (4 – 8 cameras)', for: 'Multi-storey homes, offices, workshops, shops', pts: ['24/7 recording to hard drive, days of playback', 'Stable cable / PoE, no Wi-Fi dependence', 'Add cameras later'], note: 'NVRs speak RTSP / ONVIF – view every channel in tCamKit, import lists from the vendor software.' } },
  { id: 'poe-ip', icon: 'cctv', brands: 'Hikvision ColorVu · TP-Link VIGI · Reolink RLC-510A', official: [['Hikvision', 'https://www.hikvision.com'], ['VIGI', 'https://www.tp-link.com'], ['Reolink', 'https://reolink.com']],
    vi: { name: 'Camera IP PoE rời', for: 'Bổ sung cho hệ thống sẵn có, lắp chuyên nghiệp', pts: ['Một dây mạng vừa cấp nguồn vừa truyền hình', '4MP – 8MP, ống kính góc rộng', 'Chuẩn ONVIF – dùng chung đầu ghi khác hãng'], note: 'Dễ xem bằng tCamKit nhất: RTSP / ONVIF bật sẵn trên hầu hết dòng.' },
    en: { name: 'Standalone PoE IP camera', for: 'Extending existing systems, pro installs', pts: ['One cable for power and video', '4MP – 8MP, wide lenses', 'ONVIF – works with other brands\' NVRs'], note: 'Easiest in tCamKit: RTSP / ONVIF is on by default on most models.' } },
  { id: '4g-solar', icon: 'cctv', brands: { vi: 'Ezviz · Imou · Reolink (dòng 4G / pin mặt trời)', en: 'Ezviz · Imou · Reolink (4G / solar models)' }, official: [['Ezviz', 'https://www.ezviz.com'], ['Imou', 'https://www.imoulife.com'], ['Reolink', 'https://reolink.com']],
    vi: { name: 'Camera 4G / pin năng lượng mặt trời', for: 'Vườn, trang trại, công trình, nơi không có wifi / điện', pts: ['Dùng SIM 4G, không cần đi dây', 'Pin + tấm năng lượng mặt trời', 'Thức dậy khi có chuyển động'], note: 'Dòng dùng pin thường không có RTSP (chỉ xem qua app hãng) – kiểm tra trước nếu muốn xem bằng tCamKit.' },
    en: { name: '4G / solar battery camera', for: 'Gardens, farms, sites without Wi-Fi or power', pts: ['4G SIM, no cabling', 'Battery + solar panel', 'Wakes on motion'], note: 'Battery models usually lack RTSP (vendor app only) – check first if you want them in tCamKit.' } },
];

/** link affiliate theo id từ cấu hình quản trị: { id: url } hoặc [{ id, url }]; chỉ nhận https:// */
export function affLinks(basic) {
  const a = basic && basic.aff;
  const out = {};
  const ok = (u) => typeof u === 'string' && /^https:\/\/[^\s"'<>]+$/i.test(u.trim());
  if (Array.isArray(a)) { for (const x of a) if (x && typeof x.id === 'string' && ok(x.url)) out[x.id] = x.url.trim(); }
  else if (a && typeof a === 'object') { for (const [k, v] of Object.entries(a)) if (ok(v)) out[k] = v.trim(); }
  return out;
}
