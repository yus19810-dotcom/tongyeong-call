@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ========================================
echo   통영통합콜 V16.2 실행
echo ========================================
where node >nul 2>nul
if errorlevel 1 (
  echo [오류] Node.js가 설치되어 있지 않습니다.
  echo https://nodejs.org 에서 LTS 버전을 설치한 뒤 다시 실행하세요.
  pause
  exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
  echo [오류] npm을 찾을 수 없습니다. Node.js LTS를 다시 설치하세요.
  pause
  exit /b 1
)
if not exist package.json (
  echo [오류] package.json이 없습니다. ZIP을 전체 압축 해제했는지 확인하세요.
  pause
  exit /b 1
)
if not exist node_modules\express\package.json goto install_deps
if not exist node_modules\ws\package.json goto install_deps
if not exist node_modules\selfsigned\package.json goto install_deps
goto start_server
:install_deps
echo 필요한 모듈을 설치하거나 복구합니다. 인터넷 연결이 필요합니다.
call npm install --no-audit --no-fund
if errorlevel 1 (
  echo [오류] npm install 실패. 위의 오류 내용을 확인하세요.
  pause
  exit /b 1
)
:start_server
echo 서버를 시작합니다. 창을 닫으면 통영통합콜이 종료됩니다.
call npm start
if errorlevel 1 (
  echo [오류] 서버가 종료되었습니다. 위의 오류 내용을 확인하세요.
)
pause
