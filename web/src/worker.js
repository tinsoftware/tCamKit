// tCamKit – bản web (Cloudflare Worker): tcamkit.tinsoftware.net
//  - Trang HTML dựng sẵn cho SEO: / · /en · /<công cụ> · /en/<công cụ> (page.js); công cụ chạy trên trình duyệt (public/js).
//  - Blog: /blog · /blog/<slug> · /blog/cat/<chuyên mục> · /en/blog/… (articles.js – TS-SKILL mục 5).
//  - Quản trị từ tVietCalendar › Quản trị › tCamKit › Thiết lập (basic.js): SEO trang chủ, robots, sitemap, ads.txt, mã chèn, khu vực chèn.
//  - /privacy, /terms → trang chính sách của tCamKit trên tinsoftware.net.
//  - Không nhận file của người dùng, không lưu gì.
import { renderPage, renderArticle, renderHub, renderTopic, renderBrand, BRAND_PAGES, brandPath, sitemap, SLUGS, SITE, INTRO_URL, INTRO_URL_EN, renderNotFound, llmsTxt } from './page.js';
import { articleBySlug, artPath, topicBySlug, topicPath, LEGACY_ROOT } from './articles.js';
import { getBasic, getZones, zonesWith, cspWith, htmlWith, robotsTxt, sitemapWith } from './basic.js';

export const VERSION = '0.1.0';

const CSP = "default-src 'self'; img-src 'self' data: blob: https:; media-src 'self' blob:; style-src 'self' 'unsafe-inline'; font-src 'self'; " +
  "script-src 'self' 'unsafe-inline'; connect-src 'self'; worker-src 'self' blob:; frame-ancestors 'none'; base-uri 'none'; form-action 'self'";
const SEC = { 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'strict-origin-when-cross-origin', 'Permissions-Policy': 'camera=(self), geolocation=(), microphone=()',
  'Strict-Transport-Security': 'max-age=31536000; includeSubDomains' };
