@echo off
setlocal

set EXE_NAME=asterodins

set ODIN_CMD=build
if /i "%~2"=="--run" set ODIN_CMD=run

if /i "%~1"=="release" goto :release
if /i "%~1"=="debug" goto :debug

echo Usage: %~nx0 [release^|debug] [--run]
exit /b 1

:debug
set OUT_DIR=build\debug
if not exist %OUT_DIR% mkdir %OUT_DIR%

xcopy /y /e /i assets %OUT_DIR%\assets >nul
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo Building [Desktop] in [Debug] mode...

odin %ODIN_CMD% source\main_desktop -vet -strict-style -out:%OUT_DIR%\%EXE_NAME%.exe -debug -pdb-name:%OUT_DIR%\%EXE_NAME%.pdb
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo:
echo Debug build created [%OUT_DIR%\%EXE_NAME%.exe]
echo:
goto :eof


:release
set OUT_DIR=build\desktop
if not exist %OUT_DIR% mkdir %OUT_DIR%

xcopy /y /e /i assets %OUT_DIR%\assets >nul
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo Building [Desktop] in [Release] mode...
odin %ODIN_CMD% source\main_desktop -vet -strict-style -out:%OUT_DIR%\%EXE_NAME%.exe -show-timings -o:speed
IF %ERRORLEVEL% NEQ 0 exit /b 1

echo:
echo Release build created [%OUT_DIR%\%EXE_NAME%.exe]
echo:
goto :eof


