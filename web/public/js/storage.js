// tCamKit web – Tính dung lượng ổ cứng ghi hình (cùng công thức tTool của bản máy tính).
import { U, $, f } from './ui.js';
import { RES, CODECS, estimateKbps, storageBytes, storageDays, suggestHdd, humanBytes } from './cam-core.js';

$('sr').innerHTML = RES.map((r, i) => `<option value="${i}"${i === 1 ? ' selected' : ''}>${r[0]}</option>`).join('');
$('sc').innerHTML = CODECS.map((c, i) => `<option value="${i}"${i === 2 ? ' selected' : ''}>${c[0]}</option>`).join('');
const num = (id) => +$(id).value || 0;
function run() {
  const kbps = num('sk') > 0 ? num('sk') : estimateKbps(num('sr'), num('sc'), num('sf'));
  const cams = Math.max(1, num('sn')), hours = Math.min(24, Math.max(1, num('sh'))), motion = Math.min(100, Math.max(1, num('sm') || 100));
  const b = storageBytes(kbps, cams, hours, Math.max(1, num('sd')), motion);
  $('so').textContent = f(U.need, kbps, humanBytes(b), cams, Math.max(1, num('sd')), suggestHdd(b));
  $('sdays').textContent = f(U.daysOut, (+storageDays(kbps, cams, hours, motion, Math.max(0.5, num('st'))).toFixed(1)).toLocaleString());
}
for (const el of document.querySelectorAll('#tool input,#tool select')) el.addEventListener('input', run);
run();
