# Ganpan 구현 계획서

| 항목 | 내용 |
|---|---|
| 문서 버전 | v1.1 |
| 작성일 | 2026-10-07 |
| 기준 문서 | [PRD_SRS.md](PRD_SRS.md) v0.4, [DESIGN.md](DESIGN.md) v1.1 |
| 변경 | v1.1 (2026-10-07): 음성 3단계 대체 작업 반영(D16, D19, D33~D34, D48, v1.2). 늘어난 작업량은 체크포인트 A·B의 여유일을 사용 |
| 단위 | 1인, 1일 = 1 man-day (D01~D55 = v1.0 출시 준비 완료) |

## 0. 진행 규칙

1. **브랜치**: 마일스톤마다 `dev/m{n}-<이름>` 브랜치에서 작업한다. main은 언제나 정상 상태를 유지한다.
2. **커밋**: 수정할 때마다 커밋한다. TDD 순서대로 `test:` → `feat:` → `refactor:` 커밋을 남긴다.
3. **병합과 배포**: 마일스톤의 완료 기준을 통과하면 **사용자에게 먼저 묻고** main에 병합한다. Cloudflare 배포와 Play 업로드도 먼저 묻는다.
4. **설치**: 새 도구(cwebp, npm 패키지 등)를 설치하기 전에 승인을 받는다.
5. **TDD**: `ganpan_core`의 모든 항목은 테스트부터 쓴다. 어댑터는 계약 테스트를 통과해야 완료다.
6. **하루 끝**: 그날 작업이 CI에서 통과해야 완료로 친다. 못 끝낸 항목은 다음 날 맨 앞으로 옮긴다.

## 1. 일정 요약

| 단계 | 일차 | 브랜치 | 완료 기준 | 체크포인트 |
|---|---|---|---|---|
| M0 셋업 | D01~D05 | `dev/m0-setup` | 빈 앱이 실기기에서 실행되고 CI 통과 | |
| M1 학습 | D06~D20 | `dev/m1-learning` | AC-01~12 | **A (D20)**: 스와이프 학습 실기기 데모 |
| M2 카메라 | D21~D35 | `dev/m2-camera` | AC-13~18, 매칭 성공률 70% 이상 | **B (D35)**: 거리 간판 실시간 풀이 데모 |
| M3 연결 | D36~D45 | `dev/m3-connect` | AC-19~24, 테스터 모집 시작 | |
| M4 출시 준비 | D46~D55 | `dev/m4-release` | AC-25~30, 내부 테스트 트랙 업로드 | **C (D55)**: 비공개 테스트 시작 |
| 비공개 테스트 | 달력 14일 이상 | `dev/hotfix-*` | 테스터 12명 이상 14일 연속, 크래시 없는 사용자 99% 이상 | |
| v1.0 출시 | | | 프로덕션 출시 신청 → 심사 | |
| v1.1 | D56~D70 | | 로그인·동기화 | |
| v1.2 | D71~D80 | | LLM 하이브리드 | |

## 2. 사용자 준비물

| 시점 | 준비물 | 비고 |
|---|---|---|
| D01 | Android 실기기(USB 디버깅 켬) | 카메라와 ML Kit 테스트에 필요하다. 에뮬레이터로는 거리 간판을 테스트할 수 없다 |
| D17 전 | 앱 아이콘과 디자인 방향(색, 분위기) | 없으면 DESIGN 7.7의 초안 토큰으로 진행 |
| D31 전 | Typecast 요금제와 생성 음성의 상업적 이용·표기 조건 확인(PRD O-09) | 팩 음성 생성 전에 필요 |
| D31~D33 | 사전 200항목 초안 검토 | Claude가 초안 작성 |
| D34 | 팩 음성 청취 검수(400클립, 잘못 읽은 것 표시) | 맥에서 재생하며 확인 |
| D34 | zh-Hans 번역 검수자 | 검수 전 항목은 팩에 넣지 않음 |
| D35 | Play 개발자 계정 등록($25) | 본인 확인에 며칠 걸릴 수 있어 일찍 시작 |
| D44 | 직접 촬영한 간판 사진(선택) | CC 이미지가 부족한 항목 보충 |
| D45 | 비공개 테스터 12명 이상 모집 시작 | 학교, 외국인 커뮤니티. Google 계정 이메일 필요 |
| D49 | Cloudflare 무료 계정, 개인정보처리방침 운영자 이름과 문의 메일 | `wrangler login`은 사용자가 직접 |
| 출시 전 | Typecast API 키 재발급(채팅에 노출된 키 폐기, PRD O-10) | 새 키는 `.env.local`과 `wrangler secret put`에만 직접 입력 |
| D53 | 업로드 키 비밀번호 | 채팅에 붙여넣지 말고 `key.properties`에 직접 입력 |

