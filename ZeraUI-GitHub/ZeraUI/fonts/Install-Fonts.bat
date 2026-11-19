@echo off
rem Converts both optional Rajdhani faces with ESO outline data.
call "%~dp0Install-RajdhaniFace.bat" Bold
set "BOLD=%ERRORLEVEL%"
call "%~dp0Install-RajdhaniFace.bat" SemiBold
set "SEMI=%ERRORLEVEL%"
echo.
if "%BOLD%%SEMI%"=="00" (echo Both fonts are ready. Restart ESO completely.) else (echo One or more fonts could not be converted. See the messages above.)
pause
if not "%BOLD%%SEMI%"=="00" exit /b 1
exit /b 0
