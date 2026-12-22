#!/usr/bin/env python3
"""tCamKit – thiết bị giả phát sự kiện (dữ liệu giả) để kiểm thử tcc_events / --events.
Cách chạy: python3 tests/events_fake.py <cổng>
- Hikvision ISAPI  GET  /ISAPI/Event/notification/alertStream   (Basic admin:matkhau – sai → 401)
- Dahua CGI        GET  /cgi-bin/eventManager.cgi?action=attach…  (Basic admin:matkhau)
- ONVIF            POST /onvif/device_service (GetCapabilities → Events), /onvif/events (CreatePullPointSubscription),
                   /onvif/sub1 (PullMessages: lần đầu có bản kê Initialized – phải bỏ qua – rồi mỗi lần một sự kiện chuyển động kênh 2)"""
import base64, datetime, http.server, re, sys, time

PORT = int(sys.argv[1])
BASE = f'http://127.0.0.1:{PORT}'
AUTH = 'Basic ' + base64.b64encode(b'admin:matkhau').decode()
ENV = ('<?xml version="1.0"?><s:Envelope xmlns:s="http://www.w3.org/2003/05/soap-envelope" xmlns:tt="http://www.onvif.org/ver10/schema" '
       'xmlns:tev="http://www.onvif.org/ver10/events/wsdl" xmlns:wsnt="http://docs.oasis-open.org/wsn/b-2" xmlns:wsa="http://www.w3.org/2005/08/addressing" '
       'xmlns:tds="http://www.onvif.org/ver10/device/wsdl"><s:Body>{}</s:Body></s:Envelope>')
PULLS = {'n': 0}


def hik(etype, ch, state, extra=''):
    return (f'<EventNotificationAlert version="2.0" xmlns="http://www.hikvision.com/ver20/XMLSchema"><ipAddress>192.168.1.64</ipAddress>'
            f'<channelID>{ch}</channelID><dateTime>2026-12-22T10:00:00+07:00</dateTime><activePostCount>1</activePostCount>'
            f'<eventType>{etype}</eventType><eventState>{state}</eventState><activeState>{state}</activeState>{extra}'
            f'<eventDescription>{etype} alarm</eventDescription></EventNotificationAlert>')


def msg(topic, src, data, op='Changed'):
    return (f'<wsnt:NotificationMessage><wsnt:Topic Dialect="http://www.onvif.org/ver10/tev/topicExpression/ConcreteSet">{topic}</wsnt:Topic>'
            f'<wsnt:Message><tt:Message UtcTime="2026-12-22T03:00:00Z" PropertyOperation="{op}"><tt:Source>'
            f'<tt:SimpleItem Name="VideoSourceConfigurationToken" Value="{src}"/></tt:Source><tt:Data>{data}</tt:Data></tt:Message></wsnt:Message>'
            '</wsnt:NotificationMessage>')


