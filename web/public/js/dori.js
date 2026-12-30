// tCamKit web – Tính khoảng cách nhận diện camera theo DORI (IEC 62676-4): mật độ điểm ảnh = số điểm ảnh ngang ÷ bề rộng cảnh.
import { U, $, f } from './ui.js';
import { DORI, fovOf, maxDist } from './dori-core.js';
const fmt = (x) => (x >= 10 ? x.toFixed(0) : x.toFixed(1));

function run() {
  const px = +$('dr').value;
  const mm = +$('dl').value;
  const custom = +$('dh').value;
  const fov = custom > 0 ? Math.min(179, custom) : fovOf(mm || 2.8);
  if (!(custom > 0)) $('dh').placeholder = fov.toFixed(0);
  $('dt').innerHTML = DORI.map((d, i) => `<tr><td>${U.dLevels[i]}</td><td>${d}</td><td><b>${fmt(maxDist(px, fov, d))} m</b></td></tr>`).join('');
  const dist = +$('dd').value;
  if (dist > 0) {
    const w = 2 * dist * Math.tan((fov * Math.PI) / 360);
    const dens = px / w;
    const k = DORI.findIndex((d) => dens >= d);
    $('do').textContent = f(U.dAt, dist, dens.toFixed(0), w.toFixed(1), k >= 0 ? U.dLevels[k] : U.dNone);
  } else $('do').textContent = '';
}
for (const el of document.querySelectorAll('#tool input,#tool select')) el.addEventListener('input', run);
$('dl').addEventListener('change', () => { if (+$('dl').value > 0) $('dh').value = ''; run(); });
run();
