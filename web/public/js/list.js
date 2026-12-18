// tCamKit web – Chuyển danh sách camera: tệp xuất thiết bị Dahua (SmartPSS / DSS .xml), M3U, CSV → danh sách RTSP (M3U cho VLC)
// hoặc tệp .tcc nhập vào tCamKit. Đọc ngay trên trình duyệt; mật khẩu trong tệp Dahua đã mã hóa nên không dùng – nhập lại trong app.
import { U, $, f, say, download, baseName } from './ui.js';
import { parseCamList, toM3u, toTcc, buildUrl } from './cam-core.js';

let cams = [];
const esc = (x) => String(x).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);
function show(name) {
  const tb = $('lt');
  tb.innerHTML = cams.map((c) => {
    const u = c.url || (c.host ? buildUrl(c.brand, c.host, { user: c.user }) : '');
    return `<tr><td>${esc(c.name)}</td><td>${esc(c.host || '')}</td><td>${esc(c.user || '')}</td><td>${c.p2p ? esc(f(U.p2p, c.serial)) : `<code>${esc(u)}</code>`}</td></tr>`;
  }).join('');
  const p2p = cams.filter((c) => c.p2p).length;
  say($('lm'), cams.length ? f(U.found, cams.length, p2p) : U.nothing, !cams.length);
  $('lx').disabled = $('lc').disabled = !cams.length;
  $('lx').dataset.name = $('lc').dataset.name = baseName(name);
}
async function load(file) {
  cams = parseCamList(await file.text(), file.name);
  show(file.name);
}
$('lf').addEventListener('change', (e) => e.target.files[0] && load(e.target.files[0]));
$('lp').addEventListener('click', () => { cams = parseCamList($('la').value); show('cameras'); });
$('lx').addEventListener('click', (e) => download(new Blob([toM3u(cams)], { type: 'audio/x-mpegurl' }), e.currentTarget.dataset.name + '.m3u'));
$('lc').addEventListener('click', (e) => download(new Blob([toTcc(cams)], { type: 'application/json' }), e.currentTarget.dataset.name + '.tcc'));
const drop = $('tool');
drop.addEventListener('dragover', (e) => e.preventDefault());
drop.addEventListener('drop', (e) => { e.preventDefault(); const fl = e.dataTransfer.files[0]; if (fl) load(fl); });
