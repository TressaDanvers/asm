@echo off
setlocal enabledelayedexpansion

cd /d "%~dp0"
call build-script-arg "%~1" "%~2" || exit /b 1

set "SRC_SHA=a228d3932ed51b770f8cc7184b269cf0692687f26d596ce1db86c259a200fb95"
set "BIN_SHA=e34eaf0be4a59d23c21812f570e608cd47b831e412d443f59c8e113f8d709791"

if "%~1"=="" goto build
if "%~1"=="deploy" goto deploy
if "%~1"=="check" goto check
if "%~1"=="clean" goto clean

:build
if not exist "%SystemRoot%\System32\certutil.exe" (
  call err-fatal tool "certutil not found"
  exit /b 1
)
for %%d in (stages bootstrap symbols symbols\nt) do if not exist build\%%d mkdir build\%%d
if not exist build\symbols\nt (call err-fatal build directories & exit /b 1)
call :bootstrap_emit || exit /b 1
call :bootstrap_asm || exit /b 1
call :build_asm_stages || exit /b 1
call :assemble_tool disasm_library disasm || exit /b 1
call pass build "disasm stage 1"
call :assemble_tool runtime emit || exit /b 1
call pass build "emit stage 1"
call :assemble_tool runtime dump || exit /b 1
call pass build "dump stage 1"
exit /b 0

:deploy
for %%f in (asm-stage-2 disasm-stage-1 emit-stage-1 dump-stage-1) do (
  if not exist build\stages\%%f.exe (
    call err-fatal deploy "project is not built"
    exit /b 1
  )
)
set "SYSTEM_INSTALL="
if not defined PREFIX set "SYSTEM_INSTALL=1"
if not defined PREFIX for %%i in ("%CD%") do set "PREFIX=C:\Program Files\%%~nxi"
call :deploy_program asm-stage-2 asm doc\example.asm || exit /b 1
call :deploy_program disasm-stage-1 disasm doc\example.exe || exit /b 1
call :deploy_program emit-stage-1 emit doc\example.hex || exit /b 1
call :deploy_program dump-stage-1 dump doc\example.txt || exit /b 1
if defined SYSTEM_INSTALL call :path_add || exit /b 1
exit /b 0

:check
for %%f in (asm-stage-3 disasm-stage-1 emit-stage-1 dump-stage-1) do (
  if not exist build\stages\%%f.exe (
    call err-fatal check "project is not built"
    exit /b 1
  )
)
call check-bat build.bat || exit /b 1
call :build_verification_tools || exit /b 1
call :check_bootstrap || exit /b 1
call info check "asm-stage-2 == asm-stage-3"
call :check_same build\stages\asm-stage-2.exe build\stages\asm-stage-3.exe ^
  "asm-stage-2 differs from asm-stage-3" || exit /b 1
call :check_dump_round_trips || exit /b 1
call :check_asm_tests || exit /b 1
call :check_localized_round_trip || exit /b 1
call :check_symbolized_round_trip || exit /b 1
call :check_disasm_tests || exit /b 1
exit /b 0

:clean
call info clean asm
if exist build rmdir /s /q build
if exist build (call err-fatal clean build & exit /b 1)
exit /b 0

:bootstrap_emit
call info build build\bootstrap\emit-bootstrap-1.exe
call :decode_hex src\bootstrap\emit-nt-amd64.hex build\bootstrap\emit-bootstrap-1.exe
if !errorlevel! neq 0 (
  call err-fatal build "emit bootstrap 1"
  exit /b 1
)
call info build build\bootstrap\emit-bootstrap-2.exe
build\bootstrap\emit-bootstrap-1.exe < src\bootstrap\emit-nt-amd64.hex ^
  > build\bootstrap\emit-bootstrap-2.exe || (
  call err-fatal build "emit bootstrap 2"
  exit /b 1
)
call pass build "emit bootstrap"
exit /b 0

:bootstrap_asm
call info build build\bootstrap\asm.exe
build\bootstrap\emit-bootstrap-2.exe < src\bootstrap\asm-nt-amd64.hex ^
  > build\bootstrap\asm.exe || (
  call err-fatal build "tool asm"
  exit /b 1
)
call info build build\bootstrap\res.exe
build\bootstrap\asm.exe < src\bootstrap\res-nt-amd64.asm ^
  > build\bootstrap\res.exe || (
  call err-fatal build "tool res"
  exit /b 1
)
call info build build\stages\asm-bootstrap.bat
(
  echo @echo off
  echo "%%~dp0..\bootstrap\res.exe" ^| "%%~dp0..\bootstrap\asm.exe"
) > build\stages\asm-bootstrap.bat || (
  call err-fatal build "asm bootstrap"
  exit /b 1
)
call pass build "asm bootstrap"
exit /b 0

:build_asm_stages
call :assemble_bootstrapped || exit /b 1
call :assemble asm_library build\stages\asm-stage-1.exe src\asm.asm ^
  build\stages\asm-stage-2.exe build\symbols\nt\asm.sym || exit /b 1
