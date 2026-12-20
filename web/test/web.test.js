// tCamKit web – kiểm thử: node --test test/*.test.js (không cần mạng: basic.js tắt khi không có env.ASSETS)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import worker from '../src/worker.js';
import { SLUGS, SITE, TOOLS, PAGES, renderPage } from '../src/page.js';
import { ARTICLES, ARTICLE_HUB } from '../src/articles.js';
import { ICONS } from '../src/icons.js';
import { readFileSync } from 'node:fs';
import * as C from '../public/js/cam-core.js';

const get = (path) => worker.fetch(new Request('https://tcamkit.tinsoftware.net' + path), {});

test('trang chủ vi / en: canonical, hreflang, liên kết mọi công cụ, nút tải bản máy tính', async () => {
  for (const [path, lang] of [['/', 'vi'], ['/en', 'en']]) {
    const r = await get(path);
    assert.equal(r.status, 200);
    const h = await r.text();
    assert.match(h, new RegExp(`<html lang="${lang}">`));
    assert.ok(h.includes(`<link rel="canonical" href="${SITE}${path === '/' ? '/' : path}">`));
    assert.ok(h.includes('hreflang="en"') && h.includes('hreflang="x-default"'));
    for (const s of SLUGS) assert.ok(h.includes(`href="${lang === 'en' ? '/en' : ''}/${s}"`), s);
    assert.ok(h.includes('tCamKit-releases/releases/latest'));
    assert.ok(h.includes('"@type":"FAQPage"'));
    assert.ok(r.headers.get('content-security-policy').includes("default-src 'self'"));
    assert.ok(!/karaoke|tVid|tKar/i.test(h), 'không còn nội dung tMediaKit');
  }
});

test('trang công cụ: tiêu đề riêng, HowTo, nạp đúng file JS, chữ giao diện', async () => {
  const js = { 'tao-link-rtsp': 'rtsp', 'tinh-o-cung-camera': 'storage', 'kiem-tra-webcam': 'webcam', 'chuyen-danh-sach-camera': 'list' };
  assert.deepEqual(TOOLS.map((x) => x.slug).sort(), Object.keys(js).sort());
  for (const s of Object.keys(js)) {
    for (const pre of ['', '/en']) {
      const r = await get(`${pre}/${s}`);
      assert.equal(r.status, 200, s);
      const h = await r.text();
      assert.ok(h.includes(`<script type="module" src="/js/${js[s]}.js">`), s);
      assert.ok(h.includes('id="tcc-ui"'), s);
      assert.ok(h.includes('"@type":"HowTo"'), s);
      assert.ok(h.includes(`<link rel="canonical" href="${SITE}${pre}/${s}">`), s);
    }
  }
  const vi = await (await get('/tao-link-rtsp')).text();
  assert.match(vi, /<title>Tạo link RTSP camera/);
  // bảng hãng cho SEO – mật khẩu mẫu, không phải dữ liệu thật
  assert.ok(vi.includes('rtsp://admin:pass@192.168.1.64/Streaming/Channels/101'));
  assert.ok(vi.includes('/cam/realmonitor?channel=1&amp;subtype=1'));
  const en = await (await get('/en/kiem-tra-webcam')).text();
  assert.match(en, /<title>Webcam test online/);
  assert.equal((await get('/kiem-tra-webcam')).headers.get('permissions-policy').includes('camera=(self)'), true);
});

test('sitemap, robots, chính sách, đường dẫn lạ', async () => {
  const sm = await (await get('/sitemap.xml')).text();
  assert.equal((sm.match(/<url>/g) || []).length, (SLUGS.length + 1) * 2);
  assert.match(await (await get('/robots.txt')).text(), /Sitemap: https:\/\/tcamkit\.tinsoftware\.net\/sitemap\.xml/);
  const pv = await get('/privacy');
  assert.equal(pv.status, 302);
  assert.equal(pv.headers.get('location'), 'https://tinsoftware.net/app/tcamkit/privacy');
  assert.equal((await get('/khong-co')).status, 404);
  assert.equal((await get('/en/khong-co')).status, 301);
  const st = await (await get('/api/v1/status')).json();
  assert.equal(st.ok, true);
});