// 404 dạng trang HTML (có lối về công cụ / blog) thay vì chữ trần
const notFound = (lang) => new Response(renderNotFound(lang), { status: 404, headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': CSP, ...SEC } });

const json = (obj, status = 200) => new Response(JSON.stringify(obj), { status, headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' } });

export default {
  async fetch(req, env = {}) {
    const url = new URL(req.url);
    const p = url.pathname.replace(/\/+$/, '') || '/';
    // một địa chỉ cho một trang: /blog/ → /blog (canonical không có dấu / cuối)
    if (url.pathname !== '/' && url.pathname.endsWith('/') && (req.method === 'GET' || req.method === 'HEAD')) return Response.redirect(url.origin + p + url.search, 301);
    if (p === '/api/v1/status') return json({ ok: true, app: 'tCamKit', version: VERSION, tools: SLUGS });
    if (p.startsWith('/api/')) return json({ ok: false, code: 'notfound' }, 404);
    if (p === '/privacy' || p === '/terms') return Response.redirect(INTRO_URL + p, 302);
    if (p === '/en/privacy' || p === '/en/terms') return Response.redirect(INTRO_URL_EN + p.slice(3), 302);
    // tóm tắt cho trợ lý AI / công cụ trả lời (llms.txt): web = công cụ chuẩn bị + blog, xem camera thật cần bản máy tính
    if (p === '/llms.txt') return new Response(llmsTxt(), { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
    if (p === '/sitemap.xml') return new Response(sitemapWith(sitemap(), await getBasic(env), SITE), { headers: { 'Content-Type': 'application/xml; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
    if (p === '/robots.txt') return new Response(robotsTxt(await getBasic(env), SITE), { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=300' } });
    if (p === '/ads.txt') {
      const ads = String((await getBasic(env)).adsTxt || '').trim();
      return ads ? new Response(ads + '\n', { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=300' } }) : new Response('Not found', { status: 404 });
    }
    // đường dẫn cũ của bài viết (20/12/2026): /bai-viet[/…], /en/guides[/…], /en/bai-viet → /blog[/…], /en/blog[/…]
    const old = /^(\/bai-viet|\/en\/guides|\/en\/bai-viet)(\/[a-z0-9-]+)?$/.exec(p);
    if (old) return Response.redirect(url.origin + (old[1] === '/bai-viet' ? '/blog' : '/en/blog') + (old[2] || '') + url.search, 301);
    // blog (TS-SKILL mục 5, mẫu tFolderAudit): /blog · /blog/<slug> · /blog/cat/<chuyên mục> (vi) – /en/blog · /en/blog/<slug> · /en/blog/cat/<category> (en);
    // /chuyen-muc/, /category/ → /cat/; slug của ngôn ngữ kia → 301 về đúng trang
    const bm = /^(\/en)?\/blog(?:\/(cat|chuyen-muc|category))?(?:\/([a-z0-9-]+))?$/.exec(p);
    if (bm) {
      if (req.method !== 'GET' && req.method !== 'HEAD') return new Response('Method not allowed', { status: 405 });
      const lang = bm[1] ? 'en' : 'vi', oth = lang === 'en' ? 'vi' : 'en';
      const nf = () => notFound(lang);
      let art = null, tp = null;
      if (bm[2]) {
        if (!bm[3]) return Response.redirect(url.origin + artPath(lang), 301);
        if (bm[2] !== 'cat') { const c = topicBySlug(lang, bm[3]) || topicBySlug(oth, bm[3]); return c ? Response.redirect(url.origin + topicPath(lang, c), 301) : nf(); }
        tp = topicBySlug(lang, bm[3]);
        if (!tp) { const o = topicBySlug(oth, bm[3]); return o ? Response.redirect(url.origin + topicPath(lang, o), 301) : nf(); }
      } else if (bm[3]) {
        art = articleBySlug(lang, bm[3]);
        if (!art) { const o = articleBySlug(oth, bm[3]); return o ? Response.redirect(url.origin + artPath(lang, o), 301) : nf(); }
      }
      const b = await getBasic(env), z = await getZones(env);
      const page = art ? renderArticle(lang, art, b) : tp ? renderTopic(lang, tp, b) : renderHub(lang, b);
      return new Response(zonesWith(htmlWith(page, b, false), z), {
        headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': cspWith(CSP, b, z), ...SEC },
      });
    }
    // trang RTSP từng hãng: /rtsp/<hãng> · /en/rtsp/<hãng>; /rtsp → công cụ Tạo link RTSP
    const rb = /^(\/en)?\/rtsp(?:\/([a-z0-9-]+))?$/.exec(p);
    if (rb) {
      const lang = rb[1] ? 'en' : 'vi';
      if (!rb[2]) return Response.redirect(url.origin + (rb[1] || '') + '/tao-link-rtsp', 301);
      const b = BRAND_PAGES.find((x) => x.key === rb[2]);
      if (!b) return notFound(lang);
      const bs = await getBasic(env), z = await getZones(env);
      return new Response(zonesWith(htmlWith(renderBrand(lang, b, bs), bs, false), z), {
        headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': cspWith(CSP, bs, z), ...SEC },
      });
    }
    // bài từng đặt ở gốc tên miền (/<slug>, /en/<slug> – 20/12/2026) → 301 về /blog/…
    const lg = /^(\/en)?\/([a-z0-9-]+)$/.exec(p);
    if (lg && LEGACY_ROOT.includes(lg[2])) return Response.redirect(url.origin + artPath(lg[1] ? 'en' : 'vi', articleBySlug('vi', lg[2])), 301);
    const m = /^(?:\/(en))?(?:\/([a-z0-9-]+))?$/.exec(p === '/' ? '' : p);
    if (m && (!m[2] || SLUGS.includes(m[2]))) {
      if (req.method !== 'GET' && req.method !== 'HEAD') return new Response('Method not allowed', { status: 405 });
      const b = await getBasic(env), z = await getZones(env);
      return new Response(zonesWith(htmlWith(renderPage(m[1] ? 'en' : 'vi', m[2] || '', b), b, !m[1] && !m[2]), z), {
        headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': cspWith(CSP, b, z), ...SEC },
      });
    }
    // đường dẫn lạ dưới /en → 404 thật (301 về trang chủ là "soft 404" – công cụ tìm kiếm coi là lỗi); còn lại: file tĩnh hoặc 404
    if (p.startsWith('/en/') && !p.startsWith('/en/fonts')) return notFound('en');
    if (env.ASSETS) {
      const r = await env.ASSETS.fetch(req);
      if (r.status === 404 && !/\.[a-z0-9]{2,5}$/i.test(p)) return notFound('vi');   // trang lạ (không phải tệp tĩnh) → 404 HTML
      return r;
    }
    return notFound('vi');
  },
};