---

## 3. 일별 계획

표기: 🧪 = 테스트 먼저(TDD), 📱 = 실기기 확인, 👤 = 사용자 확인 필요

### M0 셋업 (D01~D05)

| 일차 | 작업 | 산출물과 완료 조건 |
|---|---|---|
| D01 | 환경 점검: Flutter 3.41, Android SDK, `adb` PATH 등록, 실기기 연결. 모노레포 생성: `packages/ganpan_core`(dart create -t package), `app`(flutter create --org com.sehyeonkong --project-name ganpan --platforms android) | 실기기에서 기본 앱 실행 📱. 패키지명 `com.sehyeonkong.ganpan` 확인 |
| D02 | 🧪 core 기반: `Clock`, `IdGenerator`, `RandomSource` 포트와 가짜(Fixed/Seq/Scripted), 빌더 골격, `analysis_options`(strict), `tool/check_imports.sh`(core의 flutter·dart:io import 금지 검사) | `dart test` 통과 |
| D03 | app 골격: `bootstrap.dart`(조립 지점), Riverpod `ProviderScope(overrides)`, go_router 4탭 셸, gen-l10n(en, zh, zh_Hans) 기본 문자열, 테마 토큰 | 위젯 스모크 테스트 통과, 탭 전환 📱 |
| D04 | CI(`.github/workflows/ci.yml`: core, app, content 잡). `server/` wrangler 골격(`assets`만, `public/packs/manifest.json` 샘플), `wrangler dev`로 로컬 확인(배포 안 함) | GitHub에서 CI 초록 |
| D05 | 🧪 `content/tools` 패키지 골격(core 의존), YAML 스키마 정의, 샘플 항목 5개, `validate` 명령 | `dart run … validate` 통과. **M0 완료 → 병합 확인 👤** |

### M1 학습 (D06~D20)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D06 | 🧪 사전 도메인: `SignEntry`, `Translation(label, meaning, sentence)`, `ImageAsset`, `Category`, JSON 직렬화, `translationFor` 대체 순서 | 테스트 15개 이상 |
| D07 | 🧪 `Normalizer`, `Jamo`(분해, 편집거리 밴드 1) | DESIGN 10.3 해당 사례 20개 |
| D08 | 🧪 `SignMatcher` ①: 브랜드 선행 대조, 정확, 별칭 | |
| D09 | 🧪 `SignMatcher` ②: Aho-Corasick, 최장·뒤쪽 우선, matchType 우선순위 | |
| D10 | 🧪 `SignMatcher` ③: 자모 퍼지(3음절 이상), exact 유형 제한. AC-15·16 사례 | 매처 테스트 30개 |
| D11 | 🧪 `Rating`, `ReviewState`, `ReviewLog`, `ReviewScheduler` 포트와 계약 테스트. `FixedIntervalScheduler`(가짜). `fsrs` 패키지 API 확인 → `FsrsReviewScheduler`(app/adapters/srs) 계약 통과 | 계약 8개 × 2 |
| D12 | 🧪 `StudySession`: plan(priority → due → fresh, newLimit), grade(again 재삽입 3~5), summary | AC-07 단위 테스트 |
| D13 | 🧪 `CardInteraction` 리듀서(DESIGN 3.4 표 전체), `UndoStack`(20회) | 테스트 15개 이상 |
| D14 | 🧪 `StudyRepository` 포트, 인메모리 구현, 계약 테스트. 유스케이스: `GetTodayOverview`, `StartStudySession`, `GradeCard`, `UndoLastGrade`, `ToggleFavorite`(지연 생성) | 유스케이스 테스트 |
| D15 | Drift 스키마(DESIGN 6.3), `DriftStudyRepository`와 `DriftSettingsRepository` → 계약 테스트 통과. 세션 이어하기 | 인메모리 DB로 계약 통과 |
| D16 | 🧪 `DictionaryRepository`(팩 JSON 메모리 로드), `BundledPackSource`, `LocalDictionaryResolver`, `ResolverChain`. 샘플 팩을 assets에 넣기(프로토타입 음성 26개를 m4a로 변환해 포함) | |
| D17 | `SwipeCardStack` ①: 드래그, 회전, 진행도, 도장, 임계값(30%, 800dp/s), 스프링 복귀, 날아가기, 햅틱 | 위젯 테스트: 29%/31%, 플링 📱 |
| D18 | `SwipeCardStack` ②: 3D 플립, 앞면 왼쪽 자동 플립(리듀서 연동), 뒤 카드 스케일, 프리로드, ✕ ↺ ✓ 버튼, ☆ 토글(탭 분리, 스케일 애니메이션) | AC-05·06·08·09·10 위젯 테스트 |
| D19 | Learn 홈, 세션, 요약 화면 연결. 설정(하루 새 카드 수). 🧪 음성: `VoiceProfile`, `SpeechPlan`, `SpeakText`(1·3단계), `PackAudioSource`, `JustAudioPlayer`, `FlutterDeviceTts`, 🔊 상태와 자동 재생, "device voice" 알림. Semantics 액션 | AC-01·11·12, AC-31~33 📱 |
| D20 | Claude가 사전 50항목 초안(en) 작성. 실기기 전체 점검, 버그 수정, 골든 테스트(카드 앞뒤 × en/zh) | **체크포인트 A: 스와이프 학습 데모 👤. M1 병합 확인 👤** |

