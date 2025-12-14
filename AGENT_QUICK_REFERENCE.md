# ⚡ 땡자BaaS Agent Architecture - 빠른 참조 가이드

개발자를 위한 핵심 정보를 한눈에 볼 수 있는 참조 문서입니다.

---

## 📁 프로젝트 구조

```
BaaS/
├── src/
│   ├── agents/                    # 🤖 Agent 레이어
│   │   ├── base_agent.py         # 기본 추상 클래스
│   │   ├── orchestrator.py       # LangGraph 오케스트레이터
│   │   ├── conversation_agent.py # 대화 의도 분석
│   │   ├── pipeline_agent.py     # API 추천 생성
│   │   ├── explain_agent.py      # 설명 생성
│   │   ├── xai_agent.py          # xAI 추론
│   │   └── simple_conversation_agent.py  # 스몰톡
│   ├── services/                  # 🔧 서비스 레이어
│   │   ├── chatbot_service.py    # 최상위 오케스트레이터
│   │   ├── pipeline_service.py   # 파이프라인 로직
│   │   ├── api_service.py        # API 카탈로그 관리
│   │   ├── knowledge_graph_service.py  # 지식그래프
│   │   ├── presentation_service.py     # 시각화
│   │   └── retrieval_service.py  # 로컬 검색
│   ├── models/                    # 📊 데이터 모델
│   │   ├── agent.py              # AgentAction, XAIReasoning
│   │   ├── pipeline.py           # Pipeline, Node, Edge
│   │   ├── conversation.py       # Message, ConversationState
│   │   └── presentation.py       # Presentation 모델
│   ├── api/                       # 🌐 API 레이어
│   │   ├── routes.py             # Flask 라우트
│   │   └── handlers.py           # 핸들러 함수
│   └── config/                    # ⚙️ 설정
│       └── settings.py           # Pydantic Settings
├── templates/                     # 🖼️ HTML 템플릿
│   ├── index.html                # 메인 챗봇 UI
│   └── visualizations.html       # 대시보드
├── static/                        # 📦 정적 파일
│   ├── js/
│   │   ├── app.js                # 챗봇 로직
│   │   ├── presentation.js       # 시각화 렌더러
│   │   └── gojs-visualization.js # GoJS 다이어그램
│   └── css/
│       └── style.css             # 스타일
├── tests/                         # 🧪 테스트
├── api_catalog.json              # 📋 API 카탈로그
├── node-export.csv               # 📊 지식그래프 노드
├── relationship-export.csv       # 🔗 지식그래프 관계
└── requirements.txt              # 📦 의존성
```

---

## 🔄 LangGraph 파이프라인 플로우

```
START
  ↓
ConversationAgent (의도 분석, Stage 분류)
  ↓
PipelineAgent (LLM 기반 API 추천)
  ↓
ExplainAgent (설명 생성)
  ↓
XAIAgent (xAI 추론, 신뢰도 점수)
  ↓
END
```

**Small Talk 분기**:
```
Query → is_api_related? 
         ├─ No → SmallTalkAgent → 응답 (시각화 제외)
         └─ Yes → 정상 파이프라인
```

---

## 🎯 주요 API 엔드포인트

| 엔드포인트 | 메서드 | 설명 |
|-----------|--------|------|
| `/` | GET | 메인 챗봇 UI |
| `/visualizations` | GET | 대시보드 UI |
| `/api/chat` | POST | 챗봇 질의 (정상 모드) |
| `/api/chat/casual` | POST | 챗봇 질의 (캐주얼 모드) |
| `/api/stats` | GET | 통계 조회 |
| `/api/presentations` | GET | 프리젠테이션 목록 |
| `/api/presentations` | DELETE | 프리젠테이션 초기화 |
| `/api/files` | GET | 로컬 파일 목록 |
| `/api/files/preview` | GET | 로컬 파일 미리보기 |

---

## 📝 요청/응답 예시

### POST /api/chat

**요청**:
```json
{
  "query": "계좌 잔액과 거래내역을 조회하고 싶어요",
  "session_id": "user_session_001"
}
```

**응답**:
```json
{
  "reply_markdown": "### 계좌 잔액·거래내역 통합 조회\n- 한 화면에서...",
  "stage": 1,
  "stage_label": "Stage 1 · 실시간 운영 컨트롤",
  "pipeline": {
    "title": "Stage 1 · 멀티 계좌/카드 운영 오케스트레이션",
    "intent": "실시간 계좌·카드 데이터 수집과 인증 자동화",
    "direction": "parallel",
    "nodes": [
      {
        "id": "orion_intent",
        "type": "agent",
        "label": "Orion Intent Classifier"
      },
      {
        "id": "balance_api",
        "type": "api",
        "label": "계좌잔액조회",
        "company": "신한은행",
        "endpoint": "/api/v1/balance"
      }
    ],
    "edges": [
      {"from": "orion_intent", "to": "balance_api"}
    ],
    "mermaid": "flowchart TB\n  orion_intent[Orion] --> balance_api[잔액조회]\n",
    "actions": [
      {
        "label": "API 문서 보기",
        "type": "documentation",
        "url": "https://..."
      }
    ]
  },
  "trace": [
    {"stage": "Orchestrator", "detail": "파이프라인 시작"},
    {"stage": "ConversationAgent", "detail": "Stage 1로 분류"},
    {"stage": "PipelineAgent", "detail": "LLM 답변 생성"},
    {"stage": "ExplainAgent", "detail": "설명 생성"},
    {"stage": "XAIAgent", "detail": "신뢰도 점수 계산"}
  ],
  "xai_reasoning": [
    {
      "factor": "지식그래프 연결성",
      "importance": 0.9,
      "explanation": "해당 API는 요청한 UseCase와 강하게 연결되어 있습니다."
    }
  ],
  "recommendation_scores": {
    "balance_api": 0.95
  },
  "presentation": {
    "type": "flow",
    "title": "추천 파이프라인",
    "data": {...}
  }
}
```

