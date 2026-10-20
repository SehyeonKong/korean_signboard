# Ganpan PRD + SRS 통합 문서

> 간판으로 배우는 한국어: 거리에서 배우고, 앱에서 복습한다.

## 0. 문서 정보

| 항목 | 내용 |
|---|---|
| 문서 버전 | v0.7.2 |
| 작성일 | 2026-10-07 (v0.7.2: 2026-10-21) |
| 대상 플랫폼 | Android (1차 출시). iOS는 확장 대상 |
| 기술 스택 | Flutter, Google ML Kit Text Recognition(한국어, 온디바이스), ML Kit Translation(온디바이스), Cloudflare Workers(무료 플랜) |
| 원본 | 이 md 파일이 원본이다 |

### 0.1 변경 이력

| 버전 | 날짜 | 내용 |
|---|---|---|
| v0.1 | 2026-10-07 | 최초 작성. 핵심 기능 3개, 사용자 확정 사항, 인증·저장 판단, 스와이프 UX 반영 |
| v0.2 | 2026-10-07 | 앱 이름 Ganpan과 패키지명 확정(O-01). 저장소 구조를 `packages/ganpan_core`(순수 Dart) 분리 구조로 변경 |
| v0.3 | 2026-10-07 | DESIGN v1.0 반영: 번역에 label 추가, 퀴즈 보기를 label로, 사용자 사진 JPEG, 내장 팩은 항목당 이미지 1장, 백업 예산 15MB, cards 컬럼 변경, 사전 DB 테이블 삭제 |
| v0.4 | 2026-10-07 | 음성: Typecast AI(목소리 시연) 도입, 3단계 대체 구조(미리 만든 음성 → 서버 생성 → 기기 음성). FR-VOICE 신설, `/v1/tts`, KV 캐시, 관련 NFR·AC·위험·미정 사항 추가 |
| v0.5 | 2026-10-07 | 프로토타입 피드백 반영: 카드 주인공 원칙(9.1), 앱 첫 화면 = 스와이프 학습, 지하철·공항·여행 필수 표지(교통·안내 카테고리) 추가, 카테고리별 질문 문구, 사전 구성 조정 |
| v0.6 | 2026-10-20 | 카메라 개편(사용자 결정 K8): 말풍선 대신 **한글 위에 번역문을 덮어쓰는 방식**(아이폰 번역 앱처럼), 간판뿐 아니라 화면의 한글 전체(최대 10줄), 사전에 없는 글자는 **온디바이스 기계 번역**(FR-MT 신설), **글자 기준 비슷한 간판**(FR-SIMILAR 신설), 원문 보기 토글, 안정 시간 0.8 → 0.4초. 배포 이미지는 실제 사진만(9.2, 그린 간판은 프로토타입 전용) |
| v0.7 | 2026-10-21 | 프로토타입에서 확정된 내용을 문서에 반영(K9·K10): **여행 노선**(회차 = 관광지 한 곳, 40곳, 별 3개, 도착 화면, FR-ROUTE 신설), **회차 10장 고정**(하루 새 카드 수 설정 폐지), 학습 범위(전체·교통/안내·★·My Street), 정거장별 **지역 카드 120장**, 카드 뒷면 원칙과 **실제 발음** 표기, 디자인 E(간판 여권)와 **라이트/다크 테마**, 카테고리를 6개로 통일(transit·info·food·medical·services·chain) |
| v0.7.1 | 2026-10-21 | 설정에 **화면 테마**(라이트 / 다크 / 기기 설정에 맞춤, 기본 = 기기 설정에 맞춤) 추가(사용자 결정). 실기기 갤럭시 노트8(Android 9)처럼 시스템 다크 신호가 불확실한 기기에서도 다크 화면을 쓸 수 있다 |
| v0.7.2 | 2026-10-21 | 외부 검토 반영: 카드 뒷면에 손글씨 메모 없음(FR-SWIPE-02·AC-01), 구성도·포트 표를 회차·메모리 사전으로 정정, 퀴즈 오답 카드는 "다음 회차 맨 앞", **ML Kit이 진단·사용 지표를 Google로 보냄**(NFR-PRIV-02·AC-30·REL-05·REL-06), 음성 640클립·약 6.4MB(사전 200 + 지역 카드 120), 지역 카드 사진은 장소 무관(9.2), 로마자 붙임표 규칙(9.1) |

### 0.2 확정 전제 (사용자 결정)

| ID | 전제 |
|---|---|
| K1 | 앱은 Flutter와 ML Kit로 만들고, **Android로 출시**한다 |
| K2 | 간판 풀이는 MVP에서 **큐레이션 사전만** 쓴다. LLM 하이브리드는 나중에 붙이기 쉬운 구조로 만든다 |
| K3 | 지원 언어는 **en, zh-Hans**로 시작하고 다국어로 확장할 수 있게 한다 |
| K4 | 간판 사진은 **공개 라이선스(CC) 이미지**로 시작한다. 직접 촬영분과 사용자 촬영분도 같은 모델로 받는다 |
| K5 | 백엔드는 **Cloudflare**로 하고, 소셜 계정 로그인을 고려한다 |
| K6 | 스와이프는 **뒤집어서 자기채점** 방식으로 하고, **위로 스와이프는 쓰지 않는다**. 즐겨찾기는 카드 구석의 별표 버튼으로 한다 |
| K7 | 한국어 음성은 **Typecast AI의 '시연' 목소리**로 한다. **미리 만든 음성 → 서버(Worker) 생성 → 기기 내장 음성** 순서로 대체한다 |
| K8 | 카메라는 **한글 자리에 번역문을 덮어쓰는 방식**으로 보여준다(2026-10-20). 사전에 없는 글자는 온디바이스 기계 번역으로 채우고, 비슷한 간판은 **글자 기준**으로 찾는다 |
| K9 | 학습은 **여행 노선**으로 진행한다. 한 회차는 **카드 10장 고정**이고, 회차마다 관광지(정거장) 한 곳으로 날아간다. 정거장은 인천공항에서 한라산까지 **40곳**이다(2026-10-12·10-20) |
| K10 | 화면 디자인은 **E안 '간판 여권'**으로 앱 전체에 적용한다. 화면 테마는 설정에서 라이트 / 다크 / 기기 설정에 맞춤 중 고르고(기본 = 기기 설정에 맞춤, 2026-10-21), 배경은 라이트 = G6 '밝은 하늘', 다크 = G2 '노을 지평선', 다크 모드의 종이 요소는 D1 '밤 종이(남색)'이다(2026-10-11·10-20) |

### 0.3 용어

| 용어 | 뜻 |
|---|---|
| 간판 키워드 | 간판에서 업종이나 의미를 나타내는 핵심 단어. 예: "행복분식"의 "분식" |
| SignEntry | 사전 항목 하나. 키워드, 뜻, 가게에서 쓰는 한 문장, 번역을 담는다 |
| 카드 | 스와이프 학습 단위. SignEntry 1개에 간판 이미지 1장 이상이 연결된다 |
| 안정(stable) | 카메라가 같은 글자 줄을 일정 시간(기본 0.4초) 흔들림 없이 비추는 상태. 이때 번역을 덮어쓴다. (v0.5까지의 '응시 0.8초'를 대체) |
| 덮어쓰기 판(plate) | 화면 속 한글 줄을 가리는 사각형. 주변 배경색으로 칠하고 그 위에 번역문을 쓴다 |
| 학습 간판 | 덮어쓴 줄 중 사전(SignEntry)에 매칭된 것. 표시가 붙고, 탭하면 배울 수 있다 |
| 기계 번역 | 사전에 없는 글자를 ML Kit 온디바이스 번역으로 옮긴 결과. 학습 카드로 만들지 않는다 |
| 비슷한 간판 | 인식한 글자와 키워드·음절·번역 단어가 겹치는 사전 항목과 그 사진 |
| SRS | 간격 반복(Spaced Repetition System). 이 문서에서는 FSRS 알고리즘을 쓴다 |
| 콘텐츠 팩 | 사전 JSON과 이미지를 묶은 배포 단위. 앱 업데이트 없이 갱신할 수 있다 |
| 회차(round) | 한 번에 학습하는 카드 10장 묶음. 끝나면 도착 화면이 나오고 "Learn 10 more"로 다음 회차를 시작한다 |
| 여행 노선 / 정거장(stop) | 학습 진행을 한국 여행 경로로 보여주는 장치. 회차 하나 = 정거장 하나. 정거장마다 그림, 한 줄 소개, 별(최고 기록)이 있다 |
| 지역 카드 | 특정 정거장에서 만나는 간판 카드(정거장당 3장). 그 정거장 회차에서 먼저 나온다 |
| 실제 발음 | 표기와 소리가 다를 때 소리 나는 대로 적은 한글. 예: 약국 → [약꾹] |
| 포트 / 어댑터 | 헥사고날 구조의 인터페이스(포트)와 그 구현체(어댑터) |

---

## 1. 제품 개요

### 1.1 문제

- 한국을 찾는 외국인 중에는 한글을 **소리 내어 읽을 수는 있지만**, "분식", "약국", "세탁소", "부동산" 같은 간판이 **어떤 가게인지 모르는** 사람이 많다.
- 파파고나 구글 렌즈는 번역을 보여주고 거기서 끝난다. 번역문은 기억에 남지 않고, 그 가게에서 **무슨 말을 해야 하는지**도 알려주지 않는다.
- 단어장 앱은 거리 맥락과 떨어져 있다. 실제로 마주친 간판이 학습으로 이어지지 않는다.

### 1.2 해결

거리에서 만난 간판을 **학습 콘텐츠로 이어지게** 한다.

1. **여행 노선 스와이프 학습**: 실제 간판 사진 카드를 틴더처럼 좌우로 넘기며 익히고, 틀린 카드는 간격 반복으로 다시 나온다. 10장 한 회차를 마칠 때마다 비행기가 한국 여행 경로의 다음 관광지에 도착하고, 그 지역에서 만나는 간판이 먼저 나온다.
2. **카메라 실시간 번역**: 카메라를 비추면 화면 속 한글 자리에 **번역문이 덮어써진다**(아이폰 번역 앱처럼). 사전에 있는 간판은 "배울 수 있음" 표시가 붙고, 탭하면 **뜻, 그 가게에서 쓰는 한 문장, 발음, 비슷한 간판**이 나온다.
3. **거리와 앱의 연결**: 학습 간판을 탭해 내 덱에 저장한다. 퀴즈 모드에서는 번역을 덮지 않고 "무슨 가게일까요?"를 먼저 묻는다.

### 1.3 대상 페르소나

| ID | 페르소나 | 상황 | 필요 |
|---|---|---|---|
| P1 | Emily (28, 미국, 첫 방한 여행자) | 출국 전에 한글 읽기를 익혔다. 7일 동안 서울을 여행한다. 로밍 데이터가 불안정하다 | 출국 전에 자주 보는 간판을 미리 익히고, 거리에서는 바로 확인하고 싶다 |
| P2 | 李伟 Li Wei (24, 중국, 어학연수생) | 서울에서 6개월 동안 지낸다. 한국어 초급 | 생활 간판(세탁소, 부동산, 철물점)의 뜻과 가게에서 쓸 문장이 필요하다 |
| P3 | Daniel (35, 영국, 출장 재방문객) | 몇 년에 한 번씩 출장을 온다. 예전에 배운 걸 잊었다 | 짧은 시간에 복습하고, 출장 중에 본 간판을 모아 두고 싶다 |

### 1.4 차별점

| 항목 | 파파고 / 구글 렌즈 | Ganpan |
|---|---|---|
| 결과 | 번역문 | 번역문 덮어쓰기 + 학습 간판은 **뜻 + 가게에서 쓰는 한 문장 + 발음 + 비슷한 간판** |
| 이후 | 끝 | **덱 저장 → 간격 반복 복습** |
| 능동 학습 | 없음 | **퀴즈 모드**(먼저 추측, 나중에 정답) |
| 오프라인 | 제한적 | **핵심 기능 전부 오프라인** |
| 간판 특화 | 일반 번역 | 상호명 속 업종 키워드 추출("행복분식" → "분식") |

### 1.5 목표와 KPI

| 목표 | KPI | MVP 목표치 | 측정 방법 |
|---|---|---|---|
| 학습 지속 | D7 리텐션 | 20% 이상 | Play Console 지표, 비공개 테스트 설문 |
| 학습 완료 | 시작한 회차 중 10장을 끝까지 마친 비율 | 60% 이상 | 기기 내 통계(설정 화면에서 내보내기) |
| 거리 → 앱 연결 | 카메라 풀이 결과 중 덱에 추가한 비율 | 15% 이상 | 기기 내 통계 |
| 인식 품질 | 테스트 간판 이미지 세트의 키워드 매칭 성공률 | 70% 이상 | 자동 테스트(오프라인 평가 세트) |
| 응답성 | 글자 줄 안정 후 덮어쓰기 표시 시간 | p90 1.0초 이하 | 개발 중 계측(중급 기기 기준) |

> MVP에는 외부 분석 SDK를 넣지 않는다(프라이버시와 무료 운영 때문). opt-in 익명 집계는 v1.1에서 검토한다.

---

## 2. 범위

### 2.1 MVP (v1.0, Android 출시)

| 포함 | 비고 |
|---|---|
| 스와이프 학습 + FSRS 간격 반복 + 즐겨찾기 | 오프라인 |
| 여행 노선(40곳, 회차 10장, 별, 도착 화면, 노선도) + 지역 카드 120장 | 오프라인. 진행 상태는 로컬 저장 |
| 디자인 E(간판 여권), 라이트/다크 테마(기기 설정 따름) | |
| 카메라 실시간 번역 덮어쓰기(화면의 한글 최대 10줄) | ML Kit 한국어 인식 + 사전 + ML Kit 온디바이스 번역 |
| 비슷한 간판 찾기(글자 기준) | 상세 시트 안. 오프라인 |
| 학습 간판 탭으로 덱 추가(크롭 이미지 저장) | 로컬 저장 |
| 퀴즈 모드(카메라) | 카테고리 4지선다 |
| 큐레이션 사전 약 200항목(en, zh-Hans) | 앱에 내장하고 콘텐츠 팩으로 갱신 |
| 콘텐츠 팩 배포(Cloudflare Workers Static Assets) | 앱 업데이트 없이 사전 갱신 |
| 게스트 사용 + Android Auto Backup | 로그인 없음 |
| 저작자 표시 화면, 개인정보처리방침 | 출시 필수 |

