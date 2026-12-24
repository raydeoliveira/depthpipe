# Changelog

All notable changes to DepthPipe are documented in this file.

## [0.3.0] - 2026-12-23

The Linux build stays at 0.2.3. Movie conversion only runs on a Mac.

### DepthPipe Cinema (new Mac app)
- DepthPipe Cinema opens a 2D movie, estimates the depth in every frame and saves the result in 3D. The depth model, Depth Anything V2 Small (Apache 2.0), ships inside the app and runs offline on the Neural Engine. The ZIP is 47 MB.
- Red/cyan movies are free. Every Pro layout has a free test: ten seconds from the playhead, saved as an ordinary movie. The `depthpipe` command keeps its rules.
- macOS prepares the model the first time it runs, which took 16 s on an M4 Max. The app starts this in the background at launch.
- Quitting during an export asks first and removes the unfinished file. The window can't be closed while a movie is being written.
- Movies on exFAT and FAT drives open and save. You can also save into a folder that is a link. The command still refuses links.
- A test clip starts at the playhead even if the recording was cut off and its header gives the wrong length.
- The activation sheet says that Polar receives this Mac's name.

### Movies (CLI and app)
- Fixed movies filmed upright or upside down. `convert` wrote them sideways, and 0.2.3 has this fault. Mirrored, cropped and stretched-pixel movies also keep their shape now. A rotated MV-HEVC file is still refused.
- Fixed the colors of HDR and wide-gamut movies. They are converted to Rec. 709, and saved movies name their colors. 0.2.3 copied the values unchanged, so a 50% HLG gray came out as 128 instead of 98.
- A movie with an empty audio track no longer stalls the conversion.
- A movie whose picture changes size partway is refused before the conversion starts. It used to stop in the middle with a technical error.
- Time that the Mac spends asleep no longer counts as a stalled conversion.
- `inspect` reads only the header boxes of a file. It also reports `display_width` and `display_height`, the size a player shows.

### Depth and stereo (CLI and app)
- `convert --model` keeps depth steady between frames and starts afresh at scene cuts. On a still photo with film grain, the median frame-to-frame depth change fell from 3.68 to 1.06 levels out of 255. Live `capture --model` still treats each frame on its own.
- `convert --model` took 4.3 to 4.7 s for 120 frames at 1920x1080 on an M4 Max, down from 14.8 s. A 30-second clip of 900 frames took 30 to 36 s.
- `convert --model` accepts the depth model inside the DepthPipe Cinema app. The README shows the path.
- Frames are averaged down to the model's input size on the GPU instead of skipping pixels, and depth is enlarged smoothly.
- Stereo views place each pixel at its exact shift instead of the nearest of 17 steps, which removes jagged edges on thin and slanted objects.
- `--convergence` now moves 2D and RGB-D output by the full amount. It fell short and tore object edges before.

## [0.2.3] - 2026-12-20

- The command checks that your Polar key belongs to DepthPipe before it asks for a device seat. The free commands still work without a key.

## [0.2.2] - 2026-12-20

- Preview a stereo pair offline with `depthpipe render --fixture depth-map --dry-run` or inspect both views in a short MV-HEVC clip with `depthpipe inspect --fixture spatial --json`.
- Dry runs now report a supplied depth map as `input-depth` and distinguish a planned render from a written file.
- The sample guide covers output size, red/cyan glasses and spatial video in English, Spanish, Brazilian Portuguese, Simplified Chinese and Arabic.

## [0.2.1] - 2026-12-13

### Cross-platform Linux support & MCP discovery
- Added Linux `x86_64` static-stdlib release binary, Dockerfile, and Homebrew formula support alongside macOS `arm64`: `probe`, `profile`/`profiles`, `inspect` (pure-Swift ISO BMFF / MV-HEVC box inspection), `license`, and `mcp` stdio JSON-RPC work natively on Linux, while Metal DIBR rendering (`render`), VideoToolbox transcoding (`convert`), and live ScreenCaptureKit capture fail closed with exit `3` (`HARDWARE_UNAVAILABLE`) on non-macOS hosts.
- Added pure-Swift FIPS 180-4 SHA-256 and FIPS 198-1 HMAC-SHA256 license cache signing (`DepthPipeSHA256`) and a minimal C POSIX shim (`CDepthPipePOSIX`) replacing CryptoKit/Darwin-only symbols.
- Enriched all 6 tools in `MCPToolSchemas` with MCP tool `annotations` (`readOnlyHint`, `destructiveHint`, `idempotentHint`, `openWorldHint`), `additionalProperties: false`, parameter descriptions, examples, and documented output keys.
- Stripped, ad-hoc signed macOS `arm64` commercial binary: `959,728` bytes; Linux `x86_64` static-stdlib tarball: `22,882,325` bytes (`59,559,672` bytes extracted).

## [0.2.0] - 2026-12-06

