#!/usr/bin/env python3
"""tCamKit – máy chủ ONVIF giả để kiểm thử PTZ / dò kênh (dữ liệu giả). Ghi tên lệnh SOAP nhận được vào tệp log.
Cách chạy: python3 tests/onvif_fake.py <cổng> <tệp log>"""
import http.server, re, sys
PORT, LOG = int(sys.argv[1]), sys.argv[2]
BASE = f'http://127.0.0.1:{PORT}'
ENV = '<?xml version="1.0"?><s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope" xmlns:tds="http://www.onvif.org/ver10/device/wsdl" xmlns:trt="http://www.onvif.org/ver10/media/wsdl" xmlns:tt="http://www.onvif.org/ver10/schema" xmlns:tptz="http://www.onvif.org/ver20/ptz/wsdl"><s:Body>{}</s:Body></s:Envelope>'
PRESETS = [('1', 'Cổng'), ('2', 'Bãi xe')]
def resp(op, body):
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
        out = ENV.format(resp(op, body)).encode('utf-8')
        self.send_response(200); self.send_header('Content-Type', 'application/soap+xml'); self.send_header('Content-Length', str(len(out))); self.end_headers(); self.wfile.write(out)
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