### 2.2 MVP 제외 (이후 버전)

| 버전 | 내용 |
|---|---|
| v1.1 | 선택적 Google 로그인, Cloudflare D1 동기화, 계정 삭제, opt-in 익명 집계 |
| v1.2 | LLM 하이브리드 풀이(사전에 없는 간판), 미등록 간판 opt-in 제보, 음성 2단계(Worker의 Typecast 생성) |
| v1.3+ | 언어 추가(ja, zh-Hant, vi 등), Kakao 로그인, iOS 출시(Apple 로그인 필수), 사용자 사진 클라우드 동기화, (검토) 이미지 모양 기준 비슷한 간판 찾기 |
| 범위 밖 | 번역문 복사·공유, 갤러리 사진 번역, 메뉴판 전용 기능, 긴 문서 번역, 지도·길찾기, 소셜 기능 |

---

## 3. 사용자 시나리오와 유저 플로우

### 3.1 화면 구성

```
하단 탭: [Learn] [Camera] [Deck] [Settings]

Learn    : 앱을 열면 바로 현재 회차(10장)의 스와이프. 상단 회차 티켓(회차 번호, 10칸 진행선 위 비행기, ⚙ 학습 범위, 노선도 버튼)
           → 10장을 마치면 도착 화면(정거장 그림·소개·별) → [다음 비행] 노선도 → [Fly to …] 다음 회차
Camera   : 실시간 번역 덮어쓰기 / 원문 보기 / 퀴즈 모드 토글
Deck     : 기본 덱(카테고리별) · My Street(거리에서 추가) · ★ 즐겨찾기 · 미등록 간판
Settings : 언어, 화면 테마(라이트 / 다크 / 기기 설정에 맞춤), 발음 자동 재생, 안정 시간, 번역 모델, 백업 상태, 저작자 표시, 개인정보처리방침, 통계 내보내기
```

### 3.2 시나리오 S1: 출국 전 스와이프 학습 (P1)

1. Emily가 앱을 설치한다. 첫 실행에서 언어(English)를 확인한다. 로그인은 없다.
2. 첫 화면이 바로 1회차 스와이프 카드다. 상단 티켓에 "01"과 목적지 "To Incheon Airport"가 보이고, 첫 정거장(인천공항)의 지역 카드(예: "입국심사" 표지)부터 나온다.
3. 카드 앞면에 간판 사진이 보인다. "행복**분식**"의 "분식"에 강조 박스가 있고, 아래에 "What kind of shop?"이 나온다.
4. 떠올려 본 뒤 탭하면 카드가 뒤집힌다. 뒷면에는 정답("분식 · Snack bar"), 발음("bunsik 🔊", 표기와 소리가 다르면 "Written 약국, said [약꾹]"), 그 장소에서 쓰는 예문("떡볶이 1인분 포장해 주세요 ▶ / One serving of tteokbokki to go, please")만 나온다.
5. 알았으면 오른쪽으로 민다(GOT IT). 몰랐으면 왼쪽으로 민다(AGAIN). 왼쪽으로 민 카드는 같은 회차에서 3~5장 뒤에 다시 나온다.
6. 마음에 드는 카드는 우상단 ☆를 눌러 ★로 만든다.
7. 10장을 마치면 도착 화면이 나온다. 인천공항 그림과 한 줄 소개, 처음에 맞힌 수(예: 9 / 10)와 별(★★☆)이 보인다. "Retry for ★★★"로 같은 10장을 다시 하거나, "Next flight"로 노선도에 돌아가 다음 정거장(인천 차이나타운)으로 날아간다.

### 3.3 시나리오 S2: 거리에서 카메라 풀이 → 덱 추가 (P2)

1. Li Wei가 Camera 탭을 열고 거리를 비춘다. 화면에는 "행복세탁소" 간판, 옆 가게의 "영업중", 유리문의 "주차 금지" 같은 한글이 보인다.
2. 글자 줄이 약 0.4초 안정되면 한글 자리가 배경색 판으로 덮이고 그 위에 중국어가 써진다. "행복세탁소" → "幸福洗衣店", "주차 금지" → "禁止停车".
3. "행복세탁소"는 사전의 `setakso`(세탁소)와 매칭돼 판 아래에 카테고리 색 밑줄과 📖 표시가 붙는다. 나머지는 기계 번역이라 표시가 없다.
4. Li Wei가 "원문" 버튼을 누르고 있으면 덮어쓰기가 잠시 사라져 원래 한글을 볼 수 있다.
5. 📖 판을 탭하면 상세 시트가 열린다. 내용은 "세탁소 setakso 🔊 / 洗衣店 · 干洗和洗衣服务 / 이거 드라이클리닝 해 주세요"와 **비슷한 간판**(다른 세탁소 사진, 같은 생활 서비스의 '수선', '빨래방')이다.
6. "+ Add to deck"을 누르면 간판 크롭 이미지와 함께 My Street 덱에 저장된다. 다음 회차에 방금 본 간판 사진 카드가 나온다.

### 3.4 시나리오 S3: 퀴즈 모드 (P3)

1. Daniel이 Camera 탭에서 Quiz 토글을 켠다.
2. 퀴즈 모드에서는 번역을 덮지 않는다. 학습 간판 위에만 "?" 배지가 붙는다. 탭하면 "What kind of shop?" 4지선다가 나온다. 예: Pharmacy / Snack bar / Real estate / Laundry.
3. 답을 고르면 정답과 오답이 표시되고, 뜻과 한 문장이 공개된다.
4. 틀린 간판을 덱에 추가하면 그 카드가 **다음 회차 맨 앞**에 놓인다.

### 3.5 시나리오 S4: 사전에 없는 간판

1. 사전에 없는 간판(예: "루나헤어")도 기계 번역으로 덮어써진다("Luna Hair").
2. 판을 탭하면 간단 시트가 열린다. 내용: 원문 "루나헤어", 기계 번역, "Machine translation · powered by Google Translate" 표기, 🔊(기기 음성), "Not in our dictionary yet", **비슷한 간판**(번역 단어 "Hair"가 겹치는 `miyongsil`(미용실, Hair salon)처럼 글자나 번역 단어가 겹치는 사전 항목. 없으면 숨김), "Save for later".
3. "Save for later"는 인식 텍스트, 기계 번역, 크롭 이미지를 **미등록 간판 목록**(로컬)에 저장한다.
4. 이후 콘텐츠 팩이 갱신되면 미등록 목록을 자동으로 다시 매칭한다. 매칭되면 알림 배지와 함께 덱에 추가할 수 있게 된다.
5. 번역 모델을 아직 받지 않았으면(첫 실행이 오프라인 등) 사전에 매칭된 줄만 덮어쓰고, 화면 위에 "Download translation (≈30MB)" 배너를 띄운다.

---

## 4. 기능 요구사항 (FR)

우선순위는 **M**(MVP 필수), **S**(MVP 권장, 일정이 밀리면 뒤로 미룸), **L**(이후 버전)로 표기한다. 수용 기준(AC)은 12장에서 FR과 연결한다.

### 4.1 FR-SWIPE: 스와이프 학습

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-SWIPE-00 | **앱을 열면 Learn 탭의 현재 회차 스와이프가 바로 시작된다.** 별도의 홈·시작 버튼을 두지 않는다. 진행 중인 회차가 없으면 노선도를 보여준다. 학습할 카드가 없으면 노선도 버튼에 "All caught up for now"를 표시하고 카메라로 가는 길을 둔다 | M |
| FR-SWIPE-01 | 카드 앞면은 간판 사진을 카드 전체에 꽉 채워 보여준다(배너형 사진은 흐린 배경 위에 전체 표시). 학습 키워드 강조 박스, 카테고리 칩, 질문을 표시한다. 질문은 카테고리별로 다르다: 가게·시설(음식, 의료, 서비스, 체인) → "What kind of place is this?", 표지(교통·공항, 안내) → "What does this sign mean?" | M |
| FR-SWIPE-02 | 카드를 탭하면 3D 플립(약 300ms)으로 뒷면을 보여준다. **뒷면 원칙(사용자 확정): 정답, 발음, 그 장소에서 쓰는 예문만 둔다.** 정답 = 키워드(한글) + 짧은 이름(label). 발음 = 로마자 + 🔊, 표기와 소리가 다르면 실제 발음("Written 약국, said [약꾹]"). 예문 = 한국어 + 번역 + ▶. 설명(meaning)은 뒷면에 두지 않고 상세 시트(카메라·덱)에만 손글씨 메모로 보인다. 가독성을 우선하고 장식은 글자와 겹치지 않게 한다 | M |
| FR-SWIPE-03 | 카드는 드래그하는 손가락을 따라 움직이고, 가로 이동량에 비례해 최대 ±15° 기운다 | M |
| FR-SWIPE-04 | 드래그 방향에 따라 도장을 표시한다. 오른쪽은 초록 "GOT IT", 왼쪽은 주황 "AGAIN"이다. 불투명도는 이동 거리에 비례한다. 색맹 사용자를 위해 **글자와 아이콘(✓/✕)**을 함께 쓴다 | M |
| FR-SWIPE-05 | 가로 이동이 화면 폭의 30% 이상이거나 플링 속도가 임계값(기본 800 dp/s) 이상이면 카드가 화면 밖으로 날아가고 짧은 햅틱이 울린다. 그 미만이면 스프링 애니메이션으로 원위치한다 | M |
| FR-SWIPE-06 | 다음 카드는 95% 크기로 뒤에 깔려 있다가, 위 카드가 날아가면 100%로 커지며 올라온다. 뒤 카드의 이미지는 미리 불러둔다(프리로드 2장) | M |
| FR-SWIPE-07 | **뒷면 상태**에서 오른쪽으로 밀면 Good, 왼쪽으로 밀면 Again으로 채점한다 | M |
| FR-SWIPE-08 | **앞면 상태**에서 오른쪽으로 밀면 바로 Good으로 채점하고 넘긴다 | M |
| FR-SWIPE-09 | **앞면 상태**에서 왼쪽으로 밀면 Again으로 채점하되, 카드를 넘기지 않고 원위치시킨 뒤 자동으로 뒤집어 답을 보여준다. 이후 어느 방향으로 밀어도 "넘기기"로만 처리하고(채점은 Again 그대로), 도장은 "NEXT"로 표시한다 | M |
| FR-SWIPE-10 | 하단에 ✕(Again) / ↺(되돌리기) / ✓(Good) 버튼을 둔다. 버튼으로 채점해도 같은 날아가는 애니메이션이 나온다 | M |
| FR-SWIPE-11 | 되돌리기는 직전 채점을 취소한다. 카드 상태와 SRS 상태를 채점 전으로 복원하고 마지막 복습 기록을 지운다. 회차 안에서 연속 최대 20회까지 가능하다 | M |
| FR-SWIPE-12 | 위로 스와이프는 쓰지 않는다. 세로 드래그는 무시하거나 원위치한다 | M |
| FR-SWIPE-13 | 카드 **우상단에 ☆ 버튼**을 둔다. 탭하면 노란색으로 채워진 ★로 바뀌는 토글이다(짧은 스케일 애니메이션). 즐겨찾기는 플립·스와이프·채점과 독립적으로 동작하고, 앞면과 뒷면 양쪽에 보인다. 버튼 영역을 탭하면 플립되지 않는다 | M |
| FR-SWIPE-14 | 카드에 이미지가 여러 장 연결돼 있으면 출제할 때마다 바꿔 보여준다. 사용자 사진이 있으면 우선한다 | S |
| FR-SWIPE-15 | 발음 자동 재생 설정이 켜져 있으면 뒷면이 보일 때 키워드를 읽어준다(기본 꺼짐) | S |

### 4.2 FR-SRS: 간격 반복과 회차

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-SRS-01 | 스케줄링은 FSRS로 한다. Again은 FSRS Again, Good은 FSRS Good에 대응한다. 알고리즘은 `ReviewScheduler` 포트 뒤에 두어 바꿀 수 있게 한다 | M |
| FR-SRS-02 | 학습은 **회차 단위(카드 10장 고정)**로 한다(K9). 회차 카드는 이 순서로 채운다: ① 퀴즈 오답 후 추가한 카드 ② 현재 정거장의 새 지역 카드 ③ 만기 복습(due ≤ 지금, 오래된 순) ④ 이미 지나온 정거장의 새 지역 카드 ⑤ 정거장이 없는 일반 새 카드. 10장이 안 되면 이미 본 카드 중 만기가 가까운 순으로 채운다(조기 복습). 하루 새 카드 수 설정은 두지 않는다 | M |
| FR-SRS-03 | 회차 안에서 Again을 받은 카드는 남은 큐의 3~5번째 뒤(남은 카드가 적으면 맨 뒤)에 다시 넣는다. 같은 회차에서 Good을 받을 때까지 반복한다 | M |
| FR-SRS-04 | 퀴즈에서 틀린 뒤 덱에 추가한 카드는 다음 회차 맨 앞에 둔다(FR-SRS-02 ①) | M |
| FR-SRS-05 | 회차가 끝나면 도착 화면을 보여준다(FR-ROUTE-04). 내용: 처음에 맞힌 수 / 10, 별, 정거장 소개, 다음 정거장 | M |
| FR-SRS-06 | 모든 채점은 복습 기록(ReviewLog)으로 추가 전용(append-only) 저장한다. SRS 상태는 기록으로부터 다시 계산할 수 있어야 한다(동기화 충돌 대비) | M |
| FR-SRS-07 | 회차 도중 앱을 떠나도 진행 상태를 보존하고, 돌아오면 이어서 한다 | S |
| FR-SRS-08 | 회차 티켓의 ⚙에서 학습 범위를 고를 수 있다: 전체, 여행 필수(교통·안내 카테고리), ★ 즐겨찾기, My Street. 바꾸면 새 회차를 다시 만든다 | S |

