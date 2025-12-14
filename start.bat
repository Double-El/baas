@echo off
echo ========================================
echo   땡자BaaS API 챗봇 시작
echo ========================================
echo.

REM Check if virtual environment exists
if not exist "venv\" (
    echo 가상환경이 없습니다. 가상환경을 생성합니다...
    python -m venv venv
    echo.
)

REM Activate virtual environment
echo 가상환경 활성화 중...
call venv\Scripts\activate.bat
echo.

REM Install/Update dependencies
echo 의존성 설치 중...
pip install -r requirements.txt --upgrade
echo.

REM Check if .env file exists
if not exist ".env" (
    echo ⚠️  경고: .env 파일이 없습니다!
    echo 📝  .env 파일을 생성하고 OPENAI_API_KEY를 설정해주세요.
    echo.
    pause
    exit /b 1
)

REM Start the application
echo 🚀 애플리케이션 시작 중...
echo.
python app.py

pause
