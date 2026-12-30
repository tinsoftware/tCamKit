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

**One window:** opening tCamKit again while it runs (shortcut, a file from Explorer) passes the file / command to the running window
(restored if minimized) – the same camera list is never opened twice.
**Explorer context menu** (Windows, turn on in Settings › General): **t C a m K i t ▸** on folders (*Play back recordings in this folder*,
*Open tCamKit – live view*), on videos `.mp4 .mkv .mov .ts .avi` (*Play back with tCamKit*) and on lists `.tcc .m3u .tccbak`.

**Home** (or Esc) goes back; each mode keeps its work (cameras keep recording) when you switch.
Inside a mode, the **header** has buttons to jump to tLive, tScan, tRec, tTool – or **Ctrl+1 … Ctrl+4**.

**Header:** click the **tCamKit logo / name** (top left) to open About. Right side: **version button** (always shown – text = the version you use,
colour = update status) · **Language** (VI / EN) · **Text size** (90 – 175 %) · **Guide** (F1) · **About** · **Settings** (Ctrl+,).
Changing the language / text size (header or Settings › General) **applies immediately** – no restart; recording, live view, camera
discovery, clip export… keep running, and an unlocked app does not ask for the password again.

| Version button | Meaning | Click |
|---|---|---|
| green ✓ **0.5.2** | latest version | opens About |
| orange **Version 0.5.3 available** / **Restart to update** | a new version / downloaded, waiting to install | see what's new & update / install and restart |
| red **0.5.0 · outdated** | a newer version has been out 30+ days, or you are 2+ versions behind | update |
| dark **0.5.2** | not checked yet / offline | check now |

**Settings**: **General** (language, text size, Explorer context menu, **Live view**: GPU decoding, pause live view when minimized /
in another mode – recording continues; data folder) · **Tools** (ffmpeg, ffprobe, ffplay status) ·
**Linked apps** (open / install other tinsoftware apps: tFolderAudit, tNetKit, tVideoAuto, tCleanKit, tMediaKit, tDesKit) ·
**AI assistants (MCP)** (button **Add to every AI assistant on this computer** – Claude Desktop, Claude Code, Cursor, Windsurf, VS Code,
Codex… – then ask *"Which cameras are offline?"*, *"Which hours did the front gate record yesterday?"*, *"Snapshot channel 2 of the warehouse
NVR"*; read-only, never returns camera passwords) · **License & updates** (TCC-… key or tKit suite key TKS-…, update check, **Install folder**:
Open folder · **Move…**).
Installing another tinsoftware app from Linked apps: pick **exactly the folder to install into** (no extra sub-folder; suggested next to your other tKit apps);
installed apps also get **Move…** – everything is copied and checked before the old folder is deleted, settings are kept, shortcuts are fixed.

**tKit tinsoftware browser extension** (Chrome, Edge, Brave, Cốc Cốc, Firefox): Settings › Linked apps › **Browser – tKit tinsoftware
extension** › **CONNECT BROWSERS** (current Windows account / user only, no admin rights; **Disconnect** to remove). Then in the browser:
- select a camera / NVR IP or host name (e.g. `192.168.1.64`), or open the camera's web page (`http://192.168.1.64/`) › right-click ›
  **Open camera in tCamKit**: a device already in the list → tCamKit opens tLive with that device selected; not in the list → the **Add camera**
  dialog opens with the address filled in – choose the brand, enter the username / password and **Save** (the extension never sends or stores
  sign-in details);
- tCamKit buttons in the extension popup: **Live view**, **Find cameras**, **Recordings**, **Health & handover**; a status line shows how many
  cameras / channels are added.
The extension opens no network port, does not scan the network and never receives camera passwords, RTSP URLs with passwords or tokens.
**Move…** of the tCamKit install folder updates the path registered with the browsers.

**Quick view & start-up (since 0.9):** pin up to 6 channels or layouts to the home screen – right-click a tile in tLive › **Pin to home
screen**, layouts: **Grid › Pin to home screen**. Channel pins show light live video (1 frame / second, only while the home screen is shown);
click to jump to that channel / layout in tLive. **Settings › General › At start-up**: Home screen · tLive last layout · tLive a saved layout ·
**Kiosk** – full screen with only the camera grid, auto-touring per the layout, right-click menus off (ideal for a TV at the counter / guard
room); **Esc** to leave.