### 4.2a FR-ROUTE: 여행 노선 (v0.7)

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-ROUTE-01 | 정거장은 40곳이고 순서가 고정이다: 인천 2 → 서울 18 → 경기 3 → 강원 3 → 안동·전주·경주 4 → 부산 6 → 여수 1 → 제주 3. 정거장마다 id, 지역, 이름(ko·en·zh), 한 줄 태그, 한두 문장 소개, 도시, 선화 그림을 갖는다. 정거장 목록은 콘텐츠 팩에 둔다 | M |
| FR-ROUTE-02 | 회차 하나 = 현재 정거장 하나. 회차 티켓 상단에 회차 번호(01, 02…)와 목적지, 10칸 진행선이 있고, 한 장 넘길 때마다 비행기가 한 칸 이동한다 | M |
| FR-ROUTE-03 | 별 = 처음 채점의 Good 수로 정한다: 10/10 → ★★★, 8~9 → ★★, 그 밖 → ★. 정거장마다 **최고 별**만 저장한다 | M |
| FR-ROUTE-04 | 도착 화면: 정거장 그림, 번호·도시, 이름, 태그, 소개, 처음에 맞힌 수, 별, 다음 정거장 미리보기, 버튼 2개("Retry for ★★★"(별 3개면 "Fly again") = 같은 카드로 다시, "Next flight" = 노선도로) | M |
| FR-ROUTE-05 | "Next flight"를 누르면 현재 정거장이 다음으로 바뀐다. "Retry"는 정거장을 바꾸지 않는다 | M |
| FR-ROUTE-06 | 노선도: 정거장이 지그재그로 이어진 경로, 지역 구분선, 지난 정거장(✓와 최고 별), 현재 정거장(비행기 배지, "Next flight"), 앞 정거장(잠김). 위쪽에 "Cleared n / 40"과 별 합계, 아래에 다음 회차 버튼("Fly to …" / 진행 중이면 "Back to …") | M |
| FR-ROUTE-07 | 정거장마다 지역 카드 3장을 둔다(SignEntry의 `stop`). 지역 카드도 일반 카드와 같은 SRS를 쓴다 | M |
| FR-ROUTE-08 | 40곳을 모두 지나면 처음 정거장으로 돌아간다. 2바퀴째 규칙(별 초기화 여부, 표시)은 미정(O-13) | S |
| FR-ROUTE-09 | 노선 진행(현재 정거장, 정거장별 최고 별, 회차 번호)은 로컬 DB에 저장하고 백업에 포함한다. v1.1 동기화 대상에도 넣는다 | M |

### 4.3 FR-CAM: 카메라 인식

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-CAM-01 | 카메라 권한이 없으면 이유를 설명하는 화면을 먼저 보여주고 권한을 요청한다. 거부되면 설정으로 가는 경로를 안내한다 | M |
| FR-CAM-02 | 카메라 프리뷰 프레임을 샘플링해 ML Kit 한국어 텍스트 인식에 넣는다. 처리 중에는 새 프레임을 버리고 최신 프레임만 처리한다(백프레셔) | M |
| FR-CAM-03 | 인식된 텍스트를 **줄(line) 단위**로 프레임 사이에서 추적한다. 기준: 박스 IoU ≥ 0.5이고 정규화 텍스트가 같거나 자모 편집거리 1 이내 | M |
| FR-CAM-04 | 같은 줄이 안정 시간(기본 0.4초, 설정 0.2 / 0.4 / 0.8초) 이상 유지되면 안정으로 판정하고 `MeaningResolver`(사전)와 `TextTranslator`(기계 번역)를 호출한다 | M |
| FR-CAM-05 | 같은 텍스트의 풀이·번역 결과는 캐시해 다시 호출하지 않는다(세션 LRU) | M |
| FR-CAM-06 | 한 화면에 덮어쓰는 줄은 최대 10개이다. 점수(박스 넓이 × 화면 중앙과의 가까움)가 높은 순으로 고르고, 사전에 매칭된 줄을 먼저 넣는다. 한글이 없는 줄(숫자·라틴만)과 글자 높이가 화면 높이의 2.5% 미만인 줄은 번역하지 않는다 | M |
| FR-CAM-07 | 플래시 토글과 일시정지(프레임 고정) 버튼을 둔다. 일시정지 상태에서도 판 탭과 덱 추가가 된다. 일시정지하면 그 프레임의 한글 줄을 10개 제한 없이 모두 덮어쓴다 | S |
| FR-CAM-08 | 2분 동안 아무 조작이 없으면 인식을 멈추고 "탭해서 재개" 화면을 띄운다(배터리 보호) | S |

### 4.4 FR-OVERLAY: 번역 덮어쓰기

아이폰 번역 앱의 카메라 화면처럼 **한글이 있던 자리에 번역문이 바로 보이게** 한다. 말풍선은 쓰지 않는다(v0.6).

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-OVERLAY-01 | 이미지 좌표의 줄 박스(기울기 포함 네 꼭짓점)를 프리뷰 화면 좌표로 바꾼다(회전·크롭·종횡비 보정). 판은 그 줄을 정확히 덮고, 줄이 기울어 있으면 같은 각도로 기울인다 | M |
| FR-OVERLAY-02 | 판 색: 줄 박스 바로 바깥 테두리 픽셀의 대표색(중앙값)으로 칠한다. 글자 색은 판 색과 대비 4.5:1 이상인 색(검정 계열 또는 흰색 계열)으로 정한다 | M |
| FR-OVERLAY-03 | 글자 크기: 판 높이의 약 75%에서 시작해, 번역문이 판 폭을 넘으면 줄인다. 최소 크기(11sp)에서도 넘치면 판을 오른쪽·아래로 늘리고 최대 2줄로 쓴다(그래도 넘치면 말줄임) | M |
| FR-OVERLAY-04 | 판에 쓰는 글: 사전 매칭이 **정확·별칭 일치**이면 사전 label, **부분 포함**(상호 + 키워드, 예: "행복분식")이면 줄 전체의 기계 번역(예: "Happy Snack Bar")을 쓴다. 기계 번역을 쓸 수 없으면 "행복 · Snack bar"처럼 원문 나머지 + label로 쓴다 | M |
| FR-OVERLAY-05 | 학습 간판(사전 매칭) 판에는 카테고리 색 밑줄과 작은 📖 표시를 붙인다. 색만으로 구분하지 않는다(NFR-A11Y-02) | M |
| FR-OVERLAY-06 | 판을 탭하면 시트를 연다. 학습 간판 → 상세 시트(뒷면 정보 전체, 원문 → 키워드 표시, 🔊, ☆, "+ Add to deck"/"In deck ✓", 비슷한 간판). 기계 번역 → 간단 시트(원문, 기계 번역, 출처 표기, 🔊 기기 음성, "Not in our dictionary yet", 비슷한 간판, "Save for later")(S4) | M |
| FR-OVERLAY-07 | 줄이 움직이면 판이 부드럽게 따라간다(보간). 추적을 잃고 1초가 지나면 페이드아웃한다. 번역문이 바뀔 때(OCR 흔들림)는 다수결로 확정된 텍스트만 반영해 깜빡임을 막는다 | M |
| FR-OVERLAY-08 | "원문" 버튼: 누르고 있는 동안(또는 토글) 모든 판을 숨겨 원래 한글을 보여준다. 학습 앱이므로 한글을 다시 볼 수 있어야 한다 | M |
| FR-OVERLAY-09 | 카메라 화면 하단 구석에 기계 번역 출처 표기("powered by Google Translate")를 상시 표시한다(번역 판이 하나라도 있을 때) | M |

### 4.5 FR-DECK: 덱

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-DECK-01 | 기본 덱은 사전 카테고리별로 만든다. 카테고리는 6개다: **교통·공항**(transit), **안내 표지**(info), 음식(food), 의료(medical), 생활 서비스(services, 쇼핑·환전·숙박 포함), 체인점(chain). 카테고리 색은 서울 지하철 노선색을 따른다 | M |
| FR-DECK-02 | "My Street" 덱에는 카메라에서 추가한 카드가 모인다 | M |
| FR-DECK-03 | 카메라에서 덱에 추가하면 크롭 이미지(긴 변 1024px, JPEG 품질 80, 약 120KB 이하)를 앱 내부 저장소에 저장하고 `ImageAsset(source=user)`로 등록해 카드에 연결한다 | M |
| FR-DECK-04 | 이미 덱에 있는 SignEntry를 다시 추가하면 새 카드를 만들지 않고 이미지만 추가한다. SRS 상태는 유지하고 "Photo added" 토스트를 띄운다 | M |
| FR-DECK-05 | ★ 즐겨찾기 모아보기 필터를 둔다 | M |
| FR-DECK-06 | 카드를 덱에서 빼면 학습 큐에서 빠진다. 복습 기록은 보존하고, 다시 추가하면 복원한다 | S |
| FR-DECK-07 | 미등록 간판 목록에서 항목을 보고 삭제할 수 있다. 콘텐츠 팩이 갱신되면 다시 매칭한다(S4) | S |

### 4.6 FR-QUIZ: 퀴즈 모드

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-QUIZ-01 | Camera 화면에 Quiz 토글을 둔다. 켜져 있으면 번역 덮어쓰기를 끄고, 안정된 학습 간판 위에만 "?" 배지를 표시한다. 사전에 없는 줄에는 아무것도 표시하지 않는다 | M |
| FR-QUIZ-02 | "?"를 탭하면 4지선다를 낸다. 보기는 정답 항목의 짧은 이름(label) 1개와, 다른 카테고리 항목의 label 3개다(label이 서로 겹치지 않게). 보기 순서는 `RandomSource` 포트로 섞는다 | M |
| FR-QUIZ-03 | 답을 고르면 정답과 오답을 색과 아이콘으로 보여주고, 뜻과 한 문장을 공개한다 | M |
| FR-QUIZ-04 | 퀴즈 결과는 SRS 스케줄에 반영하지 않고 통계로만 저장한다. 덱에 없는 간판을 틀린 뒤 추가하면 FR-SRS-04에 따라 다음 회차 맨 앞에 둔다 | M |

### 4.7 FR-DICT: 사전과 풀이

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-DICT-01 | `MeaningResolver`는 **체인 구조**로 만든다. MVP는 `LocalDictionaryResolver` 하나다. v1.2에서는 `CachedResolver → LocalDictionaryResolver → RemoteLlmResolver` 순으로 이어 붙인다 | M |
| FR-DICT-02 | 텍스트 정규화: 유니코드 NFC, 공백·기호 제거. 브랜드 별칭(예: "GS25", "CU")은 라틴 문자와 숫자를 유지한 원문으로 먼저 대조하고, 그다음 라틴 문자와 숫자를 지운 한글 텍스트로 업종 키워드를 대조한다 | M |
| FR-DICT-03 | 매칭 순서는 ① 정확 일치 → ② 별칭 일치 → ③ 부분 포함 최장 일치(Aho-Corasick) → ④ 자모 단위 편집거리 1 이내(키워드 3음절 이상만)이다. 먼저 걸린 결과를 쓴다 | M |
| FR-DICT-04 | 한 텍스트에서 여러 키워드가 걸리면 매치 유형 우선순위(브랜드 > 업종 키워드 > 일반)와 길이로 하나를 고른다. 예: "OO약국 한의원"처럼 복수 업종이면 가장 긴 것 | M |
| FR-DICT-05 | 풀이 결과에는 `source`(curated / llm / user)와 `reviewStatus`(reviewed / unreviewed)를 붙인다. UI는 `llm`이고 `unreviewed`인 결과에 "AI" 배지를 표시한다(v1.2) | M (필드) / L (배지) |
| FR-DICT-06 | MVP 사전은 약 200항목에 **정거장별 지역 카드 120장**(40곳 × 3)을 더한다. **교통·공항 표지 약 40개**(출구, 나가는 곳, 갈아타는 곳, 타는 곳, 입국장, 출발·도착, 수하물 찾는 곳, 교통카드 충전 등), **안내 표지 약 20개**(화장실, 비상구, 24시, 영업중, 당기세요·미세요, 관광경찰 등), 업종 키워드 약 100개, 대형 프랜차이즈 약 40개. 항목마다 뜻과 한 문장 번역을 en, zh-Hans로 갖춘다 | M |
| FR-DICT-07 | 오프라인 평가 세트(간판 텍스트 300개 이상과 기대 키워드)로 매칭 성공률을 자동 테스트한다 | M |

### 4.7a FR-MT: 온디바이스 기계 번역 (v0.6)

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-MT-01 | 사전에 없는 글자 줄은 `TextTranslator` 포트로 번역한다. MVP 어댑터는 ML Kit on-device Translation(ko → 앱 언어)이다. 프레임과 글자는 기기 밖으로 나가지 않는다 | M |
| FR-MT-02 | 번역 모델은 앱에 넣지 않고 처음 필요할 때 내려받는다(언어당 약 30MB, ko와 앱 언어 2개). Camera 탭 첫 진입 시 크기를 알리고 받는다. 데이터 절약이 켜져 있으면 Wi-Fi에서만 받는다 | M |
| FR-MT-03 | 모델이 없거나 받는 중이면 사전에 매칭된 줄만 덮어쓰고, 화면 위에 "Download translation (≈30MB)" 배너와 진행률을 보여준다. 카메라 기능은 막지 않는다 | M |
| FR-MT-04 | 기계 번역 결과는 정규화 텍스트 + 언어를 키로 캐시한다(메모리 LRU 500). 한 프레임에서 새로 번역하는 줄은 최대 10개이다 | M |
| FR-MT-05 | 기계 번역 결과는 학습 카드로 만들지 않는다. 사전 결과와 구분되게 시트에 "Machine translation" 표시를 한다 | M |
| FR-MT-06 | 앱 언어를 바꾸면 그 언어 모델이 없을 때 FR-MT-02 흐름을 다시 탄다. 쓰지 않는 언어 모델은 설정 → "Translation models"에서 지울 수 있다 | S |
| FR-MT-07 | Google 번역 출처 표기 규정을 따른다. 카메라 화면 표기(FR-OVERLAY-09), 간단 시트 표기, 스토어 설명과 도움말에 "Translation powered by Google Translate" 명시, 설정 → 크레딧에 고지 문구 | M |
| FR-MT-08 | 번역기는 포트 뒤에 두어 교체할 수 있게 한다(예: v1.2 서버 번역, 다른 온디바이스 엔진). zh-Hans는 ML Kit 안에서 영어를 거쳐 번역되므로 품질을 M2에서 평가한다(O-11) | M |

