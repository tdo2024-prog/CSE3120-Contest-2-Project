@echo off
setlocal
cd /d "%~dp0"
if not defined IRVINE set "IRVINE=C:\Irvine"
where ml.exe >nul 2>&1
if errorlevel 1 (
    if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars32.bat" call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars32.bat"
)
where ml.exe >nul 2>&1
if errorlevel 1 (
    echo Open the x86 Native Tools Command Prompt for Visual Studio and run build.bat.
    exit /b 1
)
if not exist "%IRVINE%\Irvine32.lib" (
    echo Irvine32.lib not found. Set IRVINE to your Irvine library directory.
    exit /b 1
)
if not exist bin mkdir bin
ml /nologo /c /coff /I"%IRVINE%" /Fobin\typinggame.obj typinggame.asm
if errorlevel 1 exit /b 1
link /nologo /SUBSYSTEM:CONSOLE /MACHINE:X86 /LIBPATH:"%IRVINE%" /OUT:bin\typinggame.exe bin\typinggame.obj Irvine32.lib kernel32.lib user32.lib
if errorlevel 1 exit /b 1
echo Build successful. Run bin\typinggame.exe to play.
