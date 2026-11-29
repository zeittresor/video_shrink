$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$tools = Join-Path $root 'tools'
$logDir = Join-Path $root 'logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$log = Join-Path $logDir 'setup-ffmpeg.log'
function Say([string]$message, [string]$color = 'Gray') {
    Write-Host $message -ForegroundColor $color
    Add-Content -LiteralPath $log -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' ' + $message) -Encoding UTF8
}
# Run native programs by absolute path; keep stdout/stderr separate and capture exit code.
function Invoke-Checked([string]$exe, [string]$arguments, [string]$scratch) {
    $stdout = Join-Path $scratch 'stdout.txt'
    $stderr = Join-Path $scratch 'stderr.txt'
    $proc = Start-Process -FilePath $exe -ArgumentList $arguments -WorkingDirectory $scratch -NoNewWindow -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
    $null = $proc.Handle
    if (-not $proc.WaitForExit(60000)) {
        try { $proc.Kill() } catch {}
        throw ('Timed out: ' + $exe + ' ' + $arguments)
    }
    $proc.WaitForExit()
    $outText = [string](Get-Content -LiteralPath $stdout -Raw)
    $errText = [string](Get-Content -LiteralPath $stderr -Raw)
    if ($proc.ExitCode -ne 0) { throw ('Exit ' + $proc.ExitCode + ': ' + $exe + ' ' + $arguments + "`n" + $errText + "`n" + $outText) }
    return $outText
}
function Test-Pair([string]$dir, [string]$scratch) {
    $enc = Join-Path $dir 'ffmpeg.exe'
    $probe = Join-Path $dir 'ffprobe.exe'
    if (!(Test-Path -LiteralPath $enc -PathType Leaf) -or !(Test-Path -LiteralPath $probe -PathType Leaf)) { throw ('Missing local FFmpeg pair in ' + $dir) }
    Say ('[CHECK] ' + $enc) 'Cyan'
    $ev = (Invoke-Checked $enc '-hide_banner -version' $scratch) -split '\r?\n' | Select-Object -First 1
    $pv = (Invoke-Checked $probe '-hide_banner -version' $scratch) -split '\r?\n' | Select-Object -First 1
    if ($ev -notmatch '^ffmpeg version (\S+)') { throw 'Unexpected FFmpeg version output.' }
    $ver = $Matches[1]
    if ($pv -notmatch '^ffprobe version (\S+)') { throw 'Unexpected FFprobe version output.' }
    if ($ver -cne $Matches[1]) { throw 'FFmpeg and FFprobe versions do not match.' }
    Say $ev; Say $pv
    # Real H.264/AAC two-pass encode with the application's critical flags and progress protocol.
    $common = '-hide_banner -loglevel error -nostdin -y -progress pipe:1 -nostats -f lavfi -i testsrc2=size=160x90:rate=25 -f lavfi -i sine=frequency=440:sample_rate=44100 -t 1 -map 0:V:0 -vf "scale=128:72:flags=lanczos,setsar=1" -c:v libx264 -preset fast -pix_fmt yuv420p -profile:v main -bf 0 -b:v 160k -passlogfile smoke-pass'
    $one = Invoke-Checked $enc ($common + ' -pass 1 -an -f null NUL') $scratch
    $two = Invoke-Checked $enc ($common + ' -pass 2 -map 1:a:0 -c:a aac -profile:a aac_low -ar 11025 -b:a 32k -ac 1 -movflags +faststart -f mp4 smoke.mp4') $scratch
    if ($one -notmatch 'progress=end' -or $two -notmatch 'progress=end') { throw 'FFmpeg progress protocol not available.' }
    $json = Invoke-Checked $probe '-v error -show_streams -show_format -of json smoke.mp4' $scratch | ConvertFrom-Json
    $video = $json.streams | Where-Object { $_.codec_type -eq 'video' } | Select-Object -First 1
    $audio = $json.streams | Where-Object { $_.codec_type -eq 'audio' } | Select-Object -First 1
    if ($video.codec_name -ne 'h264' -or $video.width -ne 128 -or $video.height -ne 72 -or $audio.codec_name -ne 'aac' -or $audio.sample_rate -ne '11025') { throw 'Test output has unexpected video/audio parameters.' }
    Say '[OK] H.264/AAC, two-pass, progress and FFprobe verified.' 'Green'
}
$work = Join-Path ([System.IO.Path]::GetTempPath()) ('VideoShrink-' + [guid]::NewGuid().ToString('N'))
try {
    New-Item -ItemType Directory -Path $work | Out-Null
    $scratch = Join-Path $work 'test'
    New-Item -ItemType Directory -Path $scratch | Out-Null
    Say '[INFO] Only the private tools folder is used. System PATH is ignored.' 'Cyan'
    try { Test-Pair $tools $scratch; exit 0 } catch { Say ('[WARN] ' + $_.Exception.Message) 'Yellow' }
    Say '[INFO] A compatible local FFmpeg pair is required (Windows x64 Essentials ZIP, roughly 100 MB).' 'Yellow'
    Say 'Provider: https://www.gyan.dev/ffmpeg/builds/ (linked from ffmpeg.org)'
    $answer = Read-Host 'Download/repair private FFmpeg now? [Y/n]'
    if ($answer -and $answer -notmatch '^(y|yes|j|ja)$') { Say 'Skipped. Put a matching modern ffmpeg.exe and ffprobe.exe in tools and rerun Setup.cmd.' 'Yellow'; exit 1 }
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    $url = 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip'
    $zip = Join-Path $work 'ffmpeg.zip'
    $sha = Join-Path $work 'ffmpeg.sha256'
    Say '[STEP] Downloading archive and SHA-256 checksum...' 'Cyan'
    Invoke-WebRequest -UseBasicParsing -Uri ($url + '.sha256') -OutFile $sha
    Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip
    $match = [regex]::Match((Get-Content -LiteralPath $sha -Raw), '(?i)\b[0-9a-f]{64}\b')
    if (-not $match.Success) { throw 'Checksum file did not contain a SHA-256 hash.' }
    if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $match.Value) { throw 'SHA-256 mismatch; refusing to extract the archive.' }
    Say '[STEP] Extracting verified archive...' 'Cyan'
    $extract = Join-Path $work 'extract'
    Expand-Archive -LiteralPath $zip -DestinationPath $extract
    $exe = Get-ChildItem -LiteralPath $extract -Filter 'ffmpeg.exe' -File -Recurse | Select-Object -First 1
    if (-not $exe) { throw 'ffmpeg.exe missing from archive.' }
    $scratch2 = Join-Path $work 'download-test'
    New-Item -ItemType Directory -Path $scratch2 | Out-Null
    Test-Pair $exe.DirectoryName $scratch2
    New-Item -ItemType Directory -Path $tools -Force | Out-Null
    Copy-Item -LiteralPath $exe.FullName -Destination (Join-Path $tools 'ffmpeg.exe') -Force
    Copy-Item -LiteralPath (Join-Path $exe.DirectoryName 'ffprobe.exe') -Destination (Join-Path $tools 'ffprobe.exe') -Force
    $package = $exe.Directory.Parent.FullName
    Get-ChildItem -LiteralPath $package -File | Where-Object { $_.Name -match '^(LICENSE|COPYING|README)' } | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $tools -Force }
    $scratch3 = Join-Path $work 'installed-test'
    New-Item -ItemType Directory -Path $scratch3 | Out-Null
    Test-Pair $tools $scratch3
    Say '[OK] FFmpeg installed and tested locally.' 'Green'
} catch {
    Say ('[ERROR] ' + $_.Exception.Message) 'Red'
    Say ('Log: ' + $log) 'Yellow'
    exit 1
} finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue }
}
exit 0