### Pro licensing (commercial edition)
- Pro now comes only from a license cache signed with HMAC-SHA256 for this Mac (keyed by the hardware UUID, which is never transmitted) whose last Polar.sh answer was `granted`. Hand-written, edited, copied, and unsigned 0.1.0 caches no longer unlock Pro: run `depthpipe license activate --key <KEY>` once after upgrading. That first activation releases the seat a 0.1.0 cache names, when it names one, before taking a new seat.
- `license activate` stores the Polar.sh activation (device seat) id, and `license validate` and `license deactivate` send it. Activating the same key again on the same Mac re-validates the existing seat instead of taking a second one. A new seat that cannot be saved locally is released again.
- `license deactivate` treats HTTP `204` with an empty body as success. When the seat cannot be released, the local cache is kept unless `--force` is passed.
- `DEPTHPIPE_LICENSE_KEY` activates one seat on the first license check; later runs use the cache.
- A validation is trusted for 24 hours, then re-checked online at the next license check (4 s timeout; `license` commands use 10 s), at most once per hour while Polar.sh does not answer. Only a definitive non-granted answer, an expiry date, or the end of the 14-day offline grace (counted from the last successful validation) removes Pro. A cache dated more than 5 minutes in the future is refused.
- `license validate --key <KEY>` checks a key without creating a local license, even when the cache is corrupt.
- Remote failures report Polar.sh's HTTP status and `detail` text.
- `DEPTHPIPE_POLAR_API_URL` and `DEPTHPIPE_POLAR_ORG_ID` are compiled into debug builds only; release binaries do not contain the strings.
- Free layouts, `--dry-run`, and read-only commands never contact Polar.sh (new test with a loopback server and an environment key).

### Capture
- Frames stream into the video encoder as they arrive instead of being buffered. Peak RSS of the release binary for 30 / 300 / 1000 sim frames to `.mov`: 36.6 / 37.6 / 39.3 MiB (0.1.0: 44.0 / 127.1 / 341.6 MiB).
- `--frames` (alias `--max-frames`) accepts 1 to 36,000 and MCP `capture_frames` `max_frames` the same range; 0.1.0 accepted 100,000.
- `--duration-ms` (1 to 600,000) now sets the frame count to fps x ms / 1000, and with `--frames` the smaller limit wins. 0.1.0 accepted the flag and captured one frame.
- A `.png` capture output takes exactly one frame; asking for more exits `2` before capture starts. 0.1.0 reported 2 frames processed and wrote one PNG.
- `--target window` without `--window-id` exits `2`; 0.1.0 accepted it. Usage errors are reported before the Screen Recording check, so they exit `2` rather than `4`.
- Live capture waits up to frames / fps + 5 s for its frames (not covered by automated tests).

### Output files
- The extension must match the bytes written: `render` `--output`/`--depth-out` and single-frame `capture` outputs end in `.png`; video ends in `.mov` (QuickTime) or `.mp4` (MPEG-4); MV-HEVC needs `.mov`. Anything else exits `2` before work starts. 0.1.0 wrote PNG bytes to a `.jpg` path and a QuickTime file to an MV-HEVC `.mp4` path.
- PNG writes are all-or-nothing: encoded in memory, written to a `.depthpipe-<UUID>.png` temp file beside the output, then renamed into place. A short write exits `1` with `STORAGE_FAILURE` and leaves no file. 0.1.0 reported success for a PNG truncated by `ulimit -f`.
- An output directory that cannot be written exits `4` with `PERMISSION_DENIED`; 0.1.0 exited `1` with `STORAGE_FAILURE`.
- The overwrite guard moved from the CLI into `DepthPipelineService` and runs after the license gate. The MCP write tools `render_stereo`, `convert_media`, and `capture_frames` now refuse to replace an existing output unless called with `"overwrite": true`; the CLI still needs `--yes` or an interactive terminal.

### Dry runs and validation
- `--dry-run` applies the 16,384 px Metal texture bound to the input and to the planned output of `render` and `convert`. 0.1.0's dry run reported success for a 17,000 px input that the real run rejected.
- `--lens-pitch` below 1 subpixel exits `2`; 0.1.0 accepted `0.5`.
- `--lens-phase` is reduced modulo 1 in double precision before it reaches the GPU, so `16777217.5` and `0.5` weave identically.
- Packed Full-SBS, Half-SBS, and RGB-D inputs with an odd width exit `2` in dry and real runs; 0.1.0 accepted a 7 px wide Half-SBS input.

### Rendering
- Splitting Full-SBS, Half-SBS, and TAB frames clamps sampling to each eye's half, so no colour from one eye bleeds into the other at the seam.

### Interrupts
- `SIGHUP` is handled like `SIGINT` and `SIGTERM`. All three remove every registered temp output, print exactly one `INTERRUPTED` report (a JSON envelope on stdout under `--json`, otherwise a stderr line; always stderr for `mcp`), and exit `130`.
- `--describe` names exit `130` `interrupted-temp-output-removed` (0.1.0: `interrupted-after-rollback`).

