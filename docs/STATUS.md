# Status & Handoff

Living log of where the project stands. Newest entry first. Update it at the end of every session.

## 2026-12-05 — Note: an OV5647 citation doesn't support its claim

Found by a citation check run from another project. No parts or decisions changed.

### Not verified / open

- `BOM.md` (Camera: CAM-GC2083 over OV5647) cites [libcamera patch 4165](https://patchwork.libcamera.org/patch/4165/)
  for "a 1/4" sensor with 1.4 µm pixels". That page gives neither the sensor size nor the pixel size.
  It does support the other half of the sentence: its 1080p30 mode is "Full resolution centre-cropped
  down to 1080p" (crop 1928×1080 of 2592×1944). To do: find a source that states the size and pitch
  (e.g. OmniVision's OV5647 product brief), or drop those two numbers. The GC2083 pick doesn't depend
  on them.

## 2026-10-21 — Session 2: signed-in pricing, shipping, order checklist

**Phase:** ordering. **Not ordered yet.** The cart holds only the Duo 256M (soldered header).

### What changed

- **Signed-in pricing showed shipping was the real cost.** Each non-Choice store charges its own
  shipping (C$2.85–10.95). The old 17-store BOM had ≈ C$117 of shipping. `BOM.md` was rebuilt around:
  - AliExpress Choice for all small parts (they ship together);
  - few regular stores for the rest;
  - one single first order.
- **New-shopper deals:** the account qualifies. Each deal listing says "Max. 1 pcs/shopper". Deal
  sites (no official AliExpress page) say deals apply to the first order only.
- **Current order (no screen module):** C$147.95 parts + ≥ C$28.20 shipping ≈ **C$176 before HST
  (≈ C$199 with HST)**. That's ~C$26 over the C$150 budget. The Choice shipping line is unknown until the cart.
- **Duo 256M:** the unsoldered option is sold out; the soldered one is C$26.38 + C$8.76 shipping.
- **STorM32:** moved to the Choice v1.32 listing (C$34.68, free shipping). Fallback is the Sky RC listing.
- **UI decision:** the detachable ES3C28P screen module is dropped (≈ C$67 delivered). The UI lives
  on the camera instead: phone browser now, optional on-camera SPI LCD later. PRD §4/§7.6 updated.
- **Laptop compute:** the user asked whether moving compute to the laptop would save money. Answer: no.
  The Duo is the cheapest board that records good 1080p (ISP + encoder), and its TPU comes free.
  Laptop-side live tracking would tether the gimbal to Wi-Fi range and add round-trip latency. The
  laptop still does post-processing from telemetry (studio).

### Blocker for agents

- Adding to the AliExpress cart is blocked by Claude Code's auto-mode permission check
  ("Real-World Transactions"). The user adds items by hand from `BOM.md`'s checklist.
- Chrome's `find` tool hit a usage rate limit once; page-script reads (`javascript_tool`) still worked.

### Next steps

1. User adds checklist items 2–20 to the cart and reports the cart total: Choice shipping, whether
   Sky RC combines, and whether deals hold. Then decide whether to accept the ~C$26 overrun or trim.
2. Then the hardware-independent code from Session 1's next steps.

## 2026-10-20 — Session 1: parts selection and planning

**Phase:** planning done, parts **not ordered yet**, no code written yet.

### What was decided

- **Budget rules:** C$150 on AliExpress for everything except the 32 GB SDHC card (owned), 3D printing
  (free) and tools. Compactness and waterproofing don't matter; doing what a DJI Osmo Mobile does does.
- **Hardware** (`BOM.md`, `bom.csv`):
  - Milk-V Duo 256M (SG2002) + Milk-V CAM-GC2083 camera. Pi Zero 2 W rejected: C$219+ on AliExpress,
    out of stock at PiShop.ca.
  - The Duo S + OV5647 combo was rejected; GC2083 chosen for image quality.
  - ESP32-C3 SuperMini as the camera-side Wi-Fi radio (esp-hosted-mcu over SPI).
  - STorM32 BGC v1.31 clone + 3× 2204 260KV motors; 2S 18650 power.
  - ES3C28P (2.8" ESP32-S3 touch) screen module.
- **Two orders:** Order 1 (gimbal camera) C$147.20; Order 2 (screen module) C$33.07; both before HST.
  Phone/laptop browser is the remote until Order 2.
- **Software architecture** (`PRD.md` rev 3):
  - On-device daemon in C++17 (CVI MPI + TDL SDK).
  - Laptop companion "studio" in Python.
  - WebSocket control protocol + MJPEG preview.
  - TS segments for recording.
  - Flat picture profile via user-defined ISP gamma.
- **Feature set** (`FEATURES.md`):
  - No autofocus (fixed-focus lens, deep depth of field).
  - Detection-based face/person tracking using Sophgo's prebuilt `cv181x` models.
  - Face-priority exposure via ISP face AE windows.
  - Gimbal modes, gestures, timelapse/motionlapse/panorama.
  - Studio pipeline: denoise, LUT, lens correction, auto-reframe.
- **Dev laptop:** Ryzen 7 5800HS, 14 GB, RTX 3050 Laptop 4 GB, Ubuntu 25.10, ffmpeg 7.1. Studio throughput
  benchmark is in `FEATURES.md` (from `tools/bench_studio.sh`).

### Facts verified this session (with sources in the docs)

- Duo S J2 supports the Raspberry Pi OV5647. The Duo 256M uses a 16-pin CSI for the CAM-GC2083.
- GC2083 specs: 1/3", 2.7 µm pixels, 74 dB dynamic range, native 1080p30, 4 mm lens. The aperture isn't published.
- The SDK (`middleware/v2/component/isp/sensor/cv181x`) has drivers incl. `gcore_gc2083`, `ov_ov5647`,
  `sony_imx307_2L`, `sony_imx327_2L` and `sony_imx335`.
- ISP: `ISP_GAMMA_CURVE_USER_DEFINE` (256-node gamma) and AE `stFaceCrop[4]` + a 15×17 weight grid, in `cvi_comm_isp.h`.
- esp-hosted-mcu supports an ESP32-C3 co-processor with a Linux host over SPI, including SoftAP.
- The `sophgo/tdl_models` `cv181x/` folder has 61 models, incl.:
  - `yolov8n_det_hand_face_person_384_640`
  - `tracking_feartrack_*`
  - `feature_cviface_112_112`
  - `cls_hand_gesture_*`
- On the dev laptop, ffmpeg Vulkan device 0 = AMD iGPU and 1 = RTX 3050. The RTX 3050 has no AV1 hardware encode.

### Not verified / open

- **SG2002 TPU model speeds:** no public benchmarks; measure at M4.
- **esp-hosted kernel module on the Duo kernel:** unproven; fallback is a custom SPI protocol (PRD R14b).
- **256 MB RAM headroom:** measure at M1; fallback is the Duo S.
- **STorM32 clone firmware and serial command set:** PRD Q1. Don't guess commands.
- **GC2083 lens:** is it focusable or glued? Check on arrival.
- **Vertical shooting (90° roll):** user hasn't decided. It affects the roll-arm design.
- **Real AliExpress prices:** many small parts showed new-shopper deal prices in a logged-out
  browser. Re-price while signed in to the user's account before ordering. `BOM.md` lists "if no deal"
  prices; the worst case is ≈ C$201 for both orders.
- **ML studio stages** (video denoise, frame interpolation, upscaling): not benchmarked. Needs PyTorch + CUDA in
  a venv (~3 GB). The user hasn't approved the install yet. RAM was 11/14 GB used at the time.

### Next steps

1. User re-prices the BOM signed in and places Order 1 (optionally Order 2).
2. While parts ship, start the hardware-independent code:
   - Repo layout per PRD §8.
   - `docs/protocol.md` (WebSocket + MJPEG).
   - Tracking controller (deadband/slew/yaw clamp) with unit tests.
   - `MockGimbalLink` + `tools/mock_storm32.py`.
   - Web UI stub.
   - Studio ingest/join + LUT generation.
3. Research the STorM32 serial protocol against the actual clone firmware once it arrives (`docs/storm32.md`).
4. Hardware milestones M0 → M6 in `PRD.md` §9, stopping at each for verification.
