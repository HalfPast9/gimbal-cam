# PRD: DIY 3-Axis Tracking Gimbal Camera — Software

Revision 4 (2026-10-21; rev 3 2026-10-20): hardware re-selected for a C$150 AliExpress budget (see `BOM.md`).
The Raspberry Pi Zero 2 W + HQ Camera stack from rev 1 is replaced by a Milk-V Duo 256M + CAM-GC2083,
with an ESP32-C3 as the camera-side Wi-Fi radio. Since rev 4 (2026-10-21) the UI lives on the camera
(phone browser as remote); the detachable ES3C28P screen module is deferred. Goals, non-goals
and the gimbal/screen split are unchanged.

## 1. Overview

A handheld 3-axis gimbal camera (DJI OM-style vertical stick) built from AliExpress parts and a
3D-printed frame. Compactness and weather-proofing are not goals; doing the same job is.
Stabilization is handled by a STorM32 BGC clone. **This repo covers all software**: the
camera/recording/tracking stack on the Milk-V Duo 256M, the gimbal command link to the STorM32, the
ESP32-C3 radio, and the browser UI served by the camera (preview + remote). A detachable ESP32-S3 screen
module is deferred (§7.6); if built, it shows a live preview and
acts as a remote.

The mechanical frame and PID tuning are out of scope for code, but the hardware constraints below
are fixed and must be respected.

## 2. Goals

1. Record stabilized video to the SD card at 1080p30 using the SG2002 hardware H.264/H.265 encoder,
   with a flat picture profile that holds up to colour grading (§7.1).
2. Auto-track a user-selected subject by sending pan/tilt setpoints to the STorM32 over UART.
   Use the SG2002 TPU so that people and faces are tracked by detection, not just template matching.
3. Stream a low-res live preview to a phone/laptop browser over Wi-Fi (and to the screen module, if built).
4. Let the user start/stop recording, select/clear a tracking target, and recenter the gimbal from the
   browser UI and the handle buttons.
5. Run headless on boot, recover from crashes, and lose at most the last few seconds of a recording on
   power loss.

## 3. Non-goals (v1)

- Writing our own stabilization/FOC loop (STorM32 owns that).
- Detachable camera module, slip ring / continuous yaw.
- Phone app, cloud upload, audio recording.
- Being compact or waterproof.

## 4. Hardware (fixed constraints)

| Part | Detail |
|---|---|
| Camera | Milk-V CAM-GC2083: 1/3" 2 MP, 2.7 µm pixels, 74 dB DR, native 1080p30, 4 mm lens (88° diag). On the Duo 256M's 16-pin 0.5 mm CSI connector. |
| Main compute | Milk-V Duo 256M (SG2002, 256 MB, TPU 1.0 TOPS INT8, H.264/H.265 encoder, ISP), mounted **on the camera plate**. Boots from the 32 GB SDHC card. Development over USB-C networking (USB-NCM). |
| Radio | ESP32-C3 SuperMini on the camera plate, wired to the Duo's SPI2 (+ handshake/reset GPIOs). Runs esp-hosted-mcu so Linux sees `wlan0` and the Duo hosts the AP. |
| Gimbal controller | STorM32 BGC v1.31 clone (DRV8313), in the pod below the yaw motor. Camera-plate IMU. |
| Motors | 3× 2204 260KV gimbal motors. Axis order handle→camera: yaw, roll, pitch. Yaw limited to ~±170° (no slip ring). |
| Wires crossing joints | 5V/GND to the camera plate, UART TX/RX (Duo↔STorM32), IMU I2C. Keep this list short. |
| Power | 2× 18650 in series (2S) in the grip, USB-C 2S charger board, 2S protection board, rocker switch. STorM32 on 2S; Mini560 buck to 5 V for the camera plate. |
| UI | **Decided 2026-10-21: UI lives on the camera.** Phone/laptop browser is the remote + viewfinder (R17b). Optional later: small SPI LCD wired to the Duo on the camera plate. The detachable ES3C28P screen module (§7.6) is deferred; it was ≈ C$67 delivered across four stores. |
| Controls | Thumb buttons on the pod (see Q3 for wiring). |
| Base | 1/4"-20 tripod thread (printed + captive nut). |