### Agent contract
- `--describe` lists each command's accepted `flags` and `pro_out_layouts`, and labels `capture` and `mcp` `privileged` (0.1.0: `read-only`). `pro_required` is now `false` for `render`, `convert`, and `capture`, which all have a free layout.
- `--describe --json` exits `0` with the manifest (0.1.0: exit `2`). `--help --json` returns `{"ok":true,"data":{"usage":...}}` (0.1.0: plain text). `--help` lists the capture limits and exit codes.
- `DEPTHPIPE_ADAPTER=sim` (or `mcp --sim`) makes MCP `capture_frames` use the sim adapter, as the CLI already did.
- JSON-RPC: a batch array gets one array reply, an empty batch or a non-object element gets `-32600`, and notifications and client Response objects get no reply. 0.1.0 answered a batch and an empty batch with `-32700` and a client Response with `-32600`.

### Documentation
- MV-HEVC metadata is documented as written: fixed `vexu` > `eyes` (`stri`, `hero` = left), `vexu` > `cams` > `blin` = 63500, and `hfov` = 65000; no `proj`/`prji` or `cmfc`/`dadj` boxes, and no claim of visionOS Spatial Video recognition. The writer is unchanged; a test now asserts this exact box set.
- README, SKILL.md, PROJECT.md, SECURITY.md, `packaging/llms.txt`, and the Polar.sh listing describe the Vulkan layer as an experimental scaffold, list the 0.2.0 safety rules, and give measured numbers. The README capture example no longer writes a multi-frame capture to `.png`.

### Vulkan layer scaffold
- The manifest description now says the layer is an experimental scaffold that renders no stereo output. The counter `dibr_dispatch_count` is renamed `eligible_present_count`, because the layer dispatches nothing. A new test asserts that the layer intercepts no shader-module, pipeline, or dispatch entry point and forwards presents unchanged.

### Tests
- Expectations corrected because they encoded behaviour this release fixes: `--describe --json` is valid usage; a 2-frame capture to `.png` exits `2` (a 1-frame capture still succeeds); `maxFrames: 2` to a PNG output throws `invalidUsage` in the orchestrator.
- New suites cover capture streaming and limits, output containers, MCP safety, interrupt cleanup, contract truth, spatial metadata, license policy and trust, and shader oracles that compare GPU output with independently computed pixels (seam split, Half-SBS row, lenticular eye map, DIBR occlusion). Seeded mutations (lenticular eye inverted, slant sign mirrored, far-beats-near in each DIBR eye, offline grace always valid, seam clamp removed, license checked during a dry run) each fail the suite.
- Swift suites: 96 tests pass in the commercial debug build, 96 in the OSS build (6 skipped: no license gate), and 96 in the release build (14 skipped: license flows that need the debug-only Polar.sh override). Vulkan scaffold: 203 checks pass.

### Measured
- Stripped, ad-hoc signed `arm64` binary: 961,568 bytes (0.1.0: 877,424 bytes).
- `depthpipe --version`, two runs of 200 interleaved with 0.1.0 on a 16-core Apple M4 Max at load average 150-175 from other builds: min 10.55 / 10.08 ms, median 19.13 / 13.51 ms (0.1.0: min 11.13 / 9.99 ms, median 19.08 / 13.69 ms). No start-up regression shows above the noise; a quiet-machine figure was not measured.

## [0.1.0] - 2026-11-21

### Added
- Clean-room Swift 6 Ports & Adapters core and macOS adapters (`MetalDepthEngine` runtime MSL DIBR & 8 stereo output weaves, VideoToolbox/AVFoundation bidirectional MV-HEVC <-> Full-SBS pipeline, pure-Swift ISO BMFF `hvcC`/`lhvC`/`vexu` inspector, `ScreenCaptureKit` TCC-gated capture + `SimCaptureAdapter`, `CoreMLDepthAdapter`, `ProfileCatalog` 13-game DB, and `PolarLicenseAdapter`).
- Clean-room C++20/GLSL SteamOS Vulkan Z-buffer implicit layer (`vulkan-layer/`) with `VkLayer_depthpipe_zbuf.json`, `shaders/dibr_zbuf.comp`, and ASan+UBSan unit/parity/regression tests.
- Modular `DepthPipeCLI` supporting `probe`, `inspect`, `profile`/`profiles`, `render`, `convert`, `capture`, `license`, `mcp` (stdio JSON-RPC 2.0 `2024-11-05`), `--from-json -` UNIX composability, non-TTY `--yes` overwrite guard, and `SIGINT`/`SIGTERM` exit `130` handling.
- Trinity packaging and manifests (`SKILL.md`, `server.json`, `packaging/homebrew/depthpipe.rb`, `packaging/polar/PRODUCT_LISTING.md`, `packaging/llms.txt`, `scripts/package_release.sh`).
