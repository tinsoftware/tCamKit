#!/usr/bin/env python3
"""tCamKit – máy chủ ONVIF giả để kiểm thử PTZ / dò kênh (dữ liệu giả). Ghi tên lệnh SOAP nhận được vào tệp log.
Cách chạy: python3 tests/onvif_fake.py <cổng> <tệp log> [--skew <giây>] [--pass <mật khẩu>]
  --skew N: đồng hồ thiết bị lệch N giây so với máy; mọi lệnh (trừ GetSystemDateAndTime) phải có WS-Security với Created trong ±5 giây
            giờ của thiết bị, không thì trả NotAuthorized (như camera thật). GetSystemDateAndTime trả giờ đã lệch, không cần đăng nhập.
  --pass P: kiểm tra cả digest mật khẩu (Base64(SHA1(nonce + created + P))). Ghi "AUTH-FAIL <lệnh>" vào log khi từ chối."""
import base64, datetime, hashlib, http.server, re, sys
PORT, LOG = int(sys.argv[1]), sys.argv[2]
def opt(name):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else None
SKEW = int(opt('--skew')) if opt('--skew') is not None else None
PASS = opt('--pass')
def dev_now():
    return datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(seconds=SKEW or 0)
def auth_ok(body):
    created = re.search(r'Created[^>]*>([^<]+)<', body)
    if not created:
        return False
    try:
        t = datetime.datetime.strptime(created.group(1).strip(), '%Y-%m-%dT%H:%M:%SZ').replace(tzinfo=datetime.timezone.utc)
    except ValueError:
        return False
    if abs((t - dev_now()).total_seconds()) > 5:
        return False
    if PASS is not None:
        nonce = re.search(r'Nonce[^>]*>([^<]+)<', body)
        pw = re.search(r'Password[^>]*>([^<]+)<', body)
        if not nonce or not pw:
            return False
        dig = base64.b64encode(hashlib.sha1(base64.b64decode(nonce.group(1)) + created.group(1).strip().encode() + PASS.encode()).digest()).decode()
        if dig != pw.group(1).strip():
            return False
    return True
FAULT = ('<s:Fault><s:Code><s:Value>s:Sender</s:Value><s:Subcode><s:Value>ter:NotAuthorized</s:Value></s:Subcode></s:Code>'
         '<s:Reason><s:Text xml:lang="en">Sender not Authorized</s:Text></s:Reason></s:Fault>')
BASE = f'http://127.0.0.1:{PORT}'
ENV = '<?xml version="1.0"?><s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope" xmlns:tds="http://www.onvif.org/ver10/device/wsdl" xmlns:trt="http://www.onvif.org/ver10/media/wsdl" xmlns:tt="http://www.onvif.org/ver10/schema" xmlns:tptz="http://www.onvif.org/ver20/ptz/wsdl"><s:Body>{}</s:Body></s:Envelope>'
PRESETS = [('1', 'Cổng'), ('2', 'Bãi xe')]
def resp(op, body):
    if op == 'GetSystemDateAndTime':
        n = dev_now()
        return (f'<tds:GetSystemDateAndTimeResponse><tds:SystemDateAndTime><tt:DateTimeType>Manual</tt:DateTimeType><tt:UTCDateTime>'
                f'<tt:Time><tt:Hour>{n.hour}</tt:Hour><tt:Minute>{n.minute}</tt:Minute><tt:Second>{n.second}</tt:Second></tt:Time>'
                f'<tt:Date><tt:Year>{n.year}</tt:Year><tt:Month>{n.month}</tt:Month><tt:Day>{n.day}</tt:Day></tt:Date>'
                '</tt:UTCDateTime></tds:SystemDateAndTime></tds:GetSystemDateAndTimeResponse>')
    if op == 'GetDeviceInformation':
        return '<tds:GetDeviceInformationResponse><tds:Manufacturer>FakeCam</tds:Manufacturer><tds:Model>PTZ-2</tds:Model><tds:SerialNumber>1A2B3C4PAZ00000</tds:SerialNumber></tds:GetDeviceInformationResponse>'
    if op == 'GetStreamUri':
        t = re.search(r'ProfileToken>([^<]*)<', body).group(1)
        return f'<trt:GetStreamUriResponse><trt:MediaUri><tt:Uri>rtsp://127.0.0.1:8554/{t}</tt:Uri></trt:MediaUri></trt:GetStreamUriResponse>'
    if op == 'GetCapabilities':
        return f'<tds:GetCapabilitiesResponse><tds:Capabilities><tt:Media><tt:XAddr>{BASE}/onvif/media</tt:XAddr></tt:Media><tt:PTZ><tt:XAddr>{BASE}/onvif/ptz</tt:XAddr></tt:PTZ></tds:Capabilities></tds:GetCapabilitiesResponse>'
    if op == 'GetProfiles':
        p = ''
        for ch in (1, 2):
            for st in ('main', 'sub'):
                p += f'<trt:Profiles token="ch{ch}_{st}" fixed="true"><tt:Name>{st}</tt:Name><tt:VideoSourceConfiguration token="vsc{ch}"><tt:SourceToken>src{ch}</tt:SourceToken></tt:VideoSourceConfiguration></trt:Profiles>'
        return f'<trt:GetProfilesResponse>{p}</trt:GetProfilesResponse>'
    if op == 'GetPresets':
        return '<tptz:GetPresetsResponse>' + ''.join(f'<tptz:Preset token="{t}"><tt:Name>{n}</tt:Name></tptz:Preset>' for t, n in PRESETS) + '</tptz:GetPresetsResponse>'
    if op == 'SetPreset':
        PRESETS.append((str(len(PRESETS) + 1), re.search(r'PresetName>([^<]*)<', body).group(1)))
        return f'<tptz:SetPresetResponse><tptz:PresetToken>{len(PRESETS)}</tptz:PresetToken></tptz:SetPresetResponse>'
    return f'<tptz:{op}Response/>'
class H(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        body = self.rfile.read(int(self.headers.get('Content-Length', 0))).decode('utf-8', 'replace')
        m = re.search(r'<s:Body>\s*<\w+:(\w+)', body)
        op = m.group(1) if m else '?'
        tok = re.search(r'ProfileToken>([^<]*)<', body)
        vel = re.search(r'PanTilt x="([^"]*)" y="([^"]*)"', body)
        with open(LOG, 'a', encoding='utf-8') as f:
            f.write(op + (' ' + tok.group(1) if tok else '') + (f' {vel.group(1)},{vel.group(2)}' if vel and op == 'ContinuousMove' else '') + '\n')
        code = 200
        if (SKEW is not None or PASS is not None) and op != 'GetSystemDateAndTime' and not auth_ok(body):
            with open(LOG, 'a', encoding='utf-8') as f:
                f.write('AUTH-FAIL ' + op + '\n')
            out, code = ENV.format(FAULT).encode('utf-8'), 400
        else:
            out = ENV.format(resp(op, body)).encode('utf-8')
        self.send_response(code); self.send_header('Content-Type', 'application/soap+xml'); self.send_header('Content-Length', str(len(out))); self.end_headers(); self.wfile.write(out)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