**App lock (since 0.9):** **Settings › Security › Set password…** (at least 4 characters, a PIN is fine – only a hash is stored, inside the
encrypted camera list).
- **Free:** the password is required to open the app (when started with the computer, it is asked when the window is reopened). **Lock now**
  (padlock) button in the header.
- **Pro:** *Keep live view – everything else needs the password* (staff see the grid; playback / clip downloads, editing / deleting cameras,
  stopping recording, other modes, Settings and quitting ask for the password) · **Auto-lock after** 5 – 60 idle minutes · **Lock when
  restored from the tray** · **Leaving kiosk needs the password** · **Private channels** (right-click a tile › Private channel – shown in the
  grid, tree, floor plan and Quick view only when unlocked; AI assistants never see them).
- Recording keeps running while locked. Wrong passwords: increasing wait before the next try. **Forgot the password:** there is no back door –
  *Forgot password?* puts away the camera list (still encrypted) and opens the app with an empty list; recordings and settings are kept.
- While locked, **the command line and AI assistants (MCP) need the `TCC_LOCK_PASS` environment variable**; tCam Gateway runs as before
  (it has its own web password). `tCamKit-cli --lock status | set [--level full|live] | off`.
- **Activity log** (Settings › Security › Open activity log – `activity.csv`): unlocks, wrong passwords, lock set / removed, deleted /
  locked recordings, stopped recordings, private channels, kiosk – never any password.

## 3. tLive – Live view

The screen is laid out like CCTV software: the **device tree** on the left, the **channel grid** in the middle.

**Camera alerts (since 0.7):** tCamKit listens to alerts detected **by the cameras / NVRs themselves** – motion, line crossing, intrusion,
person / vehicle (AI cameras), tamper, video loss, alarm input – through official APIs: Hikvision / Ezviz (ISAPI), Dahua / KBVision / Imou (CGI),
other ONVIF cameras (PullPoint). It costs no CPU on your computer because the device does the analysis; **turn detection on and draw zones on the
device** (its web page / vendor app) – tCamKit only listens and never changes settings. On an alert the tile **flashes an orange border** with the
alert type, the **Events** (bell) button turns orange and the status line shows the latest event. Click **Events** for the list (filter by type,
listening status per device – wrong password / not supported), double-click to view the channel. Alerts are logged (`camera-events.jsonl` in
the data folder) and appear as **red marks** on the tRec timeline. Turn off in Settings › General › Live view.
Since 0.8 the Events dialog **filters by date range** (today, yesterday, 7 / 30 days) **and device**, **Play back recording** opens tRec at the
event’s channel and time, and **Export CSV** (opens in Excel) saves the rows shown.

**Auto-record on camera alerts (since 0.8):** Settings › General › **Recording** › *Auto-record on camera alerts*: **Person / vehicle detection**
or **Any detection** – the alerting channel records its main stream for 1 – 10 minutes (extended on further alerts) and stops by itself;
channels you record manually are left alone. Same place: **Delete recordings older than** 7 – 90 days (runs in the background every 30
minutes; clips locked in tRec are kept), and a warning when the recording drive has under 5% free. **Closing the window while recording**
→ minimises to the **system tray** and keeps recording (tray menu: Open tCamKit · Quit). **Start with the computer**: the app opens hidden
and **resumes the channels that were recording when it last closed**.

**Saved layouts & digital zoom (since 0.8):** **Grid** › *Save current layout…* stores the device / site in view + tile count + auto-tour as
an entry you reopen with one click (*Delete layout* to remove); the app **remembers the last layout** on restart. **Scroll on a tile** to
zoom digitally (up to ×8, around the pointer), **drag** to pan, scroll back to ×1 – read plates and faces on the main stream.

**Device health & handover report (since 0.7):** the **Health** button (or right-click a device › *Check health…*) reads vendor APIs
(Hikvision ISAPI, Dahua CGI) or ONVIF: the NVR's **hard drives** (size, free space, error / unformatted), how far the **device clock** is off
this computer, **offline NVR channels**, model, serial number, firmware and its release date – rated *Good / Warning / Danger*. Read-only: it never
changes settings, sets the clock or upgrades firmware. **Handover report…** builds an HTML page (print / save as PDF from the browser) for the
owner / customer: sites, every device, a snapshot of each channel, drives and estimated days of recording, findings – **no usernames / passwords**.

