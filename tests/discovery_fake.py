#!/usr/bin/env python3
"""tCamKit – giả thiết bị trả lời SADP (Hikvision, multicast 239.255.255.250:37020) và DHIP (Dahua, UDP 37810) để kiểm thử
tScan / --scan. Dữ liệu giả. Cách chạy: python3 tests/discovery_fake.py <giây>
Mỗi thiết bị trả lời từ địa chỉ riêng (127.0.0.2 / 127.0.0.3 – cả dải 127/8 là loopback trên Linux) và tự khai đúng địa chỉ đó: tCamKit lấy
địa chỉ NGUỒN của gói trả lời (địa chỉ tự khai giả mạo được)."""
import json, socket, struct, sys, threading, time
STOP = time.time() + float(sys.argv[1] if len(sys.argv) > 1 else 20)

def reply(src, data, addr):
    o = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        o.bind((src, 0))
    except OSError:   # máy không có 127.0.0.x khác (macOS) – gửi từ địa chỉ mặc định
        pass
    o.sendto(data, addr)
    o.close()

def sadp():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind(('', 37020))
    s.setsockopt(socket.IPPROTO_IP, socket.IP_ADD_MEMBERSHIP, struct.pack('4s4s', socket.inet_aton('239.255.255.250'), socket.inet_aton('0.0.0.0')))
    s.settimeout(0.5)
    while time.time() < STOP:
        try:
            data, addr = s.recvfrom(65535)
        except socket.timeout:
            continue
        if b'<Probe>' in data and b'inquiry' in data:
            uuid = data.split(b'<Uuid>')[1].split(b'</Uuid>')[0].decode()
            out = ('<?xml version="1.0" encoding="UTF-8"?><ProbeMatch><Uuid>%s</Uuid><Types>inquiry</Types><DeviceType>123</DeviceType>'
                   '<DeviceDescription>DS-7608NI-K2</DeviceDescription><DeviceSN>DS-7608NI-K20820201234ABCD</DeviceSN><CommandPort>8000</CommandPort>'
                   '<HttpPort>80</HttpPort><MAC>aa-bb-cc-00-11-22</MAC><IPv4Address>127.0.0.2</IPv4Address><Activated>false</Activated></ProbeMatch>') % uuid
            reply('127.0.0.2', out.encode(), addr)

def dhip():
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind(('', 37810))
    s.settimeout(0.5)
    while time.time() < STOP:
        try:
            data, addr = s.recvfrom(65535)
        except socket.timeout:
            continue
        if data[4:8] == b'DHIP' and b'DHDiscover.search' in data:
            body = json.dumps({'mac': 'aa:bb:cc:33:44:55', 'method': 'client.notifyDevInfo', 'params': {'deviceInfo': {
                'DeviceType': 'DHI-NVR4108HS', 'SerialNo': '7L0XXXXPAZ00000', 'Vendor': 'Dahua', 'IPv4Address': {'IPAddress': '127.0.0.3'}}}}).encode()
            hdr = b'\x20\x00\x00\x00DHIP' + b'\x00' * 8 + struct.pack('<I', len(body)) + b'\x00' * 4 + struct.pack('<I', len(body)) + b'\x00' * 4
            reply('127.0.0.3', hdr + body, addr)

threading.Thread(target=sadp, daemon=True).start()
dhip()
