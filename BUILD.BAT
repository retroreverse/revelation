@echo off
rem Build Revelation BBS v0.96b4 (REVELATE.EXE + REVELATE.OVR)
rem Requires: Borland Turbo Pascal 7.0 (Oct 5, 1992) (TPC.EXE + TURBO.TPL on PATH, or set TPC=path\to\TPC.EXE)
set OUTDIR=%1
if .%OUTDIR%==. set OUTDIR=BUILD
set COMP=%TPC%
if .%COMP%==. set COMP=TPC
if not exist %OUTDIR%\NUL mkdir %OUTDIR%
%COMP% /GD /L /B /$D- /$G+ /$O+ /$V- /E%OUTDIR% /U%OUTDIR%;SRC /ISRC /OSRC SRC\REVELATE.PAS
if errorlevel 1 goto fail
echo.
echo Build succeeded: %OUTDIR%\REVELATE.EXE and %OUTDIR%\REVELATE.OVR
goto done
:fail
echo.
echo Build FAILED. Ensure Borland Turbo Pascal 7.0 (Oct 5, 1992) TPC.EXE is on PATH or set TPC=path\to\TPC.EXE
:done
set OUTDIR=
set COMP=