**System check (since 1.0.3):** the **System check** button (next to Health) reviews the configuration of every camera / NVR and scores it 0–100:
device health (drives, clock skew, offline channels, old firmware), a short test of each channel's sub stream (H.265 sub stream, bitrate too
high, low FPS / stream errors), accounts (using admin, devices without a password, **several devices sharing one password** – compared only on
this PC, never written out), remote access over an Internet address instead of a VPN, hidden channels that still record, a recording drive about
to fill. Every finding has a fix; the HTML report `kiem-tra-he-thong_<date>.html` prints / saves as PDF and contains no usernames / passwords.
Read-only – no settings changed, no passwords tried; with the app lock on it needs the password.

**Floor plan (since 0.7):** the **Map** button – one plan image per site (a photo of the drawing, a map screenshot, a hand sketch…). Turn on
**Place cameras**, pick a channel and click the image to place it; drag to move, right-click to remove. When viewing: click a camera point to
view that channel in the grid; points **flash orange** while that channel has a camera alert. The image and positions stay on this computer
(`maps/`, `maps.json` in the data folder).

**Light on the computer with many cameras:** large grids use the **sub stream** and fewer frames per second as the grid grows (4 tiles: 5 fps ·
9: 4 · 16: 3 · 25 – 36: 2); one enlarged tile uses the **main stream**. Only the grid page on screen opens streams; minimizing the window or
switching to another mode pauses live view (recording continues). With a graphics card, decoding runs on the GPU; if that fails the channel
falls back to the CPU.

**Device tree (left)** – *All devices* › NVR / camera › each channel; green dot = video, orange = connecting, red = error.
- Buttons: **Add** · **Edit** · **Delete** · **Import list** (.tcc, .m3u, .csv, SmartPSS / DSS .xml) · **Export list** (no passwords).
- Click *All devices* = every channel of every device; click an NVR = its channels; click a channel = select its tile; double-click a channel = enlarge it.
- **Drag and drop** devices to reorder (or right-click › Move up / Move down).
- **Right-click a device:** View all channels · **Choose visible channels…** · **Detect channels…** · Record / Stop recording all channels ·
  Reconnect · Edit · Open web admin · Move up / down · Delete. **Right-click a channel:** View this channel · Rename channel · Hide / Show channel.

**Add an NVR:** **Add** → pick the brand, enter IP, username, password, **Channels** (4, 8, 16, 32…) – or click **Detect channels** to try each
channel (up to 32) and hide channels without cameras → **Save**. Single camera: Channels = 1. ONVIF / other brands: pick **ONVIF** → **Get from ONVIF**;
have a URL: **Custom URL**.

**Channel grid (middle)**

