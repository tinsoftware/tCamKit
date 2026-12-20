// tCamKit – bản web (Cloudflare Worker): tcamkit.tinsoftware.net
//  - Trang HTML dựng sẵn cho SEO: / · /en · /<công cụ> · /en/<công cụ> (page.js); công cụ chạy trên trình duyệt (public/js).
//  - Quản trị từ tVietCalendar › Quản trị › tCamKit › Thiết lập (basic.js): SEO trang chủ, robots, sitemap, ads.txt, mã chèn, khu vực chèn.
//  - /privacy, /terms → trang chính sách của tCamKit trên tinsoftware.net.
//  - Không nhận file của người dùng, không lưu gì.
import { renderPage, renderArticle, renderHub, sitemap, SLUGS, SITE, INTRO_URL } from './page.js';
import { articleBySlug, artPath, LEGACY_ROOT } from './articles.js';
import { getBasic, getZones, zonesWith, cspWith, htmlWith, robotsTxt, sitemapWith } from './basic.js';

export const VERSION = '0.1.0';

const CSP = "default-src 'self'; img-src 'self' data: blob: https:; media-src 'self' blob:; style-src 'self' 'unsafe-inline'; font-src 'self'; " +
  "script-src 'self' 'unsafe-inline'; connect-src 'self'; worker-src 'self' blob:; frame-ancestors 'none'; base-uri 'none'; form-action 'self'";
const SEC = { 'X-Content-Type-Options': 'nosniff', 'Referrer-Policy': 'strict-origin-when-cross-origin', 'Permissions-Policy': 'camera=(self), geolocation=(), microphone=()' };

const json = (obj, status = 200) => new Response(JSON.stringify(obj), { status, headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store' } });

export default {
  async fetch(req, env = {}) {
    const url = new URL(req.url);
    const p = url.pathname.replace(/\/+$/, '') || '/';
    if (p === '/api/v1/status') return json({ ok: true, app: 'tCamKit', version: VERSION, tools: SLUGS });
    if (p.startsWith('/api/')) return json({ ok: false, code: 'notfound' }, 404);
    if (p === '/privacy' || p === '/terms') return Response.redirect(INTRO_URL + p, 302);
    if (p === '/sitemap.xml') return new Response(sitemapWith(sitemap(), await getBasic(env), SITE), { headers: { 'Content-Type': 'application/xml; charset=utf-8', 'Cache-Control': 'public, max-age=3600' } });
    if (p === '/robots.txt') return new Response(robotsTxt(await getBasic(env), SITE), { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=300' } });
    if (p === '/ads.txt') {
      const ads = String((await getBasic(env)).adsTxt || '').trim();
      return ads ? new Response(ads + '\n', { headers: { 'Content-Type': 'text/plain; charset=utf-8', 'Cache-Control': 'public, max-age=300' } }) : new Response('Not found', { status: 404 });
    }
    // bài viết (giống tFolderAudit): /bai-viet[/<slug vi>] · /en/guides[/<slug en>]; slug của ngôn ngữ kia → 301 về đúng bài
    const am = /^(\/bai-viet|\/en\/guides)(?:\/([a-z0-9-]+))?$/.exec(p);
    if (am) {
      if (req.method !== 'GET' && req.method !== 'HEAD') return new Response('Method not allowed', { status: 405 });
      const lang = am[1] === '/en/guides' ? 'en' : 'vi';
      let art = null;
      if (am[2]) {
        art = articleBySlug(lang, am[2]);
        if (!art) {
          const o = articleBySlug(lang === 'en' ? 'vi' : 'en', am[2]);
          if (o) return Response.redirect(url.origin + artPath(lang, o), 301);
          return new Response('Not found', { status: 404, headers: { 'Content-Type': 'text/plain; charset=utf-8', ...SEC } });
        }
      }
      const b = await getBasic(env), z = await getZones(env);
      return new Response(zonesWith(htmlWith(art ? renderArticle(lang, art, b) : renderHub(lang, b), b, false), z), {
        headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': cspWith(CSP, b, z), ...SEC },
      });
    }
    // đường dẫn cũ (bài viết từng đặt ở gốc: /<slug>, /en/<slug>, /en/bai-viet) → 301 về đường dẫn mới
    const lg = /^(\/en)?\/([a-z0-9-]+)$/.exec(p);
    if (lg && LEGACY_ROOT.includes(lg[2])) {
      const lang = lg[1] ? 'en' : 'vi';
      const a = lg[2] === 'bai-viet' ? null : articleBySlug('vi', lg[2]);
      return Response.redirect(url.origin + artPath(lang, a || undefined), 301);
    }
    const m = /^(?:\/(en))?(?:\/([a-z0-9-]+))?$/.exec(p === '/' ? '' : p);
    if (m && (!m[2] || SLUGS.includes(m[2]))) {
      if (req.method !== 'GET' && req.method !== 'HEAD') return new Response('Method not allowed', { status: 405 });
      const b = await getBasic(env), z = await getZones(env);
      return new Response(zonesWith(htmlWith(renderPage(m[1] ? 'en' : 'vi', m[2] || '', b), b, !m[1] && !m[2]), z), {
        headers: { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'public, max-age=300', 'Content-Security-Policy': cspWith(CSP, b, z), ...SEC },
      });
    }
    // đường dẫn lạ dưới /en → trang chủ tiếng Anh; còn lại: file tĩnh (js, phông, ảnh) hoặc 404
    if (p.startsWith('/en/') && !p.startsWith('/en/fonts')) return Response.redirect(url.origin + '/en', 301);
    if (env.ASSETS) return env.ASSETS.fetch(req);
    return new Response('Not found', { status: 404 });
  },
};