---

## 🧩 Stage 분류

| Stage | 라벨 | 키워드 | 목적 |
|-------|------|--------|------|
| **1** | 실시간 운영 컨트롤 | 잔액, 조회, 인증, 확인 | 기본 계좌/카드 조회 |
| **2** | 복합 거래 & 리스크 | 송금, 대출, 거래, 승인 | 복합 금융 거래 |
| **3** | 전략 분석 & AI 추천 | 전략, 분석, 추천, AI | AI 기반 맞춤 추천 |

**기본값**: Stage 2 (분류 불가 시)

---

## 🎨 프리젠테이션 타입

| 타입 | 설명 | 프론트엔드 렌더러 |
|------|------|------------------|
| `chart` | Chart.js 차트 (bar, radar, pareto) | `renderChart()` |
| `flow` | Mermaid 플로우차트 | `renderFlow()` |
| `table` | HTML 테이블 | `renderTable()` |
| `text` | 텍스트 설명 | `renderText()` |

---

## 🔧 주요 설정 (`.env`)

```bash
# OpenAI
OPENAI_API_KEY=sk-...
OPENAI_MODEL=gpt-4
OPENAI_PROJECT=proj-...

# App
APP_NAME=땡자BaaS API 챗봇
APP_VERSION=2.0.0
HOST=0.0.0.0
PORT=5000
SECRET_KEY=your-secret-key

# Data
API_CATALOG_PATH=api_catalog.json
NODE_CSV=node-export.csv
RELATIONSHIP_CSV=relationship-export.csv

# LLM
TEMPERATURE=0.7
MAX_TOKENS=2000
```

---

## 🛠️ 개발 명령어

### 설치 및 실행
```bash
# 가상환경 생성 및 활성화
python -m venv venv
venv\Scripts\activate  # Windows
source venv/bin/activate  # Linux/Mac

# 의존성 설치
pip install -r requirements.txt

# 환경변수 설정
copy env.example .env  # Windows
cp env.example .env    # Linux/Mac
# .env 파일 수정

# 서버 실행
python app.py
# 또는
start.bat  # Windows
```

### 테스트
```bash
# 전체 테스트
pytest -v

# 특정 파일
pytest tests/test_agents.py -v

# 커버리지
pytest --cov=src --cov-report=html
```

### 로그 확인
```bash
# 로그 레벨 설정 (개발 환경)
export LOG_LEVEL=DEBUG  # Linux/Mac
set LOG_LEVEL=DEBUG     # Windows

# 실행 중 로그
tail -f logs/app.log
```

---

## 📊 지식그래프 구조

### 노드 타입
```
API        # 신한금융그룹 API
UseCase    # 활용사례
Concept    # 개념 (인증, 보안, 거래 등)
Feature    # 기능
Policy     # 정책
```

### 관계 타입
```
CONNECTS    # API 간 연결
USES        # API가 개념/기능 사용
RELATES_TO  # UseCase와 Concept 연결
REQUIRES    # 의존성 관계
HAS_FEATURE # API가 기능 보유
```

### CSV 포맷

**node-export.csv**:
```csv
id,label,name,company,category,description,endpoint
shinhan_balance_api,API,계좌잔액조회,신한은행,계좌,잔액 조회 API,/api/v1/balance
```

**relationship-export.csv**:
```csv
source,target,type,properties
shinhan_balance_api,balance_usecase,USED_IN,"{}"
```

---

## 🧪 테스트 패턴

### 에이전트 테스트
```python
def test_agent_execute():
    agent = MyAgent()
    state = {"query": "테스트", "trace": []}
    
    result = agent.execute(state)
    
    assert "output" in result
    assert len(result["trace"]) > 0
```

### 모킹
```python
@patch("src.services.chatbot_service.OpenAI")
def test_with_mock_openai(mock_openai):
    mock_openai.return_value.chat.completions.create.return_value = Mock(
        choices=[Mock(message=Mock(content="Mock response"))]
    )
    # 테스트 로직
```

---

## 🚀 배포 체크리스트