### 4.7b FR-SIMILAR: 비슷한 간판 (글자 기준, v0.6)

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-SIMILAR-01 | 상세 시트와 간단 시트에 "Similar signs" 가로 목록(최대 6개)을 둔다. 결과가 없으면 영역을 숨긴다 | M |
| FR-SIMILAR-02 | 후보 순서: ① 매칭된 항목 자신의 **다른 사진**(팩 이미지, 내 My Street 사진) ② 매칭된 항목의 `related`(큐레이션한 관련 항목) ③ 원문과 **2음절 조각(bigram)이 겹치는** 사전 항목 ④ 기계 번역문(en 기준)의 단어가 항목의 label·meaning(en)과 겹치는 항목 ⑤ 매칭된 항목과 **같은 카테고리**의 항목. 같은 항목은 한 번만 넣는다 | M |
| FR-SIMILAR-03 | 같은 입력에는 항상 같은 순서를 낸다(동점은 entryId 순). 계산은 기기 안에서, 네트워크 없이 한다 | M |
| FR-SIMILAR-04 | 목록 항목은 사진 썸네일, 키워드(한글), label이다. 탭하면 그 항목의 상세 시트로 바뀌고, 거기서 덱에 추가할 수 있다 | M |
| FR-SIMILAR-05 | 스와이프 카드 뒷면에는 넣지 않는다(뒷면 원칙: 정답, 발음, 예문만). Deck의 카드 상세에는 넣는다 | S |

### 4.8 FR-CONTENT: 콘텐츠 팩

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-CONTENT-01 | 앱에 콘텐츠 팩 v1(사전 전체 + **항목당 이미지 1장**)을 내장한다. 첫 실행부터 오프라인으로 동작한다. 추가 이미지는 원격 팩으로 받는다 | M |
| FR-CONTENT-02 | 앱 실행 시 하루 1회까지 Cloudflare에서 `manifest.json`을 확인한다. 더 높은 버전이 있고 `minAppVersion`을 충족하면 내려받는다 | M |
| FR-CONTENT-03 | 받은 파일은 SHA-256으로 검증한다. 전부 성공하면 원자적으로 교체하고, 실패하면 이전 팩을 유지한다 | M |
| FR-CONTENT-04 | 팩 교체 후에는 기존 카드와 복습 기록을 `entryId`로 유지한다. 삭제된 항목의 카드는 "보관됨" 상태가 되고, 학습 큐에서 빠진다 | M |
| FR-CONTENT-05 | 데이터 절약 설정이 켜져 있으면 이미지 다운로드를 Wi-Fi에서만 한다 | S |

### 4.9 FR-IMG: 이미지와 라이선스

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-IMG-01 | 모든 이미지는 `ImageAsset{source: cc / own / user, license, author, sourceUrl, attribution}`로 관리한다. license는 SPDX 식별자다(예: CC-BY-4.0, CC-BY-SA-4.0, CC0-1.0) | M |
| FR-IMG-02 | 배포하는 이미지(cc, own)는 상업적 이용이 가능한 라이선스만 쓴다. NC·ND 라이선스는 콘텐츠 빌드 단계에서 거부한다 | M |
| FR-IMG-03 | 설정 → 저작자 표시 화면에서 cc 이미지의 저작자, 라이선스, 원본 링크를 보여준다. 카드 상세에도 작은 ⓘ 표기를 둔다 | M |
| FR-IMG-04 | 이미지마다 키워드 영역 좌표(정규화 0~1 박스)를 둘 수 있다. FR-SWIPE-01의 강조 박스에 쓴다 | S |
| FR-IMG-05 | 사용자 사진(user)은 기기 밖으로 보내지 않는다(MVP). 동기화는 v1.3 이후 opt-in으로 한다 | M |

### 4.10 FR-I18N: 다국어

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-I18N-01 | UI 문자열은 Flutter gen-l10n(ARB)으로 관리한다. 지원 로케일: en, zh-Hans | M |
| FR-I18N-02 | 앱 언어는 기기 언어를 따른다. 지원하지 않는 언어이면 en을 쓴다. 설정에서 앱 안에서 바로 바꿀 수 있다 | M |
| FR-I18N-03 | 사전 번역은 `translations: { "<BCP-47>": {...} }` 맵으로 둔다. 해당 로케일 번역이 없으면 en을 쓴다 | M |
| FR-I18N-04 | 로케일 추가 = ARB 파일 1개 + 콘텐츠 팩 번역 추가. 코드는 바꾸지 않는다(지원 로케일 목록은 설정값) | M |
| FR-I18N-05 | 학습 대상인 한국어(키워드, 한 문장)는 앱 언어와 상관없이 항상 표시한다 | M |

### 4.11 FR-BACKUP / FR-AUTH / FR-SYNC: 백업, 로그인, 동기화

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-BACKUP-01 | Android Auto Backup을 켠다. 백업 규칙(`dataExtractionRules`, `fullBackupContent`)으로 학습 DB와 설정은 포함하고, 콘텐츠 팩 캐시는 뺀다(다시 받을 수 있음) | M |
| FR-BACKUP-02 | Auto Backup은 25MB를 넘으면 백업 전체를 건너뛴다. 그래서 사용자 사진을 백업 포함 폴더와 제외 폴더로 나누고, 포함 폴더를 15MB 이하로 유지한다(넘으면 오래된 사진부터 제외 폴더로 옮김). 설정의 백업 상태에 포함·제외 사진 수를 표시한다 | M |
| FR-AUTH-01 | 선택적 로그인: Google(Android Credential Manager)로 ID 토큰을 받아 Worker에 보낸다. 로그인하지 않아도 모든 MVP 기능을 쓸 수 있다 | L (v1.1) |
| FR-AUTH-02 | Worker는 공급자의 JWKS로 ID 토큰(iss, aud, exp, 서명)을 검증하고, 자체 액세스 토큰(1시간)과 리프레시 토큰(30일, 회전)을 발급한다 | L (v1.1) |
| FR-AUTH-03 | 공급자는 `OidcProvider` 포트로 추상화한다. Kakao(OIDC)와 Apple은 어댑터만 추가해 지원한다. iOS를 출시하면 Apple 로그인이 필수다(App Store 가이드라인 4.8) | L |
| FR-AUTH-04 | 앱 안에서 계정 삭제를 제공하고, 웹에서도 삭제를 요청할 수 있는 링크를 둔다(Google Play 계정 삭제 정책) | L (v1.1, 로그인 도입 시 필수) |
| FR-SYNC-01 | 동기화 대상: 카드(덱 소속, 즐겨찾기, 보관 여부), 복습 기록, 설정 일부. 사용자 사진은 제외한다 | L (v1.1) |
| FR-SYNC-02 | 복습 기록은 클라이언트가 만든 UUID로 합집합 병합하고, SRS 상태는 기록에서 다시 계산한다. 카드 필드는 `updatedAt` 기준 최신 쓰기가 이긴다(LWW) | L (v1.1) |
| FR-SYNC-03 | 게스트로 쌓은 기록은 처음 로그인할 때 계정으로 올린다 | L (v1.1) |

### 4.12 FR-LLM: LLM 하이브리드 (v1.2)

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-LLM-01 | 사전에 없는 간판은 `RemoteLlmResolver`가 Worker `/v1/resolve`를 호출한다. API 키는 Worker 시크릿에만 둔다 | L |
| FR-LLM-02 | Worker는 정규화 텍스트를 키로 D1 `llm_cache`를 먼저 찾고, 없을 때만 LLM을 호출한다. 결과는 SignEntry와 같은 스키마(JSON 출력 강제)로 저장하고 `source=llm`, `reviewStatus=unreviewed`로 표시한다 | L |
| FR-LLM-03 | 하루 호출 예산(전체, 사용자별)을 넘으면 사전 결과만 반환한다. 앱은 S4처럼 처리한다 | L |
| FR-LLM-04 | 운영자가 검수한 LLM 결과는 다음 콘텐츠 팩에 curated로 승격한다 | L |

### 4.13 FR-VOICE: 음성 (3단계 대체)

한국어 발음은 같은 목소리(Typecast '시연', 모델 `ssfm-v30`)로 들려주는 것이 원칙이다. 상황에 따라 아래 순서로 대체한다.

| 단계 | 출처 | 언제 | 목소리 | 네트워크 | 도입 |
|---|---|---|---|---|---|
| 1 | 콘텐츠 팩에 들어 있는 **미리 만든 음성** | 사전 항목의 키워드와 한 문장 | 시연 | 불필요 | MVP |
| 2 | **Worker가 Typecast로 생성**한 음성(서버·기기 캐시 포함) | 팩에 없는 문장. 예: LLM 풀이 결과, 미등록 간판 원문 | 시연 | 필요 | v1.2 |
| 3 | **기기 내장 한국어 TTS** | 1·2단계가 불가능할 때(오프라인, 로그인 안 함, 한도 초과, 서버 오류) | 기기 목소리 | 불필요 | MVP |

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-VOICE-01 | 🔊와 자동 재생은 `SpeakText` 유스케이스 하나를 거친다. 유스케이스는 1 → 2 → 3단계 순서로 시도하고, 처음 성공한 단계의 소리를 재생한다 | M |
| FR-VOICE-02 | 콘텐츠 팩의 모든 SignEntry는 키워드 음성과 한 문장 음성을 갖는다. 콘텐츠 빌드 도구가 Typecast로 생성하고, 음성이 빠진 항목은 빌드에 실패한다 | M |
| FR-VOICE-03 | 음성은 텍스트·목소리·모델·출력 설정의 해시로 식별한다. 텍스트가 바뀐 항목만 다시 생성한다(크레딧 절약) | M |
| FR-VOICE-04 | 내장 팩에도 전 항목의 음성을 넣는다. 첫 실행부터 오프라인으로 시연 목소리가 나와야 한다 | M |
| FR-VOICE-05 | 2단계: 로그인한 사용자이고 온라인일 때만 Worker `/v1/tts`를 호출한다. 받은 음성은 기기 캐시(LRU, 20MB, 백업 제외)에 저장해 다시 재생할 때 네트워크를 쓰지 않는다 | L (v1.2) |
| FR-VOICE-06 | 2단계 요청이 1.5초 안에 응답하지 않거나 실패하면(429, 5xx, 네트워크 오류) 바로 3단계로 넘어간다. 사용자에게 오류를 보여주지 않는다 | L (v1.2) |
| FR-VOICE-07 | 3단계로 재생할 때는 🔊 옆에 작은 "device voice" 표시를 1회 보여준다(목소리가 달라진 이유를 알림) | S |
| FR-VOICE-08 | 3단계에서 기기에 한국어 음성도 없으면 🔊를 비활성화하고 음성 설치 방법을 안내한다(FR-SET-02) | M |
| FR-VOICE-09 | 재생 중 다른 🔊를 누르면 이전 소리를 멈추고 새 소리를 재생한다. 학습 화면을 떠나면 재생을 멈춘다 | M |
| FR-VOICE-10 | 설정 → 크레딧에 "Korean voice by Typecast AI (voice: 시연)"를 표기한다. 상업적 이용·표기 조건은 Typecast 약관을 따른다(O-09) | M |

### 4.14 FR-SET: 설정과 기타

| ID | 요구사항 | 우선 |
|---|---|---|
| FR-SET-01 | 설정 항목: 언어, 화면 테마(라이트 / 다크 / 기기 설정에 맞춤, 기본 = 기기 설정에 맞춤, 바꾸면 즉시 적용·앱을 다시 켜도 유지), 발음 자동 재생, 안정 시간(0.2 / 0.4 / 0.8초), 번역 모델 관리, 데이터 절약, 백업 상태, 저작자 표시, 개인정보처리방침, 오픈소스 라이선스, 통계 내보내기(JSON) | M |
| FR-SET-02 | 음성 1·2단계를 쓸 수 없고 기기에 한국어 TTS 음성도 없으면 🔊를 비활성화하고 음성 설치 방법을 안내한다(FR-VOICE-08) | M |
| FR-SET-03 | 첫 실행 온보딩은 3장 이내다. 내용: 앱 소개, 언어 확인, 카메라는 나중에 요청한다는 안내 | S |

---

## 5. 비기능 요구사항 (NFR)

