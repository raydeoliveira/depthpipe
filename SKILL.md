---
name: depthpipe
description: >-
  Live 2D-to-3D stereo depth pipeline, Apple Silicon Metal DIBR synthesizer,
  and bidirectional MV-HEVC stereo video converter CLI and MCP server. Use when
  probing Metal/MV-HEVC/ScreenCaptureKit capabilities, inspecting ISO BMFF
  hvcC/lhvC/vexu boxes, looking up Game Depth Profiles, rendering
  2D/RGB-D/pair frames to Full-SBS or lenticular PNGs, converting between MV-HEVC and
  Full-SBS/Half-SBS/TAB/anaglyph video, capturing live or simulated frames, or
  composing UNIX spatial pipes via --from-json -.
---

# Skill: DepthPipe (`depthpipe`)

## Install & Discovery

The CLI runs natively on Apple Silicon macOS 14+ (0.3.0) and Linux `x86_64` (0.2.3 with `probe`, `profile`, ISO BMFF `inspect`, `license`, and `mcp` JSON-RPC; Metal DIBR rendering, VideoToolbox MV-HEVC encoding, and live ScreenCaptureKit capture require Apple Silicon macOS). The release archive also contains the source of the experimental Vulkan layer scaffold for Linux and SteamOS, which renders nothing yet.

```bash
brew install raydeoliveira/tap/depthpipe
depthpipe --describe --json
```
`--describe` lists every command with its `side_effect` (`read-only`, `reversible-write`, or `privileged` for `capture` and `mcp`), the output layouts that need Pro (`pro_out_layouts`), and its accepted `flags`.

## Try the packaged samples offline

Check `depthpipe --describe` for `--fixture depth-map` under `render` and `--fixture spatial` under `inspect`. If present, run these two read-only CLI commands.

```sh
depthpipe render --fixture depth-map --dry-run --json
depthpipe inspect --fixture spatial --json
```

Expect `data.output_width` of 640 and `data.output_height` of 192. The preview processes zero frames and writes no file. The separate clip reports `data.has_left_eye` and `data.has_right_eye` as true. Use explicit input paths for 0.2.1, your own files and MCP tool calls.

## Safe Probe, Inspect & Profile Workflow
1. Probe Apple Silicon Metal GPU, VideoToolbox MV-HEVC, ScreenCaptureKit TCC, and CoreML:
   ```bash
   depthpipe probe --json
   depthpipe probe --sim --json
   ```
2. Inspect an existing `.mov` / `.mp4` container for `hvcC`, `lhvC`, and `vexu` stereo boxes (read-only, free):
   ```bash
   depthpipe inspect spatial.mov --json
   ```
3. Look up deterministic Game Depth Profiles (`near_plane`, `far_plane`, `disparity_px`, `reversed_z`):
   ```bash
   depthpipe profile --app 1091500 --json
   depthpipe profiles --list --json
   ```

## Render, Convert & Capture Pipelines
- Preview with `--dry-run` before writing files. A dry run applies the same checks as the real run (dimensions, the 16,384 px Metal bound, extensions, frame limits):
  ```bash
  depthpipe render --input frame.png --output frame_sbs.png --out-layout full-sbs --dry-run --json
  ```
- Convert a 2D movie to a free red/cyan movie. Pass a Core ML depth model with `--model`, or depth is only simulated. If the user has DepthPipe Cinema installed, its model works. Red/cyan needs no license, other layouts exit `5` without Pro:
  ```bash
  depthpipe convert --input movie.mp4 --in-layout 2d --out-layout dubois-anaglyph \
    --model "/Applications/DepthPipe Cinema.app/Contents/Resources/DepthAnythingV2SmallF16.mlmodelc" \
    --output movie-red-cyan.mov --json
  ```
- Convert bidirectional MV-HEVC <-> Full-SBS (`.mov` is written as QuickTime, `.mp4` as MPEG-4; MV-HEVC output needs `.mov`):
  ```bash
  depthpipe convert --input spatial.mov --in-layout mv-hevc --out-layout full-sbs --output sbs.mov --json
  ```
- Capture deterministic simulation fixtures (hardware-free QA) or live ScreenCaptureKit (requires Screen Recording TCC). Frames stream into the encoder (measured peak RSS: 36.6 MiB for 30 sim frames, 39.3 MiB for 1000); `--frames` accepts 1 to 36,000. A `.png` output takes exactly one frame:
  ```bash
  depthpipe capture --sim --fixture gradient-shapes --frames 3 --out-layout mv-hevc --output sim_mv.mov --json
  ```
- MV-HEVC output carries fixed stereo metadata only (`stri`, `hero` = left, `blin` = 63500, `hfov` = 65000; no `proj`/`prji` or `cmfc`/`dadj`). Recognition as Spatial Video by visionOS has not been tested.

## UNIX Composability (`--from-json -`)
Pipe upstream `edidsmith` `solved_mode` (`fits: true`) or `xrctl` `target_surface` into `depthpipe`, then forward `media_artifact` into `glassweave`:
```bash
edidsmith edid budget --width 3840 --height 1080 --hz 60 --link usbc-4lane --json \
  | depthpipe render --input frame.png --output frame_sbs.png --out-layout full-sbs --from-json - --json \
  | glassweave weave --output woven.png --from-json - --json
```
Upstream `{"ok":false,...}` or `solved_mode.fits == false` fails closed with exit `2`. Explicit CLI flags override piped JSON fields. In non-TTY pipelines, overwriting an existing `--output` file requires `--yes`.

## Native MCP Mode
Run `depthpipe mcp` over stdio (JSON-RPC 2.0, `protocolVersion: "2024-11-05"`) to invoke `probe_pipeline`, `lookup_depth_profile`, `inspect_media`, `render_stereo`, `convert_media`, and `capture_frames`. The three write tools default to `dry_run: true` and refuse to replace an existing output unless `overwrite: true`. `DEPTHPIPE_ADAPTER=sim` makes `capture_frames` use the sim adapter, as it does for the CLI. Batch arrays get one array reply; notifications and client responses get none.

## Exit Codes
- `0` ok | `1` runtime or storage failure | `2` invalid usage / validation / refused overwrite / bandwidth / upstream error | `3` Metal GPU or source unavailable | `4` Screen Recording TCC denied or output directory not writable | `5` Pro license required (`depthpipe license activate --key <KEY>`) | `130` `SIGINT`/`SIGTERM`/`SIGHUP`, temporary outputs removed