call :assemble asm_library build\stages\asm-stage-2.exe src\asm.asm ^
  build\stages\asm-stage-3.exe || exit /b 1
call pass build "asm stage 1 2 3"
exit /b 0

:build_verification_tools
if not exist build\tools mkdir build\tools
call :assemble runtime build\stages\asm-stage-2.exe ^
  src\tools\nt\compare.asm build\tools\compare.exe || exit /b 1
call :assemble runtime build\stages\asm-stage-2.exe ^
  src\tools\nt\sha256.asm build\tools\sha256.exe || exit /b 1
exit /b 0

:check_bootstrap
call :check_checksum src\bootstrap\emit-nt-amd64.hex "%SRC_SHA%" || exit /b 1
call :check_checksum build\bootstrap\emit-bootstrap-2.exe "%BIN_SHA%" ^
  || exit /b 1
call info check "emit-bootstrap-1 == emit-bootstrap-2"
call :check_same build\bootstrap\emit-bootstrap-1.exe ^
  build\bootstrap\emit-bootstrap-2.exe ^
  "emit-bootstrap-1 differs from emit-bootstrap-2"
exit /b %errorlevel%

:check_dump_round_trips
if not exist build\dump mkdir build\dump
for %%f in (doc\example.txt build\stages\dump-stage-1.exe) do (
  call :check_dump_round_trip %%f || exit /b 1
)
rmdir /s /q build\dump || (call err-fatal check build\dump & exit /b 1)
call pass check "emit, dump"
exit /b 0

:check_asm_tests
if not exist build\tests mkdir build\tests
set "TESTS="
for %%f in (test\*.asm) do call :add_asm_test %%f
call :asm_library src nt
call :check_tests build\tests\asm.exe "%TESTS%" || exit /b 1
call pass check asm
exit /b 0

:check_localized_round_trip
call info check "localized round trip build\stages\disasm-stage-1.exe"
if not exist build\disasm mkdir build\disasm
build\stages\disasm-stage-1.exe build\stages\disasm-stage-1.exe ^
  --localized -o build\disasm\check.asm || (
  call err-fatal check "disasm localized"
  exit /b 1
)
build\stages\asm-stage-2.exe build\disasm\check.asm ^
  -o build\disasm\check.bin || (
  call err-fatal check "asm localized"
  exit /b 1
)
call :check_same build\stages\disasm-stage-1.exe build\disasm\check.bin ^
  "localized round trip differs"
exit /b %errorlevel%

:check_symbolized_round_trip
call info check "symbolized round trip build\stages\disasm-stage-1.exe"
if exist build\disasm\check rmdir /s /q build\disasm\check
build\stages\disasm-stage-1.exe build\stages\disasm-stage-1.exe ^
  build\symbols\nt\disasm.sym -d build\disasm\check || (
  call err-fatal check "disasm symbolized"
  exit /b 1
)
call :disasm_library build\disasm\check nt
build\stages\asm-stage-2.exe build\disasm\check\platform\nt\start.asm ^
  build\disasm\check\disasm.asm -o build\disasm\check.bin %LIBRARY%
if !errorlevel! neq 0 (
  call err-fatal check "asm symbolized"
  exit /b 1
)
call :check_same build\stages\disasm-stage-1.exe build\disasm\check.bin ^
  "symbolized round trip differs" || exit /b 1
rmdir /s /q build\disasm || (call err-fatal check build\disasm & exit /b 1)
exit /b 0

:check_disasm_tests
set "TESTS="
for %%f in (test\rt-*.asm) do set "TESTS=!TESTS! %%f"
call :disasm_library src nt
call :check_tests build\tests\disasm.exe "%TESTS%" test\disasm-test.asm ^
  || exit /b 1
call pass check disasm
exit /b 0

:decode_hex
if exist "%~2" del "%~2"
set "HEX="
for /f "usebackq delims=" %%a in ("%~1") do (
  set "LINE=%%a"
  if not "!LINE:~0,1!"=="#" call :append_hex_line
)
> "%~2.hex" echo !HEX!
certutil -decodehex "%~2.hex" "%~2" > nul
if not exist "%~2" exit /b 1
del "%~2.hex"
if !errorlevel! neq 0 exit /b 1
exit /b 0

:append_hex_line
for /f "delims=#" %%b in ("!LINE!") do (
  set "BYTES=%%b"
  set "HEX=!HEX!!BYTES: =!"
)
exit /b 0

:assemble_bootstrapped
call info build build\stages\asm-stage-1.exe
call :asm_library src nt
(for %%f in (src\platform\nt\start.asm src\asm.asm %LIBRARY%) do @type %%f) ^
  | call build\stages\asm-bootstrap.bat > build\stages\asm-stage-1.exe || (
  call err-fatal build "asm stage 1"
  exit /b 1
)
for %%f in (build\stages\asm-stage-1.exe) do if %%~zf==0 (
  call err-fatal build "asm stage 1"
  exit /b 1
)
exit /b 0

:assemble_tool
call :assemble %~1 build\stages\asm-stage-2.exe src\%~2.asm ^
  build\stages\%~2-stage-1.exe build\symbols\nt\%~2.sym
