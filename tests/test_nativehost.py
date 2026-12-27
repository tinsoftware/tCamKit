#!/usr/bin/env python3
"""tCamKit – kiểm thử chương trình nhận của extension trình duyệt "tKit tinsoftware" (Native Messaging, tcc_nativehost).

  python3 tests/test_nativehost.py <tCamKit-cli> <thư mục tạm>

Trình duyệt chạy bản dòng lệnh với tham số chrome-extension://<id>/ – khung tin = 4 byte độ dài (little-endian) + JSON UTF-8.
"Bản giao diện" là script giả (ghi lại tham số được gọi) qua ManualPath của tKit Link (TKIT_APPS_INI) – không mở cửa sổ thật.
HOME, TCC_DATA đều là thư mục tạm. Kiểm tra: tkit.hello (pages, actions, pro, update, page), tcc.open (IP / URL trang web của
camera / URL rtsp có mật khẩu → chỉ host, mở "--camera <host>"; thiết bị đã có / chưa có), giá trị lạ → bad_params, nút popup
(--page …), tkit.open trang lạ, tkit.status / tcc.status, lệnh lạ, Firefox (tham số 2 = tkit@tinsoftware.net), KHÔNG lộ mật khẩu;
--browser-install / --browser-status / --browser-uninstall vào HOME tạm."""
import json, os, shutil, struct, subprocess, sys, time

CLI, T = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
EXT = 'chrome-extension://nijjajgpikhdjfnophlofihfamkgcmfd/'
SECRET = 'Bí-mật#42'
fails = 0


def check(name, cond, info=''):
    global fails
    print(('OK   ' if cond else 'LỖI ') + name + ('' if cond else '  ' + str(info)[:400]))
    if not cond:
        fails += 1


def enc(o):
    b = json.dumps(o, ensure_ascii=False).encode()
    return struct.pack('<I', len(b)) + b


def run(msgs, env, args=None):
    p = subprocess.run([CLI] + (args or [EXT]), input=b''.join(enc(m) for m in msgs), capture_output=True, timeout=60, env=env)
    out, d, i = {}, p.stdout, 0
    while i + 4 <= len(d):
        n = struct.unpack('<I', d[i:i + 4])[0]
        o = json.loads(d[i + 4:i + 4 + n].decode())
        out[o.get('id')] = o
        i += 4 + n
    check('khung tin đọc hết (không lẫn chữ khác trong stdout)', i == len(d) and p.returncode == 0, (p.returncode, d[i:i + 80]))
    check('không lộ mật khẩu camera trong mọi tin trả về', SECRET.encode() not in d and b'matkhau' not in d, d[:200])
    return out


def wait_launch(f):
    for _ in range(50):
        if os.path.exists(f) and open(f, encoding='utf-8').read().count('\n') >= 2:
            time.sleep(0.05)
            return open(f, encoding='utf-8').read().splitlines()
        time.sleep(0.1)
    return []


def reset(f):
    if os.path.exists(f):
        os.remove(f)


shutil.rmtree(T, ignore_errors=True)
home, data, fake = os.path.join(T, 'home'), os.path.join(T, 'data'), os.path.join(T, 'gui')
for d in (home, data, fake):
    os.makedirs(d, exist_ok=True)
launched = os.path.join(T, 'launched.txt')
gui = os.path.join(fake, 'tCamKit')
with open(gui, 'w') as f:
    f.write('#!/bin/sh\nprintf "%%s\\n" "$@" > "%s"\n' % launched)
os.chmod(gui, 0o755)
apps = os.path.join(T, 'apps.ini')
with open(apps, 'w', encoding='utf-8') as f:
    f.write('[tCamKit]\nManualPath=%s\n' % gui)
env = dict(os.environ, HOME=home, TCC_DATA=data, TKIT_APPS_INI=apps, TCC_LANG='vi')

# một camera có mật khẩu + một đầu ghi có địa chỉ dự phòng (dữ liệu giả)
subprocess.run([CLI, '--add', 'Cổng trước', '--brand', 'hikvision', '--host', '192.168.1.64', '--user', 'admin', '--pass', SECRET],
               env=env, check=True, capture_output=True)
subprocess.run([CLI, '--add', 'Đầu ghi kho', '--brand', 'dahua', '--host', '192.168.1.108', '--chans', '8', '--pass', 'matkhau',
                '--alt', 'kho.example.net:554'], env=env, check=True, capture_output=True)

r = run([{'id': 1, 'method': 'tkit.hello', 'lang': 'vi'},
         {'id': 2, 'method': 'tcc.open', 'params': {'value': 'http://192.168.1.64/doc/page/login.asp'}, 'lang': 'vi'}], env)
h = r.get(1, {}).get('result', {})
check('tkit.hello: key tcc, protocol 1, app tCamKit', h.get('key') == 'tcc' and h.get('protocol') == 1 and h.get('app') == 'tCamKit', h)
acts = {a['id']: a for a in h.get('actions', [])}
o = acts.get('tcc.open', {})
check('tkit.hello: tcc.open (selection,page · ipOrHost · action)',
      o.get('contexts') == ['selection', 'page'] and o.get('match') == 'ipOrHost' and o.get('kind') == 'action', acts)
