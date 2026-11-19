@echo off
rem Shared converter used by Install-Rajdhani.bat and Install-Rajdhani-SemiBold.bat.
rem Usage: Install-RajdhaniFace.bat Bold   or   Install-RajdhaniFace.bat SemiBold
rem Converts with -outline so ESO can draw its own outline / thick-outline.
setlocal DisableDelayedExpansion
set "FACE=%~1"
if "%FACE%"=="" set "FACE=Bold"
title Zera UI - Install Rajdhani %FACE%
set "VAB_FONT_DIR=%~dp0"
set "VAB_SOURCE=%VAB_FONT_DIR%Rajdhani-%FACE%.ttf"
set "VAB_TARGET=%VAB_FONT_DIR%Rajdhani-%FACE%-OL.slug"
set "VAB_TEMP=%VAB_FONT_DIR%Rajdhani-%FACE%-OL.installing.slug"
set "VAB_CONVERTER="

if not exist "%VAB_SOURCE%" goto missingfont
if exist "%VAB_TARGET%" (
    for %%F in ("%VAB_TARGET%") do if %%~zF GTR 0 goto success
)

if exist "%VAB_FONT_DIR%slugfont.exe" set "VAB_CONVERTER=%VAB_FONT_DIR%slugfont.exe"
if not defined VAB_CONVERTER if exist "%ProgramFiles%\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe" set "VAB_CONVERTER=%ProgramFiles%\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe"
if not defined VAB_CONVERTER if exist "%ProgramFiles(x86)%\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe" set "VAB_CONVERTER=%ProgramFiles(x86)%\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe"
if not defined VAB_CONVERTER if exist "%ProgramFiles(x86)%\Steam\steamapps\common\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe" set "VAB_CONVERTER=%ProgramFiles(x86)%\Steam\steamapps\common\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe"
for %%D in (C D E F G H) do if not defined VAB_CONVERTER if exist "%%D:\SteamLibrary\steamapps\common\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe" set "VAB_CONVERTER=%%D:\SteamLibrary\steamapps\common\Zenimax Online\The Elder Scrolls Online\game\client\slugfont.exe"

if not defined VAB_CONVERTER (
    echo Select slugfont.exe from your ESO game\client folder.
    for /f "usebackq delims=" %%P in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $d=New-Object System.Windows.Forms.OpenFileDialog; $d.Title='Select ESO game client slugfont.exe'; $d.Filter='ESO font converter (slugfont.exe)|slugfont.exe'; if($d.ShowDialog() -eq 'OK'){ $d.FileName }"`) do set "VAB_CONVERTER=%%P"
)
if not defined VAB_CONVERTER goto missingconverter
if not exist "%VAB_CONVERTER%" goto missingconverter
for %%P in ("%VAB_CONVERTER%") do if /i not "%%~nxP"=="slugfont.exe" goto missingconverter

echo Converting Rajdhani %FACE% with ESO outline data...
for %%P in ("%VAB_CONVERTER%") do pushd "%%~dpP"
if errorlevel 1 goto failed
"%VAB_CONVERTER%" "%VAB_SOURCE%" -o "%VAB_TEMP%" -outline 0.075 -round
set "VAB_RESULT=%ERRORLEVEL%"
popd
if not "%VAB_RESULT%"=="0" goto failed
if not exist "%VAB_TEMP%" goto failed
for %%F in ("%VAB_TEMP%") do if %%~zF LEQ 0 goto failed
move /Y "%VAB_TEMP%" "%VAB_TARGET%" >nul
if errorlevel 1 goto failed

:success
echo Rajdhani %FACE% is ready.
endlocal & exit /b 0

:missingfont
echo Rajdhani-%FACE%.ttf is missing. Extract the complete addon ZIP.
endlocal & exit /b 1

:missingconverter
echo ESO slugfont.exe was not selected. Run this installer again and locate it.
endlocal & exit /b 1

:failed
echo Conversion of Rajdhani %FACE% failed. Close ESO and try again using your game's slugfont.exe.
if exist "%VAB_TEMP%" del /Q "%VAB_TEMP%" >nul 2>&1
endlocal & exit /b 1
