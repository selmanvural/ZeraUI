@echo off
rem Converts Rajdhani SemiBold with ESO outline data (Rajdhani-SemiBold-OL.slug).
call "%~dp0Install-RajdhaniFace.bat" SemiBold
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" echo Restart ESO completely, then choose Rajdhani SemiBold in Zera UI.
pause
exit /b %RESULT%