check('tkit.hello: nút popup tcc.live / tcc.find / tcc.rec / tcc.health',
      all(acts.get(k, {}).get('contexts') == ['popup'] for k in ('tcc.live', 'tcc.find', 'tcc.rec', 'tcc.health')), acts)
check('tkit.hello: pages live, scan, rec, health…', {'live', 'scan', 'rec', 'tool', 'health'} <= {p['id'] for p in h.get('pages', [])}, h)
check('tkit.hello: pro / update / page', isinstance(h.get('pro'), bool) and 'update' in h and h.get('page') == 'https://tinsoftware.net/app/tcamkit', h)
check('tkit.hello: caps có page, camera', {'page', 'camera'} <= set(h.get('caps', [])), h.get('caps'))
res = r.get(2, {}).get('result', {})
check('tcc.open (URL trang web camera đã thêm): "Đã mở tCamKit ở thiết bị này"',
      res.get('summary') == 'Đã mở tCamKit ở thiết bị này' and res.get('level') == 'ok' and ['Tên thiết bị', 'Cổng trước'] in res.get('rows', []), r.get(2))
a = wait_launch(launched)
check('tcc.open: mở bản giao diện --camera 192.168.1.64', a == ['--camera', '192.168.1.64'], a)

reset(launched)
r = run([{'id': 3, 'method': 'tcc.open', 'params': {'value': 'rtsp://admin:%s@kho.example.net:554/cam/realmonitor?channel=1' % SECRET}}], env)
res = r.get(3, {}).get('result', {})
check('tcc.open (URL rtsp có mật khẩu, địa chỉ dự phòng): đúng đầu ghi, có số kênh',
      ['Tên thiết bị', 'Đầu ghi kho'] in res.get('rows', []) and ['Số kênh', '8'] in res.get('rows', []), r.get(3))
a = wait_launch(launched)
check('tcc.open: chỉ truyền host (bỏ tài khoản / cổng / đường dẫn)', a == ['--camera', 'kho.example.net'], a)

reset(launched)
r = run([{'id': 4, 'method': 'tcc.open', 'params': {'value': ' 10.0.0.77 '}, 'lang': 'en'}], env)
res = r.get(4, {}).get('result', {})
check('tcc.open (IP chưa có, en): mở hộp Thêm camera – level info, có chữ tiếng Anh',
      res.get('level') == 'info' and res.get('summary', '').startswith('Not in the list'), r.get(4))
a = wait_launch(launched)
check('tcc.open: IP chưa có vẫn mở --camera 10.0.0.77', a == ['--camera', '10.0.0.77'], a)

reset(launched)
r = run([{'id': 5, 'method': 'tcc.open', 'params': {'value': 'xin chào bạn'}},
         {'id': 6, 'method': 'tcc.open', 'params': {'value': '999.1.1.1'}},
         {'id': 7, 'method': 'tcc.open', 'params': {}},
         {'id': 8, 'method': 'tcc.open', 'params': {'value': 'a;rm -rf /'}},
         {'id': 9, 'method': 'tkit.open', 'params': {'page': 'khong-co'}},
         {'id': 10, 'method': 'khong.co'},
         {'id': 11, 'method': 'tkit.status'},
         {'id': 12, 'method': 'tcc.status', 'lang': 'en'},
         {'id': 13, 'method': 'tcc.health'}], env)
err = lambda k: r.get(k, {}).get('error', {}).get('code')
check('tcc.open: chữ thường → bad_params', err(5) == 'bad_params', r.get(5))
check('tcc.open: IP sai (999…) → bad_params', err(6) == 'bad_params', r.get(6))
check('tcc.open: thiếu value → bad_params', err(7) == 'bad_params', r.get(7))
check('tcc.open: ký tự lạ → bad_params', err(8) == 'bad_params', r.get(8))
check('tkit.open: trang lạ → bad_params', err(9) == 'bad_params', r.get(9))
check('lệnh lạ → unknown_method', err(10) == 'unknown_method', r.get(10))
ln = r.get(11, {}).get('result', {}).get('lines', [])
check('tkit.status: "2 thiết bị · 9 kênh đã thêm"', len(ln) == 1 and ln[0].get('text') == '2 thiết bị · 9 kênh đã thêm', r.get(11))
ln = r.get(12, {}).get('result', {}).get('lines', [])
check('tcc.status (en): có dòng', len(ln) == 1 and 'added' in ln[0].get('text', ''), r.get(12))
check('tcc.health: "Đã mở trong tCamKit"', r.get(13, {}).get('result', {}).get('summary') == 'Đã mở trong tCamKit', r.get(13))
a = wait_launch(launched)
check('tcc.health: mở --page health', a == ['--page', 'health'], a)