class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.0'

    def auth_ok(self):
        if self.headers.get('Authorization') == AUTH:
            return True
        self.send_response(401)
        self.send_header('WWW-Authenticate', 'Basic realm="fake"')
        self.send_header('Content-Length', '0')
        self.end_headers()
        return False

    def body(self, text, ctype='application/xml'):
        b = text.encode()
        self.send_response(200)
        self.send_header('Content-Type', ctype)
        self.send_header('Content-Length', str(len(b)))
        self.end_headers()
        self.wfile.write(b)

    def do_GET(self):
        # ── sức khoẻ (tcc_health): Hikvision – ổ 2 lỗi, giờ lệch +10 phút, kênh 3 mất kết nối
        now = datetime.datetime.now().astimezone()
        if self.path == '/ISAPI/System/deviceInfo':
            if self.auth_ok():
                self.body('<DeviceInfo><deviceName>NVR</deviceName><model>DS-7608NI-K2</model><serialNumber>1A2B3C4PAZ00000</serialNumber>'
                          '<macAddress>00:11:22:33:44:55</macAddress><firmwareVersion>V4.30.085</firmwareVersion><firmwareReleasedDate>build 200917</firmwareReleasedDate></DeviceInfo>')
            return
        if self.path == '/ISAPI/ContentMgmt/Storage':
            if self.auth_ok():
                self.body('<storage><hddList><hdd><id>1</id><hddName>hdd1</hddName><status>ok</status><capacity>3815447</capacity><freeSpace>1024</freeSpace></hdd>'
                          '<hdd><id>2</id><hddName>hdd2</hddName><status>error</status><capacity>1907729</capacity><freeSpace>0</freeSpace></hdd></hddList></storage>')
            return
        if self.path == '/ISAPI/System/time':
            if self.auth_ok():
                t = (now + datetime.timedelta(minutes=10)).isoformat(timespec='seconds')
                self.body(f'<Time><timeMode>manual</timeMode><localTime>{t}</localTime><timeZone>CST-7:00:00</timeZone></Time>')
            return
        if self.path == '/ISAPI/ContentMgmt/InputProxy/channels/status':
            if self.auth_ok():
                self.body('<InputProxyChannelStatusList>' + ''.join(
                    f'<InputProxyChannelStatus><id>{i}</id><online>{"false" if i == 3 else "true"}</online></InputProxyChannelStatus>' for i in (1, 2, 3, 4)) +
                    '</InputProxyChannelStatusList>')
            return
        # Dahua – mọi thứ tốt, firmware 2018 (gợi ý xem bản mới)
        if self.path.startswith('/cgi-bin/magicBox.cgi'):
            if self.auth_ok():
                if 'getSystemInfo' in self.path:
                    self.body('deviceType=DHI-NVR4104HS\r\nserialNumber=1A2B3C4PAZ00001\r\n', 'text/plain')
                elif 'getDeviceType' in self.path:
                    self.body('type=DHI-NVR4104HS-P-4KS2\r\n', 'text/plain')
                else:
                    self.body('version=4.001.0000000.4.R, Build Date: 2018-03-12\r\n', 'text/plain')
            return
        if self.path.startswith('/cgi-bin/storageDevice.cgi'):
            if self.auth_ok():
                self.body('list.info[0].Detail[0].IsError=false\r\nlist.info[0].Detail[0].TotalBytes=2000000000000.000000\r\n'
                          'list.info[0].Detail[0].UsedBytes=1500000000000.000000\r\nlist.info[0].Name=/dev/sda\r\nlist.info[0].State=Success\r\n', 'text/plain')
            return
        if self.path.startswith('/cgi-bin/global.cgi'):
            if self.auth_ok():
                self.body('result=' + now.strftime('%Y-%m-%d %H:%M:%S') + '\r\n', 'text/plain')
            return
        if self.path.startswith('/ISAPI/Event/notification/alertStream'):
            if not self.auth_ok():
                return
            self.send_response(200)
            self.send_header('Content-Type', 'multipart/mixed; boundary=boundary')
            self.end_headers()
            parts = [hik('videoloss', 0, 'inactive'),  # nhịp sống – không phải sự kiện
                     hik('VMD', 1, 'active'),
                     hik('linedetection', 2, 'active', '<DetectionRegionList><DetectionRegionEntry><targetType>human</targetType></DetectionRegionEntry></DetectionRegionList>'),
                     hik('VMD', 1, 'inactive')]
            try:
                for _ in range(30):
                    for x in parts:
                        b = x.encode()
                        self.wfile.write(b'--boundary\r\nContent-Type: application/xml; charset="UTF-8"\r\nContent-Length: %d\r\n\r\n' % len(b) + b + b'\r\n')
                        self.wfile.flush()
                        time.sleep(0.3)
            except (BrokenPipeError, ConnectionResetError):
                pass
            return
        if self.path.startswith('/cgi-bin/eventManager.cgi'):
            if not self.auth_ok():
                return
            self.send_response(200)
            self.send_header('Content-Type', 'multipart/x-mixed-replace; boundary=myboundary')
            self.end_headers()
            lines = ['Heartbeat', 'Code=VideoMotion;action=Start;index=0', 'Code=CrossLineDetection;action=Start;index=2;data={"Object":{"ObjectType":"Human"}}',
                     'Code=VideoMotion;action=Stop;index=0', 'Code=SmartMotionVehicle;action=Start;index=1']
            try:
                for _ in range(30):
                    for ln in lines:
                        b = (ln + '\r\n').encode()
                        self.wfile.write(b'--myboundary\r\nContent-Type: text/plain\r\nContent-Length: %d\r\n\r\n' % len(b) + b + b'\r\n')
                        self.wfile.flush()
                        time.sleep(0.3)
            except (BrokenPipeError, ConnectionResetError):
                pass
            return
        self.send_response(404)
        self.send_header('Content-Length', '0')
        self.end_headers()

    def do_POST(self):
        body = self.rfile.read(int(self.headers.get('Content-Length', 0))).decode('utf-8', 'replace')
        m = re.search(r'<s:Body>\s*<\w+:(\w+)', body)
        op = m.group(1) if m else '?'
        if op == 'GetDeviceInformation':
            r = ('<tds:GetDeviceInformationResponse><tds:Manufacturer>Uniview</tds:Manufacturer><tds:Model>IPC2124</tds:Model>'
                 '<tds:FirmwareVersion>IPC_G6103-B0004</tds:FirmwareVersion><tds:SerialNumber>1A2B3C4PAZ00002</tds:SerialNumber>'
                 '<tds:HardwareId>V1</tds:HardwareId></tds:GetDeviceInformationResponse>')
        elif op == 'GetSystemDateAndTime':
            u = datetime.datetime.now(datetime.timezone.utc)
            r = ('<tds:GetSystemDateAndTimeResponse><tds:SystemDateAndTime><tt:UTCDateTime>'
                 f'<tt:Time><tt:Hour>{u.hour}</tt:Hour><tt:Minute>{u.minute}</tt:Minute><tt:Second>{u.second}</tt:Second></tt:Time>'
                 f'<tt:Date><tt:Year>{u.year}</tt:Year><tt:Month>{u.month}</tt:Month><tt:Day>{u.day}</tt:Day></tt:Date>'
                 '</tt:UTCDateTime></tds:SystemDateAndTime></tds:GetSystemDateAndTimeResponse>')
        elif op == 'GetCapabilities':
            r = f'<tds:GetCapabilitiesResponse><tds:Capabilities><tt:Events><tt:XAddr>{BASE}/onvif/events</tt:XAddr></tt:Events></tds:Capabilities></tds:GetCapabilitiesResponse>'
        elif op == 'CreatePullPointSubscription':
            r = (f'<tev:CreatePullPointSubscriptionResponse><tev:SubscriptionReference><wsa:Address>{BASE}/onvif/sub1</wsa:Address>'
                 '</tev:SubscriptionReference></tev:CreatePullPointSubscriptionResponse>')
        elif op == 'PullMessages':
            assert '<wsa:To>' in body, 'thiếu WS-Addressing To'
            PULLS['n'] += 1
            ms = ''
            if PULLS['n'] == 1:
                ms += msg('tns1:VideoSource/MotionAlarm', 'VideoSource_1', '<tt:SimpleItem Name="State" Value="false"/>', 'Initialized')
            ms += msg('tns1:RuleEngine/CellMotionDetector/Motion', 'VideoSource_2', '<tt:SimpleItem Name="IsMotion" Value="true"/>')
            time.sleep(0.5)
            r = f'<tev:PullMessagesResponse><tev:CurrentTime>2026-12-22T03:00:00Z</tev:CurrentTime>{ms}</tev:PullMessagesResponse>'
        else:
            r = f'<{op}Response/>'
        out = ENV.format(r).encode()
        self.send_response(200)
        self.send_header('Content-Type', 'application/soap+xml')
        self.send_header('Content-Length', str(len(out)))
        self.end_headers()
        self.wfile.write(out)

    def log_message(self, *a):
        pass


http.server.ThreadingHTTPServer(('127.0.0.1', PORT), H).serve_forever()
