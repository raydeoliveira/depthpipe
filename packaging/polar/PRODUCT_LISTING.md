# Polar.sh Product Listing — DepthPipe Pro (macOS)

> Use this copy when creating the DepthPipe Pro product in your Polar.sh dashboard (`polar.sh`).
> Enable Polar's **License Keys** benefit (prefix: `DP3D`, activation limit: `3` devices per buyer, expiration: perpetual).

---

## Product Title
**DepthPipe Pro — Apple Silicon Metal DIBR and MV-HEVC Stereo Video Pipeline**

## Price & Billing Model
- **$29 USD** — One-time purchase (Perpetual License, v0.x updates included, up to 3 devices).
- **Free Core Tier** included in the `961,568`-byte (`939 KB`) native Apple Silicon binary: `probe`, `inspect`, `profile`/`profiles`, `--dry-run`, `--out-layout dubois-anaglyph` for `render`, `convert`, and `capture`, and the read-only MCP tools. Open-source builds compiled with `OSS_EDITION=1` unlock all features offline.

## Tagline
Synthesize Full-SBS, lenticular, and MV-HEVC stereo video on Apple Silicon Metal and VideoToolbox from 2D, RGB-D, or stereo sources, live screen capture, or simulation fixtures.

## Storefront Description

Converting 2D/RGB-D content, stereo pairs, and MV-HEVC stereo video for 3D monitors, lenticular displays, or AR glasses normally requires GUI transcoders or FFmpeg wrappers.

**DepthPipe** is a single native Apple Silicon Swift 6 CLI and stdio MCP server with runtime-compiled Metal DIBR shaders, native VideoToolbox MV-HEVC encode/decode, `ScreenCaptureKit` capture, optional CoreML depth inference, and a 13-game depth profile catalog.

### What Is Included in Pro ($29 Perpetual)
- **Metal DIBR & Stereo Weaving (`render`)**: Convert `2d`, `rgbd`, `pair`, `full-sbs`, `half-sbs`, or `tab` PNGs into `full-sbs`, `half-sbs`, `tab`, `row-interlaced`, `col-interlaced`, `checkerboard`, or `lenticular` PNGs via runtime-compiled MSL compute kernels.
- **Bidirectional MV-HEVC Video Pipeline (`convert`)**: Transcode MV-HEVC `.mov` (`hvcC`/`lhvC`/`vexu`) to/from Full-SBS, Half-SBS, TAB, or interlaced `.mov`/`.mp4` while preserving audio, with `--input == --output`, even-dimension, and container-extension guards.
- **Live ScreenCaptureKit & Fixture Capture (`capture`)**: Stream display or window frames through `ScreenCaptureKit` (exit `4` if Screen Recording is denied) or deterministic `--sim --fixture` sources into a single PNG frame or a `.mov`/`.mp4` video of up to 36,000 frames. Frames stream into the encoder: measured peak memory is 36.6 MiB for 30 sim frames and 39.3 MiB for 1000.
- **Native AI-Agent MCP Server (`depthpipe mcp`)**: Stdio JSON-RPC 2.0 (`2024-11-05`) with `--describe`, `--json`, `--from-json -` UNIX piping, and `dry_run: true` and `overwrite: false` defaults on the write tools.

### Requirements & Honest Limits
- **macOS Binary**: Requires macOS 14.0+ on Apple Silicon (`arm64`) with a Metal GPU; VideoToolbox MV-HEVC encode/decode depends on the Mac's capabilities. The live ScreenCaptureKit path is not covered by automated tests.
- **MV-HEVC Metadata**: Output carries fixed stereo metadata (`stri`, `hero` = left, `blin` = 63,500 µm, `hfov` = 65,000 thousandths of a degree) and no `proj`/`prji` or `cmfc`/`dadj` boxes. Playback as Spatial Video on Apple Vision Pro or in Photos has not been tested.
- **Vulkan Layer**: The source tree carries an experimental Linux/SteamOS Vulkan layer scaffold that counts presents and renders nothing. It is not part of the Pro offer.
- **Depth Models & Media**: No large CoreML weights or FFmpeg binaries are bundled. Pass `--model <path.mlpackage>` for CoreML inference, or omit `--model` to use the built-in Metal synthetic depth estimator.
- **Activation & Privacy**: Activates one device seat via Polar.sh (`depthpipe license activate --key <KEY>`) and caches the answer in a device-signed file with `0600` permissions. depthpipe contacts Polar.sh only for `license` commands, and for Pro writes when the last validation is more than a day old or `DEPTHPIPE_LICENSE_KEY` still has to be activated (4 s timeout); free commands and `--dry-run` never connect. Offline grace is 14 days.
