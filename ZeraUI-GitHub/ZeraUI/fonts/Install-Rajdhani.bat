@echo off
rem Converts Rajdhani Bold with ESO outline data (Rajdhani-Bold-OL.slug).
call "%~dp0Install-RajdhaniFace.bat" Bold
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" echo Restart ESO completely, then choose Rajdhani Bold in Zera UI.
pause
exit /b %RESULT%
