#!/usr/bin/env python3
"""tCamKit – broker MQTT 3.1.1 giả (chỉ nhận) để thử tCam Gateway: CONNECT (kiểm tra tài khoản nếu có), PUBLISH QoS 0, PINGREQ,
DISCONNECT. Ghi mỗi gói một dòng JSON vào tệp nhật ký (không ghi mật khẩu – chỉ đúng / sai). Dữ liệu giả.
Cách chạy: python3 tests/mqtt_fake.py <cổng> <nhật ký.jsonl> <giây chạy> [tài_khoản:mật_khẩu]"""
import json, socket, sys, threading, time

PORT, LOG, STOP = int(sys.argv[1]), sys.argv[2], time.time() + float(sys.argv[3])
AUTH = sys.argv[4].split(':', 1) if len(sys.argv) > 4 else None
lock = threading.Lock()


def log(rec):
    with lock, open(LOG, 'a', encoding='utf-8') as f:
        f.write(json.dumps(rec, ensure_ascii=False) + '\n')


def read_exact(s, n):
    b = b''
    while len(b) < n:
        c = s.recv(n - len(b))
        if not c:
            raise EOFError
        b += c
    return b


def read_packet(s):
    h = read_exact(s, 1)[0]
    mult, rem = 1, 0
    for _ in range(4):
        d = read_exact(s, 1)[0]
        rem += (d & 127) * mult
        mult *= 128
        if not d & 128:
            break
    else:
        raise ValueError('bad remaining length')
    return h, read_exact(s, rem)


def mstr(b, i):
    n = int.from_bytes(b[i:i + 2], 'big')
    return b[i + 2:i + 2 + n], i + 2 + n


def conn(s, addr):
    s.settimeout(120)
    cid = '?'
    try:
        h, b = read_packet(s)
        if h != 0x10:
            log({'type': 'error', 'msg': 'first packet not CONNECT'})
            return
        proto, i = mstr(b, 0)
        level, flags, keep = b[i], b[i + 1], int.from_bytes(b[i + 2:i + 4], 'big')
        i += 4
        cidb, i = mstr(b, i)
        cid = cidb.decode()
        will_topic = will_msg = None
        if flags & 0x04:
            wt, i = mstr(b, i)
            wm, i = mstr(b, i)
            will_topic, will_msg = wt.decode(), wm.decode()
        user = pw = None
        if flags & 0x80:
            u, i = mstr(b, i)
            user = u.decode()
        if flags & 0x40:
            p, i = mstr(b, i)
            pw = p.decode()
        ok = AUTH is None or (user == AUTH[0] and pw == AUTH[1])
        log({'type': 'connect', 'proto': proto.decode(), 'level': level, 'clean': bool(flags & 2), 'keepalive': keep,
             'client': cid, 'user': user, 'has_pass': pw is not None, 'auth_ok': ok,
             'will_topic': will_topic, 'will_msg': will_msg, 'will_retain': bool(flags & 0x20)})
        s.sendall(bytes([0x20, 2, 0, 0 if ok else 4]))
        if not ok:
            return
        while time.time() < STOP:
            h, b = read_packet(s)
            t = h >> 4
            if t == 3:
                topic, i = mstr(b, 0)
                if (h >> 1) & 3:
                    i += 2  # mã gói (QoS > 0 – Gateway không dùng)
                pl = b[i:]
                rec = {'type': 'publish', 'client': cid, 'topic': topic.decode(), 'retain': bool(h & 1),
                       'qos': (h >> 1) & 3, 'len': len(pl), 'jpeg': pl[:2] == b'\xff\xd8' and pl[-2:] == b'\xff\xd9'}
                if len(pl) <= 4096 and not rec['jpeg']:
                    try:
                        rec['payload'] = pl.decode()
                    except UnicodeDecodeError:
                        pass
                log(rec)
            elif t == 12:
                log({'type': 'ping', 'client': cid})
                s.sendall(b'\xd0\x00')
            elif t == 14:
                log({'type': 'disconnect', 'client': cid})
                return
            else:
                log({'type': 'other', 'client': cid, 'header': h})
    except (EOFError, ConnectionError, socket.timeout, OSError, ValueError) as e:
        log({'type': 'closed', 'client': cid, 'why': type(e).__name__})
    finally:
        s.close()


srv = socket.socket()
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(('127.0.0.1', PORT))
srv.listen(8)
srv.settimeout(0.5)
while time.time() < STOP:
    try:
        c, a = srv.accept()
    except socket.timeout:
        continue
    threading.Thread(target=conn, args=(c, a), daemon=True).start()