// cùng kết quả với tCamKit-cli (src/tcc_cams.pas) – CI job linux so thêm trực tiếp với CLI
test('lõi camera JS giống tCamKit-cli: --rtsp-url', () => {
  assert.equal(C.buildUrl('hikvision', '192.168.1.64', { user: 'admin', pass: 'a@b#1', ch: 2 }), 'rtsp://admin:a%40b%231@192.168.1.64/Streaming/Channels/201');
  assert.equal(C.buildUrl('dahua', '10.0.0.5', { user: 'admin', pass: 'x', main: false }), 'rtsp://admin:x@10.0.0.5/cam/realmonitor?channel=1&subtype=1');
  assert.equal(C.buildUrl('xmeye', '10.0.0.6', { user: 'admin', pass: 'p' }), 'rtsp://10.0.0.6/user=admin&password=p&channel=1&stream=0.sdp?real_stream');
  assert.equal(C.buildUrl('reolink', 'cam.local', { user: 'admin', pass: 'Bí', ch: 3, port: 8554 }), 'rtsp://admin:B%C3%AD@cam.local:8554/h264Preview_03_main');
  assert.equal(C.buildUrl('phone', '192.168.1.9'), 'http://192.168.1.9:8080/video');
  assert.equal(C.buildUrl('hikvision', ''), '');
  assert.equal(C.maskUrl('rtsp://admin:secret@1.2.3.4/x'), 'rtsp://admin:***@1.2.3.4/x');
  assert.equal(C.maskUrl('rtsp://1.2.3.4/user=a&password=b&channel=1'), 'rtsp://1.2.3.4/user=a&password=***&channel=1');
});

test('lõi camera JS giống tCamKit-cli: --storage', () => {
  const k = C.estimateKbps(1, 2, 15);
  assert.equal(k, 811);
  const b = C.storageBytes(k, 8, 24, 30, 100);
  assert.equal(C.humanBytes(b), '1.91 TB');
  assert.equal(C.suggestHdd(b), '3 TB');
  assert.equal(C.estimateKbps(1, 2, 25), 1126);
  assert.equal(C.storageDays(1126, 8, 24, 100, 4).toFixed(1), '38.2');
});

test('chuyển danh sách: tệp xuất Dahua (mẫu giả), M3U, CSV – không đọc mật khẩu', () => {
  const xml = '<?xml version="1.0"?><DeviceManager version="2.0">' +
    '<Device name="Kho A" domain="192.168.1.64" port="37777" username="admin" password="QUJD" protocol="1" connect="0" />' +
    '<Device name="Cổng" domain="1A2B3C4PAZ00000" port="37777" username="admin" password="QUJD" protocol="1" connect="19" /></DeviceManager>';
  const L = C.parseCamList(xml, 'x.xml');
  assert.equal(L.length, 2);
  assert.deepEqual([L[0].host, L[0].p2p, L[1].serial, L[1].p2p], ['192.168.1.64', false, '1A2B3C4PAZ00000', true]);
  assert.ok(!JSON.stringify(L).includes('QUJD'));
  const m3u = C.toM3u(L);
  assert.ok(m3u.includes('#EXTINF:-1,Kho A\nrtsp://admin@192.168.1.64/cam/realmonitor?channel=1&subtype=0'));
  assert.ok(!m3u.includes('Cổng'));
  const tcc = JSON.parse(C.toTcc(L));
  assert.equal(tcc.cameras[1].serial, '1A2B3C4PAZ00000');
  assert.equal(tcc.cameras[0].pass, undefined);
  const M = C.parseCamList('#EXTM3U\n#EXTINF:-1,Sân\nrtsp://u:p@10.1.1.1/live\n');
  assert.deepEqual([M[0].name, M[0].url, M[0].user], ['Sân', 'rtsp://10.1.1.1/live', 'u']);
  assert.equal(C.parseCamList('ten,url\nCửa,rtsp://10.0.0.2/s1\n')[0].name, 'Cửa');
});