### M2 카메라 (D21~D35)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D21 | `camera`, `google_mlkit_text_recognition`, `permission_handler` 추가(설치 승인 👤). 권한 설명 화면, 거부 처리, 프리뷰 화면, 생명주기(dispose와 재초기화) | AC-13 📱 |
| D22 | `MlKitSignTextRecognizer`: NV21 → InputImage, 회전 계산, 백프레셔(busy + 150ms), 계측 로그 | 실기기에서 텍스트 블록 로그 확인 📱 |
| D23 | 🧪 `RecognizedBlock`, `FrameResult`, `ViewMapping`(cover), 정규화(회전 후 크기) | 테스트 8개 |
| D24 | 🧪 `DwellTracker`: IoU, 텍스트 동일성(자모 1), 다수결, 0.8초, 1회, 1초 lost | AC-14 단위 테스트 |
| D25 | 🧪 `ResolveSignText`(LRU 캐시), `OverlayPicker`(상위 3개), 말풍선 배치 규칙 | |
| D26 | 오버레이 레이어: 말풍선 위젯, 지수 이동 평균 보간, 페이드아웃, 가로·세로 대응. `ScriptedRecognizer`로 위젯 테스트 | AC-17 📱 |
| D27 | 상세 시트(뒷면 정보, 🔊, ☆, 원문 → 키워드), "Not in our dictionary yet" 표시 | |
| D28 | 플래시, 일시정지(프레임 고정 + 오버레이 유지), 2분 무조작 정지 | |
| D29 | 성능 측정: 응시→표시 p90, OCR 처리량, 해상도 조정. ML Kit 번들과 Play 서비스 방식의 앱 크기 측정 → 결정 기록(NFR-SIZE-01) | AC-18 측정값 기록 📱 |
| D30 | 🧪 평가 세트 형식(`signs.csv`), 평가 러너(`content/tools evaluate`), `baseline.json` | CI에서 평가 실행 |
| D31 | 사전 확장 ①: 음식, 쇼핑, 의료·약국(약 60항목, en) — Claude 초안 | |
| D32 | 사전 확장 ②: 생활 서비스, 교통·숙박, 금융·공공(약 60항목) | |
| D33 | 사전 확장 ③: 나머지 업종과 프랜차이즈 50 → **200항목**. 사용자 검토 👤. 🧪 음성 생성 도구: Typecast Dart SDK(설치 승인 👤, attribution `api-page`/`claude-code`), `content/voice.json`, `index.json` 해시 비교, afconvert m4a 변환 | `validate` 통과 |
| D34 | zh-Hans 번역 초안 → 검수 요청 👤. 200항목 음성 생성 → 청취 검수 요청 👤(잘못 읽은 항목은 `speechText`로 고쳐 재생성). 평가 세트 300건(실제 OCR 결과 수집 포함), 매칭 규칙 튜닝 | 성공률 70% 이상, 음성 400클립 |
| D35 | 거리 실전 테스트(간판 30개 이상) 📱, 버그 수정 | **체크포인트 B: 실시간 풀이 데모 👤. M2 병합 확인 👤. Play 계정 등록 시작 👤** |

