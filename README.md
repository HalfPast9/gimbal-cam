# gimbal-cam

A DIY 3-axis tracking gimbal camera, in the style of a DJI OM, built from roughly C$150 of AliExpress parts and a 3D-printed frame.

- **Camera + brain:** a Milk-V Duo 256M (SG2002) with Milk-V's GC2083 camera. It records 1080p H.264 to the SD card and runs a person detector on its built-in AI accelerator for subject tracking.
- **Stabilization:** a STorM32 BGC clone driving three 2204 gimbal motors.
- **Remote/viewfinder:** your phone's browser, served by the camera over its own Wi-Fi. An on-camera screen may come later.

- **Studio:** laptop companion software that turns raw takes into finished footage: grading, denoise, lens correction and auto-reframe.

Docs:
- [`docs/STATUS.md`](docs/STATUS.md): where the project stands and what's next
- [`docs/FEATURES.md`](docs/FEATURES.md): what the camera and studio do, by priority
- [`docs/PRD.md`](docs/PRD.md): requirements, architecture and milestones
- [`docs/BOM.md`](docs/BOM.md): parts list with prices and links

Status: parts selection. No code yet.
