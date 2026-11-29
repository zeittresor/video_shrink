# Test results v1.0.2

New setup smoke-test FFmpeg arguments executed on Linux with FFmpeg/FFprobe 7.1.5 (Windows NUL replaced by /dev/null). Both passes completed with `progress=end`; ffprobe confirmed H.264 128 x 72 and AAC 11025 Hz. The version commands with `-hide_banner` produced matching FFmpeg and FFprobe version identifiers. This validates the CLI parameters, not the Windows PowerShell launcher, Windows binaries, or the repaired GUI. No Windows compiler or PowerShell runtime available here. The exact incompatible binary from the reported screenshot was not available for inspection.

# Test results v1.0

FFmpeg command-line smoke tests on Linux using locally generated videos. These exercise the same video/audio filters and encoding flags as the C# source; the Windows application and setup scripts were not executed.

| Input | Settings | Verified output |
|---|---|---|
| 1280 × 540, 60 FPS, 48 kHz audio | 576p padded, 30 FPS, 2-pass, 800 kbps video, AAC 11.025 kHz | 1024 × 576, 30 FPS, H.264 Main and AAC-LC 11025 Hz |
| 540 × 960 portrait, 25 FPS, 48 kHz audio | 480p unpadded, CRF 26, AAC 8 kHz | 480 × 852, 25 FPS, H.264 and AAC 8000 Hz |
| 1280 × 540, 24 FPS, silent | 576p unpadded, CRF 26 | 1024 × 432, 24 FPS, H.264 only; FFmpeg progress key/value output received |

Windows build, actual GUI behaviour, cancellation, downloader and WhatsApp upload/playback remain untested. Target-size computation has not been validated across a representative sample of long captures.
