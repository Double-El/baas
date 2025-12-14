@echo off
echo ========================================
echo   의존성 문제 해결 중...
echo ========================================
echo.

REM Activate virtual environment if it exists
if exist "venv\Scripts\activate.bat" (
    echo 가상환경 활성화 중...
    call venv\Scripts\activate.bat
    echo.
)

echo pydantic-settings 설치 중...
pip install pydantic-settings>=2.0.0
echo.

echo python-dotenv 설치/업데이트 중...
pip install python-dotenv>=1.0.0
echo.

echo 기타 필수 의존성 설치 중...
pip install -r requirements.txt
echo.

echo ========================================
echo   ✅ 의존성 설치 완료!
echo ========================================
echo.
echo 이제 다음 명령으로 실행할 수 있습니다:
echo   python app.py
echo.
pause
