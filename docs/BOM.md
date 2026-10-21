# Bill of Materials

Budget: **C$150**. Not included: the microSD card (have a 32 GB SDHC), 3D printing (free), and tools
(soldering iron, solder, heat-set insert tip, multimeter).

**How these prices were captured:** AliExpress, CAD, 2026-10-20, logged-out browser, **before HST and
before shipping**. Every price is the listed price of the exact option named in the "Option" column.
Some listings were running a new-shopper deal in that session. Those rows are marked **deal**, and the
"If no deal" column gives the lowest price the same listing showed without the deal (from search results).
Signing in to AliExpress shows your real price for those rows.

A machine-readable copy is in [`bom.csv`](bom.csv).

## Order 1: gimbal camera (everything except the screen module)

Works on its own: the preview and controls are a web page, so a phone or laptop browser is the remote
until the screen module arrives.

| # | Part | Qty | Listing | Option to pick | Price | If no deal |
|---|---|---|---|---|---|---|
| 1 | Milk-V Duo 256M (SG2002, 256 MB, 1 TOPS TPU) | 1 | [1005008631341756](https://www.aliexpress.com/item/1005008631341756.html) | Duo 256M / Unsoldered header | 21.79 | |
| 2 | Milk-V CAM-GC2083 camera (2 MP, 1/3", 2.7 µm) | 1 | [1005006067887259](https://www.aliexpress.com/item/1005006067887259.html) | (single option) | 21.99 | |
| 3 | FFC cable, 16-pin 0.5 mm, same-side (A), 200 mm, 10 pcs (spare camera cable) | 1 | [1005002409484538](https://www.aliexpress.com/item/1005002409484538.html) | 16P, A type, 200 mm | 2.71 | |
| 4 | ESP32-C3 SuperMini (Wi-Fi radio for the Duo) | 1 | [1005012631245655](https://www.aliexpress.com/item/1005012631245655.html) | ESP32-C3 welded / 1pcs | 4.40 | |
| 5 | STorM32 BGC v1.31 clone (DRV8313, dual IMU) | 1 | [1005007377542537](https://www.aliexpress.com/item/1005007377542537.html) | (single option) | 34.99 | |
| 6 | 2204 260KV gimbal motor | 2 | [32929665214](https://www.aliexpress.com/item/32929665214.html) | 2PCS 2204 260KV | 18.68 | |
| 7 | 2204 260KV gimbal motor | 1 | [32929665214](https://www.aliexpress.com/item/32929665214.html) | 1PCS 2204 260KV | 10.08 | |
| 8 | 18650 cells, VariCore HG2 3000 mAh | 2 | [32821524948](https://www.aliexpress.com/item/32821524948.html) | 2PCS Battery | 7.40 | |
| 9 | 2S USB-C charger board (8.4 V, 1.5 A) | 1 | [1005004846748321](https://www.aliexpress.com/item/1005004846748321.html) | 2S Type-c 1PCS | 2.06 | |
| 10 | 2S BMS 10 A protection board | 1 | [1005012416439822](https://www.aliexpress.com/item/1005012416439822.html) | 2S BMS 10A 8.4V 1 pcs | 1.71 **deal** | 3.99 |
| 11 | 2×18650 holder | 1 | [4000859859685](https://www.aliexpress.com/item/4000859859685.html) | 2X18650 | 1.44 | |
| 12 | Mini560 5 V buck, 5 pcs | 1 | [1005006721626109](https://www.aliexpress.com/item/1005006721626109.html) | output 5V | 1.71 **deal** | 5.49 |
| 13 | KCD11 rocker power switch, 5 pcs | 1 | [1005009143297950](https://www.aliexpress.com/item/1005009143297950.html) | KCD11 10X15mm 5PCS | 1.71 **deal** | 3.69 |
| 14 | Heat-set inserts M3 × OD5 × 4 mm, 20 pcs | 1 | [1005010503399939](https://www.aliexpress.com/item/1005010503399939.html) | M3xod5 (20pcs) 4mm | 1.70 | |
| 15 | M3 countersunk screw kit, 480 pcs | 1 | [1005007021342718](https://www.aliexpress.com/item/1005007021342718.html) | M3 480pcs | 1.71 **deal** | 8.19 |
| 16 | M2 countersunk screw kit, 660 pcs | 1 | [1005007021342718](https://www.aliexpress.com/item/1005007021342718.html) | M2 660pcs | 1.71 **deal** | 8.19 |
| 17 | Silicone wire 30 AWG, 5 m (red, black, one more colour) | 3 | [1005001590476043](https://www.aliexpress.com/item/1005001590476043.html) | <colour> 5m 30 AWG | 4.92 | |
| 18 | Silicone wire 22 AWG, 1 m (red, black) | 2 | [1005001590476043](https://www.aliexpress.com/item/1005001590476043.html) | <colour> 1m 22 AWG | 1.88 | |
| 19 | 6×6 tactile switch kit, 100 pcs | 1 | [1005008263223549](https://www.aliexpress.com/item/1005008263223549.html) | 100pcs | 3.05 | |
| 20 | Dupont jumpers F-F, 40 pcs | 1 | [1005011947332215](https://www.aliexpress.com/item/1005011947332215.html) | F-F | 1.06 | |
| 21 | 1/4"-20 hex nut (tripod mount) | 1 | local hardware store | — | ~0.50 | |
| | **Order 1 total** | | | | **147.20** | **≈ 168** |

## Order 2: screen module

| # | Part | Qty | Listing | Option to pick | Price | If no deal |
|---|---|---|---|---|---|---|
| 22 | ES3C28P: ESP32-S3 N16R8, 2.8" IPS 240×320 (ILI9341, SPI), capacitive touch, LiPo charger | 1 | [1005010254147612](https://www.aliexpress.com/item/1005010254147612.html) | ES3C28P touch | 19.99 | |
| 23 | 1S LiPo 1000 mAh (102535), JST 1.25 2-pin | 1 | [1005006896379716](https://www.aliexpress.com/item/1005006896379716.html) | 102535 1.25 2Pin | 7.41 | |
| 24 | Magnetic pogo connector, 4-pin pair | 1 | [1005011994533247](https://www.aliexpress.com/item/1005011994533247.html) | C-C2-05 4P Bent 1 Set | 2.92 | |
| 25 | Magnets 6×3 mm N35, 20 pcs | 1 | [1005012438008759](https://www.aliexpress.com/item/1005012438008759.html) | 20pcs | 2.75 | |
| | **Order 2 total** | | | | **33.07** | |

## Totals

| | As listed | If no new-shopper deals |
|---|---|---|
| Order 1 | C$147.20 | ≈ C$168 |
| Order 2 | C$33.07 | C$33.07 |
| **Everything** | **C$180.27** | **≈ C$201** |
| With 13 % HST | ≈ C$204 | ≈ C$227 |

**Order 1 comes in under C$150 at today's prices (before tax). The whole build doesn't.**
Order 2 is the cleanest thing to defer, because the phone browser covers the screen's job until then.

## Changes from the first draft and why

- **Camera: OV5647 → CAM-GC2083 (+C$16.69).** The OV5647's 1080p30 mode is a centre crop of a 1/4"
  sensor with 1.4 µm pixels ([libcamera driver](https://patchwork.libcamera.org/patch/4165/)). The GC2083 is a
  native-1080p 1/3" sensor with 2.7 µm pixels and 74 dB dynamic range ([Milk-V](https://milkv.io/docs/duo/camera/gc2083)),
  and it is Milk-V's own camera with its own ISP tuning. The camera is the product, so the money goes here.
- **Board: Duo S → Duo 256M (−C$9.00).** The GC2083 plugs straight into the Duo 256M's 16-pin CSI
  connector, and the SG2002's TPU is rated 1.0 TOPS vs 0.5 on the SG2000
  ([Milk-V](https://milkv.io/docs/duo/getting-started/duo256m)). We give up Ethernet, USB-A and half the RAM;
  development goes over USB-C networking instead. 256 MB is the main risk (see PRD).
- **Screen: JC3248W535C → ES3C28P.** The JC3248W535C's C$13.72 was a new-shopper deal (regular C$32.46).
  The ES3C28P has no deal (C$19.99), a better-documented SPI display ([LCDwiki](https://www.lcdwiki.com/2.8inch_ESP32-S3_Display)),
  and a built-in TP4054 LiPo charger with battery voltage on IO9.
- **Cells: LiitoKala → VariCore HG2.** The LiitoKala price was a deal (about C$24 for one cell
  without it). VariCore: C$7.40 for two, 3,000+ sold. They are probably rewrapped cells, so treat the
  capacity as optimistic. The gimbal draws a few amps at most, well inside any 18650's limits.

## Not in the BOM (on purpose)

- Bearings: the gimbal motors carry the load directly.
- Slip ring: yaw is limited to ±170°.
- Heatsink: add one only if thermal testing at M1 calls for it.
- Motor and controller mounting screws: these usually ship with the 2204 motors and the STorM32. Check before printing.