exit /b %errorlevel%

:assemble
set "SYMBOLS="
if not "%~5"=="" set "SYMBOLS=--symbols %~5"
call info build %~4
call :%~1 src nt
%~2 src\platform\nt\start.asm %~3 %SYMBOLS% -o %~4 %LIBRARY%
if !errorlevel! neq 0 (
  call err-fatal build "%~4"
  exit /b 1
)
exit /b 0

:check_checksum
call info check "sha256 %~1"
set "ACTUAL="
for /f "tokens=1 delims= " %%h in ('build\tools\sha256.exe "%~1"') do set "ACTUAL=%%h"
if /i not "!ACTUAL!"=="%~2" (call err-fatal check checksum & exit /b 1)
exit /b 0

:check_same
build\tools\compare.exe "%~1" "%~2" || (call err-fatal check "%~3" & exit /b 1)
exit /b 0

:check_dump_round_trip
call info check "round trip %~1"
build\stages\dump-stage-1.exe %~1 -o build\dump\check.hex || (
  call err-fatal check "dump %~1"
  exit /b 1
)
build\stages\emit-stage-1.exe build\dump\check.hex -o build\dump\check.bin || (
  call err-fatal check "emit %~1"
  exit /b 1
)
call :check_same %~1 build\dump\check.bin "round trip differs %~1"
exit /b %errorlevel%

:add_asm_test
for %%x in (test cleanup asm-test disasm-test) do if /i "%~n1"=="%%x" exit /b 0
set "NAME=%~n1"
if /i "!NAME:~0,3!"=="rt-" exit /b 0
set "TESTS=%TESTS% %~1"
exit /b 0

:check_tests
call info build %~1
build\stages\asm-stage-2.exe test\platform\nt\header.asm test\test.asm ^
  %~2 test\cleanup.asm test\asm-test.asm %~3 -o %~1 %LIBRARY%
if !errorlevel! neq 0 (
  call err-fatal check "%~1"
  exit /b 1
)
call info check %~1
%~1
exit /b %errorlevel%

:runtime
set "LIBRARY="
call :append_runtime "%~1" "%~2"
exit /b 0

:asm_library
set "LIBRARY="
call :append_asm_library "%~1" "%~2"
exit /b 0

:disasm_library
set "LIBRARY="
call :append "%~1\libdasm\*.asm" "%~1\arch\amd64\decode.asm"
call :append_asm_library "%~1" "%~2"
exit /b 0

:append_asm_library
call :append "%~1\libasm\*.asm" "%~1\libgen\*.asm"
call :append "%~1\arch\amd64\pack.asm" "%~1\arch\amd64\encode.asm"
call :append "%~1\platform\linux\elf.asm" "%~1\platform\nt\pe.asm"
call :append_runtime "%~1" "%~2"
exit /b 0

:append_runtime
call :append "%~1\util-*.asm" "%~1\platform\%~2\io.asm" "%~1\platform\%~2\mem.asm"
call :append "%~1\platform\%~2\name.asm" "%~1\arch\amd64\name.asm"
exit /b 0

:append
for %%f in (%*) do set "LIBRARY=!LIBRARY! %%~f"
exit /b 0

:deploy_program
call :deploy_file build\stages\%~1.exe "%PREFIX%\bin\%~2.exe" %~2 || exit /b 1
call :deploy_file doc\%~2.1 "%PREFIX%\share\man\man1\%~2.1" %~2.1 || exit /b 1

:deploy_example
if "%~3"=="" exit /b 0
call :deploy_file "%~3" "%PREFIX%\share\doc\%~2\%~nx3" "%~nx3" || exit /b 1
shift /3
goto deploy_example

:deploy_file
call info deploy %~3
if not exist "%~dp2" mkdir "%~dp2"
copy /y "%~1" "%~2" > nul
if !errorlevel! neq 0 (
  call err-fatal deploy "%~2"
  exit /b 1
)
exit /b 0

:path_add
setlocal disabledelayedexpansion
set "REGKEY=HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment"
set "BINDIR=%PREFIX%\bin"
set "REGTYPE=REG_EXPAND_SZ"
set "SYSPATH="
for /f "tokens=1,2,* delims= " %%a in ('reg query "%REGKEY%" /v Path') do (
  if /i "%%a"=="Path" set "REGTYPE=%%b"
  if /i "%%a"=="Path" set "SYSPATH=%%c"
)
if not defined SYSPATH (
  call err-fatal deploy "cannot read the system path"
  exit /b 1
)
set "FOUND="
for %%p in ("%SYSPATH:;=" "%") do if /i "%%~p"=="%BINDIR%" set "FOUND=1"
if defined FOUND (
  call info deploy "already on system path"
  exit /b 0
)
call info deploy "adding %BINDIR% to the system path"
reg add "%REGKEY%" /v Path /t %REGTYPE% /d "%SYSPATH%;%BINDIR%" /f > nul
if errorlevel 1 (
  call err-fatal deploy "cannot add %BINDIR% to the system path"
  exit /b 1
)
call pass deploy "%BINDIR% added to the system path"
exit /b 0