- [ ] `.env` 파일에 실제 API 키 설정
- [ ] `DEBUG=False` 설정
- [ ] CORS 정책 설정 (프로덕션 도메인)
- [ ] 로그 레벨 `INFO` 또는 `WARNING`으로 설정
- [ ] Gunicorn/Waitress 설정
- [ ] HTTPS 인증서 설정
- [ ] 데이터베이스 연결 (세션 저장 시)
- [ ] 모니터링 도구 설정 (Prometheus, ELK)
- [ ] 부하 테스트 수행

---

## 🔍 디버깅 팁

### 1. Trace 정보 확인
응답의 `trace` 필드를 확인하여 어느 단계에서 문제가 발생했는지 파악

### 2. 로그 레벨 조정
```python
import logging
logging.basicConfig(level=logging.DEBUG)
```

### 3. LangGraph 시각화
```python
from langchain.graphs import visualize_graph
visualize_graph(orchestrator.graph, output_path="debug.png")
```

### 4. 프로파일링
```python
import cProfile
cProfile.run('orchestrator.run_pipeline(query, session_id)', 'output.prof')
```

### 5. 일반적인 오류

| 오류 | 원인 | 해결 |
|------|------|------|
| `OpenAI API key not found` | 환경변수 미설정 | `.env` 파일 확인 |
| `CSV file not found` | 경로 오류 | `node-export.csv` 경로 확인 |
| `Mermaid syntax error` | 문법 오류 | YAML frontmatter 제거 |
| `Timeout error` | LLM 응답 지연 | 타임아웃 설정 증가 |

---

## 💡 모범 사례

### 에이전트 작성
- `BaseAgent` 상속
- `execute()` 메서드 구현
- Trace 정보 업데이트
- 에러 핸들링 추가
- 로깅 활용

### 프롬프트 작성
- 구체적이고 명확하게
- 예시 포함
- 마크다운 포맷 명시
- 병렬 처리 가능 시 명시

### 지식그래프 설계
- 명확한 노드 라벨 사용
- 의미 있는 관계 타입
- 필수 속성 포함 (name, description)
- 회사명 일관성 유지

### 테스트 작성
- 단위 테스트 우선
- 통합 테스트 추가
- 모킹 적극 활용
- 엣지 케이스 고려

---

## 📚 유용한 함수 및 클래스

### 자주 사용하는 함수
```python
# ChatbotService
chatbot_service.get_api_recommendations(query, session_id)
chatbot_service.get_casual_reply(query, session_id)
chatbot_service.reset_conversation(session_id)

# PipelineService
pipeline_service.classify_stage(query)
pipeline_service.build_pipeline_payload(stage, query)
pipeline_service.is_api_related(query)

# KnowledgeGraphService
kg_service.get_nodes_by_label(label)
kg_service.get_related_nodes(node_id, relationship_type)
kg_service.find_shortest_path(source, target)

# APIService
api_service.get_api_data()
api_service.get_api_by_id(api_id)
api_service.search_apis(keyword)
```

### 주요 모델
```python
# AgentAction
AgentAction(name, description, output, confidence)

# XAIReasoning
XAIReasoning(factor, importance, explanation)

# Pipeline
Pipeline(title, intent, direction, nodes, edges, mermaid)

# Node
Node(id, type, label, description, company, endpoint)

# Presentation
Presentation(type, title, summary, data)
```

---

## 🌐 외부 서비스

| 서비스 | 용도 | 문서 |
|--------|------|------|
| OpenAI GPT-4 | LLM 추론 | [링크](https://platform.openai.com/docs) |
| LangGraph | 에이전트 오케스트레이션 | [링크](https://langchain-ai.github.io/langgraph/) |
| NetworkX | 그래프 처리 | [링크](https://networkx.org/documentation/) |
| Mermaid | 다이어그램 | [링크](https://mermaid.js.org/) |
| Chart.js | 차트 | [링크](https://www.chartjs.org/) |
| GoJS | 인터랙티브 다이어그램 | [링크](https://gojs.net/latest/index.html) |

---

## 📖 추가 문서

- [AGENT_ARCHITECTURE.md](AGENT_ARCHITECTURE.md) - 전체 아키텍처 설명
- [AGENT_DIAGRAMS.md](AGENT_DIAGRAMS.md) - 상세 다이어그램
- [AGENT_IMPLEMENTATION_GUIDE.md](AGENT_IMPLEMENTATION_GUIDE.md) - 구현 가이드
- [README.md](README.md) - 프로젝트 개요

---

## 🤝 기여 가이드

1. 이슈 생성 또는 선택
2. 브랜치 생성: `git checkout -b feature/my-feature`
3. 코드 작성 및 테스트
4. 커밋: `git commit -m "Add: 새 기능 설명"`
5. Push: `git push origin feature/my-feature`
6. Pull Request 생성

---

## 📞 문의 및 지원

- **이메일**: myungmin@shinhan.com
- **GitHub Issues**: [링크](https://github.com/your-repo/issues)
- **문서**: 이 프로젝트의 Markdown 파일 참조

---

**최종 업데이트**: 2025-10-20  
**버전**: 2.0.0  
**작성자**: 땡자BaaS 개발팀