| Task | How |
|---|---|
| Grid size | **Grid** → Auto (fits the channel count, up to 16 tiles per page), 1, 4, **6, 8** (1 large + small tiles), 9, **13** (large tile in the centre), 16, 25, 36 – or keys **1–9**; more channels: **Previous / Next page** (Page Up / Page Down) |
| Page tour | **Grid** › *Page tour* every 10 / 20 / 30 / 60 seconds – cycles through the pages and back to the first (monitoring wall) |
| PTZ control | Right-click a tile › **PTZ control…** – hold a direction / Zoom button to move, release to stop (or arrow keys, + / −); pick a **Preset** › Go to, or **Save current position** (cameras / NVRs with PTZ over ONVIF). **Gamepad / USB joystick (since 1.0):** while the PTZ panel is active – left stick pans / tilts (gentle push = slow), right stick up / down = zoom, buttons 1–4 = presets 1–4, buttons 5 / 6 = zoom out / in |
| Enlarge a tile | Double-click (or Enter); double-click / Esc to go back |
| Move the selection | Arrow keys |
| Full screen | Ctrl+Enter / F11 / **Full screen** – low-latency ffplay window, main stream |
| Snapshot | **Snapshot** – full-resolution JPG in `Videos\tCamKit\<device> - <channel>\` |
| Record | **Record** / **Stop recording** – one MP4 every 15 minutes, video copied without re-encoding |
| Recorder playback | **Playback** – enter the start (recorder time) and minutes; Hikvision, Ezviz, Dahua, Imou, Uniview |

**Right-click a tile:** Full screen · Enlarge / Back to grid · **Main stream (sharp)** for that tile · Snapshot · Record / Stop recording ·
**Play back from recorder…** · **Download clip from recorder…** (MP4) · Open recordings folder · **Stream info & quality** (since 1.0: a 10-second test – real FPS, bitrate, stream errors, with findings and setting tips; read-only, never changes the camera) · Reconnect ·
Rename channel · Hide channel from grid · Copy URL (without password) · Edit device · Open web admin.

**Sites and multiple connection paths (since 0.2):**
- **Site** (shop, branch, home…): set in the device dialog; the tree shows *Site › NVR › Channel*. Click a site to view all its channels;
  drag a device onto another site to move it; right-click a site › Rename.
- **Backup addresses**: add a DDNS host name (with the forwarded RTSP port, e.g. `shop.ddns.net:5541`) and / or a VPN IP (Tailscale `100.x.x.x`).
  The main address is tried first; if it fails the app **switches automatically** to the next one. Each tile shows the path in use and the
  source stream: `LAN / WAN / VPN · Main / Sub · H.265 · 2560×1440 · 25 fps`.
- **Detect channels** reads the channel count and **channel names** straight from the NVR (Hikvision ISAPI, Dahua CGI, ONVIF); otherwise each channel is tried.
- **Password-protected backup** (Export list › *.tccbak*): move the list (with camera passwords) to another computer – the file is encrypted
  with ChaCha20-Poly1305 using your password; on the new computer: Import list › pick the file › enter the password. A forgotten backup password cannot be recovered.
- **Power-loss-safe recording**: fragmented MP4 – a sudden power cut loses only the last seconds, the file still plays.
- **Self-resuming recording**: network drop / camera reboot → the tile shows an orange **REC** (hollow dot), the app resumes into a new file after 5 – 60 seconds and says so in the status line.

**Overview (since 0.3):** the **Overview** button – number of sites, devices and channels; **devices online** (the app tries to open a connection
to each device, main address then backups – no login); channels recording; free space on the recording drive; recent errors of the tiles being viewed.

- Multi-tile grids use the **sub stream** (light); 1 tile / enlarged / *Main stream* uses the **main stream** (sharp). Changing grid or page keeps running channels.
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

1. **Network range**: leave empty to scan **every network adapter** of this computer (Wi-Fi, wired, VPN – up to 4 ranges); or type the first 3 numbers of the IP, e.g. `192.168.1`.
2. Click **Discover**: the app asks ONVIF cameras (WS-Discovery), **Hikvision / HiLook (SADP)** and **Dahua / KBVision / Imou (DHIP)** devices on the network,
   then scans camera ports (554 RTSP, 80, 8000 Hikvision, 37777 Dahua, 34567 XMeye, 9000 Reolink…) on all 254 addresses – about 10 – 30 seconds.
3. The table shows IP, **guessed brand**, name / model, open ports, **MAC address**, **serial number** and **found via** (ONVIF / SADP / DHIP / Port).
   **Not activated** devices (new, no password yet) are marked – set the first password in the device's web page or the vendor's tool. Select a row → **Add to grid** (or double-click):
   the camera dialog is pre-filled with brand and IP – enter the login, click **Get from ONVIF** or **Check stream**, then **Save**.
4. **Open web admin** opens the device web page in your browser.

**Windows firewall:** before the first scan the app shows a short guide (see it again with **Firewall…**). When Windows asks
*"Windows Defender Firewall has blocked some features of this app"*: tick **Private networks** → **Allow access**, then click **Discover** again
(Windows blocks camera replies while it waits for your choice). If Windows pre-ticks only *Public*, the network is set to **Public** – switch it
to **Private** (Settings › Network & Internet › Properties). If nothing is found on a Public network, the status line says so.

tScan is **read-only**: it never tries passwords or changes device settings.

## 5. tRec – Recordings

**Timeline (since 0.4)** – at the top: one row per camera, 24 hours of the selected day; **blue bars** = recorded video, **orange ticks** = snapshots.
- Pick the day in the day box (only days with recordings) or with **‹ ›**. **Scroll** over the timeline to zoom in to 1 hour / back to 24 hours.
- **Click** a point = pick a time (red line); **double-click** or **Play from selected time** = play the 15-minute files **back to back** from that
  exact second (gaps jump to the next recording). **Speed** ×2 / ×4 / ×8 / ×16 to fast-forward (sound off from ×4).
- In the player: **Space** pause · **S** **frame by frame** · **← / →** seek 10 seconds · **↑ / ↓** seek 1 minute · **Esc** close.
- **Export a clip:** hold **Shift** and drag on a camera's row to select a range → **Export selected range** → `clip_<date>_<start>_<end>.mp4`
  in the camera folder (joins several files, stream copy without re-encoding – very fast; the start snaps back to the nearest keyframe).
- **Red marks** at the top edge of a row = camera-detected alerts (since 0.7) – click there to play back the moment of motion / person / vehicle.
- **Synced multi-channel playback (since 0.7):** **Ctrl + click the names** of 2–9 cameras on the left (marked blue), click a time, click
  **Synced playback** → one mosaic window (2×1 / 2×2 / 3×3) plays the cameras **at the same time** – follow a person across cameras. Cameras
  without a recording at that time show a black tile. **Export mosaic clip:** also select a range (Shift + drag) → `ghep_<date>_<time>.mp4`
  in the recordings folder (re-encoded H.264).
- **Disk usage (tFolderAudit):** opens the recordings folder in tFolderAudit (tKit) – size tree by camera / day, largest files, growth;
  installs tFolderAudit from the official release if missing.

- **Recordings** and **snapshots** of every camera, newest first (folder `Videos\tCamKit\<camera name>\`).
- **View** (Enter / double-click) plays a video with ffplay; images open in your image viewer.
- **Trim**: enter the start and length (min:sec) → a new MP4 next to it (stream copy, no re-encoding – very fast).
- **Open other video…** / drop: open NVR exports (`.mp4`, `.dav`, `.264`, `.h265`…).
- **Open folder**, **Delete** (asks first), **Refresh** (F5).
- **Lock / unlock** (since 0.8): keep a clip as evidence – never auto-deleted with old recordings (app and Gateway), a manual delete needs an
  extra confirmation; the list shows *[locked]* (marker file `<name>.lock` next to it).
- Long NVR clip downloads (tLive) show % in the status line – **click the status line to stop**.

**Advanced tools (since 1.0)** – the ✨ button at the end of the toolbar, on the camera selected on the timeline:
- **Whole-day timelapse:** a full day of recording in about 2 minutes (`tuanhanh_<date>.mp4`). Very fast because only keyframes are decoded.
- **Region search…:** draw an area on a frame (store-room door, safe, parking spot) → tCamKit finds **every time that area changes** in the
  selection (Shift + drag) or the whole day and marks it with **purple ticks** at the bottom of the row; **F3** jumps to the next, double-click plays.
- **Privacy masks…:** draw areas to hide (faces, neighbours' windows…) – blacked out in **Export selection – with masks** and in timelapses;
  original recordings are unchanged. Changing masks needs the app lock password (if set).
- **Evidence package:** the video selected in the list (or a Shift + drag selection) → folder `Videos/tCamKit/bang-chung/bang-chung_<camera>_<time>/`
  with the video **copied byte-for-byte**, its **SHA-256**, a 12-frame contact sheet, `manifest.json` and a printable `index.html` – no usernames /
  passwords. The recipient verifies integrity by computing the SHA-256 and comparing it with the package.
- **Storage plan (since 1.0.3):** the **actual** daily recording volume of each camera (average of the last 7 days), how many days are kept, free
  space on the recording drive, **days until full** at the current rate and how long the whole drive would keep; cameras whose latest day jumped
  (bitrate change, night noise, moving trees) are flagged.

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
| `--list [--json]` · `--add <name> --brand <brand> --host <IP> [--chans 16] [--site <site>] [--alt <ddns:port,vpn-ip>] …` · `--remove <name>` | manage the camera list |
| `--backup <file.tccbak>` · `--restore <file.tccbak> [--replace]` | password-protected backup / restore (`TCC_BACKUP_PASS` or prompt) |
| `--import <file>` · `--export <file.tcc\|m3u>` | import (.tcc, .m3u, .csv, SmartPSS / DSS .xml) / export (no passwords) |
| `--scan [--prefix 192.168.1] [--json]` | discover cameras on the network (ONVIF, SADP, DHIP, port scan; no `--prefix` = every adapter) |
| `--ptz <camera name> [--ch N] --move x,y,z [--ms 800] \| --stop \| --presets \| --goto <token> \| --set-preset <name>` | PTZ control over ONVIF (x, y, z from -1 to 1) |
| `--onvif <IP> [--user U] [--pass P]` | ask an ONVIF camera: maker, model, stream URLs |
| `--channels <NVR name> [--max 16] [--save]` | detect channels with video |
| `--playback <NVR name> [--ch N] --from "2026-01-31 08:30" [--minutes 5] <clip.mp4>` | download a recorded clip from the NVR |
| `--probe <rtsp://… \| camera name> [--ch N]` | check a stream (channel N of an NVR) |
| `--snapshot <rtsp://… \| camera name> <image.jpg>` | take a snapshot |
| `--record <rtsp://… \| camera name> <folder> [--minutes N]` | record N minutes |
| `--timeline <camera \| folder> [--date 2026-01-31] [--json]` | days with recordings / recordings of a day |
| `--clip <camera \| folder> --from "2026-01-31 08:30" --to "2026-01-31 08:45" <clip.mp4> [--dir <recordings folder>]` | export a clip from recorded files |
| `--storage [--res 1080p] [--codec h265] [--fps 15] [--cams 8] [--days 30] [--hdd 4]` | storage calculator |
| `--capabilities` · `--find-app <key>` · `--detect <file…>` · `--version` | tKit Link, diagnostics |
| `--mcp` · `--mcp-config` · `--mcp-clients` · `--mcp-install <name\|all>` · `--mcp-uninstall <name\|all>` | MCP server for AI assistants (read-only: `list_devices`, `device_status`, `recordings`, `gateway_events`, `camera_events`, `device_health`, `snapshot`, `find_cameras`, `storage_estimate`, `rtsp_url`, `brands`) – adds itself to the assistants' config, backing up the old file |
| `--explorer-menu on\|off` | Windows: turn the Explorer context menu on / off (mass deployment) |
| `--browser-status` · `--browser-install [chrome,edge,chromium,brave,cốc cốc,firefox]` · `--browser-uninstall [list]` | connect / remove the tKit tinsoftware browser extension (no list = every browser on this computer) |
| `--events <camera name\|all> [--seconds 60] [--json] [--log]` · `--events-log [--limit 50] [--json]` | listen to camera-detected alerts (ISAPI / Dahua CGI / ONVIF) · show the alert log |
| `--mosaic <camera 1> <camera 2> … <out.mp4> --from "…" --to "…" [--dir <recordings folder>]` | export a 2–9 camera mosaic clip of the same time |
| `--health <camera name\|all> [--json]` | device health (drives, clock, channels, firmware) – exit code 3 = problems found |
| `--handover <report.html> [--site <site>] [--title "…"] [--note "…"] [--no-snapshots]` | installation handover report (no usernames / passwords) |
| `--add … --onvif-url http://<IP>:<port>/onvif/device_service` | ONVIF address – if the web port is not 80, alerts / channel detection use this port |
| `--timelapse <camera> <out.mp4> [--date yyyy-mm-dd] [--minutes 2] [--masked]` | whole-day timelapse (1.0) |
| `--region-search <camera> --from "…" --to "…" --rect x,y,w,h [--sens 0.03] [--json]` | times when the area (0..1 of the frame) changes |
| `--mask <camera> [x,y,w,h;… \| off]` · `--clip … --masked` | privacy masks · masked clip export |
| `--evidence <clip.mp4> [--out dir] [--cam name]` | evidence package (SHA-256, contact sheet, manifest) |
| `--quality <camera> [--ch N] [--sub] [--seconds 15] [--json]` | stream quality advisor (read-only) |
| `--audit [--json] [--out report.html] [--no-stream-test] [--seconds 6]` | whole-system configuration check with a score (exit code 3 = danger findings) |
| `--storage-plan [--dir <recordings>] [--json]` | storage plan from the actual recording volume |

