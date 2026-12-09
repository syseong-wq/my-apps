@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 말로코딩하자 - 이 창을 닫지 마세요

rem ===== 휴대폰에 보일 세션 이름 (바꾸고 싶으면 이 줄만 고치세요) =====
set "SESSION_NAME=말로코딩하자 %USERNAME%"

set "PATH=%PATH%;%USERPROFILE%\.local\bin;%ProgramFiles%\Git\cmd;%ProgramFiles%\GitHub CLI"

echo.
echo  [1/4] 필요한 프로그램 확인 중...
where winget >nul 2>nul
if errorlevel 1 (
  echo  [!] winget 이 없습니다. Microsoft Store 에서 "앱 설치 프로그램"을 업데이트한 뒤 다시 실행하세요.
  pause
  exit /b
)
where git >nul 2>nul
if errorlevel 1 (
  echo      Git 설치 중... ^(1~2분^)
  winget install -e --id Git.Git --silent --accept-package-agreements --accept-source-agreements
)
where gh >nul 2>nul
if errorlevel 1 (
  echo      GitHub CLI 설치 중...
  winget install -e --id GitHub.cli --silent --accept-package-agreements --accept-source-agreements
)
where claude >nul 2>nul
if errorlevel 1 (
  echo      Claude Code 설치 중...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://claude.ai/install.ps1 | iex"
)
for %%P in (git gh claude) do (
  where %%P >nul 2>nul
  if errorlevel 1 (
    echo  [!] %%P 설치가 끝나지 않았습니다. 이 창을 닫고 시작 파일을 한 번 더 실행하세요.
    pause
    exit /b
  )
)

echo  [2/4] Claude 로그인 확인 중...
claude auth status 2>nul | findstr /c:"\"loggedIn\": true" >nul
if errorlevel 1 (
  echo      브라우저가 열리면 회사 Claude 계정으로 로그인하세요.
  call claude auth login
)

echo  [3/4] GitHub 로그인 확인 중...
gh auth status >nul 2>nul
if errorlevel 1 (
  echo      브라우저가 열리면 GitHub 에 로그인하고, 이 창의 8자리 코드를 붙여 넣으세요.
  echo      ^(코드는 자동으로 복사됩니다. 질문이 나오면 Enter^)
  gh auth login --web --clipboard --git-protocol https --hostname github.com
)

rem ===== PC 켤 때 자동으로 연결되도록 시작프로그램에 등록 (처음 한 번) =====
set "STARTUP_LNK=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\말로코딩-시작.lnk"
set "BAT_PATH=%~f0"
set "BAT_DIR=%~dp0"
if not exist "%STARTUP_LNK%" (
  powershell -NoProfile -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut($env:STARTUP_LNK); $s.TargetPath=$env:BAT_PATH; $s.WorkingDirectory=$env:BAT_DIR; $s.Save()"
  echo      PC를 켜면 이 창이 자동으로 열리도록 등록했습니다.
)

echo  [4/4] 휴대폰 연결 시작
echo.
echo  ==========================================================
echo   처음이면: trust 질문에 y, Enable Remote Control 에 y
echo   Connected 가 뜨면 스페이스바 -^> QR 코드를 휴대폰 카메라로 찍기
echo   * 이 창을 닫거나 PC를 절전시키면 연결이 끊깁니다.
echo  ==========================================================
echo.

claude remote-control --name "%SESSION_NAME%" --spawn=same-dir
pause
