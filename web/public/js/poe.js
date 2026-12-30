// tCamKit web – Tính nguồn PoE và chọn switch: tổng công suất + dự phòng, chuẩn PoE theo cổng cao nhất, số cổng, băng thông uplink.
import { U, $, f } from './ui.js';
import { classFor, SWITCH_PORTS } from './poe-core.js';

function run() {
  const n = (id) => Math.max(0, +$(id).value || 0);
  const groups = [[n('pc'), n('pw')], [n('pz'), n('pzw')], [n('po'), n('pow')]];
  const ports = groups.reduce((s, g) => s + g[0], 0);
  const total = groups.reduce((s, g) => s + g[0] * g[1], 0);
  const need = Math.ceil(total * (1 + n('ph') / 100));
  const maxW = Math.max(0, ...groups.filter((g) => g[0] > 0).map((g) => g[1]));
  const cls = classFor(maxW);
  const sw = SWITCH_PORTS.find((p) => p >= Math.ceil(ports * 1.2)) || SWITCH_PORTS.find((p) => p >= ports) || ports;
  const mbps = ((n('pc') + n('pz')) * n('pk')) / 1000;
  $('pout').textContent = f(U.pOut, total.toFixed(1), need, ports);
  $('pl').innerHTML = [
    f(U.pStd, cls ? cls[0] : '> 71.3 W'),
    f(U.pPorts, sw, Math.max(0, sw - ports)),
    f(U.pUp, mbps.toFixed(1), mbps <= 70 ? U.pUp100 : mbps <= 700 ? U.pUp1g : U.pUp10g),
  ].map((x) => `<li>${x}</li>`).join('');
}
for (const el of document.querySelectorAll('#tool input')) el.addEventListener('input', run);
run();