| ID | 분류 | 요구사항 |
|---|---|---|
| NFR-PERF-01 | 성능 | 줄 안정 판정 후 판 표시까지 p90 1.0초 이하(사전·기계 번역 모두, 모델 로드 후, 중급 기기 예: 2022년 이후 출시된 갤럭시 A5x급). 한 프레임 번역 10줄 처리 p90 300ms 이하 |
| NFR-PERF-02 | 성능 | 스와이프 애니메이션 60fps 유지(프레임 드롭 5% 이하) |
| NFR-PERF-03 | 성능 | 콜드 스타트에서 Learn 화면까지 2초 이하 |
| NFR-PERF-04 | 성능 | OCR 처리량은 초당 5회 이상. 프레임 해상도를 낮춰(긴 변 약 1280px) 처리한다 |
| NFR-PERF-05 | 성능 | 🔊를 누른 뒤 소리가 나기까지: 1단계 p90 150ms 이하, 2단계(캐시 없음) p90 1.5초 이하, 3단계 p90 500ms 이하 |
| NFR-OFF-01 | 오프라인 | 학습, 카메라 풀이(사전), 덱, 퀴즈, 비슷한 간판, 사전 항목 발음(1단계)은 네트워크 없이 100% 동작한다. 기계 번역은 모델을 한 번 받은 뒤부터 오프라인으로 동작한다. 네트워크는 콘텐츠 팩 갱신과 번역 모델 다운로드에만 쓴다(MVP) |
| NFR-PRIV-01 | 프라이버시 | 카메라 프레임은 기기 밖으로 보내지 않는다 |
| NFR-PRIV-02 | 프라이버시 | MVP는 우리 서버로 개인 데이터를 수집하지 않는다. 앱이 직접 하는 네트워크 호출은 콘텐츠 팩 요청뿐이다. 단, 포함한 **ML Kit SDK가 Google과 통신한다**: 번역 모델 다운로드, 그리고 진단·사용 분석용 기기 정보·앱 정보·성능 지표 전송(HTTPS, Google 안내상 제3자 공유 없음). 카메라 프레임과 번역할 글자는 기기 밖으로 보내지 않는다 |
| NFR-PRIV-03 | 프라이버시 | 사용자 사진은 앱 내부 저장소에 둔다. 기기 갤러리에 쓰지 않는다 |
| NFR-SEC-01 | 보안 | 모든 통신은 HTTPS. 앱에 비밀 키를 넣지 않는다. **Typecast API 키는 콘텐츠 빌드 환경(로컬)과 Worker 시크릿에만 둔다** |
| NFR-A11Y-01 | 접근성 | 모든 스와이프 동작에 같은 기능의 버튼이 있다. TalkBack 레이블을 단다. 시스템 글꼴 200%에서 레이아웃이 깨지지 않는다 |
| NFR-A11Y-02 | 접근성 | 색만으로 의미를 전달하지 않는다(도장, 퀴즈 정답에 아이콘과 글자를 함께 씀). 텍스트 대비 4.5:1 이상(라이트·다크 테마 모두) |
| NFR-THEME-01 | 테마 | 기본은 기기의 라이트/다크 설정을 따르고, 설정에서 라이트 또는 다크로 고정할 수 있다(FR-SET-01, K10). 다크 모드에서도 카드·시트·패널은 D1 밤 종이(남색), 사진과 카메라 화면은 그대로 |
| NFR-SIZE-01 | 크기 | 설치 크기 목표 60MB 이하(번역 모델은 설치 후 내려받으므로 제외, 기기 저장 공간 약 60MB 추가). ML Kit 한국어 모델은 번들 방식이나 Google Play 서비스 다운로드 방식 중 M2에서 측정해 정한다. 내장 음성은 AAC 모노 48kbps로 줄여 사전 200 + 지역 카드 120 = 320항목 × 2 = 640클립 기준 약 6.4MB 이하로 한다 |
| NFR-COST-01 | 비용 | 운영비는 0원을 목표로 한다. Cloudflare는 무료 플랜 한도 안에서 쓰고 R2는 쓰지 않는다. 예외는 Play 개발자 등록비(1회 $25), Typecast API 요금(팩 빌드 때 1회 생성 + v1.2 서버 생성, 월 예산 상한), v1.2 LLM 비용(예산 상한 설정)뿐이다 |
| NFR-COMPAT-01 | 호환성 | minSdk 26(Android 8.0). targetSdk는 출시 시점 Google Play 요구 수준(2026년 신규 앱은 API 36으로 예상, 출시 전 재확인) |
| NFR-QUAL-01 | 품질 | 도메인과 애플리케이션 계층의 테스트 커버리지 90% 이상. 테스트를 먼저 쓴다(TDD) |
| NFR-BATT-01 | 배터리 | 카메라 화면 30분 연속 사용 시 배터리 소모가 같은 기기의 기본 카메라 미리보기 대비 1.5배 이하. 번역은 안정된 줄에만, 캐시 우선으로 한다 |
| NFR-MAINT-01 | 유지보수 | 외부 기술(OCR 엔진, 번역 엔진, DB, TTS 공급자·목소리, 로그인 공급자, LLM)을 바꿔도 도메인과 애플리케이션 코드는 바뀌지 않는다 |

---

## 6. 시스템 구조

### 6.1 원칙

- **경량 헥사고날**: Domain(순수 모델과 규칙) ← Application(유스케이스 + 포트) ← Adapters(ML Kit, SQLite, TTS, HTTP, Flutter UI). 의존은 항상 안쪽으로만 향한다. 계층은 이 3개만 둔다.
- **의존성 주입**: 유스케이스는 포트만 안다. 구현체는 조립 지점(`lib/bootstrap.dart`) 한 곳에서 만들어 주입한다. UI는 Riverpod 프로바이더로 유스케이스를 받는다. 테스트에서는 프로바이더를 가짜로 덮어쓴다.
- **테스트 가능성**: 시간(`Clock`), ID(`IdGenerator`), 난수(`RandomSource`), 네트워크, OCR을 포트로 빼서 가짜로 바꿀 수 있게 한다. 포트마다 인메모리 어댑터와 계약 테스트를 둔다.
- **변경 주기로 나누기**: 자주 바뀌는 사전과 이미지(콘텐츠 팩)는 앱 코드와 분리해 따로 배포한다.

### 6.2 구성도

```
┌──────────────────────────── Flutter App (Android) ────────────────────────────┐
│                                                                                │
│  Adapters (UI)            Application                      Domain              │
│  ┌──────────────┐        ┌─────────────────────────┐      ┌─────────────────┐  │
│  │ Learn 화면    │──────▶│ StartRound / FinishRound│─────▶│ SignEntry       │  │
│  │ Camera 화면   │        │ GradeCard / UndoGrade   │      │ Card, ReviewLog │  │
│  │ Deck 화면     │        │ ToggleFavorite          │      │ Round, Trip     │  │
│  │ Settings     │        │ ResolveSignText         │      │ (재삽입 규칙)     │  │
│  └──────────────┘        │ StableLineTracker       │      │ SignMatcher     │  │
│                          │ BuildTranslationOverlay │      │ (정규화·매칭)     │  │
│                          │ FindSimilarSigns        │      │ LinePicker      │  │
│                          │ AddSignToDeck           │      │ PlateStyle      │  │
│                          │ AnswerQuiz              │      │ SimilarSigns    │  │
│                          │ SyncContentPack         │      └─────────────────┘  │
│                          │ SaveUnknown / Rematch   │                           │
│                          └───────────┬─────────────┘                           │
│                                      │ ports                                   │
│  Adapters (infra)                    ▼                                         │
│  ┌──────────────────────────────────────────────────────────────────────────┐  │
│  │ MlKitSignTextRecognizer · MlKitTextTranslator · DriftStudyRepository     │  │
│  │ HttpContentPackSource · FileImageStore · FsrsReviewScheduler             │  │
│  │ PackAudioSource · DeviceTts(flutter_tts) · JustAudioPlayer               │  │
│  │ SystemClock · UuidGenerator · DartRandom                                 │  │
│  │ (v1.1) GoogleOidcProvider · HttpSyncGateway                              │  │
│  │ (v1.2) HttpLlmResolver · HttpSpeechGateway · FileSpeechCache             │  │
│  └──────────────────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────┬────────────────────────────────────────┘
                                        │ HTTPS
┌───────────────────────────────────────▼────────────────────────────────────────┐
│ Cloudflare (무료 플랜)                                                          │
│  Workers Static Assets : /packs/manifest.json, /packs/v{n}/…(사전, 이미지, 음성)  │
│                          /privacy, /delete-account(정책 페이지)                    │
│  (v1.1) Worker API + D1 : /v1/auth/*, /v1/sync, /v1/account                      │
│  (v1.2) Worker API + D1 : /v1/resolve → llm_cache → LLM API                      │
│  (v1.2) Worker API + KV : /v1/tts → tts 캐시(KV) → Typecast API(시연)            │
└────────────────────────────────────────────────────────────────────────────────┘
```

### 6.3 포트와 어댑터

| 포트 | 역할 | MVP 어댑터 | 테스트 어댑터 | 관련 FR |
|---|---|---|---|---|
| `SignTextRecognizer` | 프레임 → 텍스트 블록(텍스트, 박스, 신뢰도) | ML Kit 한국어 | 고정 결과 재생기 | CAM-02 |
| `MeaningResolver` | 정규화 텍스트 → 풀이 결과 또는 없음 | `LocalDictionaryResolver`(체인) | 인메모리 | DICT-01 |
| `TextTranslator` | (한국어 텍스트, 대상 언어) → 번역문. 모델 상태 조회·다운로드 | ML Kit on-device Translation | 고정 표 번역기 | MT-01~06 |
| `DictionaryRepository` | SignEntry 조회, 매칭 색인 | 활성 팩 `entries.json`을 메모리로 올림(DB에 넣지 않음, DESIGN 6.3) | 인메모리 | DICT-03, CONTENT-04 |
| `ContentPackSource` | manifest와 팩 파일 가져오기 | HTTP(Cloudflare) + 내장 에셋 | 가짜 서버 | CONTENT-01~03 |
| `ImageStore` | 이미지 저장과 읽기, ImageAsset 메타 | 앱 내부 파일 + Drift | 인메모리 | DECK-03, IMG-01 |
| `StudyRepository` | 카드, 복습 기록, 회차 상태, 노선 진행, 즐겨찾기 | Drift | 인메모리 | SRS-06, SWIPE-11·13 |
| `ReviewScheduler` | (상태, 채점, 시각) → 다음 상태 | FSRS | 고정 간격 가짜 | SRS-01 |
| `SpeechSource` | 음성 클립 찾기(체인의 한 단계) | `PackAudioSource`(1단계), (v1.2) `CachedRemoteSpeechSource`(2단계) | 고정 응답 가짜 | VOICE-01~06 |
| `AudioPlayer` | 클립 재생·정지 | just_audio | 기록용 가짜 | VOICE-01·09 |
| `DeviceTts` | 기기 내장 TTS(3단계), 사용 가능 여부 | flutter_tts | 기록용 가짜 | VOICE-07·08, SET-02 |
| `Connectivity` | 온라인 여부 | connectivity_plus | 토글 가짜 | VOICE-05 |
| `Clock` / `IdGenerator` / `RandomSource` | 시간, ID, 난수 | 시스템 | 고정값 | 전반 |
| `OidcProvider` | ID 토큰 얻기 | (v1.1) Google | 가짜 토큰 | AUTH-01·03 |
| `SyncGateway` | 변경분 올리기와 내려받기 | (v1.1) HTTP | 인메모리 서버 | SYNC-01~03 |

### 6.4 확장 지점

| 확장 | 바꾸는 곳 | 바뀌지 않는 곳 |
|---|---|---|
| LLM 하이브리드 | `MeaningResolver` 체인에 `RemoteLlmResolver` 추가, Worker `/v1/resolve` | 도메인, 카메라 덮어쓰기 UI(`source` 필드는 이미 있음) |
| 번역 엔진 교체 | `TextTranslator` 어댑터 1개 | 덮어쓰기 규칙, 비슷한 간판, UI |
| 이미지 모양 기준 비슷한 간판(검토) | `FindSimilarSigns`에 후보 공급자 추가 | 시트 UI, 정렬 규칙의 앞 단계 |
| 목소리·TTS 공급자 교체 | 콘텐츠 빌드의 음성 생성 설정, Worker `/v1/tts` 어댑터 | `SpeakText` 유스케이스, UI(음성 해시가 바뀌어 다시 생성됨) |
| 로그인 공급자 추가 | `OidcProvider` 어댑터 1개, Worker 검증기 설정 1개 | 동기화 로직, 도메인 |
| 언어 추가 | ARB 파일 1개, 콘텐츠 팩 번역, 지원 로케일 설정 | 코드 |
| 이미지 출처 추가 | 콘텐츠 빌드 스크립트(cc/own), `ImageStore`(user) | 카드와 학습 로직 |
| OCR 엔진 교체 | `SignTextRecognizer` 어댑터 | 안정 판정, 매칭, 덮어쓰기 |
| SRS 알고리즘 교체 | `ReviewScheduler` 어댑터(복습 기록으로 재계산) | 회차, UI |
| iOS 출시 | 플랫폼 설정, Apple `OidcProvider`, 권한 문구 | 도메인, 애플리케이션 |

### 6.5 기술 선택 (후보는 M0에서 확정)

| 영역 | 선택 | 이유 |
|---|---|---|
| OCR | google_mlkit_text_recognition (Korean script) | 온디바이스, 무료, 한국어 지원 |
| 기계 번역 | google_mlkit_translation | 온디바이스, 무료, 한국어·영어·중국어 지원, 모델은 설치 후 다운로드(언어당 약 30MB) |
| 카메라 | camera | 프레임 스트림을 ML Kit 입력으로 쓸 수 있음 |
| 로컬 DB | drift (SQLite) | 타입 안전 쿼리, 마이그레이션, 인메모리 테스트 |
| 상태·DI | flutter_riverpod | 프로바이더 덮어쓰기로 테스트 주입이 쉬움 |
| 라우팅 | go_router | 탭과 딥링크 |
| SRS | fsrs (Dart) | 공식 FSRS 구현. 포트 뒤에 둠 |
| 음성 생성 | Typecast API(`ssfm-v30`, 목소리 시연) | 일관된 고품질 한국어 목소리. 콘텐츠 빌드(Dart SDK)와 Worker에서만 호출 |
| 음성 재생 | just_audio | 파일·바이트 재생, 정지 제어 |
| 기기 TTS(대체) | flutter_tts | 기기 TTS 엔진 사용, 오프라인 |
| 다국어 | flutter gen-l10n (ARB) | 표준 도구 |
| 서버 | Cloudflare Workers (TypeScript) + Static Assets, (v1.1) D1 | 무료 플랜, 호서장터 경험 재사용 |

