# gimbal-cam

A DIY 3-axis tracking gimbal camera, in the style of a DJI OM, built from roughly C$150 of AliExpress parts and a 3D-printed frame.

- **Camera + brain:** a Milk-V Duo 256M (SG2002) with Milk-V's GC2083 camera. It records 1080p H.264 to the SD card and runs a person detector on its built-in AI accelerator for subject tracking.
- **Stabilization:** a STorM32 BGC clone driving three 2204 gimbal motors.
- **Remote/viewfinder:** a 3.5" ESP32-S3 touch screen showing a live preview. It works docked on the handle or detached over Wi-Fi.

- **Studio:** laptop companion software that turns raw takes into finished footage: grading, denoise, lens correction and auto-reframe.

Docs:
- [`docs/STATUS.md`](docs/STATUS.md): where the project stands and what's next
- [`docs/FEATURES.md`](docs/FEATURES.md): what the camera and studio do, by priority
- [`docs/PRD.md`](docs/PRD.md): requirements, architecture and milestones
- [`docs/BOM.md`](docs/BOM.md): parts list with prices and links

Status: parts selection. No code yet.
