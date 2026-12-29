// tCamKit web – lõi camera dùng chung các công cụ (bản JS của src/tcc_cams.pas – sửa mẫu hãng / công thức thì sửa CẢ HAI;
// CI so kết quả với tCamKit-cli --rtsp-url / --storage). Không phụ thuộc DOM – kiểm thử bằng node.

/** mẫu đường dẫn theo hãng: {ch} {ch02} {hik} {hiksub} {user} {pass} – giống BRANDS trong tcc_cams.pas */
export const BRANDS = [
  { key: 'hikvision', name: 'Hikvision / HiLook / HIKMICRO', scheme: 'rtsp', port: 554, main: '/Streaming/Channels/{hik}', sub: '/Streaming/Channels/{hiksub}', user: 'admin' },
  { key: 'ezviz', name: 'Ezviz', scheme: 'rtsp', port: 554, main: '/Streaming/Channels/{hik}', sub: '/Streaming/Channels/{hiksub}', user: 'admin' },
  { key: 'dahua', name: 'Dahua / KBVision / Amcrest', scheme: 'rtsp', port: 554, main: '/cam/realmonitor?channel={ch}&subtype=0', sub: '/cam/realmonitor?channel={ch}&subtype=1', user: 'admin' },
  { key: 'imou', name: 'Imou', scheme: 'rtsp', port: 554, main: '/cam/realmonitor?channel={ch}&subtype=0', sub: '/cam/realmonitor?channel={ch}&subtype=1', user: 'admin' },
  { key: 'tapo', name: 'TP-Link Tapo', scheme: 'rtsp', port: 554, main: '/stream1', sub: '/stream2', user: '' },
  { key: 'vigi', name: 'TP-Link VIGI', scheme: 'rtsp', port: 554, main: '/stream1', sub: '/stream2', user: 'admin' },
  { key: 'uniview', name: 'Uniview (UNV)', scheme: 'rtsp', port: 554, main: '/unicast/c{ch}/s0/live', sub: '/unicast/c{ch}/s1/live', user: 'admin' },
  { key: 'reolink', name: 'Reolink', scheme: 'rtsp', port: 554, main: '/h264Preview_{ch02}_main', sub: '/h264Preview_{ch02}_sub', user: 'admin' },
  { key: 'xmeye', name: 'XMeye / iCSee', scheme: 'rtsp', port: 554, main: '/user={user}&password={pass}&channel={ch}&stream=0.sdp?real_stream', sub: '/user={user}&password={pass}&channel={ch}&stream=1.sdp?real_stream', user: 'admin', authInPath: true },
  { key: 'yoosee', name: 'Yoosee', scheme: 'rtsp', port: 554, main: '/onvif1', sub: '/onvif2', user: 'admin' },
  { key: 'camhi', name: 'CamHi', scheme: 'rtsp', port: 554, main: '/11', sub: '/12', user: 'admin' },
  { key: 'axis', name: 'Axis', scheme: 'rtsp', port: 554, main: '/axis-media/media.amp?camera={ch}', sub: '/axis-media/media.amp?camera={ch}&resolution=640x360', user: 'root' },
  { key: 'hanwha', name: 'Hanwha Vision (Wisenet)', scheme: 'rtsp', port: 554, main: '/profile2/media.smp', sub: '/profile3/media.smp', user: 'admin' },
  { key: 'vivotek', name: 'Vivotek', scheme: 'rtsp', port: 554, main: '/live1s1.sdp', sub: '/live1s2.sdp', user: 'root' },
  { key: 'phone', name: 'IP Webcam', scheme: 'http', port: 8080, main: '/video', sub: '/video', user: '' },
];

/** giống UrlEncodePart: giữ A-Z a-z 0-9 - _ . ~, còn lại %XX theo từng byte UTF-8 */
/** %xx hỏng (VD "ad%zz") không làm hỏng cả lần dán / tệp */
function safeDecode(x) {
  try { return decodeURIComponent(x); } catch { return x; }
}