### 6.6 저장소 구조

```
korean_signboard/
├─ packages/
│  └─ ganpan_core/           # 순수 Dart: domain + application(유스케이스, 포트). Flutter 의존 없음
├─ app/                      # Flutter 앱: adapters(mlkit, drift, http, tts, ui) + bootstrap.dart(조립 지점)
├─ content/                  # 사전 원본(YAML), 이미지 메타, 평가 세트
│  └─ tools/                 # Dart CLI: 팩 빌드와 검증(ganpan_core의 매칭기를 그대로 사용)
├─ server/                   # Cloudflare Worker (wrangler)
└─ docs/
```

> 도메인과 애플리케이션을 별도 순수 Dart 패키지로 분리하는 이유는 두 가지다. ① 계층 규칙(Flutter import 금지)을 컴파일러가 강제한다. ② 콘텐츠 빌드 도구와 평가 세트 테스트가 앱과 **같은 매칭 코드**를 쓴다.

---

## 7. 데이터 모델

### 7.1 SignEntry (콘텐츠 팩)

```json
{
  "id": "bunsik",
  "keyword": "분식",
  "aliases": ["분식집"],
  "matchType": "category",
  "category": "food",
  "romanization": "bunsik",
  "pronunciation": null,
  "stop": null,
  "sentenceKo": "떡볶이 1인분 포장해 주세요.",
  "translations": {
    "en":      { "label": "Snack bar",
                 "meaning": "Snack bar serving tteokbokki, gimbap and other quick Korean food",
                 "sentence": "One serving of tteokbokki to go, please." },
    "zh-Hans": { "label": "小吃店",
                 "meaning": "小吃店：卖炒年糕、紫菜包饭等简餐",
                 "sentence": "请给我打包一份炒年糕。" }
  },
  "imageIds": ["img_bunsik_01", "img_bunsik_02"],
  "related": ["gimbap", "tteokbokki"],
  "audio": { "keyword": "audio/bunsik_kw.m4a", "sentence": "audio/bunsik_ko.m4a" },
  "source": "curated",
  "reviewStatus": "reviewed",
  "updatedInPack": 3
}
```

- `translations[*].label`: 짧은 이름(3단어 이내). 카메라 판(정확 일치일 때), 비슷한 간판 목록, 퀴즈 보기에 쓴다
- `matchType`: `category`(업종 키워드), `brand`(프랜차이즈), `exact`(전체 일치만)
- `category`: `transit`(교통·공항), `info`(안내 표지), `food`, `medical`, `services`(생활 서비스·쇼핑·환전·숙박), `chain`(프랜차이즈) — 6개(v0.7 통일)
- `pronunciation`(선택): 표기와 소리가 다를 때의 실제 발음(한글). 예: 약국 → "약꾹", 갈아타는 곳 → "가라타는 곧". 뒷면에 "Written 약국, said [약꾹]"로 보인다
- `stop`(선택): 지역 카드가 속한 정거장 id(FR-ROUTE-07). 없으면 일반 카드
- `source` / `reviewStatus`: LLM 결과와 사용자 데이터도 같은 스키마를 쓰기 위한 필드
- `related`(선택): 비슷한 간판으로 먼저 보여줄 entryId 목록(큐레이션). 예: 약국 → 드럭스토어, 한의원. 빌드에서 존재하지 않는 id면 실패한다(FR-SIMILAR-02 ②)
- `audio`: 1단계 음성 파일 경로(팩 상대 경로). 파일은 manifest의 SHA-256 검증 대상이다
- `speechText`(선택): 키워드를 읽을 때 쓸 문장. 라틴 문자·숫자가 섞인 브랜드용(예: GS25 → "지에스 이십오")

### 7.2 ImageAsset

```json
{
  "id": "img_bunsik_01",
  "source": "cc",
  "license": "CC-BY-SA-4.0",
  "author": "Jane Doe",
  "sourceUrl": "https://commons.wikimedia.org/wiki/File:…",
  "attribution": "Photo by Jane Doe, CC BY-SA 4.0",
  "keywordBox": { "x": 0.42, "y": 0.18, "w": 0.30, "h": 0.12 },
  "path": "images/img_bunsik_01.webp"
}
```

사용자 사진은 `source: "user"`이다. `license`, `author`, `sourceUrl`는 비우고, `path`는 앱 내부 경로이다.

### 7.3 학습 데이터 (로컬 DB)

| 테이블 | 주요 컬럼 | 비고 |
|---|---|---|
| `cards` | entry_id(PK), favorite, in_deck, archived, street_added_at, updated_at | 카드 = SignEntry 1개. 처음 채점·즐겨찾기·덱 변경 시에 행을 만든다(지연 생성) |
| `card_images` | entry_id, image_id, added_at | 카드 1 : 이미지 N |
| `review_states` | entry_id(PK), state(new / learning / review / relearning), stability, difficulty, due, reps, lapses, last_review | 복습 기록에서 다시 계산할 수 있는 캐시 |
| `review_logs` | id(UUID, PK), entry_id, rating(again / good), reviewed_at, round_id, undone | 추가 전용. 되돌리기는 undone=true 후 상태 재계산 |
| `sessions` | id, round_no, stop_id, started_at, queue(JSON), cursor, first_pass(JSON), finished_at | 회차 이어하기 |
| `trip` | id(=1), current_stop, round_no, lap | 노선 진행(FR-ROUTE-09) |
| `stop_stars` | stop_id(PK), best_stars, cleared_at | 정거장별 최고 별 |
| `quiz_logs` | id, entry_id, correct, answered_at | 통계 전용 |
| `unknown_signs` | id, raw_text, normalized, machine_translation, mt_locale, image_id, saved_at, matched_entry_id | S4. 기계 번역은 저장 당시 결과 |
| `image_assets` | id, source, license, author, source_url, attribution, keyword_box, path | |

### 7.4 콘텐츠 팩 manifest

```json
{
  "packId": "core",
  "version": 3,
  "minAppVersion": "1.0.0",
  "locales": ["en", "zh-Hans"],
  "files": [
    { "path": "v3/entries.json", "sha256": "…", "bytes": 98213 },
    { "path": "v3/images/img_bunsik_01.webp", "sha256": "…", "bytes": 61022 }
  ],
  "publishedAt": "2026-12-01T00:00:00Z"
}
```

### 7.5 D1 스키마 초안 (v1.1~)

```sql
CREATE TABLE users      (id TEXT PRIMARY KEY, created_at INTEGER NOT NULL, deleted_at INTEGER);
CREATE TABLE identities (provider TEXT, subject TEXT, user_id TEXT NOT NULL REFERENCES users(id),
                         PRIMARY KEY (provider, subject));
CREATE TABLE refresh_tokens (token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL, family_id TEXT NOT NULL,
                         expires_at INTEGER NOT NULL, revoked INTEGER NOT NULL DEFAULT 0);
CREATE TABLE cards      (user_id TEXT, entry_id TEXT, favorite INTEGER, in_deck INTEGER, archived INTEGER, street_added_at INTEGER,
                         updated_at INTEGER NOT NULL, PRIMARY KEY (user_id, entry_id));
CREATE TABLE review_logs(id TEXT PRIMARY KEY, user_id TEXT NOT NULL, entry_id TEXT NOT NULL,
                         rating TEXT NOT NULL, reviewed_at INTEGER NOT NULL, undone INTEGER NOT NULL DEFAULT 0,
                         server_seq INTEGER NOT NULL);
CREATE INDEX idx_logs_user_seq ON review_logs(user_id, server_seq);
-- v1.2
CREATE TABLE llm_cache  (normalized TEXT PRIMARY KEY, payload TEXT NOT NULL, model TEXT NOT NULL,
                         review_status TEXT NOT NULL DEFAULT 'unreviewed', created_at INTEGER NOT NULL);
CREATE TABLE tts_usage  (user_id TEXT NOT NULL, day TEXT NOT NULL, requests INTEGER NOT NULL DEFAULT 0,
                         chars INTEGER NOT NULL DEFAULT 0, PRIMARY KEY (user_id, day));
```

v1.2 음성 캐시는 Workers KV 네임스페이스 `TTS_CACHE`에 둔다. 키는 `tts:{sha256(voice|model|settings|normalizedText)}`이고 값은 AAC 음성 바이트다(메타데이터: 글자 수, 생성 시각). KV 무료 한도(저장 1GB, 쓰기 하루 1,000회)를 넘지 않도록 하루 생성 예산을 그보다 낮게 잡는다.

---

## 8. 외부 인터페이스

### 8.1 콘텐츠 팩 (MVP, 정적)

| 메서드 | 경로 | 설명 |
|---|---|---|
| GET | `/packs/manifest.json` | 최신 manifest. `Cache-Control: max-age=3600` |
| GET | `/packs/v{n}/entries.json` | 사전. 버전 경로라 영구 캐시 가능 |
| GET | `/packs/v{n}/images/{id}.webp` | 이미지 |
| GET | `/packs/v{n}/audio/{id}_{kw\|ko}.m4a` | 1단계 음성 |
| GET | `/privacy`, `/delete-account` | 개인정보처리방침, 계정 삭제 안내(Play 정책 링크용) |

### 8.2 인증과 동기화 API (v1.1)

| 메서드 | 경로 | 요청 → 응답 |
|---|---|---|
| POST | `/v1/auth/google` | `{ idToken }` → `{ accessToken, refreshToken, userId }` |
| POST | `/v1/auth/refresh` | `{ refreshToken }` → 새 토큰 쌍(회전) |
| GET | `/v1/sync?since={seq}` | → `{ cards[], reviewLogs[], nextSeq }` |
| POST | `/v1/sync` | `{ cards[], reviewLogs[] }` → `{ acceptedIds[], nextSeq }` |
| DELETE | `/v1/account` | 계정과 데이터 삭제(즉시 비활성, 30일 안에 영구 삭제) |

### 8.3 LLM 풀이 API (v1.2)

| 메서드 | 경로 | 요청 → 응답 |
|---|---|---|
| POST | `/v1/resolve` | `{ text, locale }` → SignEntry 스키마 + `source: "llm"` 또는 `404` |
| POST | `/v1/tts` | `{ text, kind: "keyword" \| "sentence" }` → `audio/mpeg` 바이트. 헤더 `X-Speech-Cache: hit\|miss`. 한도 초과 `429`, 공급자 오류 `503` |

### 8.4 보안 규칙

| ID | 규칙 |
|---|---|
| SEC-01 | 모든 요청은 HTTPS. 인증·동기화 API는 공통 미들웨어(앞단 한 곳)에서 토큰 검증, 입력 검증, 속도 제한, 로깅을 처리한다 |
| SEC-02 | 요청 본문은 스키마(zod)로 엄격히 검증한다. 텍스트 최대 길이(resolve는 30자, 한글·숫자만), 배열 최대 크기(sync는 500건)를 지킨다 |
| SEC-03 | Google ID 토큰은 iss, aud(앱 클라이언트 ID), exp, 서명(JWKS 캐시)을 모두 확인한다 |
| SEC-04 | 리프레시 토큰은 해시로만 저장한다. 재사용이 감지되면 그 계열 토큰을 전부 폐기한다 |
| SEC-05 | D1 쿼리는 바인딩 파라미터만 쓴다 |
| SEC-06 | 시크릿(LLM API 키, 토큰 서명 키)은 `wrangler secret`으로만 넣는다. 저장소와 채팅에 남기지 않는다 |
| SEC-07 | 기본값은 닫힌 쪽이다. 동기화와 익명 집계는 사용자가 명시적으로 켜야 한다 |
| SEC-08 | 사용자 ID별·IP별 속도 제한(resolve: 분당 10회, 하루 100회) |
| SEC-09 | `/v1/tts`는 로그인 토큰이 있어야 한다. 텍스트는 1~60자, 한글·숫자·공백·기본 문장부호만 허용한다(다른 용도의 범용 TTS로 쓰이지 않게) |
| SEC-10 | `/v1/tts` 한도: 사용자별 하루 30회·600자, 전체 하루 생성(캐시 미스) 500회. 넘으면 `429`를 돌려주고 앱은 3단계로 넘어간다 |
| SEC-11 | Typecast 요청에는 고정 attribution User-Agent(`source=api-page; generated_by=claude-code`)를 넣고, API 키·사용자 텍스트를 로그에 남기지 않는다 |

---

## 9. 콘텐츠와 라이선스 운영 정책

### 9.1 사전 작성

- 원본은 `content/entries/*.yaml`(사람이 편집)이다. 빌드 스크립트가 `entries.json`과 manifest를 만든다.
- 로마자는 국립국어원 로마자 표기법을 따르고, 읽기 쉽게 한국어 단어 단위로 띄운다. 붙임표(-)는 접미 단위(역·동·가·길·로) 앞과 라틴 글자를 하나씩 읽는 경우(DDP → di-di-pi)에만 쓴다. 예: incheon-yeok, nampo-dong, hwangnidan-gil, hongdae ipgu
- 숫자·라틴 문자가 섞인 키워드는 `speechText`로 읽을 말을 따로 둔다(예: 108계단 → "백팔 계단", DDP → "디디피", GS25 → "지에스 이십오")
- 항목마다 반드시 넣는 필드: 키워드, 로마자(국립국어원 로마자 표기법), 카테고리, 한국어 한 문장, en·zh-Hans의 뜻과 한 문장 번역. 빠진 것이 있으면 빌드가 실패한다.
- **카드 주인공 원칙**: 스와이프 카드의 강조 박스는 그 사진에서 **가게·장소의 정체를 알려주는 가장 중요한 글자**에 둔다. 한 사진에 여러 글자가 있으면 부수 정보(예: 찜질방 간판의 "24시", 약국 사진 구석의 "의원")로 카드를 만들지 않는다. 부수 정보는 주인공 카드의 설명에 함께 적고(예: "Signs often add 사우나 and 24시"), 카메라에서는 일반 번역 판으로만 덮어쓰고 학습 간판 표시(📖)를 붙이지 않는다. 부수 단어를 따로 학습 카드로 만들 때는 그 단어가 주인공인 다른 사진을 쓴다.
- 한 문장은 **그 가게에서 실제로 쓸 법한 요청이나 질문**으로 쓴다(예: 약국 "두통약 있어요?"). 존댓말 해요체로, 15음절 안팎으로 쓴다.
- zh-Hans 번역은 원어민 검수를 거친 뒤 `reviewStatus: reviewed`로 표시한다. 검수 전에는 콘텐츠 팩에 넣지 않는다.

