# 🤖 땡자BaaS 챗봇 Agent Architecture

## 📋 목차
1. [개요](#개요)
2. [아키텍처 다이어그램](#아키텍처-다이어그램)
3. [핵심 컴포넌트](#핵심-컴포넌트)
4. [Agent 상세 설명](#agent-상세-설명)
5. [데이터 흐름](#데이터-흐름)
6. [서비스 레이어](#서비스-레이어)
7. [확장성 및 유지보수](#확장성-및-유지보수)

---

## 개요

땡자BaaS API 추천시스템은 **Multi-Agent 아키텍처**를 기반으로 신한금융그룹의 Open API를 사용자 요구사항에 맞춰 추천하는 지능형 챗봇입니다. LangGraph를 활용한 에이전트 오케스트레이션과 지식그래프(Knowledge Graph) 기반 추론을 결합하여 사용자에게 최적의 API 파이프라인을 제시합니다.

### 주요 특징
- ✅ **LangGraph 기반 에이전트 오케스트레이션**: 여러 전문 에이전트를 체계적으로 조율
- ✅ **지식그래프 기반 추론**: Neo4j 기반 API 관계도를 활용한 정밀한 추천
- ✅ **xAI(설명 가능한 AI)**: 추천 근거와 신뢰도 점수 제공
- ✅ **병렬 처리 최적화**: 독립적인 API 호출을 병렬로 실행하여 성능 향상
- ✅ **멀티 모달 시각화**: Mermaid, Chart.js, GoJS를 활용한 다양한 시각화

---

## 아키텍처 다이어그램

```mermaid
flowchart TB
    subgraph User Layer
        U[사용자] -->|질의| API[API Routes]
    end

    subgraph Application Layer
        API -->|요청 전달| CS[ChatbotService]
        CS -->|세션 관리| ConvSvc[ConversationService]
        CS -->|에이전트 실행| Orch[AgentOrchestrator]
    end

    subgraph Agent Layer - LangGraph Pipeline
        Orch -->|START| CA[ConversationAgent]
        CA -->|의도분석| PA[PipelineAgent]
        PA -->|추천생성| EA[ExplainAgent]
        EA -->|설명생성| XA[XAIAgent]
        XA -->|END| Orch
        
        Orch -.->|Casual Mode| STA[SmallTalkAgent]
    end

    subgraph Service Layer
        CA -->|Stage 분류| PS[PipelineService]
        PA -->|API 검색| AS[APIService]
        PS -->|그래프 탐색| KGS[KnowledgeGraphService]
        AS -->|데이터 조회| KGS
        XA -->|추론생성| PS
        PA -->|컨텍스트 검색| RS[RetrievalService]
    end

    subgraph Data Layer
        KGS -->|노드/관계| CSV[CSV Exports]
        KGS -->|그래프 빌드| NX[NetworkX Graph]
        AS -->|API 정보| JSON[api_catalog.json]
        RS -->|로컬 검색| Files[Project Files]
    end

    subgraph AI Layer
        PA -->|LLM 호출| GPT[OpenAI GPT-4]
        STA -->|대화 생성| GPT
        Orch -->|Fallback| GPT
    end

    subgraph Output Layer
        Orch -->|결과 반환| CS
        CS -->|프리젠테이션 생성| PrSvc[PresentationService]
        PrSvc -->|시각화 데이터| U
    end

    style Orch fill:#4A90E2,stroke:#2E5C8A,color:#fff
    style CA fill:#7B68EE,stroke:#5A4CB8,color:#fff
    style PA fill:#7B68EE,stroke:#5A4CB8,color:#fff
    style EA fill:#7B68EE,stroke:#5A4CB8,color:#fff
    style XA fill:#7B68EE,stroke:#5A4CB8,color:#fff
    style STA fill:#9370DB,stroke:#6A52A8,color:#fff
    style KGS fill:#50C878,stroke:#3A9659,color:#fff
    style GPT fill:#FF6B6B,stroke:#CC5656,color:#fff
```

---

## 핵심 컴포넌트

### 1. **AgentOrchestrator** (오케스트레이터)
- **역할**: 여러 전문 에이전트를 조율하고 실행 흐름을 제어
- **기술**: LangGraph StateGraph를 활용한 파이프라인 구성
- **주요 기능**:
  - 에이전트 초기화 및 의존성 주입
  - LangGraph 워크플로우 빌드
  - Small Talk 감지 및 분기 처리
  - OpenAI Fallback 답변 생성
  - 결과 포맷팅 및 정규화

**파일**: `src/agents/orchestrator.py`

```python
# LangGraph 파이프라인 구조
START → ConversationAgent → PipelineAgent → ExplainAgent → XAIAgent → END
```

### 2. **Agent 계층**

#### 2.1 **ConversationAgent** (대화 에이전트)
- **역할**: 사용자 의도를 분석하고 Stage를 분류
- **주요 기능**:
  - 최신 메시지 추출 및 전처리
  - Stage 분류 (1: 실시간 운영, 2: 복합 거래, 3: 전략 분석)
  - 파이프라인 초기 구조 생성
  - 규칙 기반 답변 생성 (특정 패턴 감지 시)
- **출력**: `stage`, `pipeline`, `system_prompt`, `query`, `trace`

**특징**: 병렬 처리가 가능한 경우 명시적으로 표시 (잔액+거래내역, PFM 소비·예산, 멀티은행 비교 등)

#### 2.2 **PipelineAgent** (파이프라인 에이전트)
- **역할**: LLM을 활용하여 API 추천 파이프라인 생성
- **주요 기능**:
  - 대화 컨텍스트 빌드 (HumanMessage, AIMessage)
  - 증강 프롬프트 생성 (API 정보, 활용사례, 엔드포인트)
  - OpenAI GPT 모델 호출
  - 마크다운 답변 생성 (섹션 헤더, 리스트, 이모티콘, Mermaid 다이어그램)
- **출력**: `messages`, `pipeline`, `reply_markdown`, `trace`

**프롬프트 전략**:
- 병렬 처리 명시: "[병렬 실행] API_A + API_B + API_C"
- 가독성 향상: 섹션 헤더(###), 굵게(**), 이모티콘(✅⚙️🔒📊🚀)
- 시각화 포함: Mermaid flowchart 다이어그램 생성

#### 2.3 **ExplainAgent** (설명 에이전트)
- **역할**: 추천 파이프라인에 대한 설명 생성
- **주요 기능**:
  - 각 API 노드의 선택 이유 설명
  - 파이프라인 단계별 흐름 해설
  - 사용자 친화적 언어로 변환
- **출력**: `explanations`, `trace`

#### 2.4 **XAIAgent** (설명 가능한 AI 에이전트)
- **역할**: 추천 근거와 신뢰도 점수 계산
- **주요 기능**:
  - xAI 추론 생성 (XAIReasoning 모델)
  - 추천 점수 계산 (recommendation_scores)
  - 지식그래프 기반 근거 제시
- **출력**: `xai_reasoning`, `recommendation_scores`, `trace`

#### 2.5 **SmallTalkAgent** (스몰톡 에이전트)
- **역할**: 일상적인 대화 처리 (API 관련 없는 질의)
- **주요 기능**:
  - 캐주얼 모드 감지
  - 친근한 톤으로 대화 응답
  - 시각화 페이로드 제외
- **분기 조건**: `is_api_related(query)` 가 False 일 때

### 3. **BaseAgent** (추상 기본 클래스)
- **역할**: 모든 에이전트의 공통 인터페이스 정의
- **주요 메서드**:
  - `execute(state)`: 에이전트 로직 실행 (추상 메서드)
  - `_state_to_dict(state)`: LangGraph 상태를 딕셔너리로 변환
  - `_create_action(output, confidence)`: AgentAction 생성
  - `_log_execution(state, result)`: 실행 로그 기록

---

## Agent 상세 설명

### ConversationAgent 동작 흐름

```mermaid
flowchart LR
    A[사용자 메시지 수신] --> B{메시지 추출}
    B -->|LangChain Message| C[content 추출]
    B -->|Dict Message| D[role: user 필터]
    C --> E[Stage 분류]
    D --> E
    E --> F{특수 패턴 감지}
    F -->|잔액+거래내역| G[병렬 구조 답변]
    F -->|송금+즉시| H[즉시 송금 답변]
    F -->|소비+예산| I[PFM 답변]
    F -->|기타| J[파이프라인 빌드]
    G --> K[System Prompt 생성]
    H --> K
    I --> K
    J --> K
    K --> L[State 반환]
```

### Stage 분류 로직

| Stage | 라벨 | 대표 키워드 | 목적 |
|-------|------|------------|------|
| **Stage 1** | 실시간 운영 컨트롤 | 잔액, 조회, 인증, 확인, 가입 | 기본적인 계좌/카드 정보 조회 |
| **Stage 2** | 복합 거래 & 리스크 거버넌스 | 송금, 대출, 거래, 승인, 정산, 보험 | 복합 금융 거래 및 리스크 관리 |
| **Stage 3** | 전략 분석 & AI 추천 | 전략, 분석, 추천, 통합, AI, GNN, 포트폴리오 | AI 기반 맞춤 추천 및 최적화 |

**기본값**: 분류 불가 시 Stage 2 (복합 구성)

### PipelineAgent 프롬프트 구조

```python
f"""
사용자의 질의: {query}
분류된 단계: Stage {stage} / {stage_label}

추천 파이프라인 개요:
{pipeline_outline}  # API 노드 리스트 (회사, 카테고리, 설명, 활용사례, 엔드포인트)

권장 후속 액션:
{actions_outline}   # MCP 액션 리스트

작성 지침:
1. 자연스럽고 전문적인 LLM 답변 스타일 (인사, 요구 재정리, 핵심 요약)
2. Stage {stage} 파이프라인의 적합성 설명
3. 병렬 처리 가능 시 명시: "[병렬 실행] API_A + API_B"
4. MCP 액션 제안
5. 마크다운 헤더/리스트 활용
6. 한국어로 답변
"""
```

### XAIAgent 추론 생성

```python
# XAIReasoning 모델
class XAIReasoning:
    factor: str          # 추천 요인 (예: "높은 신뢰도", "지식그래프 연결성")
    importance: float    # 중요도 (0.0 ~ 1.0)
    explanation: str     # 상세 설명

# 예시
xai_reasoning = [
    XAIReasoning(
        factor="지식그래프 연결성",
        importance=0.9,
        explanation="해당 API는 요청한 UseCase와 강하게 연결되어 있습니다."
    ),
    XAIReasoning(
        factor="활용사례 매칭",
        importance=0.85,
        explanation="'계좌 잔액 조회' 활용사례와 정확히 일치합니다."
    )
]
```

---

## 데이터 흐름

### 1. **사용자 요청 → 응답 전체 플로우**

```mermaid
sequenceDiagram
    participant U as 사용자
    participant API as API Routes
    participant CS as ChatbotService
    participant Orch as AgentOrchestrator
    participant CA as ConversationAgent
    participant PA as PipelineAgent
    participant EA as ExplainAgent
    participant XA as XAIAgent
    participant KGS as KnowledgeGraphService
    participant LLM as OpenAI GPT-4
    participant Pres as PresentationService

    U->>API: POST /api/chat (query)
    API->>CS: get_api_recommendations(query, session_id)
    CS->>Orch: run_pipeline(query, session_id, history)
    
    rect rgb(200, 220, 250)
        Note over Orch,XA: LangGraph 파이프라인 실행
        Orch->>CA: execute(state)
        CA->>KGS: classify_stage(query)
        KGS-->>CA: stage
        CA->>KGS: build_pipeline_payload(stage, query)
        KGS-->>CA: pipeline
        CA-->>Orch: {stage, pipeline, system_prompt, query, trace}
        
        Orch->>PA: execute(state)
        PA->>LLM: invoke(messages)
        LLM-->>PA: response
        PA-->>Orch: {messages, reply_markdown, trace}
        
        Orch->>EA: execute(state)
        EA-->>Orch: {explanations, trace}
        
        Orch->>XA: execute(state)
        XA->>KGS: generate_xai_reasoning(pipeline)
        KGS-->>XA: xai_reasoning, scores
        XA-->>Orch: {xai_reasoning, recommendation_scores, trace}
    end
    
    Orch-->>CS: result_state
    CS->>Pres: build_payload(draft, pipeline, stage)
    Pres-->>CS: presentation, presentation_meta
    CS-->>API: {reply_markdown, pipeline, trace, xai_reasoning, presentation}
    API-->>U: JSON 응답
```

### 2. **Small Talk 분기 플로우**

```mermaid
flowchart TD
    A[사용자 질의 수신] --> B{is_api_related?}
    B -->|No| C{should_handle?}
    B -->|Yes| D[LangGraph 파이프라인 실행]
    C -->|Yes| E[SmallTalkAgent.execute]
    C -->|No| D
    E --> F[Casual 답변 생성]
    F --> G[시각화 제외 반환]
    D --> H[API 추천 파이프라인 생성]
    H --> I{API 노드 있음?}
    I -->|No| J[OpenAI Fallback 생성]
    I -->|Yes| K[정상 응답 반환]
    J --> K
    K --> L[프리젠테이션 빌드]
    L --> M[최종 응답]
```

### 3. **지식그래프 탐색 플로우**

```mermaid
flowchart LR
    A[질의] --> B[ConversationAgent]
    B --> C[Stage 분류]
    C --> D[PipelineService.build_pipeline_payload]
    D --> E[KnowledgeGraphService]
    E --> F{그래프 탐색}
    F -->|NodesBy Label| G[특정 타입 노드 검색]
    F -->|GraphTraversal| H[관계 기반 탐색]
    F -->|Similarity| I[BFS + 거리 계산]
    G --> J[필터링 & 랭킹]
    H --> J
    I --> J
    J --> K[API 노드 리스트]
    K --> L[파이프라인 구조 생성]
    L --> M[Mermaid 다이어그램 생성]
```

---

## 서비스 레이어

### 1. **ChatbotService**
- **역할**: 최상위 서비스 오케스트레이터
- **주요 메서드**:
  - `get_api_recommendations(query, session_id)`: API 추천 요청 처리
  - `get_casual_reply(query, session_id)`: 캐주얼 대화 처리
  - `reset_conversation(session_id)`: 세션 초기화
  - `get_stats()`: 통계 조회
- **의존성**:
  - `KnowledgeGraphService`: 지식그래프 조회
  - `APIService`: API 카탈로그 관리
  - `ConversationService`: 대화 이력 관리
  - `PipelineService`: 파이프라인 생성
  - `PresentationService`: 시각화 데이터 생성
  - `AgentOrchestrator`: 에이전트 실행

### 2. **PipelineService**
- **역할**: 파이프라인 생성 및 관리
- **주요 메서드**:
  - `classify_stage(query)`: Stage 분류
  - `build_pipeline_payload(stage, query)`: 파이프라인 구조 생성
  - `generate_xai_reasoning(pipeline, stage, query)`: xAI 추론 생성
  - `calculate_recommendation_scores(pipeline)`: 신뢰도 점수 계산
  - `is_api_related(query)`: API 관련 질의 판별

**Stage 메타데이터**:
```python
{
    1: {
        "stage_label": "Stage 1 · 실시간 운영 컨트롤",
        "title": "Stage 1 · 멀티 계좌/카드 운영 오케스트레이션",
        "intent": "실시간 계좌·카드 데이터 수집과 인증 자동화"
    },
    # ...
}
```

### 3. **KnowledgeGraphService**
- **역할**: 지식그래프 로딩 및 탐색
- **데이터 소스**:
  - `node-export.csv`: 노드 정보 (API, UseCase, Concept 등)
  - `relationship-export.csv`: 관계 정보 (CONNECTS, USES, RELATES_TO 등)
- **주요 메서드**:
  - `get_nodes_by_label(label)`: 특정 라벨의 노드 조회
  - `get_related_nodes(node_id, relationship_type)`: 관계 기반 노드 탐색
  - `find_shortest_path(source, target)`: 최단 경로 탐색
  - `get_api_recommendations(query, top_k)`: 유사도 기반 API 추천

**그래프 구조**:
```
Node Types:
  - API: 신한금융그룹 각 계열사 API
  - UseCase: 활용사례
  - Concept: 개념 노드 (인증, 보안, 거래 등)
  - Feature: 기능 노드
  - Policy: 정책 노드

Relationship Types:
  - CONNECTS: API 간 연결
  - USES: API가 특정 개념/기능 사용
  - RELATES_TO: UseCase와 Concept 연결
  - REQUIRES: 의존성 관계
```

### 4. **APIService**
- **역할**: API 카탈로그 관리
- **데이터 소스**: `api_catalog.json`
- **주요 메서드**:
  - `get_api_data()`: 전체 API 데이터 조회
  - `get_api_by_id(api_id)`: 특정 API 조회
  - `search_apis(keyword)`: 키워드 기반 API 검색
  - `get_api_stats()`: API 통계 조회

### 5. **PresentationService**
- **역할**: 시각화 페이로드 생성
- **주요 메서드**:
  - `build_payload(draft, pipeline, stage, intent_hint, recommendation_scores)`: 프리젠테이션 생성
  - `_infer_presentation_type(intent_hint)`: 시각화 타입 추론
- **지원 시각화**:
  - `chart`: Chart.js 차트 (bar, radar, pareto)
  - `flow`: Mermaid 플로우차트
  - `table`: HTML 테이블
  - `text`: 텍스트 설명

### 6. **ConversationService**
- **역할**: 대화 이력 관리
- **주요 메서드**:
  - `add_message(session_id, role, content)`: 메시지 추가
  - `get_conversation(session_id)`: 대화 이력 조회
  - `format_conversation_for_llm(session_id)`: LLM 입력 포맷 변환
  - `clear_conversation(session_id)`: 대화 초기화

### 7. **RetrievalService**
- **역할**: 로컬 파일 검색 (Fallback 컨텍스트 제공)
- **주요 메서드**:
  - `retrieve(query, max_chars, max_files)`: 로컬 파일에서 관련 내용 검색
- **사용 시점**: 지식그래프에서 적합한 API를 찾지 못했을 때

---

## 확장성 및 유지보수

### 1. **새로운 에이전트 추가**

새로운 에이전트를 추가하려면 다음 단계를 따릅니다:

```python
# 1. BaseAgent 상속
from .base_agent import BaseAgent

class NewAgent(BaseAgent):
    def __init__(self):
        super().__init__(
            name="NewAgent",
            description="새로운 에이전트 설명"
        )
    
    def execute(self, state):
        state = self._state_to_dict(state)
        # 로직 구현
        trace = list(state.get("trace", []))
        trace.append({
            "stage": "NewAgent",
            "detail": "새로운 에이전트가 실행되었습니다."
        })
        return {
            "new_output": "결과",
            "trace": trace
        }

# 2. Orchestrator에 등록
class AgentOrchestrator:
    def __init__(self, ...):
        # ...
        self.new_agent = NewAgent()
        self.graph = self._build_langgraph()
    
    def _build_langgraph(self):
        builder = StateGraph(dict)
        builder.add_node("new_agent", self.new_agent.execute)
        # 엣지 추가
        builder.add_edge("explain_agent", "new_agent")
        builder.add_edge("new_agent", "xai_agent")
        return builder.compile()
```

### 2. **Stage 확장**

새로운 Stage를 추가하려면:

```python
# src/services/pipeline_service.py

def _load_stage_meta(self):
    return {
        # 기존 Stage 1-3
        4: {
            "stage_label": "Stage 4 · 신규 분류",
            "title": "Stage 4 · 신규 파이프라인",
            "intent": "신규 의도 설명"
        }
    }

def classify_stage(self, query):
    # 새로운 키워드 추가
    stage4_keywords = ["신규", "키워드", ...]
    if any(keyword in lower for keyword in stage4_keywords):
        return 4
    # ...
```

### 3. **지식그래프 업데이트**

1. Neo4j에서 데이터 업데이트
2. CSV 파일 재생성 (node-export.csv, relationship-export.csv)
3. 애플리케이션 재시작 (자동 로드)

### 4. **API 카탈로그 업데이트**

`api_catalog.json` 파일을 수정하고 재시작:

```json
{
  "신한은행": {
    "새로운_API": {
      "name": "새로운 API",
      "category": "카테고리",
      "description": "설명",
      "endpoint": "/api/new",
      "features": ["특징1", "특징2"],
      "usecases": ["활용사례1"]
    }
  }
}
```

### 5. **모니터링 및 로깅**

모든 에이전트는 `logging` 모듈을 활용:

```python
self.logger = logging.getLogger(self.__class__.__name__)
self.logger.debug(f"Agent {self.name} executed")
self.logger.error(f"Error: {e}")
```

**Trace 정보 수집**:
```python
trace = [
    {"stage": "Orchestrator", "detail": "파이프라인 시작"},
    {"stage": "ConversationAgent", "detail": "Stage 2로 분류"},
    {"stage": "PipelineAgent", "detail": "LLM 답변 생성"},
    {"stage": "ExplainAgent", "detail": "설명 생성"},
    {"stage": "XAIAgent", "detail": "신뢰도 점수 계산"}
]
```

### 6. **테스트 전략**

```bash
# 전체 테스트
pytest -v

# 에이전트 테스트
pytest tests/test_agents.py -v

# 서비스 테스트
pytest tests/test_services.py -v

# 특정 테스트
pytest tests/test_agents.py::test_conversation_agent -v
```

---

## 기술 스택

| 카테고리 | 기술 |
|---------|------|
| **Framework** | Flask |
| **Agent Orchestration** | LangGraph |
| **LLM** | OpenAI GPT-4 (langchain-openai) |
| **Graph Processing** | NetworkX |
| **Visualization** | Mermaid, Chart.js, GoJS |
| **Config Management** | Pydantic Settings |
| **Testing** | PyTest |
| **Logging** | Python logging |

---

## 성능 최적화

### 1. **병렬 처리**
- 독립적인 API 호출을 병렬로 실행
- 예: 잔액 조회 + 거래내역 조회 → 응답 시간 50% 단축

### 2. **캐싱**
- `@lru_cache` 데코레이터 활용 (KnowledgeGraphService)
- 지식그래프는 메모리에 로드 (초기 로딩 후 재사용)

### 3. **조기 종료**
- 규칙 기반 답변 가능 시 LLM 호출 생략
- Small Talk 감지 시 파이프라인 실행 스킵

### 4. **경량 응답**
- CSV/JSON 미리보기는 상위 50행만 반환
- 로컬 파일 스캔 시 프로젝트 루트 내부만 탐색

---

## 보안 고려사항

1. **API 키 관리**: `.env` 파일 사용, 저장소에 커밋 금지
2. **파일 접근 제한**: 프로젝트 루트 내부만 접근, `venv`, `.git`, `__pycache__` 제외
3. **입력 검증**: 경로 검증, SQL/NoSQL Injection 방지
4. **CORS 정책**: 프로덕션 환경에서 적절한 CORS 설정

---

## 배포 가이드

### 개발 환경
```bash
python -m venv venv
venv\Scripts\activate  # Windows
pip install -r requirements.txt
copy env.example .env
# .env 파일 수정
python app.py
```

### 프로덕션 환경
```bash
# Gunicorn 사용 (Linux/Mac)
gunicorn -w 4 -b 0.0.0.0:5000 src.main:app

# Waitress 사용 (Windows)
waitress-serve --host 0.0.0.0 --port 5000 src.main:app
```

---

## 참고 자료

- [LangGraph 공식 문서](https://langchain-ai.github.io/langgraph/)
- [OpenAI API 문서](https://platform.openai.com/docs/api-reference)
- [NetworkX 문서](https://networkx.org/documentation/stable/)
- [Mermaid 문법](https://mermaid.js.org/)

---

**작성일**: 2025-10-20  
**버전**: 2.0.0  
**작성자**: 땡자BaaS 개발팀