export function enc(s) {
  return Array.from(new TextEncoder().encode(String(s))).map((b) => {
    const c = String.fromCharCode(b);
    return /[A-Za-z0-9\-_.~]/.test(c) ? c : '%' + b.toString(16).toUpperCase().padStart(2, '0');
  }).join('');
}

export function brand(key) {
  return BRANDS.find((b) => b.key === String(key || '').toLowerCase()) || null;
}

export function fillPath(tpl, user, pass, ch) {
  ch = Math.max(1, parseInt(ch, 10) || 1);
  return tpl.replaceAll('{hiksub}', String(ch * 100 + 2)).replaceAll('{hik}', String(ch * 100 + 1))
    .replaceAll('{ch02}', String(ch).padStart(2, '0')).replaceAll('{ch}', String(ch))
    .replaceAll('{user}', enc(user || '')).replaceAll('{pass}', enc(pass || ''));
}

/** đường dẫn luồng đầy đủ (giống BuildUrl) – '' nếu thiếu IP / hãng lạ */
export function buildUrl(key, host, { port = 0, user = '', pass = '', ch = 1, main = true } = {}) {
  const b = brand(key);
  host = String(host || '').trim();
  if (!b || !host) return '';
  const tpl = main ? b.main : b.sub;
  port = parseInt(port, 10) || b.port;
  let auth = '';
  if (user && !b.authInPath) auth = enc(user) + (pass ? ':' + enc(pass) : '') + '@';
  let u = b.scheme + '://' + auth + host;
  if (!(b.scheme === 'rtsp' && port === 554) && !(b.scheme === 'http' && port === 80)) u += ':' + port;
  return u + fillPath(tpl, user, pass, ch);
}

/** ẩn mật khẩu: rtsp://admin:***@… và password=*** */
export function maskUrl(u) {
  u = String(u || '').replace(/(password=)[^&]*/i, '$1***');
  return u.replace(/^([a-z]+:\/\/[^:/@]+:)[^@/]*@/i, '$1***@');
}

// ----- dung lượng ổ ghi (giống EstimateKbps / StorageBytes / StorageDays / SuggestHdd) -----
export const RES = [['720p (1MP)', 1024], ['1080p (2MP)', 2048], ['3MP', 3072], ['2K (4MP)', 4096], ['5MP', 5120], ['6MP', 6144], ['4K (8MP)', 8192]];
export const CODECS = [['H.264', 1.0], ['H.264+', 0.6], ['H.265', 0.55], ['H.265+', 0.35]];
export const HDD_USABLE = 0.93;

export function estimateKbps(res, codec, fps) {
  const r = RES[res] || RES[1], c = CODECS[codec] || CODECS[0];
  fps = fps > 0 ? fps : 25;
  return Math.round(r[1] * c[1] * (0.3 + 0.7 * fps / 25));
}
export function storageBytes(kbps, cams, hours, days, motion = 100) {
  if (!(motion > 0)) motion = 100;
  return kbps * 1000 / 8 * 3600 * hours * days * cams * motion / 100;
}
export function storageDays(kbps, cams, hours, motion, tb) {
  const d = storageBytes(kbps, cams, hours, 1, motion);
  return d > 0 ? tb * 1e12 * HDD_USABLE / d : 0;
}
export function suggestHdd(bytes) {
  const tb = bytes / 1e12 / HDD_USABLE;
  for (const s of [1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 20]) if (s >= tb) return s + ' TB';
  return Math.trunc(tb / 20) + 1 + ' × 20 TB';
}
/** giống HumanBytes của tcc_sys (1024, 2 chữ số) */
export function humanBytes(b) {
  const u = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
  let i = 0;
  while (b >= 1024 && i < u.length - 1) { b /= 1024; i++; }
  return (i === 0 ? String(Math.round(b)) : b.toFixed(2)) + ' ' + u[i];
}

