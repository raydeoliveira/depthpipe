# DepthPipe

> **Product Hub:** [raymonddeoliveira.com/software#depthpipe](https://www.raymonddeoliveira.com/software#depthpipe) · **Releases:** [GitHub Releases](https://github.com/raydeoliveira/depthpipe/releases) · **Verified MCP:** [Glama](https://glama.ai/mcp/servers/raydeoliveira/depthpipe) · **Official MCP Registry:** [io.github.raydeoliveira/depthpipe](https://registry.modelcontextprotocol.io/v0.1/servers/io.github.raydeoliveira%2Fdepthpipe/versions/latest) · **Free Core:** `brew install raydeoliveira/tap/depthpipe` · **Skill:** `npx skills add raydeoliveira/depthpipe`

Turn 2D movies into 3D on an Apple Silicon Mac, without uploading them. [DepthPipe Cinema](#depthpipe-cinema-mac-app) is the app for that. The `depthpipe` command [converts movies too](#convert-a-movie-with-the-command), and it turns an image and its depth map into a stereo pair. It also inspects MV-HEVC spatial video and calculates stereo frame sizes on macOS and Linux.

## DepthPipe Cinema (Mac app)

[Compare the original clip and its 3D conversion](https://raydeoliveira.github.io/scoop-hardware/apps/). Both run for five seconds. The converted MOV uses red/cyan glasses.

![A photo of a tea room next to its estimated depth map and the red/cyan 3D result](docs/cinema/photo-depth-red-cyan.webp)

DepthPipe Cinema opens an ordinary movie (MOV, MP4 or M4V), estimates the depth in every frame and shows the result in 3D before you export it. The depth model is inside the app, so your movie never leaves the Mac.

| Export | Where it's used | Price |
|---|---|---|
| Red/cyan | Any screen, with red/cyan glasses | Free |
| Side by side | 3D TVs and display glasses with a 3D mode | Pro |
| Top and bottom | 3D TVs and projectors that accept it | Pro |
| Spatial video (MV-HEVC) | Apple Vision Pro | Pro |

Test any Pro layout for free with ten seconds of your own movie, and play it on your TV, glasses or headset. [DepthPipe Pro costs $29 once](https://buy.polar.sh/polar_cl_pM3CJwYQ9ilUfvBxDVLf0iMGnTBJltLssCFFj1YSozm?utm_source=github&utm_medium=listing&utm_campaign=depthpipe&utm_content=readme&utm_term=en) and converts whole movies. You enter the key in the app.

[Download DepthPipe Cinema 0.3.0](https://github.com/raydeoliveira/depthpipe/releases/download/v0.3.0/DepthPipe-Cinema-0.3.0-macos-arm64.zip) (47.3 MB). It needs an Apple Silicon Mac with macOS 14 or later. The interface comes in English, Spanish, Brazilian Portuguese, French, Japanese, Simplified Chinese and Arabic.

Upright phone videos stay upright, and HDR movies are saved in standard colors. On an M4 Max, a 30-second 1080p clip took 30 to 36 seconds to convert. The first launch took another 16 seconds while macOS prepared the depth model.

Depth is an estimate, so some scenes will look better than others. A slider sets how strong the effect is. We've checked the saved files on a Mac, not on glasses, a 3D TV or a Vision Pro.

Homebrew users can run `brew install --cask raydeoliveira/tap/depthpipe-cinema` instead.

macOS blocks the first launch because the app is not notarized by Apple. If you downloaded the ZIP, check it before you extract it. The result should be `073387068bbc7c1b1cb7baa722441c7ffa8c17114fc3d88d4e8717a6fb530a05`.

```sh
shasum -a 256 DepthPipe-Cinema-0.3.0-macos-arm64.zip
```

Open the app once, then choose **Open Anyway** under **System Settings → Privacy & Security**.

## Convert a movie with the command

This makes a free red/cyan movie. It uses the depth model inside DepthPipe Cinema, so install the app first.

```sh
depthpipe convert --input movie.mp4 --in-layout 2d --out-layout dubois-anaglyph \
  --model "/Applications/DepthPipe Cinema.app/Contents/Resources/DepthAnythingV2SmallF16.mlmodelc" \
  --output movie-red-cyan.mov
```

Pass `--disparity` to set how far near and far parts move apart, in pixels. Another Core ML depth model works too. Without `--model`, depth is only simulated.

If you convert movies with version 0.2.3, please update. It turns upright movies sideways and copies HDR colors without converting them.

## Try a depth map offline

![Two views of the same colored shapes. The foreground shapes shift farther between views.](docs/depth-map-example/stereo.png)

Compare the [color image](docs/depth-map-example/color.png) with its [depth map](docs/depth-map-example/depth.png). Brighter shapes are closer in this example. Look at how far they move between the two views above.

DepthPipe 0.2.2 and newer include the samples. Keep the `docs` folder beside the executable when you extract the archive. If you have 0.2.1, use [the same files with explicit paths](#use-the-samples-with-021).

### Check the output size on macOS or Linux

```sh
depthpipe render --fixture depth-map --dry-run
```

```text
Planned 2d -> full-sbs (640x192, depth=input-depth). No files written.
```

Each eye gets 320 × 192 pixels. Add `--out-layout tab` to stack the views vertically and compare the resulting 320 × 384 frame. Add `--json` to read the dimensions in a script.

### Make a free red/cyan PNG on Apple Silicon

```sh
depthpipe render --fixture depth-map --out-layout dubois-anaglyph --output preview.png
```

Open `preview.png` in an image viewer. The 320 × 192 image combines both views for red/cyan glasses. This render needs no license, depth model or screen recording. To save the full side-by-side PNG shown above on an Apple Silicon Mac, get [DepthPipe Pro ($29 once)](https://buy.polar.sh/polar_cl_pM3CJwYQ9ilUfvBxDVLf0iMGnTBJltLssCFFj1YSozm?utm_source=github&utm_medium=listing&utm_campaign=depthpipe&utm_content=readme&utm_term=en). [Activate a key](#pro-licensing).

### Check both eyes in a spatial video

```sh
depthpipe inspect --fixture spatial --json
```

The [320 × 240 sample clip](docs/depth-map-example/spatial.mov) reports `"is_mv_hevc":true`, `"has_left_eye":true` and `"has_right_eye":true`. To check your own clip, run `depthpipe inspect movie.mov --json`.

<details>
<summary>Español · Comprobar el tamaño del par estéreo</summary>

En macOS o Linux, ejecuta `depthpipe render --fixture depth-map --dry-run`. Las dos vistas de 320 × 192 píxeles ocupan 640 × 192 en paralelo. Añade `--out-layout tab` para colocarlas una encima de otra. La prueba no guarda archivos.

</details>

<details>
<summary>Português do Brasil · Criar uma imagem para óculos vermelho e ciano</summary>

Em um Mac com Apple Silicon, execute `depthpipe render --fixture depth-map --out-layout dubois-anaglyph --output preview.png`. Abra `preview.png` para ver a imagem de 320 × 192 pixels. Essa opção é gratuita. No Linux, use `depthpipe render --fixture depth-map --dry-run` para conferir as dimensões do par estéreo.

</details>

<details>
<summary>简体中文 · 查看立体图像的尺寸</summary>

在 macOS 或 Linux 上运行 `depthpipe render --fixture depth-map --dry-run`。左右两幅图各为 320 × 192 像素，并排后为 640 × 192。添加 `--out-layout tab` 可查看上下排列时的尺寸。预览不会写入文件。

</details>

<details>
<summary>العربية · التحقق من وجود صورتين في الفيديو المجسّم</summary>

على نظام macOS أو Linux، شغّل `depthpipe inspect --fixture spatial --json`. في مقطع المثال، تظهر القيمة `true` لكل من `has_left_eye` و`has_right_eye`، أي أن بيانات المقطع تشير إلى وجود صورة لكل عين. لفحص ملفك، استبدل `--fixture spatial` بمسار الملف.

</details>

### Use the samples with 0.2.1

With 0.2.1, download the files once and keep them for offline use. If you already have the three files, run the last two commands from their directory.

```sh
brew install raydeoliveira/tap/depthpipe
work_dir=$(mktemp -d)
cd "$work_dir"
sample=https://raw.githubusercontent.com/raydeoliveira/depthpipe/main/docs/depth-map-example
curl --fail --location --silent --show-error --remote-name-all "$sample/color.png" "$sample/depth.png" "$sample/spatial.mov"
depthpipe render --input color.png --depth depth.png --out-layout full-sbs --dry-run --json
depthpipe inspect spatial.mov --json
```

## What It Does and Does Not Do

| Capability | Status | Notes / Requirements |
|---|---|---|
| Hardware & media probing (`probe`, `inspect`) | Supported | Reports Metal GPU, VideoToolbox MV-HEVC encode/decode, ScreenCaptureKit TCC, and CoreML status; parses ISO BMFF `hvcC`, `lhvC`, and `vexu` boxes |
| Game Depth Profile catalog (`profile`, `profiles`) | Supported | 13 deterministic profiles (`near_plane`, `far_plane`, `disparity_px`, `convergence_px`, `depth_invert`, `reversed_z`) keyed by Steam AppID or bundle ID |
| Metal DIBR & stereo weaving (`render`) | Supported | Runtime-compiled MSL compute kernels (`rgbd_dibr_synthesize`, `split_packed_stereo`, `shift_stereo_convergence`, `weave_stereo_pair`) across 8 PNG output layouts (`full-sbs`, `half-sbs`, `tab`, `row-interlaced`, `col-interlaced`, `checkerboard`, `lenticular`, `dubois-anaglyph`). Outputs must end in `.png`. Half-SBS and TAB inputs are split without sampling across the seam between the eyes |
| Bidirectional MV-HEVC video (`convert`) | Supported | Audio-preserving VideoToolbox MV-HEVC `.mov` <-> Full-SBS/Half-SBS/TAB/interlaced/anaglyph video. `.mov` is written as QuickTime and `.mp4` as MPEG-4; MV-HEVC output needs `.mov`. Upright movies keep their shape and HDR colors are converted to Rec. 709. A rotated MV-HEVC file or a movie that changes size partway is refused |
| Live capture & sim fixtures (`capture`) | Supported (live path not covered by automated tests) | `ScreenCaptureKit` 32BGRA capture (exit `4` when Screen Recording is denied) or `--sim --fixture` (`gradient-shapes`, `checker-fg`, `portrait-card`, `desktop-sim`, `desktop-pillar`). Frames go to the video encoder as they arrive: peak RSS of the release binary is `36.6` / `37.6` / `39.3` MiB for 30 / 300 / 1000 sim frames to `.mov` (0.1.0: `44.0` / `127.1` / `341.6` MiB). A `.png` output takes exactly one frame. One capture is limited to 36,000 frames and 600,000 ms |
| MV-HEVC stereo metadata | Fixed values only | MV-HEVC output carries `vexu` > `eyes` (`stri` = left and right views, `hero` = left) and `vexu` > `cams` > `blin` = `63500` (micrometres), plus `hfov` = `65000` (thousandths of a degree) beside `vexu`. These are constants, not measured from the source. depthpipe writes no `proj`/`prji` (projection) and no `cmfc`/`dadj` (disparity adjustment) boxes. Whether visionOS or Photos treat the output as Spatial Video has not been tested |
| SteamOS Vulkan layer (`vulkan-layer/`) | Experimental scaffold; renders nothing | Tracks depth images, views and framebuffers, adds `VK_IMAGE_USAGE_SAMPLED_BIT` to depth images, and counts presents (`eligible_present_count`, `bypassed_present_count`). It creates no shader module, pipeline or dispatch, and forwards every present unchanged. `shaders/dibr_zbuf.comp` and the CPU reference `src/dibr_cpu_ref.cpp` exist but the layer never uses them; the Makefile does not compile the shader. Tested on macOS with `clang++ -std=c++20` ASan+UBSan unit tests against minimal Khronos ABI types, never loaded into a real Vulkan loader |
| Neural weights & FFmpeg | Not in the command | `--model <path>` takes a Core ML depth model, such as the one [inside DepthPipe Cinema](#convert-a-movie-with-the-command). Without it, depth is simulated from the picture. No FFmpeg is included |

## Install and Uninstall

Homebrew installs 0.3.0 on Apple Silicon with macOS Sonoma (14) or later, and 0.2.3 on x86_64 Linux. The Mac executable measures 1,020,864 bytes. List the built-in stereo depth profiles without recording the screen.

```sh
brew install raydeoliveira/tap/depthpipe
depthpipe profiles --json
```

You can also download [0.3.0 for Mac](https://github.com/raydeoliveira/depthpipe/releases/tag/v0.3.0) or [0.2.3 for Linux](https://github.com/raydeoliveira/depthpipe/releases/tag/v0.2.3) and verify the archive or MCP bundle against `SHA256SUMS.txt`. Linux stays at 0.2.3 for now, because movie conversion only runs on a Mac. The macOS executable has an ad hoc signature and has not been notarized by Apple.

For Linux or SteamOS Vulkan development, the release archives include the layer scaffold source. Extract the archive and run this command from the directory containing the extracted folder.

```sh
make -C depthpipe-0.3.0-macos-arm64/vulkan-layer all test
```

Vulkan layer environment variables include `DEPTHPIPE_VK_ENABLE=1`, `DEPTHPIPE_VK_DISABLE=1`, `DEPTHPIPE_BYPASS=1`, `DEPTHPIPE_NEAR_PLANE`, `DEPTHPIPE_FAR_PLANE`, `DEPTHPIPE_DISPARITY_PX`, `DEPTHPIPE_CONVERGENCE_PX`, `DEPTHPIPE_REVERSED_Z`, `DEPTHPIPE_DEPTH_INVERT`. Today they only change the layer's bookkeeping (bypass state and recorded parameters), never an image.

### Uninstall

```bash
brew uninstall depthpipe
rm -rf ~/.config/depthpipe
```

## Quick Start (Human + `--json` Agent Usage)

With DepthPipe installed, add the [agent instructions](SKILL.md) to your project for depth profiles and spatial video conversion.

```sh
npx skills add raydeoliveira/depthpipe
```

```bash
$ depthpipe --version
depthpipe 0.3.0 (commercial, arm64)

$ depthpipe probe --json
{"data":{"capture_backend":"ScreenCaptureKit","coreml_available":true,"gpu_available":true,"gpu_backend":"Metal","gpu_name":"Apple M4 Max","metal_available":true,"mv_hevc_decode_supported":true,"mv_hevc_encode_supported":true,"screen_capture_permitted":true},"error":null,"ok":true,"schema_version":1}

$ depthpipe profile --app 1091500 --json
{"data":{"aliases":["com.cdprojektred.cyberpunk2077","cyberpunk2077"],"app_id":"1091500","convergence_px":0,"depth_invert":false,"disparity_px":26,"far_plane":1000,"id":"cyberpunk-2077","matched":true,"near_plane":0.1,"notes":"REDengine 4 reversed-Z float32 depth buffer; moderate convergence for indoor HUD.","reversed_z":true,"title":"Cyberpunk 2077"},"error":null,"ok":true,"schema_version":1}

$ depthpipe capture --sim --fixture gradient-shapes --frames 2 --out-layout full-sbs --output /tmp/dp_cap.mov --dry-run --json
{"data":{"convergence_px":0,"depth_source":"metal-synthetic","disparity_px":20,"elapsed_ms":0,"fixture_name":"gradient-shapes","fps":30,"frames_captured":0,"frames_processed":0,"gpu_name":"Apple M4 Max","media_artifact":{"eye_height":240,"eye_width":320,"frames_processed":0,"out_layout":"full-sbs","output_height":240,"output_path":"/tmp/dp_cap.mov","output_width":640},"out_layout":"full-sbs","source":{"bundle_id":"com.depthpipe.sim","height":240,"kind":"sim","source_id":1,"title":"Simulated Spatial Desktop (320x240)","width":320},"target_surface":{"eye_height":240,"eye_width":320,"out_layout":"full-sbs","refresh_hz":30,"swap_eyes":false,"total_height":240,"total_width":640},"used_sim":true},"error":null,"ok":true,"schema_version":1}

# A .png holds one frame, so the same capture to .png is refused before anything runs (exit 2)
$ depthpipe capture --sim --fixture gradient-shapes --frames 2 --out-layout full-sbs --output /tmp/dp_cap.png --dry-run --json
{"data":null,"error":{"code":"INVALID_USAGE","hint":"Pass --frames 1 for a still image.","message":"A .png output holds one frame, but this capture asks for 2; write multi-frame captures to a .mov or .mp4 path."},"ok":false,"schema_version":1}

# UNIX composability: chain edidsmith/xrctl -> depthpipe -> glassweave via --from-json -
$ edidsmith edid budget --width 3840 --height 1080 --hz 60 --link usbc-4lane --json \
  | depthpipe render --input frame.png --output frame_sbs.png --out-layout full-sbs --from-json - --json \
  | glassweave weave --output woven.png --from-json - --json
```

`--frames` (alias `--max-frames`) and `--duration-ms` both limit a capture: the smaller limit wins, and `--duration-ms` alone captures fps x duration / 1000 frames. Live capture waits at most frames / fps + 5 s for its frames (a code path the automated tests do not cover).

## Safety and Rollback

- **Screen Recording TCC gating**: live `capture` calls `CGPreflightScreenCaptureAccess()` after its usage checks and exits `4` with `System Settings > Privacy & Security > Screen Recording` instructions when denied. `--sim`, `--fixture`, or `DEPTHPIPE_ADAPTER=sim` select the sim adapter, for the CLI and for `depthpipe mcp` alike.
- **No silent overwrite**: `render`, `convert`, `capture` and the MCP tools `render_stereo`, `convert_media`, `capture_frames` refuse to replace an existing output with exit `2` / `INVALID_USAGE`. The CLI allows it from an interactive terminal or with `--yes`; MCP calls need `"overwrite": true`. The same check in the core service serves both.
- **Path guards**: overlapping input/output or colliding `--output`/`--depth-out` paths (including resolved symlinks and case variants) exit `2`; HEVC video outputs reject odd or `< 2x2` dimensions with exit `2`.
- **The extension names the bytes written**: still images are PNG, so `--output` and `--depth-out` for `render` and single-frame `capture` must end in `.png`; video must end in `.mov` (QuickTime) or `.mp4` (MPEG-4), and MV-HEVC must end in `.mov`. Anything else exits `2` before work starts.
- **All-or-nothing writes**: PNGs are encoded in memory, written to a hidden `.depthpipe-<UUID>.png` beside the output and renamed into place. A short write (for example under `ulimit -f`) exits `1` with `STORAGE_FAILURE` and leaves neither a truncated PNG nor a temporary file. Video is written to a hidden `.depthpipe-<UUID>.mov` or `.mp4` and renamed when finalized.
- **Unwritable output directory**: exits `4` with `PERMISSION_DENIED` before any frame is processed.
- **Predictive `--dry-run`**: runs the same dimension, even-size, extension, frame-limit and 16,384 px Metal texture checks as the real run, so a dry run fails wherever the real run would.
- **Signals**: `SIGINT`, `SIGTERM` and `SIGHUP` remove every registered temporary output, print one `INTERRUPTED` error (a JSON envelope on stdout under `--json`, a stderr line otherwise, and always stderr for `mcp`), and exit `130`. An output that was already renamed into place is kept.
- **`--from-json -` fails closed**: upstream `ok: false` or `solved_mode.fits == false` (`BANDWIDTH_EXCEEDED`) aborts immediately with exit `2`.

## Exit Codes and CLI Reference

- `0`: Success
- `1`: Runtime, GPU, capture, media or storage failure, including a short write
- `2`: Invalid usage: NaN/Inf or odd dimensions, outputs beyond 16,384 px, an extension that does not match the container, a multi-frame capture to `.png`, more than 36,000 frames or 600,000 ms, `--target window` without `--window-id`, `--lens-pitch` below 1 subpixel, odd-width Half-SBS input, a refused overwrite, `BANDWIDTH_EXCEEDED`, or upstream `--from-json` `ok: false`
- `3`: Metal GPU or capture source unavailable
- `4`: Screen Recording TCC permission denied, or the output directory is not writable
- `5`: Pro license required or invalid (`depthpipe license activate --key <KEY>`)
- `130`: Interrupted by `SIGINT`, `SIGTERM` or `SIGHUP`; temporary outputs were removed

Run `depthpipe --help` for human usage (`--help --json` wraps it in a JSON envelope). `depthpipe --describe` (with or without `--json`) prints the capability manifest: each command's `side_effect` (`read-only`, `reversible-write`, or `privileged` for `capture` and `mcp`, which can record the screen), `pro_out_layouts`, and accepted `flags`. `depthpipe mcp` serves stdio JSON-RPC 2.0 (`2024-11-05`) tools `probe_pipeline`, `lookup_depth_profile`, `inspect_media`, `render_stereo`, `convert_media` and `capture_frames`; it answers batch arrays with one array, and sends nothing for notifications or client responses. Write tools default to `dry_run: true` and `overwrite: false`; `capture_frames` accepts `max_frames` from 1 to 36,000.

`--lens-phase` is reduced modulo 1 before it reaches the GPU, so `16777217.5` and `0.5` weave identically.

## Pro Licensing

If you need all four tools, the [$49 Spatial bundle](https://buy.polar.sh/polar_cl_KTtCY3iQC4bzjqp93aC6LCog8UZqzZzuDgkAs3BvF74?utm_source=github&utm_medium=listing&utm_campaign=spatial-bundle&utm_content=readme&utm_term=en) includes EdidSmith, xrctl, DepthPipe and GlassWeave. The four individual keys cost $106. StereoWeave is sold separately.

Have a key? Use the [current GitHub release](https://github.com/raydeoliveira/depthpipe/releases/latest) and supply the key privately through `DEPTHPIPE_LICENSE_KEY`. Keep it out of prompts and shared configuration files.

`depthpipe license activate --key <KEY>` activates one device seat at Polar.sh. With `DEPTHPIPE_LICENSE_KEY` set, the first license check activates a seat the same way, so the device limit applies to both. The answer is stored in `~/.config/depthpipe/license.json` (mode `0600`), signed with a key derived from this Mac's hardware UUID: edited caches, caches copied from another Mac, and caches dated more than 5 minutes in the future are refused. This is tamper evidence, not protection against reverse engineering. depthpipe contacts Polar.sh only for `license` commands and Pro writes (free layouts and `--dry-run` never check), and a check re-validates online only when the last successful validation is more than a day old (4 s timeout, retried at most hourly after no answer). A definitive non-granted answer or an expired licence drops to Free at once; without an answer Pro continues until 14 days after the last successful validation. `license deactivate` releases the seat (Polar answers `204` with an empty body).

## License and Support

- License: Commercial Free Core + Polar.sh Pro `DP3D`. The commercial licence is `COMMERCIAL_LICENSE.md` in the public GitHub repository, where `LICENSE` is the MIT licence for the documentation, manifests and skill files.
- Security policy: [SECURITY.md](SECURITY.md)
- Agent skill & MCP manifest: [SKILL.md](SKILL.md), [server.json](server.json)