test('trang Mẹo & hỏi đáp, Gợi ý chọn camera: FAQPage, không nạp JS công cụ', async () => {
  for (const pg of PAGES) {
    for (const pre of ['', '/en']) {
      const r = await get(`${pre}/${pg.slug}`);
      assert.equal(r.status, 200, pg.slug);
      const h = await r.text();
      assert.ok(h.includes(`<link rel="canonical" href="${SITE}${pre}/${pg.slug}">`));
      assert.ok(h.includes('"@type":"BreadcrumbList"'));
      assert.ok(!h.includes('type="module"'), 'trang nội dung không nạp công cụ');
    }
  }
  const faq = await (await get('/meo-xem-camera')).text();
  assert.ok(faq.includes('"@type":"FAQPage"') && faq.includes('Xem camera trên máy tính bằng cách nào?'));
  assert.ok(faq.includes('Thủ thuật nhanh'));
  const home = await (await get('/')).text();
  for (const pg of PAGES) assert.ok(home.includes(`href="/${pg.slug}"`));
});

test('Gợi ý chọn camera: chưa cấu hình → chỉ trang hãng, không nhãn tiếp thị; có basic.aff → Xem giá rel=sponsored + công bố', () => {
  const plain = renderPage('vi', 'goi-y-camera', {});
  assert.ok(!plain.includes('sponsored') && !plain.includes('liên kết tiếp thị:'));
  assert.ok(plain.includes('https://www.hikvision.com'));
  const withAff = renderPage('vi', 'goi-y-camera', { aff: { 'nvr-kit': 'https://example.com/aff?x=1', 'indoor-ptz': 'javascript:alert(1)' } });
  assert.ok(withAff.includes('href="https://example.com/aff?x=1" rel="sponsored nofollow noopener"'));
  assert.ok(!withAff.includes('javascript:'), 'chỉ nhận https://');
  assert.ok(withAff.includes('liên kết tiếp thị'));
  const arr = renderPage('en', 'goi-y-camera', { aff: [{ id: 'poe-ip', url: 'https://example.com/p' }] });
  assert.ok(arr.includes('See price') && arr.includes('affiliate links'));
});

test('bài viết: Article + FAQPage + Breadcrumb 3 cấp, mục lục, liên kết hợp lệ, đủ 2 ngôn ngữ', async () => {
  const slugs = new Set(SLUGS);
  for (const a of ARTICLES) {
    assert.ok(ICONS[a.icon], `biểu tượng ${a.icon}`);
    for (const sl of [...a.tools, ...a.related]) assert.ok(slugs.has(sl), `${a.slug} → ${sl}`);
    for (const lang of ['vi', 'en']) {
      const x = a[lang];
      assert.ok(x && x.title && x.desc && x.h1 && x.secs.length >= 3 && x.faq.length >= 2 && x.app, `${a.slug} ${lang}`);
      assert.ok(x.desc.length <= 230, `${a.slug} ${lang}: mô tả quá dài (${x.desc.length})`);
      const r = await get(`${lang === 'en' ? '/en' : ''}/${a.slug}`);
      assert.equal(r.status, 200, a.slug);
      const h = await r.text();
      for (const k of ['"@type":"Article"', '"@type":"FAQPage"', '"@type":"BreadcrumbList"', 'property="og:type" content="article"', 'href="#s1"', `${lang === 'en' ? '/en' : ''}/${ARTICLE_HUB.slug}"`])
        assert.ok(h.includes(k), `${a.slug} ${lang}: ${k}`);
      assert.ok(!h.includes('type="module"'));
      // dữ liệu mẫu, không phải dữ liệu thật của người dùng
      assert.ok(!/CFEO|V360-|@gmail/i.test(h.replace('tinsoftware89@gmail.com', '')), a.slug);
    }
  }
  const hub = await (await get('/bai-viet')).text();
  assert.ok(hub.includes('"@type":"CollectionPage"'));
  for (const a of ARTICLES) assert.ok(hub.includes(`href="/${a.slug}"`), a.slug);
  const home = await (await get('/en')).text();
  assert.ok(home.includes('href="/en/rtsp-la-gi"'));
  const tool = await (await get('/tao-link-rtsp')).text();
  assert.ok(tool.includes('href="/rtsp-la-gi"'), 'công cụ có bài liên quan');
  const sm = await (await get('/sitemap.xml')).text();
  assert.ok(sm.includes('<lastmod>'));
});

test('wrangler run_worker_first có mọi trang', () => {
  const w = readFileSync(new URL('../wrangler.jsonc', import.meta.url), 'utf8');
  for (const s of SLUGS) assert.ok(w.includes(`"/${s}"`), s);
});
