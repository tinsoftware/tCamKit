// tCamKit web – Kiểm tra webcam / camera USB: xem hình, độ phân giải, FPS thật, chụp ảnh – ngay trên trình duyệt, không gửi đi đâu.
import { U, $, f, say, download } from './ui.js';

let stream = null, frames = 0, t0 = 0, raf = 0;
const v = $('wv');
async function list() {
  try {
    const devs = (await navigator.mediaDevices.enumerateDevices()).filter((d) => d.kind === 'videoinput');
    $('wd').innerHTML = devs.map((d, i) => `<option value="${d.deviceId}">${d.label || 'Camera ' + (i + 1)}</option>`).join('');
  } catch { /* trình duyệt cũ */ }
}
function count() {
  frames++;
  const s = (performance.now() - t0) / 1000;
  if (s >= 1) {
    const tr = stream && stream.getVideoTracks()[0];
    const st = tr ? tr.getSettings() : {};
    $('wi').textContent = f(U.info, v.videoWidth, v.videoHeight, (frames / s).toFixed(1), tr ? tr.label : '');
    frames = 0; t0 = performance.now();
    if (st.width && st.width < 1280) $('wi').textContent += ' · ' + U.low;
  }
  raf = v.requestVideoFrameCallback ? v.requestVideoFrameCallback(count) : requestAnimationFrame(count);
}
async function start() {
  stop();
  const m = $('wm');
  if (!navigator.mediaDevices?.getUserMedia) return say(m, U.noApi, true);
  try {
    const id = $('wd').value;
    const res = +$('wr').value;
    stream = await navigator.mediaDevices.getUserMedia({ video: { deviceId: id ? { exact: id } : undefined, width: { ideal: res * 16 / 9 }, height: { ideal: res } }, audio: false });
    v.srcObject = stream;
    await v.play();
    say(m, U.ok);
    await list();
    frames = 0; t0 = performance.now();
    count();
    $('ws').disabled = false; $('wx').disabled = false;
  } catch (e) {
    say(m, e && e.name === 'NotAllowedError' ? U.denied : e && e.name === 'NotFoundError' ? U.none : String(e && e.message || e), true);
  }
}
function stop() {
  if (stream) stream.getTracks().forEach((t) => t.stop());
  stream = null;
  v.srcObject = null;
  $('ws').disabled = true; $('wx').disabled = true;
}
$('wg').addEventListener('click', start);
$('wx').addEventListener('click', () => { stop(); $('wi').textContent = ''; });
$('ws').addEventListener('click', () => {
  const c = document.createElement('canvas');
  c.width = v.videoWidth; c.height = v.videoHeight;
  c.getContext('2d').drawImage(v, 0, 0);
  c.toBlob((b) => download(b, 'webcam-' + new Date().toISOString().replace(/[:.]/g, '-') + '.jpg'), 'image/jpeg', 0.92);
});
list();
