# Feature Set

What the camera does on-device, what the laptop companion ("studio") does afterwards, and what we
deliberately don't do. Priorities: **P0** = v1 must-have, **P1** = v1.x, **P2** = later.

The benchmark is a DJI Osmo Mobile-style gimbal: the phone does the imaging, the gimbal does
stabilization + subject tracking + gimbal modes + gestures + capture modes. We have to do the imaging too.

## Focus: no autofocus, on purpose

The CAM-GC2083 is a fixed-focus module (4 mm lens, [Milk-V](https://milkv.io/docs/duo/camera/gc2083)),
and none of our hardware has a focus motor, so **autofocus is not possible without a different camera.**
It mostly doesn't need it. At 4 mm on a 1/3" sensor the depth of field is huge.

Hyperfocal distance H = f² / (N·c), with f = 4 mm and c = 5.4 µm (two 2.7 µm pixels). Milk-V doesn't
publish the aperture N, so two typical values:

| Aperture | H | In focus when focused at H |
|---|---|---|
| f/2.0 | ≈ 1.5 m | ≈ 0.75 m → ∞ |
| f/2.8 | ≈ 1.1 m | ≈ 0.53 m → ∞ |

So: set focus once at assembly (if the lens is threaded and not glued — check on arrival) and
everything from about arm's length to infinity is sharp. Close-up selfies at < 0.6 m will be slightly soft.

## On-device features

### Gimbal (STorM32 does the work; we command it)

| P | Feature | Notes |
|---|---|---|
| P0 | Follow mode (pan follows handle, tilt/roll locked) | Default mode. STorM32 pan modes — verify on the clone firmware (Q1). |
| P0 | Lock mode (all axes hold heading) | |
| P0 | FPV mode (all axes follow) | |
| P0 | Recenter (button / screen / web) | |
| P1 | Selfie flip (yaw 180°) | Inside the ±170° yaw limit only if started off-centre the right way; clamp otherwise. |
| P1 | Vertical shooting (camera rolled 90°) | DJI OMs do this for native 9:16. Needs a roll arm designed for 90° and STorM32 behaviour at 90° roll checked. Native 1080×1920 beats cropping later. |

### Tracking (SG2002 TPU, prebuilt models from [sophgo/tdl_models `cv181x/`](https://github.com/sophgo/tdl_models/tree/main/cv181x))

| P | Feature | Model / mechanism |
|---|---|---|
| P0 | Auto-track people and faces | `yolov8n_det_hand_face_person_384_640` (hands + faces + people in one pass) |
| P0 | Tap-to-track anything | `tracking_feartrack_128_128_256_256` (learned single-object tracker); KCF on CPU as fallback |
| P0 | Re-acquire the *same* person after occlusion | `feature_cviface_112_112` face embeddings, compared against the one captured at selection |
| P0 | Composition: subject held at centre or a thirds line, with headroom from face position | Controller setpoint offset, no extra model |
| P1 | Gesture control: open palm = start/stop tracking, V sign = photo/record | `yolov8n_det_hand_*` → `cls_hand_gesture_128_128` / `keypoint_hand_128_128` |
| P2 | Pose-aware framing (keep whole body in frame when walking away) | `keypoint_yolov8pose_person17_384_640` |

Model speeds on the SG2002 are not published; every row above is "benchmark at M4 before committing".
Running two models per frame (detector + face embedding) may need the embedding at a lower rate
(e.g. 2–5 Hz) since it's only for re-identification.

### Imaging

| P | Feature | Mechanism |
|---|---|---|
| P0 | 1080p30 video, H.264/H.265, TS segments | VENC |
| P0 | Standard and Flat (log-style) profiles | User-defined ISP gamma (`ISP_GAMMA_CURVE_USER_DEFINE`, 256 nodes) |
| P0 | **Face-priority exposure**: meter on the tracked face, not the scene | ISP AE has `stFaceCrop[4]` face windows + a 15×17 metering weight grid (`cvi_comm_isp.h`) |
| P0 | Exposure/white-balance lock | ISP AE/AWB manual modes |
| P0 | Photo (2 MP still, JPEG) | VENC JPEG from the main channel |
| P1 | Timelapse (interval stills or low-fps video) | |
| P1 | Motionlapse (gimbal moves slowly between 2–4 keyframes during a timelapse) | Controller replays a keyframe path |
| P1 | Panorama sweep (gimbal steps across N positions and shoots stills) | Stitched on the laptop |
| P2 | Hyperlapse (walking timelapse) | Stabilization done on the laptop |

### Metadata (feeds the laptop companion)

| P | Feature |
|---|---|
| P0 | Sidecar per segment: per-frame PTS, exposure time, gain, WB gains, profile ID |
| P0 | Tracking boxes + subject IDs per frame (enables auto-reframe on the laptop) |
| P0 | Gimbal angles + mode from STorM32 status, timestamped on the video clock |
| P2 | Camera-plate gyro at ~1 kHz in Gyroflow `.gcsv` format (needs a ≈C$2–3 IMU on the Duo's I2C/SPI; not in the BOM yet) |

## Laptop companion: "studio"

The laptop has 10–100× the compute of the SG2002, so anything that doesn't have to happen live
happens there. It's the main lever for footage quality.

| P | Feature | How |
|---|---|---|
| P0 | Ingest over Wi-Fi or SD; join TS segments losslessly into one file per take | ffmpeg concat (no re-encode) |
| P0 | Flat → Rec.709 conversion + `.cube` LUT export for Resolve/Premiere | LUT generated from the same curve the camera used |
| P0 | Temporal denoise | Largest single quality win for a small sensor. Start with ffmpeg (`nlmeans`/`hqdn3d`), add an ML denoiser if the laptop has a GPU |
| P0 | Lens distortion correction | One-time checkerboard calibration in the app (OpenCV); profile reused for every clip |
| P1 | Auto-reframe to 9:16 / 1:1 following the tracked subject | Uses the on-device tracking boxes; smooth crop path. Cropping 1080p to vertical gives ≈ 608×1080, so native vertical (gimbal roll 90°) is better when planned ahead |
| P1 | Timelapse/motionlapse assembly + deflicker | |
| P1 | Panorama stitching | OpenCV stitcher on the sweep stills |
| P2 | Gyroflow hand-off: export `.gcsv` + lens profile | Rolling-shutter correction on fast pans and removal of residual jitter. Can't remove vertical walking bob (that's translation) |
| P2 | Frame interpolation for slow motion, super-resolution | GPU-dependent ML; optional plugins |

### Studio performance on the dev laptop

Ryzen 7 5800HS, 14 GB RAM, RTX 3050 Laptop 4 GB, ffmpeg 7.1. Measured 2026-10-20 with
`tools/bench_studio.sh`: synthetic noisy 1080p30 H.264 clip, so this is speed only, not quality.

| Stage | fps | × real time |
|---|---|---|
| Decode (CPU) | 306 | 10.2 |
| `atadenoise` (CPU, temporal) | 184 | 6.1 |
| `hqdn3d` (CPU, spatio-temporal) | 106 | 3.5 |
| `nlmeans_opencl` s=3 p=5 r=7 (RTX 3050) | 21.5 | 0.7 |
| `nlmeans_opencl` s=3 p=7 r=9 (RTX 3050) | 13.6 | 0.45 |
| `nlmeans_vulkan` s=3 p=5 r=7 (RTX 3050, device 1) | 18.4 | 0.6 |
| `nlmeans` r=15 (CPU) | 0.6 | 0.02 |
| Encode HEVC, NVENC p5 20 Mb/s | 110 | 3.7 |
| Encode HEVC, x265 medium 20 Mb/s | 25 | 0.8 |

Notes:
- Vulkan device 0 on this laptop is the AMD iGPU; device 1 is the RTX 3050.
- `nlmeans_vulkan` with r=15 runs out of memory on the RTX 3050.
- The RTX 3050 (Ampere) has no AV1 hardware encoder, even though ffmpeg lists `av1_nvenc`. Use HEVC NVENC for exports.
- ML stages (video denoise, frame interpolation, upscaling) are not benchmarked yet; that needs PyTorch + CUDA in a venv.

## Not doing (and why)

- **Autofocus**: fixed-focus camera, see above.
- **On-device background blur / "portrait"**: segmentation models exist (`topformer_seg_person_*`) but
  TPU time goes to tracking. Could be a laptop-side P2 effect.
- **Optical zoom**: no zoom lens. Digital zoom from a 2 MP sensor isn't worth shipping.
- **Audio**: still a non-goal.
