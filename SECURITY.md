# Security Policy — DepthPipe

## Reporting a Vulnerability
Report security vulnerabilities privately via GitHub Security Advisories on `https://github.com/raydeoliveira/depthpipe`.

## Security & Privacy Model
- **No third-party dependencies**: built only against Apple system frameworks (`Metal`, `VideoToolbox`, `AVFoundation`, `ScreenCaptureKit`, `CoreML`, `ImageIO`, `CryptoKit`).
- **Screen capture permission**: live capture checks `CGPreflightScreenCaptureAccess()` after argument validation and exits `4` when permission is denied. It never calls `CGRequestScreenCaptureAccess()`. `--sim` and `DEPTHPIPE_ADAPTER=sim` (CLI and `depthpipe mcp`) never open ScreenCaptureKit.
- **Output safety**: rejects `--input == --output` (including resolved symlinks), refuses to write through symlinked output paths, and refuses to replace an existing output without `--yes`, an interactive TTY, or MCP `"overwrite": true`. An output directory that cannot be written exits `4`.
- **All-or-nothing writes**: PNGs are encoded in memory, written in full to a `.depthpipe-<UUID>` temp file created with `O_EXCL` beside the target, then moved into place with `rename(2)`. A short write is an error and leaves no partial file. Video is encoded to a temp file and moved into place only after the encoder finishes.
- **Interrupts**: `SIGINT`, `SIGTERM`, and `SIGHUP` delete every registered temp file, print one `INTERRUPTED` report (a JSON envelope under `--json`), and exit `130`. `SIGKILL` and power loss cannot be handled; a `.depthpipe-*` file can remain after them.
- **MCP**: `render_stereo`, `convert_media`, and `capture_frames` default to `dry_run: true`. `--describe` labels `capture` and `mcp` as `privileged`.

## DepthPipe Cinema (Mac app)
- **Movies stay on the Mac**: the app reads the movie you open and writes the file you name. The depth model is part of the app, so a conversion needs no network.
- **License**: the app uses the same license file and the same Polar.sh requests as the command, described below.

## License Cache & Network
- **When it connects**: `depthpipe license activate`, `validate`, and `deactivate` contact `https://api.polar.sh/v1/customer-portal/license-keys`. A license check (`license status`, or a Pro write: a Pro output layout without `--dry-run`, from the CLI or MCP) connects only when the cached validation is more than 24 hours old or `DEPTHPIPE_LICENSE_KEY` must be activated, with a 4 s timeout and at most one retry per hour while offline. Free commands, free layouts and `--dry-run` make no network calls.
- **What it sends**: activation sends your key and this computer's name, which Polar shows next to the device seat. Later checks send the key and the seat's ID.
- **`DEPTHPIPE_LICENSE_KEY`**: the first license check activates one device seat for that key and caches it; later runs use the cache.
- **Cache**: `~/.config/depthpipe/license.json` (or `--config-dir` / `DEPTHPIPE_CONFIG_DIR`), mode `0600`, symlinked paths refused. Each cache is signed with HMAC-SHA256 keyed by this Mac's hardware UUID, which is never transmitted. The signature rejects caches copied from another Mac, hand-edited caches, and unsigned 0.1.0 caches. It is not a secret: someone with the source code can compute it for their own Mac.
- **Offline grace**: 14 days from the last successful validation. A cache dated more than 5 minutes in the future is refused. Only a definitive non-granted answer from Polar.sh, an expiry date, or the end of the grace period removes Pro; a network failure does not.
- **Test overrides**: `DEPTHPIPE_POLAR_API_URL` and `DEPTHPIPE_POLAR_ORG_ID` exist only in debug builds, for loopback test servers. Release binaries do not contain these strings.
