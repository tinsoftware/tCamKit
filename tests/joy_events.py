#!/usr/bin/env python3
"""tCamKit – sinh chuỗi js_event giả (time u32, value s16, type u8, number u8) cho tests/joy_parse.pas.
Bản ghi type 0xFF = "in trạng thái". Cách chạy: python3 tests/joy_events.py <tệp ra>"""
import struct, sys
ev = lambda v, t, n: struct.pack('<IhBB', 0, v, t, n)
MARK = struct.pack('<IhBB', 0, 0, 0xFF, 0)
out = b''
# khởi tạo (0x80): 6 trục kiểu Xbox (xpad) về giữa, 8 nút nhả
out += b''.join(ev(0, 0x82, n) for n in range(6)) + b''.join(ev(0, 0x81, n) for n in range(8)) + MARK
out += ev(32767, 2, 0) + ev(-32767, 2, 1) + MARK          # cần trái phải hết + lên hết → X 1, Y 1
out += ev(3000, 2, 0) + ev(-3000, 2, 1) + MARK            # trong vùng chết → 0 0
out += ev(-16384, 2, 4) + MARK                            # cần phải đẩy lên một nửa → zoom vào ~0.41
out += ev(1, 1, 0) + ev(1, 1, 5) + MARK                   # nút 1 + nút 6 → bit 0 + bit 5 = 33
out += ev(0, 1, 0) + ev(0, 2, 4) + MARK                   # nhả nút 1, cần phải về giữa → nút 32
open(sys.argv[1], 'wb').write(out)
