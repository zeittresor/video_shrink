# **Video Shrink** for WhatsApp v1.0.2

Unabhaengiges Drittanbieter-Tool. Keine Verbindung zu WhatsApp oder Meta; keine offizielle Anwendung.

## Changelog v1.0.2
- Fix: no system PATH or root-directory FFmpeg lookup; use only the private tools folder.
- Setup verifies matching encoder/probe versions and performs a real two-pass H.264/AAC encode and JSON probe before accepting the binaries. Invalid or missing local binaries trigger a repair/download prompt.
- Conversion validates the local tools again and reports their full paths and versions.
- Dark-mode combo boxes use owner-drawn text; checkbox/label colors are explicit and controls are re-enabled before the conversion error dialog.
- Persistent diagnostics: logs/setup-ffmpeg.log and logs/conversion.log.

## Changelog v1.0.1
- Renamed application, window title, executable and setup branding.
- Added independent-tool disclaimer. No encoding changes.

Kleine portable C#-WinForms-Anwendung für Windows 10/11, insbesondere für Xbox Game Bar / Win+G-Aufnahmen. Keine Administratorrechte, kein Python, kein .NET-SDK erforderlich. Die Oberfläche ist englischsprachig.

## Start

1. ZIP vollständig in einen beschreibbaren Ordner entpacken (nicht direkt im ZIP starten).
2. `Setup.cmd` doppelklicken. Kompiliert den enthaltenen C#-Quellcode mit dem Windows-.NET-Framework-Compiler (4.5+ erforderlich, .NET Framework 4.8 empfohlen). FFmpeg/FFprobe werden ausschließlich im privaten Ordner `tools` gesucht und mit einer tatsächlichen Testkonvertierung geprüft. Der Windows-PATH bleibt unangetastet und wird ignoriert. Falls die Programme fehlen oder inkompatibel sind, fragt das Setup nach einem Reparatur-Download der Windows Essentials ZIP von gyan.dev (etwa 100 MB), prüft die SHA-256-Prüfsumme und kopiert die EXEs in `tools`.
3. Anschließend `VideoShrink.exe` starten. Einmal installiert funktioniert die Konvertierung offline. `Build.cmd` erstellt bei Bedarf die EXE erneut ohne Download.

Alternativ: eigene `ffmpeg.exe` und `ffprobe.exe` in `tools` ablegen. Unterstützt wird ein zusammengehöriges modernes FFmpeg/FFprobe-Paar mit libx264 und AAC, das den Setup-Selbsttest besteht. Der Downloadanbieter ist auf https://ffmpeg.org/download.html verlinkt. Keine FFmpeg-Binärdateien sind im ausgelieferten ZIP enthalten. Keine Änderungen an PATH, Registry oder Systemordnern.

## Bedienung

- Browse: Quelldatei auswählen (startet nach Möglichkeit in Videos/Captures). Alternativ Drag & Drop auf das Fenster.
- Save as: Speicherort auswählen; Standard: `<Original>_whatsapp.mp4`.
- Resolution: 360p, 480p, 576p, 720p, 1080p, 1440p, 2160p oder Originalauflösung. Das Bild wird proportional in die gewählte Auflösung eingepasst und nicht hochskaliert. Hochformat dreht die Zielbox. Ohne Padding wird nur die benötigte Bildfläche ausgegeben; mit „Pad to preset“ wird die Zielbox mit schwarzen Balken gefüllt. Quadratische Pixel, geradzahlige Abmessungen; Rundung kann das Verhältnis minimal verändern.
- Frame rate: Original oder ein FPS-Limit; niedrige Quell-FPS werden nicht erhöht, soweit die Bildrate erkannt werden kann.
- Target file size: 8/15/25/50/95/150 MB (dezimal). Dauer wird mit ffprobe ermittelt, Videobitrate mit 5% Reserve errechnet, zwei Durchläufe. Zielgröße ist eine Schätzung, kein hartes Limit. Bei sehr langen Videos kann das Ziel zu klein sein. Auch kann eine sehr kleine Quelldatei bei ungünstigen Einstellungen größer werden.
- Constant quality: CRF 20–32, höher = kleiner, aber stärkerer Qualitätsverlust. Keine garantierte Zielgröße.
- Audio: AAC-LC, 48/44.1/32/24/22.05/16/11.025/8 kHz, 128 bis 16 kbps, optional Mono. Bei sehr niedriger Abtastrate wird eine zu hohe Bitrate begrenzt. Erste Audiospur wird übernommen, sofern vorhanden; weitere Spuren werden nicht übernommen. Game-Bar-Aufnahmen haben normalerweise eine gemeinsame Tonspur.
- Convert video: Progressbar von 0 bis 100%, bei zwei Durchläufen je 50%, inkl. FFmpeg-Geschwindigkeit. Cancel beendet den aktiven Encoder. Originaldatei bleibt unverändert. Eine bestehende Zieldatei wird erst nach erfolgreicher Konvertierung ersetzt (nach Rückfrage). Open output folder markiert die Datei im Explorer.

## Empfehlungen für Game Bar

Standard: 720p, max. 30 FPS, 25 MB, AAC 22.05 kHz/64 kbps Stereo, Encoder fast. Für sehr kleine Clips 576p/15 MB oder 480p/8 MB; für lesbare Texte und viel Bewegung eher 720p/50 MB. Bei älteren CPUs `veryfast` wählen, wenn die Konvertierung zu lange dauert. Die Videobitrate bestimmt die Dateigröße viel stärker als die Audio-Abtastrate.

Ausgabe: MP4, H.264 Main, yuv420p, keine B-Frames, AAC-LC und faststart. Diese Parameter sind bewusst auf breite Player-Kompatibilität ausgerichtet. WhatsApp kann selbst nochmals komprimieren; konkrete Limits und Akzeptanz hängen von Client und Übertragungsart ab. Ungewöhnlich niedrige Audio-Abtastraten können auf einzelnen Clients weniger zuverlässig sein; 44.1/48 kHz sind die konservative Wahl.

## Teststatus

Die Windows-GUI und Setup-Skripte konnten in der Linux-Umgebung nicht kompiliert oder ausgeführt werden: kein C#-Compiler verfügbar, kein Zugriff auf externe Paketdownloads. Die FFmpeg-Parameter wurden lokal mit synthetischen Testvideos verifiziert (siehe TESTS.md). Keine Behauptung eines vollständigen Windows-End-to-End-Tests. Der erste Windows-Start kompiliert das Programm lokal.

## Fehlerdiagnose / Upgrade

Alte App schließen, neues ZIP in einen eigenen Ordner entpacken und Setup.cmd starten. Download mit Enter oder Y bestätigen, wenn kein funktionierendes lokales Paar vorhanden ist. Bei einer Fehlermeldung die Datei `logs/setup-ffmpeg.log` bzw. `logs/conversion.log` zur Diagnose bereitstellen. Die Logs können lokale Dateipfade enthalten.
