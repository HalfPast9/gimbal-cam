#!/usr/bin/env bash
# Throughput benchmark for studio processing stages on this machine.
# Measures speed only (fps on a 1080p30 clip); it says nothing about image quality.
# Usage: tools/bench_studio.sh [seconds_of_test_clip]
set -euo pipefail

SECS="${1:-10}"
# Vulkan device index; on this laptop 0 = AMD iGPU, 1 = RTX 3050, 2 = llvmpipe.
VK_DEVICE="${VK_DEVICE:-1}"
ONLY="${ONLY:-}"   # optional regex: run only stages whose label matches
OUT="$(dirname "$0")/../out/bench"
mkdir -p "$OUT"
IN="$OUT/noisy_1080p30.mp4"

# Synthetic stand-in for camera output: 1080p30, temporal noise, 8-bit H.264 at 16 Mb/s.
if [[ ! -f "$IN" ]]; then
  ffmpeg -hide_banner -loglevel error -y \
    -f lavfi -i "testsrc2=s=1920x1080:r=30:d=${SECS}" \
    -vf "noise=alls=14:allf=t+u" -c:v libx264 -preset veryfast -b:v 16M -pix_fmt yuv420p "$IN"
fi

# run <label> <ffmpeg args before -i> <ffmpeg args after -i>
run() {
  local label="$1" pre="$2" post="$3" start end frames
  [[ -n "$ONLY" && ! "$label" =~ $ONLY ]] && return
  start=$(date +%s.%N)
  if ! ffmpeg -hide_banner -loglevel error -y $pre -i "$IN" $post -f null - 2>"$OUT/err.txt"; then
    printf '%-34s FAILED: %s\n' "$label" "$(head -c 160 "$OUT/err.txt" | tr '\n' ' ')"
    return
  fi
  end=$(date +%s.%N)
  frames=$((SECS * 30))
  awk -v l="$label" -v f="$frames" -v s="$start" -v e="$end" \
    'BEGIN { t = e - s; printf "%-34s %6.1f fps  (%.1fx realtime)\n", l, f / t, (f / t) / 30 }'
}

echo "clip: ${SECS}s 1080p30 -> $IN"
run "decode only (CPU)"            ""                          ""
run "decode only (NVDEC)"          "-hwaccel cuda"             ""
run "hqdn3d (CPU, spatio-temporal)" ""                         "-vf hqdn3d=4:3:6:4.5"
run "atadenoise (CPU, temporal)"   ""                          "-vf atadenoise"
run "nlmeans (CPU)"                ""                          "-vf nlmeans=s=3:p=7:r=15"
run "nlmeans_opencl (GPU)"         "-init_hw_device opencl=gpu -filter_hw_device gpu" \
                                   "-vf format=yuv420p,hwupload,nlmeans_opencl=s=3:p=5:r=7,hwdownload,format=yuv420p"
run "nlmeans_vulkan (GPU)"         "-init_hw_device vulkan=vk:${VK_DEVICE} -filter_hw_device vk" \
                                   "-vf format=yuv420p,hwupload,nlmeans_vulkan=s=3:p=5:r=7,hwdownload,format=yuv420p"
run "encode HEVC (NVENC)"          ""                          "-c:v hevc_nvenc -preset p5 -b:v 20M"
run "encode HEVC (x265 medium)"    ""                          "-c:v libx265 -preset medium -b:v 20M"