## 5. System architecture

```
 ┌──────────────── Camera plate (moves) ────────────────────┐
 │  GC2083 ──CSI──► Duo 256M (SG2002)                        │
 │                  VI → VPSS ─┬─ ch0 1920×1080 → VENC H.264 → SD (TS segments)
 │                             ├─ ch1 lores → TPU detector + tracker
 │                             └─ ch1 lores → VENC JPEG → preview ─┐
 │                  control API (HTTP + WebSocket)  ◄──────────────┤
 │                  │ UART            │ SPI                         │
 │                  │                 ▼                             │
 │                  │           ESP32-C3 (esp-hosted, SoftAP) ◄─ Wi-Fi ─► phone/laptop browser
 └──────────────────┼──────────────────────────────────────────┘
                    ▼
          STorM32 BGC (pod) ──► 3 gimbal motors
```

One camera pipeline. VPSS produces the full-resolution stream for recording and one small stream
(e.g. 320×240 or 384×216) shared by the tracker and the hardware JPEG encoder for preview. Preview
JPEG encoding is done in hardware, not on the CPU.

## 6. Software stack

- **OS:** Milk-V Duo 256M Buildroot image (duo-buildroot-sdk), on microSD. Custom image adds the
  esp-hosted kernel module, our daemon and init scripts.
- **On-device code: C++17**, because the camera (CVI MPI), encoder and TPU (TDL SDK / cviruntime)
  APIs are C. Single daemon `gimbald` with one thread per subsystem and lock-free hand-off between
  them; this keeps memory use and copies low on 256 MB with ION reserved for video.
- **Host-side tools: Python** (replay, mock STorM32, desktop preview client).
- **Screen firmware:** PlatformIO, ESP-IDF or Arduino-ESP32, LVGL + JPEGDEC.
- **Radio firmware:** esp-hosted-mcu slave firmware for ESP32-C3, configured for SPI.

## 7. Components & requirements

### 7.1 `camd` — capture & recording (C++, CVI MPI)
- R1: Configure VI (GC2083) → VPSS with two channels: main 1920×1080@30 → VENC H.264/H.265, and lores → tracker + VENC JPEG.
- R1b: "Flat" picture profile for grading, selectable in config: a user-defined ISP gamma curve
  (`ISP_GAMMA_CURVE_USER_DEFINE`, 256 nodes, 12-bit, in `cvi_comm_isp.h`) shaped log-like, reduced
  sharpening/saturation, lockable exposure and white balance, and a high recording bitrate.
  Ship a matching LUT in `tools/` that converts the flat profile back to Rec.709. A "standard" profile
  stays the default for footage that won't be graded.
- R2: Record to timestamped MPEG-TS segments (1–2 min). TS needs no index at the end, so a power cut
  leaves a playable file up to the last flushed packet. Optional remux to MP4 on stop.
- R3: Expose state: `idle | recording | error`, current file, free SD space, elapsed time.
- R4: Refuse to start recording below a free-space threshold; stop gracefully when it's hit.
- R5: Hand lores frames to the tracker and preview encoder without blocking the recorder. Dropping
  preview/tracker frames is acceptable; dropping recorded frames is not.

### 7.2 `trackd` — subject tracking (C++, TPU + CPU)
- R6: Two modes, chosen by what the user tapped:
  - *Detected subject*: run a person/face detector on the TPU on the lores stream; the target is the
    detection nearest the tap. Associate frame-to-frame by IoU + motion. Target ≥15 Hz.
  - *Generic box*: CPU tracker (KCF or MOSSE) on whatever was boxed, for non-people. Target ≥15 Hz.
  Benchmark both on the SG2002 before committing (Q2).
