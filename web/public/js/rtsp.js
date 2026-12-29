// tCamKit web – Tạo đường dẫn RTSP theo hãng (chạy trên trình duyệt, không gửi mật khẩu đi đâu).
import { U, $ } from './ui.js';
import { BRANDS, brand, buildUrl, maskUrl } from './cam-core.js';

const sel = $('rb');
sel.innerHTML = BRANDS.map((b) => `<option value="${b.key}">${b.name}</option>`).join('');
const q = new URLSearchParams(location.search).get('hang');
if (q && brand(q)) sel.value = q;

function run() {
  const b = brand(sel.value);
  if ($('ru').dataset.auto !== '0' && document.activeElement !== $('ru')) { $('ru').value = b.user; $('ru').dataset.auto = '1'; }
  const o = { port: $('rp').value, user: $('ru').value.trim(), pass: $('rw').value, ch: $('rc').value };
  const main = buildUrl(b.key, $('rh').value, { ...o, main: true });
  const sub = buildUrl(b.key, $('rh').value, { ...o, main: false });
  $('rm').value = main;
  $('rs').value = sub;
  $('rmask').textContent = main ? maskUrl(main) : U.needIp;
  $('rn').textContent = U.notes[b.key] || '';
}
// người dùng gõ tên đăng nhập → thôi tự điền theo hãng (đăng ký TRƯỚC run, không thì run ghi đè lần gõ đầu bằng tài khoản mặc định)
$('ru').addEventListener('input', () => { $('ru').dataset.auto = $('ru').value === '' ? '1' : '0'; });
for (const id of ['rb', 'rh', 'rp', 'ru', 'rw', 'rc']) $(id).addEventListener('input', run);
for (const [btn, src] of [['rcm', 'rm'], ['rcs', 'rs']]) {
  $(btn).addEventListener('click', async () => {
    try { await navigator.clipboard.writeText($(src).value); $('rmsg').textContent = U.copied; } catch { $(src).select(); }
  });
}
run();