reset(launched)
r = run([{'id': 14, 'method': 'tkit.open', 'params': {'page': 'scan'}}], env, ['/tmp/x.json', 'tkit@tinsoftware.net'])
check('Firefox (tham số 2 = tkit@tinsoftware.net): tkit.open scan → ok', r.get(14, {}).get('result', {}).get('ok') is True, r.get(14))
a = wait_launch(launched)
check('tkit.open: mở --page scan', a == ['--page', 'scan'], a)

# khoá app (0.9) bật: không trả tên / hãng / số thiết bị – chỉ mở tCamKit (app tự hỏi mật khẩu)
subprocess.run([CLI, '--lock', 'set'], env=dict(env, TCC_NEW_LOCK_PASS='khoa1234'), check=True, capture_output=True)
reset(launched)
r = run([{'id': 16, 'method': 'tcc.open', 'params': {'value': '192.168.1.64'}},
         {'id': 17, 'method': 'tkit.status'}], env)
o = json.dumps(r.get(16), ensure_ascii=False)
check('khoá app: tcc.open vẫn mở --camera', wait_launch(launched) == ['--camera', '192.168.1.64'], r.get(16))
check('khoá app: tcc.open không lộ tên / hãng thiết bị', 'Cổng trước' not in o and 'Hikvision' not in o and 'khoá' in o, o)
ln = r.get(17, {}).get('result', {}).get('lines', [])
check('khoá app: tkit.status không báo số thiết bị', len(ln) == 1 and 'khoá' in ln[0].get('text', '') and 'thiết bị' not in ln[0].get('text', ''), r.get(17))
subprocess.run([CLI, '--lock', 'off'], env=dict(env, TCC_LOCK_PASS='khoa1234'), check=True, capture_output=True)

# chưa có bản giao diện → not_found
solo = os.path.join(T, 'solo')
os.makedirs(solo, exist_ok=True)
shutil.copy(CLI, os.path.join(solo, 'tCamKit-cli'))
CLI0, CLI = CLI, os.path.join(solo, 'tCamKit-cli')   # thư mục chỉ có bản dòng lệnh
r = run([{'id': 15, 'method': 'tcc.live'}], dict(env, TKIT_APPS_INI=os.path.join(T, 'trong.ini')))
CLI = CLI0
check('chưa có bản giao diện → not_found', r.get(15, {}).get('error', {}).get('code') == 'not_found', r.get(15))

# đăng ký chương trình nhận vào HOME tạm
bh = os.path.join(T, 'bh')
os.makedirs(os.path.join(bh, '.config', 'google-chrome'), exist_ok=True)
os.makedirs(os.path.join(bh, '.mozilla'), exist_ok=True)
eb = dict(env, HOME=bh)
p = subprocess.run([CLI, '--browser-install'], env=eb, capture_output=True, text=True)
mf = os.path.join(bh, '.config', 'google-chrome', 'NativeMessagingHosts', 'net.tinsoftware.tcc.json')
ok = p.returncode == 0 and os.path.isfile(mf)
if ok:
    m = json.load(open(mf, encoding='utf-8'))
    ok = m.get('name') == 'net.tinsoftware.tcc' and m.get('path') == CLI and EXT in m.get('allowed_origins', [])
check('--browser-install: tệp khai báo Chrome trỏ tCamKit-cli, đúng allowed_origins', ok, (p.returncode, p.stdout, p.stderr))
ff = os.path.join(bh, '.mozilla', 'native-messaging-hosts', 'net.tinsoftware.tcc.json')
check('--browser-install: Firefox (allowed_extensions tkit@tinsoftware.net)',
      os.path.isfile(ff) and 'tkit@tinsoftware.net' in open(ff, encoding='utf-8').read(), p.stdout)
p = subprocess.run([CLI, '--browser-status'], env=eb, capture_output=True, text=True)
check('--browser-status: Google Chrome đã kết nối', any(l.startswith('Google Chrome') and 'đã kết nối' in l for l in p.stdout.splitlines()), p.stdout)
p = subprocess.run([CLI, '--browser-uninstall', 'firefox'], env=eb, capture_output=True, text=True)
check('--browser-uninstall firefox: chỉ gỡ Firefox', not os.path.exists(ff) and os.path.exists(mf), p.stdout)
p = subprocess.run([CLI, '--browser-uninstall'], env=eb, capture_output=True, text=True)
check('--browser-uninstall: gỡ hết', not os.path.exists(mf), p.stdout)
b0 = os.path.join(T, 'bh0')
os.makedirs(b0, exist_ok=True)
p = subprocess.run([CLI, '--browser-install'], env=dict(env, HOME=b0), capture_output=True, text=True)
check('--browser-install không có trình duyệt → mã 1', p.returncode == 1, (p.returncode, p.stdout, p.stderr))

print('== TẤT CẢ ĐẠT' if fails == 0 else '== CÓ %d LỖI' % fails)
sys.exit(1 if fails else 0)