Exit codes: 0 ok · 1 error / not found · 2 bad arguments.

The desktop app also accepts (tKit Link, browser extension): `tCamKit --page live|scan|rec|tool|health|overview|events` (open a page directly) ·
`tCamKit --camera <IP | host name>` (select the device in tLive; not in the list → Add camera with the address filled in) ·
`tCamKit --add-camera <IP> [--brand brand]` · `tCamKit --mode tlive|tscan|trec|ttool`.

### tCam Gateway (since 0.5) – an always-on recorder instead of an NVR

`tCamKit-cli --gateway` runs headless on an always-on machine (mini PC, old PC, Raspberry Pi 4/5 – the `tCamKit-cli-linux-arm64` build,
a Linux NAS): **24/7 or scheduled recording**, **motion detection** (photo alerts via **Telegram**), **automatic deletion of old recordings**
and a **phone web page** (live view, playback, download). It uses the same encrypted camera list and recordings folder as the app –
tRec (timeline) reads the Gateway's recordings.

1. Add cameras (tLive, or `--add`), then choose the channels to record:
   `tCamKit-cli --gateway channel "Front gate" --record always --motion on` ·
   `--record schedule --hours "1-5 08:00-18:00; 6 08:00-12:00"` (1 = Monday … 7 = Sunday) · `--record motion` (record only on motion, plus 60 seconds) ·
   `--sensitivity 0.02` (smaller = more sensitive) · **`--source camera`** – use the **camera's own alerts** (motion, line crossing, person / vehicle…) instead of the
   Gateway analysing video: much lighter (a Raspberry Pi handles more channels), no false alarms from leaves / light changes when the camera
   filters people / vehicles · `--source scene` switches back · `--remove`.
   The Gateway also **checks device health** 2 minutes after start and every 6 hours – new problems (drive error, clock drift, channel offline)
   are logged and sent to Telegram.
