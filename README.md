# 🤖 땡자BaaS API 챗봇

신한금융그룹 API 추천/시각화 챗봇입니다. 챗 대화, 파이프라인/차트/플로우 시각화, 로컬 파일 미리보기 대시보드를 제공합니다.

---

## Quick Start (English)

- **Project Title**: Ttaengja BaaS API Chatbot
- **Description**: A Flask-based chatbot with API recommendation, visualization dashboard (Mermaid/Chart.js/GoJS), and local file preview.

### How to Run

```bash
# 1) Create venv and install deps
python -m venv venv
venv\Scripts\activate
pip install -r requirements.txt

# 2) Prepare environment
copy env.example .env
# Open .env and fill in values

# 3) Start the app (either command works)
python app.py              # thin wrapper that calls src.main:main()
# or
python -m src.main         # run directly via module
```

The server runs at `http://127.0.0.1:5000` by default (check `HOST`/`PORT` in `.env`).

### How to Test

```bash
# run full test suite
pytest -v

# or run only the main smoke test
pytest tests/test_main.py -v
```

---

## 🏗️ 디렉터리 개요

```
src/
├── main.py                      # 앱 엔트리포인트 (Flask 생성)
├── api/                         # 라우트/핸들러
│   ├── routes.py                # 라우트 정의
│   └── handlers.py              # Chat/Stats/Presentation/FileScan 핸들러
├── services/                    # 비즈니스 로직
│   ├── chatbot_service.py
│   ├── presentation_service.py  # 프리젠테이션 페이로드 빌더
│   └── presentation_store.py    # 인메모리 저장소
├── models/                      # 모델(프리젠테이션/의도 등)
├── agents/                      # 에이전트
└── config/                      # 설정 (Pydantic)

templates/
├── index.html                   # 메인 챗 UI
└── visualizations.html          # Visualization Dashboard (로컬 파일 탐색 포함)

static/
├── js/app.js                    # 챗 UI 로직, Mermaid 렌더/줌
├── js/presentation.js           # 시각화 렌더러(차트/플로우/테이블)
├── js/visualizations.js         # 대시보드 + 로컬 파일 탐색/미리보기
├── js/gojs-visualization.js     # GoJS 파이프라인(옵션) + Mermaid Fallback
└── css/style.css                # 사이트 전반 스타일
```

## ✨ 최신 기능 요약

- Mermaid 다이어그램 렌더링 개선: theme "neutral" + 가독성 향상 폰트(20px)
- 다이어그램 클릭 시 새 창 확대(팝업 차단 시 모달 폴백)
- Visualization Dashboard에 로컬 파일 탐색/미리보기 추가
  - 프로젝트 루트 내 `.csv`, `.json`, `.md`, `.txt` 자동 수집
  - CSV/JSON 배열: 상위 50행 미리보기 → 경량 바 차트 요약
  - 기타 텍스트/JSON: 요약 플로우로 미리보기
- 한글 폰트 스택 적용으로 깨짐 최소화

## 🔌 런타임/엔드포인트

- 메인 페이지: `/`
- Visualization Dashboard: `/visualizations`
- Chat API: `POST /api/chat`
- 통계: `GET /api/stats`
- 프리젠테이션 목록: `GET /api/presentations`
- 프리젠테이션 초기화: `DELETE /api/presentations`
- 로컬 파일 목록: `GET /api/files`
- 로컬 파일 미리보기: `GET /api/files/preview?path=상대경로`

보안: 파일 탐색은 프로젝트 루트 내부만 가능하며 `venv`, `.git`, `node_modules`, `__pycache__`는 제외됩니다.

## 📦 설치 및 실행

1) 가상환경 및 의존성
```bash
python -m venv venv
venv\\Scripts\\activate  # Windows
pip install -r requirements.txt
```

2) 환경변수
```bash
copy env.example .env  # Windows
# .env 를 열어 키/설정을 채워주세요 (샘플 값은 모두 플레이스홀더)
```

3) 실행
```bash
python app.py
# 또는
start.bat
```

서버: `http://127.0.0.1:5000` (환경에 따라 HOST/PORT 상이)

## 🖼️ UI/시각화 동작

- Mermaid
  - 초기화: theme 'neutral', securityLevel 'loose', fontSize 20px
  - 코드 블록에 YAML frontmatter는 사용하지 않습니다(OSS 10.6.x 호환성)
  - 다이어그램 클릭 시 팝업(90% 뷰포트) 또는 모달로 확대
- Chart.js
  - 전역 폰트: Inter, Noto Sans KR, Malgun Gothic 등 한글 호환 스택
  - Radar/Bar/Pareto 지원
- GoJS
  - 파이프라인 대체 뷰 제공, 실패 시 Mermaid로 폴백

## 🧪 테스트

```bash
pytest -v
```

## ⚙️ 설정

`.env` 주요 항목(예시 값 아님):
```
OPENAI_API_KEY=<your-key>
OPENAI_MODEL=gpt-5
APP_NAME=땡자BaaS API 챗봇
APP_VERSION=2.0.0
HOST=0.0.0.0
PORT=5000
SECRET_KEY=<random-secret>
API_CATALOG_PATH=api_catalog.json
```

## 🔒 보안 주의

- README나 저장소에 실제 API 키를 절대 커밋하지 마세요
- 파일 미리보기는 루트 내부만 접근(경로 검증)
- JSON 응답/HTML에 UTF-8 강제 설정(한글 깨짐 최소화)

## 🧭 트러블슈팅

- 팝업 차단으로 확대창이 안 뜨는 경우: 브라우저 팝업 허용을 켜거나 모달이 자동 사용됩니다
- Mermaid에서 "Syntax error in text": YAML frontmatter 제거 후 순수 Mermaid 문법만 사용하세요
- 한글 깨짐: Noto Sans KR가 로드되는지 개발자도구 Network 탭에서 확인하세요

## 📄 라이선스

MIT License (LICENSE 참조)

## 🙏 기술 스택

- Flask, Chart.js, Mermaid, GoJS
- Pydantic 기반 설정, PyTest
