# gimbal-cam — agent notes

DIY DJI Osmo Mobile-style 3-axis tracking gimbal camera on a C$150 AliExpress budget.

**Start here:** `docs/STATUS.md` (where things stand + next steps). Then `docs/PRD.md` (requirements,
milestones), `docs/FEATURES.md` (feature priorities, studio benchmarks) and `docs/BOM.md` (parts).

## Ground rules

- **Facts, not guesses.** Every hardware claim in the docs has a source. Keep it that way, especially the
  STorM32 serial protocol: cite the doc and firmware version for every command in `docs/storm32.md`.
  If something can't be verified, say so in `docs/STATUS.md` under "Not verified / open".
- **Work milestone by milestone** (PRD §9) and stop at each one for hardware verification.
- **Budget is real.** Any part change updates `docs/BOM.md` *and* `docs/bom.csv`, with listing URL, exact
  option name and price. AliExpress shows new-shopper deal prices when logged out; record the "if no deal" price.
- **Commits:** no AI attribution lines (no `Co-Authored-By`, no "Generated with").
- **Update `docs/STATUS.md`** at the end of each session: newest entry on top.

## Stack

- On-device (Milk-V Duo 256M, SG2002, Buildroot): C++17, CVI MPI (camera/ISP/encoder), TDL SDK (TPU models).
- Laptop companion `studio/`: Python, ffmpeg (OpenCL/Vulkan/NVENC on the RTX 3050).
- Screen module `screen-fw/`: PlatformIO, ESP32-S3 (ES3C28P).
- Radio: ESP32-C3 running esp-hosted-mcu (SPI).

## Useful

- `tools/bench_studio.sh [secs]`: studio throughput benchmark. `ONLY=regex` selects stages and
  `VK_DEVICE=1` selects the RTX 3050 (Vulkan device 0 is the AMD iGPU). Output goes to `out/` (gitignored).
