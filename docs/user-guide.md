# tCamKit user guide

tCamKit shows cameras of **every brand on one screen**: Hikvision, HiLook, Ezviz, Dahua, Imou, Amcrest, Tapo, VIGI, Uniview,
Reolink, XMeye / iCSee, Yoosee, Axis, Hanwha, Vivotek and any ONVIF / RTSP camera. One window, 4 modes: **tLive** live view,
**tScan** find cameras, **tRec** recordings, **tTool** camera tools.
tCamKit connects straight from your computer to the cameras – images, recordings, camera lists and passwords are never sent anywhere.

> Preview release. Bugs or a brand to add: tinsoftware89@gmail.com

## 1. Installation

- **Windows 10 / 11 (64-bit):** download `tCamKit-win64.zip` from
  [Releases](https://github.com/tinsoftware/tCamKit-releases/releases/latest), unzip, run `tCamKit.exe`. No installer.
  SmartScreen may warn because the file is not signed: *More info* → *Run anyway*.
- **Linux (x86_64):** download `tCamKit-linux-x86_64.tar.gz`, unzip, install `libgtk2.0-0` and `ffmpeg`
  (`sudo apt install libgtk2.0-0 ffmpeg`), run `./tCamKit`.
- **The first time you view a camera** the app offers to download **ffmpeg** (about 130 MB, once) – the open-source tool that reads
  camera streams, takes snapshots and records.
- **Portable:** create an empty `portable.txt` next to `tCamKit.exe` → data is kept in the `data\` folder beside it.
- The computer must be on the **same local network** as the cameras / NVR (same router or VPN). tCamKit views cameras over **RTSP**,
  which almost every IP camera and NVR offers; cloud-only (P2P) cameras need their local IP address.

## 2. Home screen

Click one of the 4 cards, or **drop** onto the window – the app opens the right mode:
- camera lists (`.tcc`, `.m3u`, `.csv`, SmartPSS / DSS device export `.xml`) → tLive (imported into the grid);
- recordings, NVR exports (`.mp4`, `.dav`, `.264`…), images → tRec;
- an `rtsp://…` URL passed to the app → tTool (stream check).

**Home** (or Esc) goes back; each mode keeps its work (cameras keep recording) when you switch.
Inside a mode, the **header** has buttons to jump to tLive, tScan, tRec, tTool – or **Ctrl+1 … Ctrl+4**.

**Header** (right): **Language** (VI / EN) · **Text size** (90 – 175 %) · **Guide** (F1) · **About** · **Settings** (Ctrl+,).

**Settings**: **General** (language, text size, data folder) · **Tools** (ffmpeg, ffprobe, ffplay status) ·
**Linked apps** (open / install other tinsoftware apps: tFolderAudit, tNetKit, tVideoAuto, tCleanKit, tMediaKit) ·
**License & updates** (TCC-… key or tKit suite key TKS-…, update check).

## 3. tLive – Live view

| Task | How |
|---|---|
| Add a camera | **Add camera** → pick the brand, enter IP, channel, username, password → **Check stream** → **Save** |
| Multi-channel NVR | Add one camera per channel (same IP, **Channel** 1, 2, 3…) |
| ONVIF / other brands | Pick **ONVIF**, enter IP and login → **Get from ONVIF** (the app asks the camera for its stream URLs) |
| You have a URL | Pick **Custom URL** and paste `rtsp://…` (sub stream optional) |
| Grid size | **Grid** → 1, 4, 9, 16 tiles; with more cameras use **Previous / Next page** (Page Up / Page Down) |
| Full screen | Double-click a tile (or select it and press Enter / **Full screen**) – opens a low-latency ffplay window |
| Snapshot | Select a tile → **Snapshot**: full-resolution JPG in `Videos\tCamKit\<camera name>\` |
| Record | Select a tile → **Record**; click again (**Stop recording**) to stop. One MP4 every 15 minutes, video copied without re-encoding |
| Edit / delete | Select a tile → **Edit** / **Delete** (removes it from the list; recordings are kept) |
| Import / export | **Import list** (.tcc, .m3u, .csv, SmartPSS / DSS .xml) · **Export list** (.tcc / .m3u, without passwords) |

- Multi-tile grids use the **sub stream** (light) to spare the network and CPU; a 1-tile grid uses the **main stream** (sharp).
- On disconnect the tile shows why (wrong password, wrong URL, camera off…) and **reconnects automatically**. With a wrong password it
  waits 60 seconds between tries so the camera does not lock the account.
- **Camera details are personal data:** the whole list (names, addresses, usernames, passwords) is **encrypted with tCamKit's own scheme**
  (key bound to this install and computer) – nothing is stored in plain text; copied to another computer it cannot be read, the app keeps the
  old file and asks you to add the cameras again.
- **Saved passwords are never shown again**, not even inside the app: the Edit dialog leaves the password box empty (empty = keep, type to
  replace), URLs always show as `admin:***@…`, exports and the command line never include passwords. Forgot it? Reset it on the camera.
  Camera names, addresses and usernames (personal data) are shown in green.
- **Import from SmartPSS / DSS (Dahua):** in that software choose *Devices › Export* to an `.xml` file and drop it on tCamKit.
  The app takes names, addresses and usernames; **passwords in that file are encrypted by the other software, so they are left empty** –
  select each tile, click **Edit** and enter the password (tCamKit re-encrypts it with its own scheme). Devices added by **serial number (P2P)**
  need their local IP address.

## 4. tScan – Find cameras

1. Check the **Network range** (first 3 numbers of the IP, filled in from this computer, e.g. `192.168.1`).
2. Click **Discover**: the app asks ONVIF cameras on the network (WS-Discovery) and scans camera ports (554 RTSP, 80, 8000 Hikvision,
   37777 Dahua, 34567 XMeye, 9000 Reolink…) on all 254 addresses – about 10 – 30 seconds.
3. The table shows IP, **guessed brand**, name / model (ONVIF) and open ports. Select a row → **Add to grid** (or double-click):
   the camera dialog is pre-filled with brand and IP – enter the login, click **Get from ONVIF** or **Check stream**, then **Save**.
4. **Open web admin** opens the device web page in your browser.

tScan is **read-only**: it never tries passwords or changes device settings.

## 5. tRec – Recordings

- **Recordings** and **snapshots** of every camera, newest first (folder `Videos\tCamKit\<camera name>\`).
- **View** (Enter / double-click) plays a video with ffplay; images open in your image viewer.
- **Trim**: enter the start and length (min:sec) → a new MP4 next to it (stream copy, no re-encoding – very fast).
- **Open other video…** / drop: open NVR exports (`.mp4`, `.dav`, `.264`, `.h265`…).
- **Open folder**, **Delete** (asks first), **Refresh** (F5).

## 6. tTool – Camera tools

**RTSP URL builder** – pick the brand, enter IP, port (0 = default), channel, login, main / sub stream → the full URL.
**Copy URL** (paste into VLC, another NVR…) · **Check stream** (H.264 / H.265, resolution, frames per second, audio) · **View** · **Add to grid**.

| Brand | Main stream (channel 1) | Notes |
|---|---|---|
| Hikvision / HiLook / Ezviz | `/Streaming/Channels/101` (sub `102`) | Ezviz: password is the verification code on the label |
| Dahua / Amcrest / Imou | `/cam/realmonitor?channel=1&subtype=0` (sub `subtype=1`) | Imou: password is the Safety Code |
| Tapo / VIGI | `/stream1` (sub `/stream2`) | Tapo: create a *Camera Account* in the Tapo app |
| Uniview | `/unicast/c1/s0/live` (sub `s1`) | |
| Reolink | `/h264Preview_01_main` (sub `_sub`) | enable RTSP in camera settings |
| XMeye / iCSee | `/user=…&password=…&channel=1&stream=0.sdp` | the login is part of the URL |
| Yoosee · CamHi | `/onvif1` · `/11` | |

**Storage calculator** – resolution, codec (H.264, H.264+, H.265, H.265+), frames per second, cameras, hours per day, % of time recorded
(motion recording), retention days → storage needed and a suggested drive; enter **Drive you have** to see how many days it keeps.
Estimates use an average bitrate – busy scenes and noisy nights need more.

## 7. Command line

`tCamKit-cli` (next to `tCamKit.exe`) – for scripts, servers and mass deployment:

| Command | Does |
|---|---|
| `--brands` | brands and URL templates |
| `--rtsp-url <brand> <IP> [--user U] [--pass P] [--port N] [--ch N] [--sub]` | print the RTSP URL |
| `--list [--json]` · `--add <name> --brand <brand> --host <IP> …` · `--remove <name>` | manage the camera list |
| `--import <file>` · `--export <file.tcc\|m3u>` | import (.tcc, .m3u, .csv, SmartPSS / DSS .xml) / export (no passwords) |
| `--scan [--prefix 192.168.1] [--json]` | discover cameras on the network |
| `--onvif <IP> [--user U] [--pass P]` | ask an ONVIF camera: maker, model, stream URLs |
| `--probe <rtsp://… \| camera name>` | check a stream |
| `--snapshot <rtsp://… \| camera name> <image.jpg>` | take a snapshot |
| `--record <rtsp://… \| camera name> <folder> [--minutes N]` | record N minutes |
| `--storage [--res 1080p] [--codec h265] [--fps 15] [--cams 8] [--days 30] [--hdd 4]` | storage calculator |
| `--capabilities` · `--find-app <key>` · `--detect <file…>` · `--version` | tKit Link, diagnostics |

Exit codes: 0 ok · 1 error / not found · 2 bad arguments.

## 8. FAQ

**"Wrong username or password"?** Double-check in the vendor app. Ezviz uses the verification code on the label, Imou the Safety Code,
Tapo needs a *Camera Account* created in the Tapo app (not your TP-Link ID).

**"Cannot connect"?** The computer and camera must share a network; check the IP (tScan), the RTSP port (usually 554) and that RTSP is
enabled (Reolink, Ezviz).

**Can I view P2P cameras (added by serial number)?** Yes if the camera has RTSP and you know its local IP – use tScan to find it.
tCamKit does not use vendor cloud servers.

**Remote viewing?** Use a VPN into the camera network. Do not expose RTSP to the Internet – passwords get brute-forced.

**How much storage does recording need?** Use tTool › Storage calculator. A 1080p H.265 camera uses about 8 – 10 GB per day.

**Legal:** only view and record cameras you own or are allowed to access; recording other people must follow personal data protection rules.
