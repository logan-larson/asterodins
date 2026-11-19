@echo off

set OUT_DIR=build\desktop_debug
if not exist %OUT_DIR% mkdir %OUT_DIR%

:: -debug   emits full debug info (line tables, locals) and sets ODIN_DEBUG=true
:: -o:none  no optimization, so stepping and variable inspection behave
odin build source\main_desktop -debug -o:none -out:%OUT_DIR%\game_desktop.exe
IF %ERRORLEVEL% NEQ 0 exit /b 1

xcopy /y /e /i assets %OUT_DIR%\assets >nul
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo Debug desktop build created in %OUT_DIR%