2. Retention: `tCamKit-cli --gateway set --keep-days 30 --max-use 90` (older than 30 days, or drive over 90% full → the oldest files go first).
   **Pre-event recording (since 0.8):** `--gateway set --pre 10` – `--record motion` channels always keep the last 10 seconds in a buffer
   (`.pre`), so on motion the recording **starts before the event** (you see the person approach, not just mid-frame). Recordings are
   split into 10-second files; snapshots and Telegram run in the background – recording starts immediately without waiting on the network.
3. Phone web: `tCamKit-cli --gateway web-pass` (password ≥ 8 characters, only a hash is stored) → open `http://<Gateway IP>:8787`.
   Remote access: install **Tailscale** (or WireGuard) on the Gateway and the phone – **do not open ports to the Internet**.
4. Telegram alerts: create a bot with @BotFather, get the chat id, then `tCamKit-cli --gateway telegram --chat <id>` (enter the token –
   it is encrypted like camera passwords) · `--gateway telegram-test`.
5. Run: `tCamKit-cli --gateway run` (Ctrl+C to stop) · start with the computer: `tCamKit-cli --gateway install` (Linux: systemd service;
   Windows: prints the command for a sign-in task) · `--gateway status` · `--gateway cleanup`.

6. **Home Assistant / MQTT (since 1.0):** `tCamKit-cli --gateway mqtt --host 192.168.1.10 [--user U] [--topic tcamkit]` (the broker password is asked
   separately and encrypted like the Telegram token) · `--gateway mqtt-test` · `--gateway mqtt off`. Each channel gets a motion sensor
   (`<topic>/<channel>/motion` ON / OFF) and event snapshots (`…/snapshot`) – Home Assistant **discovers them automatically** (MQTT discovery).