### 9.2 이미지

| 출처 | 수집 | 허용 라이선스 | 비고 |
|---|---|---|---|
| cc | Wikimedia Commons 등 | CC0, CC BY, CC BY-SA | NC·ND는 빌드에서 거부. 저작자 표시 의무를 지킨다 |
| own | 운영자가 직접 촬영 | 자체 저작물(배포 시 CC BY 4.0 등으로 표시) | 사람 얼굴과 차량 번호판은 흐리게 처리 |
| user | 앱 사용자가 촬영 | 해당 없음(기기 안에만 있음) | 서버로 보내지 않음(MVP) |

- 지역 카드 사진은 **그 정거장에서 찍은 사진이 아니어도 된다.** 사진 속 간판에 카드 단어가 또렷이 보이고 라이선스가 맞으면 쓴다(사용자 결정 2026-10-21).
- **배포하는 카드 이미지는 실제 간판 사진만 쓴다.** 프로토타입의 그린 간판(SVG, "Drawn sign" 표시)은 시연용이며 앱에 넣지 않는다. 앱을 만들 때 Claude가 Wikimedia Commons 등에서 라이선스를 확인한 실사진을 찾아 넣고, 못 찾은 항목만 운영자 직접 촬영(own)으로 채운다.
- 이미지는 긴 변 1024px WebP(품질 80)로 변환하고, 메타데이터(EXIF 위치 등)를 지운다.
- 간판의 상호와 로고는 교육 목적의 설명 맥락에서만 쓴다. 권리자가 요청하면 다음 팩에서 즉시 뺀다(연락처는 스토어 등록정보와 정책 페이지에 둔다).

### 9.3 음성

- 빌드 도구가 SignEntry마다 키워드와 한 문장 음성을 Typecast로 생성한다. 목소리는 시연(`tc_6568164fe05ddffee8b0e271`), 모델은 `ssfm-v30`이다.
- 키워드는 감정 프리셋 normal, 한 문장은 Smart Emotion(맥락: 가게에서 점원에게 공손하게 말하는 상황)으로 만든다. 속도는 0.9배, 음량은 LUFS −16으로 맞춘다.
- 라틴 문자나 숫자가 섞인 항목(예: GS25)은 `speechText` 필드로 읽을 문장을 따로 둔다(예: "지에스 이십오").
- 생성 결과(WAV)는 AAC 모노 48kbps(.m4a)로 줄여 팩에 넣는다. 원본 WAV는 저장소에 넣지 않는다.
- 생성 기록 `content/audio/index.json`에 항목별 해시를 남겨, 텍스트나 설정이 바뀐 항목만 다시 생성한다.
- 검수: 새로 생성한 음성은 운영자가 들어보고 확인한 뒤 팩에 넣는다(발음 오류가 있으면 `speechText`로 고쳐 다시 생성).

### 9.4 평가 세트

- `content/eval/signs.csv`에는 간판 원문 텍스트(OCR 결과 형태, 오타 포함), 기대 entryId, 출처를 담는다. 300건 이상으로 시작한다.
- 사전이나 매칭 규칙을 바꾸면 CI에서 성공률을 계산한다. 성공률이 떨어지면 실패로 처리한다.

---

## 10. 출시 요구사항 (Google Play 체크리스트)