// ----- danh sách camera: tệp xuất thiết bị Dahua (SmartPSS / DSS – XML DeviceManager), M3U, CSV -----
/** đọc thuộc tính của <Device …/> (không cần DOMParser – chạy được trong node) */
function attrs(tag) {
  const o = {};
  for (const m of tag.matchAll(/([A-Za-z_:][\w:.-]*)="([^"]*)"/g)) o[m[1]] = m[2].replace(/&amp;/g, '&').replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"');
  return o;
}

/** → [{name, host, serial, user, port, brand, p2p}] – mật khẩu KHÔNG đọc (tệp Dahua đã mã hóa bằng khoá riêng của phần mềm đó) */
export function parseCamList(text, fileName = '') {
  const out = [];
  const t = String(text || '');
  if (/<DeviceManager/i.test(t) || /<Device\s/i.test(t)) {
    for (const m of t.matchAll(/<Device\s[^>]*>/gi)) {
      const a = attrs(m[0]);
      const dom = (a.domain || '').trim();
      const ip = (a.connect === '0' || !a.connect) && dom.includes('.');
      out.push({ name: (a.name || dom).trim(), host: ip ? dom : '', serial: ip ? '' : dom, user: a.username || '', port: +a.port || 0, brand: 'dahua', p2p: !ip });
    }
    return out;
  }
  const lines = t.split(/\r?\n/);
  let name = '';
  for (let ln of lines) {
    ln = ln.trim();
    if (!ln) continue;
    if (/^#EXTINF/i.test(ln)) { name = ln.slice(ln.lastIndexOf(',') + 1).trim(); continue; }
    if (ln.startsWith('#')) continue;
    const parts = ln.split(ln.includes(';') ? ';' : ',').map((x) => x.trim());
    const url = parts.find((x) => x.includes('://'));
    if (!url) continue;
    const m = /^([a-z]+):\/\/(?:([^:@/]*)(?::([^@/]*))?@)?([^/:]+)/i.exec(url);
    // bỏ tài khoản trong đường dẫn và mật khẩu ở tham số (?user=…&password=… kiểu XMeye / Foscam) – tệp xuất không kèm mật khẩu
    const clean = url.replace(/^([a-z]+:\/\/)[^@/]*@/i, '$1').replace(/([?&;](?:password|passwd|pass|pwd|loginpas|token)=)[^&;\s]*/gi, '$1');
    out.push({ name: name || (parts.length > 1 ? parts[0] : '') || (m ? m[4] : url), url: clean, host: m ? m[4] : '', user: m && m[2] ? safeDecode(m[2]) : '', brand: 'custom', p2p: false });
    name = '';
  }
  return out;
}

/** danh sách → M3U (VLC mở được) – không kèm mật khẩu; Brand cho thiết bị IP của tệp Dahua */
export function toM3u(cams, { main = true } = {}) {
  const rows = ['#EXTM3U'];
  for (const c of cams) {
    const u = c.url || (c.host ? buildUrl(c.brand || 'dahua', c.host, { user: c.user, ch: c.ch || 1, main }) : '');
    if (!u) continue;
    rows.push('#EXTINF:-1,' + c.name, u);
  }
  return rows.join('\n') + '\n';
}

/** danh sách → tệp .tcc của tCamKit bản máy tính (không mật khẩu – nhập rồi gõ lại trong app) */
export function toTcc(cams) {
  return JSON.stringify({
    app: 'tCamKit', version: 1,
    cameras: cams.map((c, i) => Object.fromEntries(Object.entries({
      id: 'w' + (i + 1).toString(16).padStart(7, '0'), name: c.name, brand: c.url ? 'custom' : c.brand, host: c.host || undefined, user: c.user || undefined,
      ch: c.ch || 1, url: c.url || undefined, group: c.p2p ? 'P2P' : undefined, serial: c.serial || undefined,
    }).filter(([, v]) => v !== undefined))),
  }, null, 2);
}