- R7: Output normalized target error (x, y ∈ [-1, 1]) plus a confidence. Declare "lost" after N
  low-confidence frames and hold still (don't hunt). In detected mode, re-acquire if the same-class
  detection reappears near the last position.
- R8: Convert error → pan/tilt rate setpoints with a P(I) controller: deadband, rate limits,
  configurable max slew. Uses the lens FOV from config.
- R9: Respect the yaw soft limit (~±170° from center); clamp and report when reached.

### 7.3 `gimbal-link` — STorM32 UART interface (C++)
- R10: Implement the STorM32 serial commands needed to set pan/tilt (yaw/pitch) angles or rates,
  recenter, and read status (mode, angles, battery voltage).
- R11: **Verify the protocol against the STorM32 documentation and the firmware actually on the clone
  board.** Don't invent command IDs or framing; if docs are ambiguous, stop and list what needs
  confirming on hardware. Notes go in `docs/storm32.md` with a source for every command.
- R12: `GimbalLink` interface with a `MockGimbalLink` for development without hardware.
- R13: Watchdog: if the tracker stops sending, the gimbal falls back to normal stabilized hold.

### 7.4 `radio` — ESP32-C3 + network
- R14: The Duo runs the AP on the ESP32-C3 via esp-hosted-mcu (SoftAP). Station mode to a home
  network is a config option. USB-C networking (USB-NCM) stays available for development.
- R14b: Fallback if the esp-hosted port fails: custom SPI framing between the Duo and our own ESP32-C3
  firmware that runs the AP and forwards preview frames + control messages. The protocol in §7.5 must
  work over either path.

### 7.5 `api` — control & preview server (C++)
- R15: Preview: MJPEG of the lores stream at ~10–15 fps, from the hardware JPEG encoder, quality tuned
  so the ESP32-S3 decodes in real time.
- R16: Control channel over WebSocket, documented in `docs/protocol.md`: `record_start`,
  `record_stop`, `track_select{x,y,w,h}` (normalized), `track_clear`, `recenter`, `status` push at ~2 Hz.
- R17: Overlay data (tracking box, detections, recording state) is sent as metadata, not burned into
  the preview; the screen module draws it.
- R17b: Serve a small web UI (preview + overlays + buttons + tap-to-select) so a phone or laptop
  browser works as the remote before the screen module exists. Same WebSocket protocol.

### 7.6 `screen-fw` — ESP32-S3 screen module (PlatformIO) — DEFERRED
Not in the current order (see §4 "UI"). Requirements kept for if it comes back.
- R18: Join the AP, auto-reconnect, show connection state clearly.
- R19: Decode and display the MJPEG preview (JPEGDEC) on the ILI9341 over SPI. Target ≥10 fps.
- R20: Draw overlays: REC indicator + timer, tracking box, battery levels (module + gimbal), link status.
- R21: Tap-to-select tracking target (capacitive touch). Send commands per §7.5.
- R22: Detect docked vs. detached (pogo sense pin) and adjust brightness/power. Works the same detached.

### 7.7 `studio` — laptop companion (Python)
Detailed feature list and priorities: `FEATURES.md`.
- R27: The device writes a sidecar metadata file per segment: per-frame PTS, exposure/gain/WB,
  profile ID, tracking boxes + subject IDs, gimbal angles + mode, all on the video clock.
- R28: Ingest clips + sidecars over Wi-Fi (HTTP from the device) or from the SD card; join TS segments
  without re-encoding.
- R29: Processing pipeline of independent, optional stages: flat→Rec.709 / LUT export, temporal
  denoise, lens undistort (from a one-time calibration), auto-reframe from tracking metadata,
  timelapse/panorama assembly. CPU-only by default; GPU/ML stages are plugins.
- R30: Gyroflow is used, not reimplemented: export `.gcsv` + a lens profile when gyro data exists (P2).
- R31: Runs on Linux first (the dev laptop); a CLI plus a simple local UI.

### 7.8 System integration
- R23: Init scripts (BusyBox init / S-scripts, since Buildroot) that start everything on boot and
  restart on failure.
- R24: One config file (TOML) for resolution, fps, segment length, lens FOV, tracker gains, Wi-Fi
  credentials, UART device/baud.
- R25: Structured logs to a rotating file on the SD card.
- R26: Optional status LED on a Duo GPIO.

## 8. Repo layout

```
duo/                  # on-device C++ (gimbald)
  camd/ trackd/ gimbal_link/ api/ common/
  config/gimbal.toml
  init/               # Buildroot init scripts
  tests/              # host-buildable unit tests (controller, protocol encode/decode)
radio/                # ESP32-C3 esp-hosted config / fallback firmware
screen-fw/            # PlatformIO project for ES3C28P
studio/               # laptop companion (Python): ingest, grade, denoise, reframe, export
docs/
  PRD.md  BOM.md
  protocol.md         # Duo <-> screen module
  storm32.md          # verified STorM32 command notes
tools/
  replay_video.py     # feed recorded footage through the tracker offline
  mock_storm32.py     # serial-side simulator for UART tests
  preview_client.py   # desktop stand-in for the screen module
```

## 9. Milestones & acceptance criteria

| # | Milestone | Done when |
|---|---|---|
| M0 | Bring-up | Duo 256M boots our image from the SDHC card; GC2083 streams via Milk-V's camera test; SSH over USB-NCM. |
| M1 | Record | Duo records 1080p30 TS segments on command via CLI, in both standard and flat profiles; pulling power mid-recording loses ≤1 segment; no thermal throttling in 10 min; memory headroom measured. |
| M2 | Preview | Laptop/phone browser shows MJPEG preview (over USB-NCM first, then Wi-Fi via ESP32-C3) while recording, with no dropped recorded frames. |
| M3 | Gimbal link | Duo can recenter and command yaw/pitch on the real STorM32; mock passes the same test suite. |
| M4 | Tracking | Offline replay: ≥15 Hz in both modes on the SG2002. Live: gimbal follows a person walking across frame smoothly, holds still on loss. |
| M5 | Screen module | ESP32-S3 shows preview ≥10 fps with overlays, starts/stops recording, selects target, works docked and detached. |
| M5b | Studio | Laptop ingests a recorded take with sidecar, outputs a joined, denoised, Rec.709 file, a `.cube` LUT, and a 9:16 auto-reframe that keeps the tracked subject in frame. |
| M6 | Hardening | Cold boot to ready <30 s, self-recovering services, documented config, README with build + flash steps. |

## 10. Testing without hardware

- Unit tests (host build): controller (deadband, slew, yaw clamp), STorM32 encode/decode, protocol messages.
- `MockGimbalLink` and `tools/mock_storm32.py` for UART logic.
- `tools/replay_video.py` runs the tracker logic against recorded clips and reports fps, lost-target
  events and command smoothness (CPU path on a laptop; TPU numbers only on the board).
- Screen firmware: `tools/preview_client.py`'s server mode serves a canned MJPEG stream + fake status.

## 11. Risks & open questions

- **Q1:** STorM32 clone firmware version and which serial command set it supports. Determines §7.3.
- **Q2:** Tracker choice and detector fps on the SG2002 TPU (no public benchmark found). Decide after M4 benchmarking.
- **Q3:** Pod buttons: the Duo is on the moving plate, so record/track buttons need 2–3 extra thin
  wires through the joints, or are limited to STorM32 functions (recenter) with recording from the
  screen module only. Leaning: extra 30 AWG wires.
- **Q4:** Thermal: SG2002 doing ISP + encode + TPU + Wi-Fi traffic inside a printed plate.
- **Risk A:** 256 MB RAM shared with ION video buffers, the TPU model and the esp-hosted driver.
  Measure at M1. Fallback: Duo S (512 MB, C$30.79), which also has a GC2083-compatible connector (J1).
- **Risk B:** esp-hosted-mcu kernel module on the Duo kernel (RISC-V, Buildroot) is unproven. Fallback: R14b.
- **Risk C:** Image quality ceiling: 8-bit 4:2:0 H.264/H.265 from a 1/3" security-camera sensor. Grading
  latitude is limited; clipped highlights can't be recovered. Upgrade path: the SDK has 2-lane drivers for
  Sony IMX307/IMX327 (and IMX335), but Pi-style modules cost C$71+ and cheap raw modules need an adapter PCB.
- **Risk D:** Budget. Order 1 (gimbal camera) is C$147.20 before tax at today's prices, C$168 if no
  new-shopper deals apply; the screen module adds C$33.07 (`BOM.md`).

## 12. Notes for the coding agent

- Don't guess hardware protocols; cite the doc/source for every STorM32 command in `docs/storm32.md`.
- Keep the on-device stack lean — 256 MB shared with ION video buffers. Profile before adding dependencies.
- Prefer small, testable modules with mocks so most work can happen before the hardware arrives.
- Work milestone by milestone; stop at each milestone for hardware verification.
