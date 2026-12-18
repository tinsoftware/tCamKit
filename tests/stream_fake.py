#!/usr/bin/env python3
"""tCamKit – luồng camera giả nhiều kết nối (HTTP MPEG-TS, phát lặp theo thời gian thực) để thử Gateway: ghi hình,
chuyển động (tệp có đổi cảnh mỗi vòng), xem trên web – cùng lúc. Dữ liệu giả.
Cách chạy: python3 tests/stream_fake.py <cổng> <tệp.ts> <giây video> <giây chạy>"""
import http.server, socketserver, sys, time

PORT, FILE, DUR, STOP = int(sys.argv[1]), sys.argv[2], float(sys.argv[3]), time.time() + float(sys.argv[4])
DATA = open(FILE, 'rb').read()
RATE = len(DATA) / DUR  # byte / giây

class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header('Content-Type', 'video/mp2t')
        self.end_headers()
        t0, sent = time.time(), 0
        try:
            while time.time() < STOP:
                chunk = DATA[sent % len(DATA):][:18800]
                self.wfile.write(chunk)
                sent += len(chunk)
                ahead = sent / RATE - (time.time() - t0)
                if ahead > 0.5:
                    time.sleep(ahead - 0.5)
        except (BrokenPipeError, ConnectionResetError):
            pass

    def log_message(self, *a):
        pass

class S(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True

srv = S(('127.0.0.1', PORT), H)
srv.timeout = 0.5
while time.time() < STOP:
    srv.handle_request()