### M3 연결 (D36~D45)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D36 | 🧪 `ImageStore` 포트, 인메모리, `FileImageStore`(backup/local 폴더). `Cropper`(isolate, NV21 → JPEG 1024 q80) | 크롭 결과 크기 120KB 이하 |
| D37 | 🧪 `AddSignToDeck`(중복이면 사진만 추가, streetAddedAt, 퀴즈 오답 우선). 상세 시트 버튼 연결 | AC-19·20 |
| D38 | Deck 화면: Decks(카테고리 7 + My Street), ★, Unknown 탭, 덱 상세 그리드, 카드 상세(사진 목록, 덱 제외·복원) | |
| D39 | 🧪 `QuizBuilder`(다른 카테고리, label 중복 없음), `BuildQuiz`, `AnswerQuiz`, quiz_logs | |
| D40 | 퀴즈 UI: "?" 말풍선, 4지선다 시트, 정답 공개, 오답 후 추가 시 큐 맨 앞 | AC-21·22 📱 |
| D41 | 🧪 `SaveUnknownSign`, `RematchUnknowns`. Unknown 탭 UI | AC-23 |
| D42 | 카드 이미지 순환(사용자 사진 우선), 키워드 강조 박스(keywordBox), 이미지 없는 항목의 플레이스홀더 | |
| D43 | 저작자 표시 화면, 오픈소스 라이선스, 카드 ⓘ. `PackValidator` 라이선스 화이트리스트(NC 거부) | AC-24 |
| D44 | CC 이미지 수집과 `images.yaml` 작성(항목당 1장 이상, 저작자와 라이선스 기록). 부족한 항목 표시 → 직접 촬영 요청 👤 | 이미지 커버리지 보고 |
| D45 | M3 회귀 테스트 📱, 버그 수정. **테스터 모집 공지 👤** | **M3 병합 확인 👤** |

### M4 출시 준비 (D46~D55)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D46 | 🧪 `PackManifest.parse`(경로 순회 차단), `PackStore` 계약, `FilePackStore`(staging → rename → active, 손상 시 내장 팩) | 테스트 15개 이상 |
| D47 | 🧪 `SyncContentPack`(하루 1회, minAppVersion, 데이터 절약, 해시 실패), `HttpContentPackSource`, 팩 교체 후 Rematch와 archived 처리 | AC-26·27 |
| D48 | 콘텐츠 빌드 완성: cwebp(사전 빌드 바이너리, 설치 승인 👤), EXIF 제거, 음성 단계(5단계) 연결과 `reviewed` 검사, SHA-256, manifest, `server/public/packs`와 `app/assets/pack` 생성 | `build --release --version 1` 성공, 내장 음성 4MB 이하 |
| D49 | `server/public`: `_headers`, `privacy`(en/zh-Hans/ko), `delete-account`(MVP 안내). `wrangler login`(사용자 👤) → **배포 확인 👤** → `wrangler deploy` | 앱에서 manifest 수신 확인 📱 |
| D50 | Auto Backup 규칙 XML, 🧪 `BackupBudgetPolicy`와 `EnforceBackupBudget`, 백업 상태 화면. bmgr 복원 테스트 | AC-29 📱 |
| D51 | 온보딩 3장, 설정 화면 완성(언어 즉시 전환, 응시 시간, 데이터 절약, 통계·진단 내보내기) | AC-28 |
| D52 | 다국어 점검(zh-Hans 레이아웃, 한글 글꼴 locale 지정), 접근성(TalkBack, 글꼴 200%, 대비) | NFR-A11Y 📱 |
| D53 | 릴리스 빌드: 업로드 키(`key.properties`, 저장소 밖), Play App Signing, targetSdk 확인, R8 규칙(ML Kit), AAB 크기 확인 | 설치 크기 60MB 이하 |
| D54 | 스토어 등록정보(en, zh-Hans): "Ganpan: Learn Korean from Street Signs", 스크린샷, 기능 그래픽, Data safety, IARC, 정책 URL | 👤 검토 |
| D55 | 전체 회귀(AC-01~30), 네트워크 로그 확인(AC-30), 비행기 모드 첫 실행(AC-25) → **내부 테스트 트랙 업로드 확인 👤** → 비공개 테스트 트랙에 테스터 등록 | **체크포인트 C. M4 병합 확인 👤** |

