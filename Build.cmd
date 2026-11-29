@echo off
setlocal
cd /d "%~dp0"
title Video Shrink for WhatsApp - Build v1.0.2
color 0B
 echo [BUILD] Video Shrink for WhatsApp v1.0.2
set "CSC=%WINDIR%\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if not exist "%CSC%" set "CSC=%WINDIR%\Microsoft.NET\Framework\v4.0.30319\csc.exe"
if not exist "%CSC%" (
  color 0C
  echo [ERROR] .NET Framework 4.x C# compiler not found.
  echo Install or enable .NET Framework 4.8 and retry.
  exit /b 1
)
"%CSC%" /nologo /target:winexe /platform:anycpu /optimize+ /codepage:65001 /out:"VideoShrink.exe" /reference:System.dll /reference:System.Core.dll /reference:System.Drawing.dll /reference:System.Windows.Forms.dll /reference:System.Web.Extensions.dll "source\Program.cs"
if errorlevel 1 (
  color 0C
  echo [ERROR] Compilation failed.
  exit /b 1
)
color 0A
echo [OK] VideoShrink.exe
exit /b 0