7. **Smooth phone view (HLS, since 1.0):** the Gateway channel page has **Smooth view (HLS, low data)** – the sub stream with audio, using far
   less mobile data than the live picture. It runs only while someone watches and stops after 60 idle seconds. H.265 sub streams may not
   play in browsers – use the live picture then.
8. **Nightly recording self-check (since 1.0.3):** every day at 03:30 the Gateway checks **yesterday's** recordings of channels set to record:
   **gaps** longer than 5 minutes during recording hours, channels that **recorded nothing all day**, **damaged files** (0 bytes, too small,
   unreadable) and actual retention versus the setting. Problems (or a change from the previous night) are sent to Telegram; the result also shows
   on the Gateway web page, MQTT `<topic>/rec_check` and a Home Assistant "Recording check" sensor. `--gateway set --rec-check on|off
   --rec-check-at 03:30 --rec-check-gap 5` · run now: `--gateway rec-check [--date …]` (exit code 3 = problems). Light on a Raspberry Pi: only the
   first / last file of each continuous run and suspicious files are test-read.

Windows: the firewall asks the first time the web page starts – allow **Private networks** so phones on the network (or via Tailscale) can open it. Needs ffmpeg and curl. Channels are recorded by stream copy (no re-encoding), so CPU use is very low; motion detection uses the sub stream scaled down at 2 frames per second.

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