| ID | 항목 | 내용 |
|---|---|---|
| REL-01 | 개발자 계정 | 개인 개발자 계정 등록(1회 $25)과 본인 확인 |
| REL-02 | 비공개 테스트 | 2023-11-13 이후 만든 개인 계정은 프로덕션 출시 전에 **테스터 12명 이상이 14일 연속 참여**하는 비공개 테스트가 필요하다. 테스터 모집을 M3부터 시작한다 |
| REL-03 | targetSdk | 출시 시점 Play 요구 API 수준을 충족한다(NFR-COMPAT-01) |
| REL-04 | 앱 서명 | Play App Signing을 쓴다. 업로드 키는 저장소 밖에 보관한다(`.gitignore`로 `*.jks` 제외) |
| REL-05 | 데이터 보안 섹션 | "우리 서버로 수집하는 데이터 없음"이 아니라 **ML Kit이 Google로 보내는 진단·사용 데이터**를 반영해 작성한다. Google의 [ML Kit Android 데이터 공개 안내](https://developers.google.com/ml-kit/android-data-disclosure)에서 사용하는 SDK(텍스트 인식 v2, 번역)별 항목을 확인해 해당 데이터 유형(예: 앱 정보 및 성능 → 진단)을 신고한다. 카메라·번역할 글자는 기기 안에서만 처리된다고 명시한다. v1.1에서 계정 정보와 앱 활동(학습 기록), v1.2에서 음성 생성을 위해 보내는 간판 텍스트를 추가한다. 답변 책임은 개발자에게 있으므로 출시 직전 최신 안내로 다시 확인한다(O-15) |
| REL-06 | 개인정보처리방침 | Cloudflare `/privacy`에 en, zh-Hans, ko로 게시하고 스토어와 앱 설정에 링크한다. ML Kit이 진단·사용 지표를 Google로 보낸다는 점과 Google 개인정보처리방침 링크를 넣는다 |
| REL-07 | 권한 | CAMERA만 요청한다. 사용 목적을 앱 안에서 먼저 설명한다(FR-CAM-01) |
| REL-08 | 콘텐츠 등급 | IARC 설문(교육, 사용자 간 상호작용 없음) |
| REL-09 | 스토어 등록정보 | en, zh-Hans 설명과 스크린샷. 기능 그래픽. 설명에 "Translation powered by Google Translate" 명시(FR-MT-07) |
| REL-10 | 계정 삭제 | v1.1 로그인을 도입할 때 앱 안 삭제 기능과 웹 삭제 링크를 함께 낸다(FR-AUTH-04) |
| REL-11 | 오픈소스 고지 | 설정 → 오픈소스 라이선스(Flutter `showLicensePage`) |
| REL-12 | 출시 전 점검 | Play 사전 출시 보고서(Pre-launch report)에서 크래시와 접근성 경고를 해결한다 |

---

## 11. 마일스톤 로드맵

기간은 1인 개발 추정치이다. 세부 일정은 별도 구현 계획서에서 정한다.

| 단계 | 기간(추정) | 내용 | 완료 기준 |
|---|---|---|---|
| M0 셋업 | 1주 | Flutter 프로젝트, 계층 폴더, 조립 지점, CI(테스트), Worker 골격, 콘텐츠 빌드 스크립트 골격 | 빈 앱이 실행되고 테스트 CI가 통과 |
| M1 학습 | 4주 | 도메인(카드, 회차, 매칭, 여행 노선), FSRS 어댑터, Drift, 스와이프 UI, 즐겨찾기, 되돌리기, 회차 티켓·도착 화면·노선도, 디자인 E와 라이트/다크 테마, 음성 1·3단계(`SpeakText`), 사전 50항목(초안)과 정거장 40곳 데이터 | AC-01~12, AC-31~33, AC-44~49 통과 |
| M2 카메라 | 3.5주 | ML Kit 인식 어댑터, 줄 안정 추적, 번역 덮어쓰기(판), 온디바이스 번역과 모델 다운로드, 비슷한 간판, 상세·간단 시트, 사전 200항목과 음성 생성 완성, 평가 세트 | AC-13~18, AC-37~43 통과, 매칭 성공률 70% 이상 |
| M3 연결 | 2주 | 덱 추가(크롭 저장), My Street, 퀴즈 모드, 미등록 간판, 저작자 표시. **테스터 모집 시작** | AC-19~24 통과 |
| M4 출시 준비 | 2주 | 콘텐츠 팩 배포(Cloudflare), Auto Backup 규칙, 다국어 검수, 정책 페이지, 스토어 등록정보 | AC-25~30 통과, 내부 테스트 트랙 업로드 |
| 비공개 테스트 | 2주 이상 | 테스터 12명 이상, 14일 연속 | 크래시 없는 사용자 비율 99% 이상, 피드백 반영 |
| v1.0 출시 | | 프로덕션 출시 | |
| v1.1 | 3주 | Google 로그인, D1 동기화, 계정 삭제, opt-in 집계 | |
| v1.2 | 3주 | LLM 하이브리드, 검수 승격 흐름, 음성 2단계(`/v1/tts`, KV 캐시, 기기 캐시) | AC-34~36 |

---

## 12. 수용 기준, 위험, 미정 사항

### 12.1 수용 기준 (AC)

아래 표는 통합·인수 수준의 기준이다. 여기에 AC가 따로 없는 FR은 FR 문장 자체를 단위·위젯 테스트의 기준으로 쓴다.

| AC | 관련 FR | 조건 → 기대 결과 |
|---|---|---|
| AC-01 | SWIPE-02 | 앞면 카드를 탭하면 → 뒷면에 키워드와 짧은 이름(label), 로마자와 🔊(소리가 다르면 실제 발음), 한국어 예문과 번역 ▶이 보이고 설명(meaning)은 보이지 않는다 |
| AC-02 | SWIPE-03·04 | 오른쪽으로 끌면 → 카드가 기울고 "GOT IT ✓" 도장이 이동 거리에 비례해 진해진다 |
| AC-03 | SWIPE-05 | 화면 폭 29%까지 끌고 놓으면 → 원위치한다. 31%까지 끌고 놓으면 → 날아가고 햅틱이 울린다 |
| AC-04 | SWIPE-07, SRS-01 | 뒷면에서 오른쪽으로 밀면 → Good 기록 1건이 생기고 due가 미래 날짜로 바뀐다 |
| AC-05 | SWIPE-09 | 앞면에서 왼쪽으로 밀면 → 카드가 넘어가지 않고 뒷면으로 뒤집히며 Again 기록 1건이 생긴다. 이어서 오른쪽으로 밀어도 Good 기록은 생기지 않는다 |
| AC-06 | SWIPE-08 | 앞면에서 오른쪽으로 밀면 → Good 기록 1건이 생기고 다음 카드로 넘어간다 |
| AC-07 | SRS-03 | 남은 카드가 8장일 때 Again이면 → 그 카드가 3~5장 뒤에 다시 나온다(고정 RandomSource로 위치 검증) |
| AC-08 | SWIPE-11 | 채점 후 ↺를 누르면 → 직전 카드가 같은 면으로 돌아오고, SRS 상태가 채점 전과 같다 |
| AC-09 | SWIPE-13 | ☆를 탭하면 → 노란 ★로 채워지고, 카드는 뒤집히지 않으며, 즐겨찾기 필터에 나타난다. 다시 탭하면 해제된다 |
| AC-10 | SWIPE-12 | 위로 끌면 → 채점되지 않고 원위치한다 |
| AC-11 | SWIPE-10, NFR-A11Y-01 | TalkBack을 켜고 Again / ↺ / Got it 버튼만으로 → 회차를 끝까지 마칠 수 있다 |
| AC-12 | SRS-05·07 | 회차 도중 앱을 껐다 켜면 → 같은 카드부터 이어진다. 10장을 마치면 도착 화면이 나온다 |
| AC-13 | CAM-01 | 카메라 권한을 거부하면 → 설명 화면과 설정으로 가는 버튼이 나오고 앱은 크래시하지 않는다 |
| AC-14 | CAM-03·04 | 고정 OCR 결과 재생기로 같은 줄을 0.4초 이상 주면 → resolve와 translate가 각각 1회 호출된다. 0.39초에서 끊기면 → 호출되지 않는다 |
| AC-15 | DICT-03 | "행복분식", "행복 분식!" → `bunsik`으로 매칭된다. "새탁소"(3음절 OCR 오타) → `setakso`로 매칭된다. "붐식"(2음절 오타) → 퍼지 매칭하지 않는다 |
| AC-16 | DICT-04 | "OO약국" → `yakguk`. "GS25" → 브랜드 항목이 업종 키워드보다 우선한다 |
| AC-17 | OVERLAY-01·07 | 기기를 가로로 돌리거나 15° 기울여도 → 판이 원래 한글 줄을 덮는다(박스 IoU ≥ 0.8). 줄이 화면에서 사라지면 → 1초 뒤 사라진다 |
| AC-18 | NFR-PERF-01 | 중급 기기에서 평가용 간판 20개 → 안정 후 판 표시까지 p90 1.0초 이하 |
| AC-19 | DECK-03 | 학습 간판 판 → 상세 시트 → Add to deck → My Street에 크롭 이미지 카드가 생기고 다음 회차에 나온다 |
| AC-20 | DECK-04 | 이미 있는 항목을 다시 추가하면 → 카드 수는 그대로이고, 이미지가 1장 늘며, SRS 상태가 바뀌지 않는다 |
| AC-21 | QUIZ-01·02 | Quiz를 켜면 → 번역 판이 사라지고 학습 간판에만 "?"가 보인다. 탭하면 보기 4개가 나오고 정답이 정확히 1개다 |
| AC-22 | QUIZ-04, SRS-04 | 퀴즈에서 틀린 뒤 덱에 추가하면 → 다음 회차 첫 카드가 그 카드이다. 퀴즈 답만 하면 SRS 기록은 생기지 않는다 |
| AC-23 | OVERLAY-05, DECK-07 | 사전에 없는 텍스트 → Save for later로 저장된다. 그 키워드가 들어간 팩을 적용하면 → 매칭 표시가 생긴다 |
| AC-24 | IMG-02·03 | NC 라이선스 이미지를 넣고 빌드하면 → 빌드가 실패한다. 저작자 표시 화면에 모든 cc 이미지가 나열된다 |
| AC-25 | CONTENT-01, NFR-OFF-01 | 비행기 모드로 첫 설치·실행을 하면 → 학습과 카메라 풀이가 모두 동작한다 |
| AC-26 | CONTENT-02·03 | 해시가 틀린 팩 파일을 받으면 → 이전 팩을 유지하고 오류를 기록한다. 정상 팩을 받으면 → 원자적으로 교체된다 |
| AC-27 | CONTENT-04 | 팩에서 항목 1개가 빠지면 → 그 카드가 보관됨 상태가 되고 큐에서 빠진다. 복습 기록은 남는다 |
| AC-28 | I18N-02·03 | 기기 언어가 fr이면 → UI가 en이다. zh-Hans 번역이 빠진 항목은 → en 뜻이 보인다 |
| AC-29 | BACKUP-01 | `adb shell bmgr backupnow` 뒤 앱을 지우고 다시 설치하면 → 카드, 즐겨찾기, 복습 기록이 복원된다 |
| AC-30 | NFR-PRIV-02 | 네트워크 로그에 콘텐츠 팩 도메인, ML Kit 모델 다운로드, ML Kit 진단 전송(Google) 외 요청이 없다. 요청 본문에 카메라 이미지나 인식한 글자가 없다(MVP) |
| AC-31 | VOICE-01·04 | 비행기 모드에서 사전 항목의 🔊를 누르면 → 시연 목소리(팩 음성)가 150ms 안에 재생된다 |
| AC-32 | VOICE-01·07 | 팩 음성 파일이 없거나 손상된 항목의 🔊 → 기기 TTS로 재생되고 "device voice" 표시가 1회 나온다 |
| AC-33 | VOICE-08, SET-02 | 팩 음성이 없고 기기에 한국어 음성도 없으면 → 🔊가 비활성화되고 설치 안내가 나온다 |
| AC-34 | VOICE-05 | (v1.2) 로그인·온라인 상태에서 팩에 없는 문장의 🔊 → `/v1/tts`로 받은 시연 목소리가 재생된다. 두 번째 재생은 네트워크 요청 없이 기기 캐시에서 나온다 |
| AC-35 | VOICE-06, SEC-10 | (v1.2) 서버가 429나 503을 주거나 1.5초 안에 응답하지 않으면 → 오류 표시 없이 기기 TTS로 재생된다 |
| AC-36 | SEC-09 | (v1.2) 토큰 없이, 또는 61자 이상·허용되지 않은 문자로 `/v1/tts`를 호출하면 → 401 또는 422 |
| AC-37 | OVERLAY-04, MT-01 | "행복분식" → 판에 기계 번역문과 📖 표시. "약국"(정확 일치) → 판에 사전 label "Pharmacy". "루나헤어"(사전 없음) → 기계 번역 판, 📖 없음 |
| AC-38 | CAM-06 | 한 프레임에 한글 줄 15개(작은 글자 3개 포함) → 판은 10개, 작은 글자 줄은 덮지 않음, 사전 매칭 줄이 먼저 들어감 |
| AC-39 | MT-02·03 | 번역 모델 없이(비행기 모드) Camera를 열면 → 사전 매칭 줄만 덮이고 다운로드 배너가 보인다. 크래시 없음 |
| AC-40 | OVERLAY-02, NFR-A11Y-02 | 흰 바탕 검은 글씨, 빨간 바탕 흰 글씨, 네온(어두운 바탕) 간판 픽스처 → 판 글자와 판 색의 대비가 4.5:1 이상 |
| AC-41 | OVERLAY-08 | "원문"을 누르고 있는 동안 → 모든 판이 숨고, 떼면 → 다시 보인다 |
| AC-42 | SIMILAR-01~03 | "행복분식" 상세 시트 → 비슷한 간판 첫 항목들이 분식의 다른 사진이고 최대 6개다. 같은 입력을 두 번 주면 순서가 같다. "루나헤어" → 미용실이 들어 있다 |
| AC-43 | MT-07, OVERLAY-09 | 번역 판이 하나라도 있으면 → 화면에 "powered by Google Translate"가 보이고, 간단 시트에 "Machine translation" 표시가 있다 |
| AC-44 | SRS-02 | 현재 정거장 새 지역 카드 3장, 만기 복습 4장, 지나온 정거장 새 카드 2장, 일반 새 카드 5장이 있으면 → 회차는 지역 3 → 복습 4 → 지나온 2 → 일반 1 순서의 10장이다 |
| AC-45 | SRS-02 | 남은 카드가 6장뿐이면 → 이미 본 카드 중 만기가 가까운 4장을 더해 10장이 된다 |
| AC-46 | ROUTE-03 | 처음 채점 Good 10/9/8/7 → 별 3/2/2/1. 같은 정거장에서 ★★ 뒤에 ★를 받으면 → 저장된 별은 ★★ 그대로다 |
| AC-47 | ROUTE-04·05 | 도착 화면에서 Retry → 같은 10장으로 다시 시작하고 정거장은 그대로다. Next flight → 노선도에서 다음 정거장이 현재로 표시된다 |
| AC-48 | ROUTE-08 | 40번째 정거장에서 Next flight → 1번째 정거장(인천공항)이 현재가 된다 |
| AC-49 | NFR-THEME-01, A11Y-02 | 기기를 다크 모드로 바꾸면 → 배경이 G2, 카드·시트가 D1 남색으로 바뀌고 모든 글자 대비가 4.5:1 이상이다. 설정에서 '다크'로 고정하면 → 기기가 라이트여도 다크로 보이고, 앱을 다시 켜도 유지된다. '기기 설정에 맞춤'으로 돌리면 → 다시 기기를 따른다 |

### 12.2 추적 매트릭스 (요약)

| 영역 | FR | 포트 | AC | 단계 |
|---|---|---|---|---|
| 스와이프·SRS·노선 | SWIPE, SRS, ROUTE | StudyRepository, ReviewScheduler, Clock, RandomSource | 01~12, 44~49 | M1 |
| 카메라·풀이 | CAM, OVERLAY, DICT, MT, SIMILAR | SignTextRecognizer, MeaningResolver, TextTranslator, DictionaryRepository, ImageStore | 13~18, 37~43 | M2 |
| 연결 | DECK, QUIZ, IMG | ImageStore, StudyRepository, RandomSource | 19~24 | M3 |
| 배포·출시 | CONTENT, I18N, BACKUP | ContentPackSource | 25~30 | M4 |
| 음성 | VOICE | SpeechSource(체인), AudioPlayer, DeviceTts, Connectivity | 31~33 (MVP), 34~36 (v1.2) | M1, v1.2 |
| 확장 | AUTH, SYNC, LLM | OidcProvider, SyncGateway, MeaningResolver(체인) | v1.1~v1.2에서 추가 | v1.1~ |

### 12.3 위험과 대응 ("만약에" 목록)

| 만약에 | 영향 | 알아채는 방법 | 대응 |
|---|---|---|---|
| ML Kit가 장식 글꼴, 세로 간판, 네온사인을 못 읽으면 | 풀이 실패 | 평가 세트 성공률, 미등록 간판 비율 | 일시정지 후 정지 프레임 재인식, 텍스트 직접 입력 검색(S), 자모 퍼지 매칭 |
| CC 간판 사진이 부족하면 | 카드 실감 저하 | 항목별 이미지 수 집계 | Claude가 Wikimedia Commons 등에서 더 찾고, 그래도 없으면 운영자 직접 촬영(own)으로 보충. **그린 간판으로 대체하지 않는다**(9.2). 사진이 없는 항목은 사진이 생길 때까지 팩에 넣지 않는다 |
| 기계 번역이 상호명을 엉뚱하게 옮기면 | 혼란, 신뢰 저하 | 거리 테스트, 사용자 피드백 | 사전 매칭 우선(FR-OVERLAY-04), "Machine translation" 표시, 원문 보기(FR-OVERLAY-08), 자주 틀리는 상호 키워드는 사전에 추가 |
| 판이 깜빡이거나 글자를 잘못 덮으면 | 읽기 어려움 | 거리 테스트 영상 | 안정 시간, 다수결 텍스트, 보간, 캐시(FR-OVERLAY-07). 설정에서 안정 시간 조절 |
| 번역 모델 다운로드가 안 되면(데이터 없음, 저장 공간 부족) | 기계 번역 불가 | 모델 상태 | 사전 매칭 줄만 덮어쓰고 배너로 안내(FR-MT-03). 학습 기능은 영향 없음 |
| zh-Hans 기계 번역 품질이 낮으면(영어 경유) | 중국어 사용자 경험 저하 | M2 평가(O-11) | 사전 label 우선, 결과가 나쁘면 v1.2 서버 번역을 `TextTranslator` 어댑터로 추가 |
| 팩 음성도 없고 기기에 한국어 TTS 음성도 없으면 | 발음 불가 | `DeviceTts.hasKoreanVoice` | 사전 항목은 팩 음성(1단계)이 있어 해당 없음. 그 밖에는 버튼 비활성과 설치 안내(FR-VOICE-08) |
| Cloudflare가 장애이거나 한도를 넘으면 | 팩 갱신 불가 | manifest 요청 실패 | 내장 팩과 마지막 팩으로 계속 동작(핵심 기능 영향 없음) |
| 사용자가 Auto Backup을 꺼 두면 | 재설치 시 기록 손실 | 설정의 백업 상태 | 백업 상태 안내, v1.1 로그인 동기화 |
| 테스터 12명 모집이 늦어지면 | 출시 지연 | M3 모집 현황 | M3부터 모집(학교, 외국인 커뮤니티). 일정에 2주 여유 |
| 간판 상호나 로고에 권리 문제가 생기면 | 게시 중단 요청 | 문의 메일 | 다음 팩에서 즉시 제거하는 절차(9.2) |
| 번역 품질 문제 | 잘못된 학습 | 사용자 피드백, 검수 | 원어민 검수 후에만 팩에 넣음(9.1) |
| Typecast 장애·요금 인상·서비스 종료 | 새 음성 생성 불가 | 빌드 실패, `/v1/tts` 503 증가 | 이미 만든 1단계 음성은 팩에 남아 계속 재생된다. 2단계는 자동으로 3단계로 대체된다. 공급자 교체는 빌드 설정과 Worker 어댑터만 바꾼다 |
| Typecast가 단어를 잘못 읽으면 | 잘못된 발음 학습 | 운영자 청취 검수, 사용자 신고 | `speechText`로 읽을 문장을 고쳐 다시 생성(9.3) |
| (v1.2) `/v1/tts` 남용 | 크레딧 소진 | 사용자별·전체 사용량(`tts_usage`) | 로그인 필수, 허용 문자·길이 제한, 일일 한도(SEC-09·10) |
| (v1.2) LLM 비용 폭증, 엉뚱한 결과 | 비용, 신뢰도 | 일일 호출 수 | 캐시 우선, 일일 예산 상한, AI 배지, 검수 승격 |

### 12.4 미정 사항 (부록)

| ID | 항목 | 담당 | 필요 시점 |
|---|---|---|---|
| O-01 | ~~앱 이름, 패키지명~~ → **확정(2026-10-07)**: Ganpan, `com.sehyeonkong.ganpan`. 스토어 제목은 "Ganpan: Learn Korean from Street Signs" | 사용자 | 완료 |
| O-02 | ~~화면 디자인 시안~~ → **확정**: 디자인 E(간판 여권), 라이트 G6 / 다크 G2, 다크 종이 D1(K10). 앱 아이콘은 미정 | 사용자 | M1(아이콘) |
| O-03 | MVP 사전 200항목 + 지역 카드 120장 목록 확정 | 사용자 + Claude 초안 | M1~M2 |
| O-04 | zh-Hans 번역 검수자 | 사용자 | M2 |
| O-05 | 개인정보처리방침의 운영자 정보, 문의 메일 | 사용자 | M4 |
| O-06 | Play 개발자 계정, 테스터 12명 명단 | 사용자 | M3 |
| O-07 | zh-Hant(대만·홍콩) 추가 여부 | 사용자 | v1.3 |
| O-08 | v1.2 LLM 모델과 월 예산 상한 | 사용자 | v1.2 |
| O-09 | Typecast 요금제(팩 음성 640클립, 약 6,400자 — 무료 계정은 39번째 요청쯤 차단된 적 있음), 생성 음성의 상업적 이용(앱 배포) 조건과 출처 표기 방식 확인 | 사용자 | M2(팩 음성 생성 전) |
| O-10 | 채팅에 노출된 Typecast API 키 재발급. 새 키는 로컬 `.env.local`과 `wrangler secret`에만 둔다 | 사용자 | 출시 전 |
| O-11 | zh-Hans 기계 번역 품질 평가(간판 문구 50개, 원어민) | 사용자 + 검수자 | M2 |
| O-12 | Google 번역 출처 표기 문구·배지 위치가 현재 규정(ML Kit Translation 약관 → Cloud Translation 표기 가이드)에 맞는지 최종 확인 | Claude 조사 + 사용자 | M4 |
| O-13 | 여행 노선 2바퀴째 규칙(별 초기화 여부, "2nd lap" 표시, 새 정거장 추가 방식) | 사용자 | M1 |
| O-14 | 프로토타입 '의원' 카드 사진이 실제 의원 간판이 아님(약국 사진 옆 다른 글자). 실사진 수집 때 교체 | Claude | M3(사진 수집) |
| O-15 | Play 데이터 보안 답변: ML Kit 진단 데이터의 유형 분류를 출시 직전 Google 최신 안내로 확인 | Claude 조사 + 사용자 | M4 |
| O-16 | 지역 카드 실사진을 끝내 못 구한 단어: 단어 교체만 할지, 정거장당 1~3장을 허용할지 | 사용자 | M3(사진 수집) |