### 비공개 테스트 (달력 14일 이상)

- 매일: Play Console 크래시와 ANR 확인, 테스터 피드백 분류(버그 / 사전 오류 / 요청).
- 사전 오류는 **앱 업데이트 없이 콘텐츠 팩**으로 고친다(팩 v2, v3 …, 배포 전 확인 👤).
- 코드 수정: `dev/hotfix-<이름>` → 테스트 → 병합 확인 👤 → 비공개 트랙 업로드.
- 14일 뒤: Play Console의 프로덕션 액세스 신청 질문에 답변 → 심사.

---

## 4. 이후 버전 개요

### v1.1 로그인·동기화 (D56~D70, 약 15일)

| 묶음 | 내용 |
|---|---|
| 서버 기반(3일) | Hono, 공통 미들웨어(요청 ID, 속도 제한, JWT, zod), D1 마이그레이션, vitest 환경 |
| 인증(4일) | 🧪 Google ID 토큰 검증(JWKS 캐시), 세션과 리프레시 토큰 회전·재사용 감지, `/v1/account` 삭제. 앱: Credential Manager, `GoogleOidcProvider` |
| 동기화(5일) | 🧪 로그 합집합, 카드 LWW, server_seq 증분 pull. 앱: `HttpSyncGateway`, 게스트 데이터 첫 업로드, 백그라운드 동기화 시점(앱 시작과 세션 종료) |
| 출시 작업(3일) | Data safety 갱신, 계정 삭제 웹 페이지, 개인정보처리방침 개정, 회귀 테스트 |

### v1.2 LLM 하이브리드 + 음성 2단계 (D71~D85, 약 15일)

| 묶음 | 내용 |
|---|---|
| 서버(4일) | 🧪 `/v1/resolve`: 입력 검증(30자, 한글), llm_cache, 일일 예산, JSON 출력 강제, 실패 시 404 |
| 앱(3일) | `RemoteLlmResolver`를 체인 끝에 추가, "AI" 배지, 오프라인이면 건너뜀 |
| 운영(3일) | 검수 도구(캐시 목록 → curated 승격 → 다음 팩), 비용 모니터링 |
| 음성 서버(3일) | 🧪 `/v1/tts`: zod 검증, KV `TTS_CACHE`, D1 `tts_usage` 한도, Typecast 어댑터(8초 제한, attribution User-Agent), 429·503 매핑. `/v1/resolve`가 새 항목의 음성을 미리 생성해 KV에 저장 |
| 음성 앱(2일) | 🧪 `CachedRemoteSpeechSource`, `FileSpeechCache`(LRU 20MB), `HttpSpeechGateway`, 1.5초 제한과 10분 쉬기, 로그인 상태 연동. AC-34~36 |

---

## 5. 위험 대응 일정 여유

- 체크포인트마다 하루씩 여유를 둔다. 일정이 밀리면 **S 우선순위 FR**(FR-SWIPE-14·15, FR-CAM-07·08, FR-OVERLAY-06, FR-DECK-06·07, FR-SRS-08, FR-SET-03, FR-CONTENT-05)을 v1.0.x로 미룬다.
- M2에서 OCR 품질이 기준(70%)에 못 미치면 D34~D35를 튜닝에 쓰고, 정지 프레임 재인식과 텍스트 직접 검색을 M3 앞에 넣는다.
