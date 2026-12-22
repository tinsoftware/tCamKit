#!/usr/bin/env python3
"""Kiểm thử máy chủ MCP của tCamKit (stdio): python3 tests/test_mcp.py <tCamKit-cli> [cổng luồng giả]
Cần TCC_DATA trỏ tới thư mục dữ liệu có sẵn thiết bị thử (dữ liệu giả – 192.168.1.64, mật khẩu 'matkhau-bimat').
Kiểm tra: initialize, tools/list, list_devices KHÔNG lộ mật khẩu / tài khoản, device_status, storage_estimate, rtsp_url,
brands, recordings, gateway_events, lỗi tham số trả isError, (có luồng giả) snapshot trả ảnh JPEG."""
import json, subprocess, sys, base64

cli = sys.argv[1]
live = len(sys.argv) > 2
SECRET = 'matkhau-bimat'

p = subprocess.Popen([cli, '--mcp'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, encoding='utf-8')
nid = 0


def call(method, params=None, notify=False):
    global nid
    msg = {'jsonrpc': '2.0', 'method': method}
    if params is not None:
        msg['params'] = params
    if not notify:
        nid += 1
        msg['id'] = nid
    p.stdin.write(json.dumps(msg) + '\n')
    p.stdin.flush()
    if notify:
        return None
    line = p.stdout.readline()
    assert line, 'máy chủ không trả lời ' + method
    assert SECRET not in line, 'LỘ MẬT KHẨU trong ' + method
    r = json.loads(line)
    assert r.get('id') == nid, r
    return r


def tool(name, args=None):
    r = call('tools/call', {'name': name, 'arguments': args or {}})
    return r['result']


r = call('initialize', {'protocolVersion': '2025-06-18', 'capabilities': {}, 'clientInfo': {'name': 'test', 'version': '1'}})
assert r['result']['serverInfo']['name'] == 'tcamkit', r
call('notifications/initialized', notify=True)
tools = [t['name'] for t in call('tools/list')['result']['tools']]
for t in ['list_devices', 'device_status', 'recordings', 'gateway_events', 'camera_events', 'device_health', 'snapshot', 'find_cameras', 'storage_estimate', 'rtsp_url', 'brands']:
    assert t in tools, 'thiếu công cụ ' + t
r = tool('list_devices')
assert not r['isError'], r
devs = r['structuredContent']['devices']
assert len(devs) >= 1, devs
txt = json.dumps(r)
assert 'pass' not in json.dumps(devs[0]).lower().replace('has_password', ''), 'có trường mật khẩu'
assert 'user' not in devs[0], 'lộ tài khoản'
assert devs[0]['has_password'] is True
assert '***' in devs[0]['main_stream_masked'] or devs[0]['main_stream_masked'].startswith('http'), devs[0]
r = tool('device_status', {'device': devs[0]['name']})
assert r['structuredContent']['devices'][0]['status'] in ('online', 'offline', 'unknown'), r
r = tool('storage_estimate', {'cameras': 4, 'resolution': '4MP', 'codec': 'h265', 'days': 30})
assert r['structuredContent']['bytes'] > 0 and r['structuredContent']['suggested_hdd'], r
r = tool('storage_estimate', {'cameras': 8, 'hdd_tb': 4})
assert r['structuredContent']['days_of_recording'] > 0, r
r = tool('rtsp_url', {'brand': 'hikvision', 'host': '192.168.1.64', 'channel': 2})
assert r['structuredContent']['url'] == 'rtsp://admin:PASSWORD@192.168.1.64/Streaming/Channels/201', r
r = tool('brands')
assert r['structuredContent']['count'] > 10
r = tool('recordings')
assert not r['isError'], r
r = tool('gateway_events', {'limit': 5})
assert not r['isError'], r
r = tool('camera_events', {'limit': 5})
assert not r['isError'], r
r = tool('camera_events', {'since': 'sai'})
assert r['isError'] is True, r
r = tool('snapshot', {'device': 'khong-co-thiet-bi-nay'})
assert r['isError'] is True, r
r = tool('rtsp_url', {'brand': 'khong-co-hang'})
assert r['isError'] is True, r
r = call('khong/co')
assert r['error']['code'] == -32601, r
if live:
    r = tool('snapshot', {'device': 'Luong gia'})
    assert not r['isError'], r
    imgs = [c for c in r['content'] if c['type'] == 'image']
    assert imgs and base64.b64decode(imgs[0]['data'])[:2] == b'\xff\xd8', 'không phải JPEG'
    r = tool('device_status', {'device': 'Luong gia'})
    assert r['structuredContent']['devices'][0]['status'] == 'online', r
p.stdin.close()
p.wait(timeout=10)
print('MCP OK:', len(tools), 'công cụ' + (' + chụp ảnh từ luồng giả' if live else ''))
