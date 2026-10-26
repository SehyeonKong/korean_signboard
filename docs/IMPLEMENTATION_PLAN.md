# Ganpan 구현 계획서

| 항목 | 내용 |
|---|---|
| 문서 버전 | v2.1 |
| 작성일 | 2026-10-07 (v2.1: 2026-10-26) |
| 기준 문서 | [PRD_SRS.md](PRD_SRS.md) v0.10.5, [DESIGN.md](DESIGN.md) v1.9 |
| 변경 | v1.1 (2026-10-07): 음성 3단계 대체 작업 반영(D16, D19, D36~D37, D51, v1.2). 늘어난 작업량은 체크포인트 A·B의 여유일을 사용 |
| 변경 | v1.2 (2026-10-20): 카메라 번역 덮어쓰기·온디바이스 번역·비슷한 간판으로 M2를 3일 늘림(D21~D38). 이후 일차는 모두 +3. 카드 이미지는 실사진만(D47) |
| 변경 | v1.3 (2026-10-21): 여행 노선·회차 10장·디자인 E·라이트/다크로 M1을 4일 늘림(D06~D24), 지역 카드 120장 실사진 수집으로 M3를 1일 늘림. 출시 준비 완료 D58 → **D63** |
| 변경 | v1.3.1 (2026-10-21): 실기기 = 갤럭시 노트8(Android 9), D25 전까지만 있으면 됨. M0~M1은 에뮬레이터. 설정에 화면 테마(라이트 / 다크 / 기기 설정에 맞춤) 추가(D23) |
| 변경 | v1.3.2 (2026-10-21): 외부 검토 반영 — 음성 청취 검수 640클립(D41), 지역 카드 사진은 장소 무관(D52), Play 데이터 보안에 ML Kit 진단 데이터 반영(D62) |
| 변경 | v1.4 (2026-10-21): 첫 실행 안내와 방문 경험 질문(PRD FR-ONBOARD) — 규칙은 M1(D12·D14·D15)에, 화면은 M4에 1일 추가(D59). 출시 준비 완료 D63 → **D64** |
| 변경 | v1.5 (2026-10-21): 완주 후 자유 여행과 정거장 추가 설계로 M1에 1일 추가(D22). 이후 일차 +1, 출시 준비 완료 D64 → **D65** |
| 변경 | v1.6 (2026-10-21): 카테고리를 팩 데이터로(D06 CategoryCatalog, D12 StudyScope, D21 검증). 기존 작업에 흡수해 일정 변화 없음(출시 준비 완료 D65 유지) |
| 변경 | v1.9 (2026-10-26): M4 진행 기록 — `dev/m4-release`(M3 위)에서 D55~D62 구현, D63 서명 설정·R8·글꼴 부분집합(Ganpan Sans KR, 5.5MB → 1.6MB, fonttools 사용자 승인), D64 등록정보 초안(`docs/store/`), D65 점검표(`docs/REGRESSION.md`). 남은 사용자 몫: 업로드 키·Play 계정·운영자 정보(O-05)·Cloudflare 배포·청취 검수·zh 검수·테스터 12명. 노트8에서 판 글자 잘림(시스템 글자 배율)·판 겹침을 찾아 고침 |
| 변경 | v2.0 (2026-10-26): D52·D53 결과 — Wikimedia 실사진 51장·53항목(429로 수집 중단) + 나머지 270항목은 임시 그린 간판(PRD 9.2 v0.11, 사용자 결정). 실사진 교체는 `tool/replace_photo.py`. Play 업로드·업로드 키·테스터 모집은 당분간 보류(사용자 결정) |
| 변경 | v2.1 (2026-10-26): **앱 v1.0.0 완료 선언**(사용자 결정). D01~D65의 Claude 몫 구현 완료, M3·M4 main 병합, 태그 `v1.0.0`. Play 업로드·비공개 테스트·Cloudflare 배포는 하지 않음(출시 보류). 완료 시점 남은 확인은 `docs/REGRESSION.md`의 ⏳(비행기 모드 첫 설치·백업 복원·네트워크 로그·거리·배터리·손맛)과 청취·zh 검수 — 1.0.x에서 처리 |
| 변경 | v1.8 (2026-10-26): M2·M3 진행 기록 — M2는 D42까지 하고 병합(사용자 결정 2026-10-26). D43 거리 실전 테스트·배터리 30분은 사용자 일정에 맞춰 D65 전체 회귀로 미룸. 프로젝트 위치를 iCloud 바탕화면 밖(~/dev)으로 옮김(" 2" 복사본이 생기고 테스트가 멈춤). M3 D44~D51 구현 완료. D52·D53 사진 수집은 Commons 카테고리에서 한국 간판 사진 풀을 모아 Vision OCR로 키워드 위치를 찾는 방식(항목별 검색은 음식 사진 위주라 적중률이 낮음) |
| 변경 | v1.7 (2026-10-21): M0·M1 진행 기록 — 실기기 노트8이 처음부터 연결돼 에뮬레이터 대신 사용. 여행 노선 기초(정거장 카탈로그·진행)를 StartRound에 필요해 D14로 당김. 회차 화면(D20)은 D19 음성보다 먼저 만들어 기기에서 확인. 글꼴 번들, 골든 기준 macOS. 내장 팩 170항목(사전 50 초안 + 지역 카드 120, 사진·음성은 계획대로 D39~D52). 일정 변화 없음 |
| 단위 | 1인, 1일 = 1 man-day (D01~D65 = v1.0 출시 준비 완료) |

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
| M1 학습 | D06~D25 | `dev/m1-learning` | AC-01~12, AC-31~33, AC-44~49, AC-54~61 | **A (D25)**: 여행 노선 스와이프 학습 실기기 데모 |
| M2 카메라 | D26~D43 | `dev/m2-camera` | AC-13~18, AC-37~43, 매칭 성공률 70% 이상 | **B (D43)**: 거리 간판 실시간 번역 덮어쓰기 데모 |
| M3 연결 | D44~D54 | `dev/m3-connect` | AC-19~24, 테스터 모집 시작 | |
| M4 출시 준비 | D55~D65 | `dev/m4-release` | AC-25~30, AC-50·53, 내부 테스트 트랙 업로드 | **C (D65)**: 비공개 테스트 시작 |
| 비공개 테스트 | 달력 14일 이상 | `dev/hotfix-*` | 테스터 12명 이상 14일 연속, 크래시 없는 사용자 99% 이상 | |
| v1.0 출시 | | | 프로덕션 출시 신청 → 심사 | |
| v1.1 | D66~D80 | | 로그인·동기화 | |
| v1.2 | D81~D95 | | LLM 하이브리드 | |

## 2. 사용자 준비물

| 시점 | 준비물 | 비고 |
|---|---|---|
| D01 | (없어도 됨) Android 에뮬레이터 | M0~M1(D01~D25)은 에뮬레이터로 진행한다. 이 맥은 인텔이라 느릴 수 있다 |
| D26 전 | 실기기: **갤럭시 노트8**(Android 9, USB 디버깅 켬, 사용자 결정 2026-10-21) | 카메라·거리 간판·속도·햅틱 확인용. 기준 기기(2022년 이후 중급)보다 오래돼 속도 측정은 보수적인 값이 된다. 다크 화면은 설정의 화면 테마로 고정해서 확인할 수 있다(나이트 모드 전달 여부와 상관없음) |
| D17 전 | (해결됨) 앱 아이콘 → 시안 2 '단어장 여권'으로 확정, 파일은 `design/app-icon/`(DESIGN 7.7) | |
| D21 전 | (해결됨) 여행 노선 2바퀴째 규칙 → 완주 후 자유 여행(PRD K12) | |
| D39 전 | Typecast 요금제와 생성 음성의 상업적 이용·표기 조건 확인(PRD O-09) | 팩 음성 생성 전에 필요 |
| D39~D41 | 사전 200항목 초안과 지역 카드 120장 검토 | Claude가 초안 작성 |
| D42 | 팩 음성 청취 검수(640클립 = 사전 200 + 지역 카드 120, 잘못 읽은 것 표시) | 맥에서 재생하며 확인 |
| D42 | zh-Hans 번역 검수자 | 검수 전 항목은 팩에 넣지 않음. 같은 검수자에게 zh 기계 번역 품질 평가(간판 문구 50개, PRD O-11)도 부탁 |
| D43 | (보류: 당분간 Play 업로드 안 함) Play 개발자 계정 등록($25) | 본인 확인에 며칠 걸릴 수 있어 일찍 시작 |
| 나중에 | 직접 촬영한 간판 사진(선택) | 그린 간판(drawn) 항목을 실사진으로 바꿀 때 `content/photos_inbox/<id>.jpg`에 넣고 `python3 tool/replace_photo.py --inbox --author "이름"` (PRD 9.2 v0.11) |
| D54 | 비공개 테스터 12명 이상 모집 시작 | 학교, 외국인 커뮤니티. Google 계정 이메일 필요 |
| D58 | Cloudflare 무료 계정, 개인정보처리방침 운영자 이름과 문의 메일 | `wrangler login`은 사용자가 직접 |
| 출시 전 | Typecast API 키 재발급(채팅에 노출된 키 폐기, PRD O-10) | 새 키는 `.env.local`과 `wrangler secret put`에만 직접 입력 |
| D63 | 업로드 키 비밀번호 | 채팅에 붙여넣지 말고 `key.properties`에 직접 입력 |

---

## 3. 일별 계획

표기: 🧪 = 테스트 먼저(TDD), 📱 = 기기에서 확인(D25까지는 에뮬레이터, D26부터 갤럭시 노트8. 체크포인트 A 데모는 노트8이 있으면 노트8로), 👤 = 사용자 확인 필요

### M0 셋업 (D01~D05)

| 일차 | 작업 | 산출물과 완료 조건 |
|---|---|---|
| D01 | 환경 점검: Flutter 3.41, Android SDK, `adb` PATH 등록, 에뮬레이터(API 28 = 노트8과 같은 Android 9, API 36 두 개) 만들기. 모노레포 생성: `packages/ganpan_core`(dart create -t package), `app`(flutter create --org com.sehyeonkong --project-name ganpan --platforms android) | 에뮬레이터에서 기본 앱 실행. 패키지명 `com.sehyeonkong.ganpan` 확인 |
| D02 | 🧪 core 기반: `Clock`, `IdGenerator`, `RandomSource` 포트와 가짜(Fixed/Seq/Scripted), 빌더 골격, `analysis_options`(strict), `tool/check_imports.sh`(core의 flutter·dart:io import 금지 검사) | `dart test` 통과 |
| D03 | app 골격: `bootstrap.dart`(조립 지점), Riverpod `ProviderScope(overrides)`, go_router 4탭 셸, gen-l10n(en, zh, zh_Hans) 기본 문자열, 테마 토큰, 앱 아이콘 적용(`design/app-icon/`의 적응형 레이어, '가'는 경로로 변환) | 위젯 스모크 테스트 통과, 탭 전환 📱 |
| D04 | CI(`.github/workflows/ci.yml`: core, app, content 잡). `server/` wrangler 골격(`assets`만, `public/packs/manifest.json` 샘플), `wrangler dev`로 로컬 확인(배포 안 함) | GitHub에서 CI 초록 |
| D05 | 🧪 `content/tools` 패키지 골격(core 의존), YAML 스키마 정의, 샘플 항목 5개, `validate` 명령 | `dart run … validate` 통과. **M0 완료 → 병합 확인 👤** |

### M1 학습 (D06~D25)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D06 | 🧪 사전 도메인: `SignEntry`, `Translation(label, meaning, sentence)`, `ImageAsset`, `CategoryCatalog`(팩 `categories.json`, kind·essential·라이트/다크 색), JSON 직렬화, `translationFor` 대체 순서 | 테스트 15개 이상 |
| D07 | 🧪 `Normalizer`, `Jamo`(분해, 편집거리 밴드 1) | DESIGN 10.3 해당 사례 20개 |
| D08 | 🧪 `SignMatcher` ①: 브랜드 선행 대조, 정확, 별칭 | |
| D09 | 🧪 `SignMatcher` ②: Aho-Corasick, 최장·뒤쪽 우선, matchType 우선순위 | |
| D10 | 🧪 `SignMatcher` ③: 자모 퍼지(3음절 이상), exact 유형 제한. AC-15·16 사례 | 매처 테스트 30개 |
| D11 | 🧪 `Rating`, `ReviewState`, `ReviewLog`, `ReviewScheduler` 포트와 계약 테스트. `FixedIntervalScheduler`(가짜). `fsrs` 패키지 API 확인 → `FsrsReviewScheduler`(app/adapters/srs) 계약 통과 | 계약 8개 × 2 |
| D12 | 🧪 `Round`(grade: again 재삽입 3~5, undo, firstGood), `RoundPlanner`(10장 고정, 5단계 순서, 조기 복습으로 채우기, 학습 범위 `StudyScope`(All·Essentials·카테고리별·★·My Street, 안 간 정거장 카드로 채우기), 방문 경험별 기본 표지 순서) | AC-07·44·45·51 단위 테스트 |
| D13 | 🧪 `CardInteraction` 리듀서(DESIGN 3.4 표 전체), `UndoStack`(20회) | 테스트 15개 이상 |
| D14 | 🧪 `StudyRepository` 포트(회차·trip 포함), 인메모리 구현, 계약 테스트. 유스케이스: `StartRound`, `GradeCard`, `UndoLastGrade`, `ToggleFavorite`(지연 생성), `CompleteOnboarding`·`ApplyVisitExperience`(repeat = 안 본 기본 표지를 '이미 앎') | 유스케이스 테스트, AC-52 |
| D15 | Drift 스키마(DESIGN 6.3, `sessions`·`trip`·`stop_progress`·`profile` 포함), `DriftStudyRepository`와 `DriftSettingsRepository` → 계약 테스트 통과. 회차 이어하기 | 인메모리 DB로 계약 통과 |
| D16 | 🧪 `DictionaryRepository`(팩 JSON 메모리 로드), `BundledPackSource`, `LocalDictionaryResolver`, `ResolverChain`. 샘플 팩을 assets에 넣기(프로토타입 음성 26개를 m4a로 변환해 포함) | |
| D17 | `SwipeCardStack` ①: 드래그, 회전, 진행도, 도장, 임계값(30%, 800dp/s), 스프링 복귀, 날아가기, 햅틱 | 위젯 테스트: 29%/31%, 플링 📱 |
| D18 | `SwipeCardStack` ②: 3D 플립, 앞면 왼쪽 자동 플립(리듀서 연동), 뒤 카드 스케일, 프리로드, Again / ↺ / Got it 버튼, ☆ 토글(탭 분리, 스케일 애니메이션) | AC-05·06·08·09·10 위젯 테스트 |
| D19 | 🧪 음성: `VoiceProfile`, `SpeechPlan`, `SpeakText`(1·3단계), `PackAudioSource`, `JustAudioPlayer`, `FlutterDeviceTts`, 🔊 상태와 자동 재생, "device voice" 알림. Semantics 액션 | AC-31~33 📱 |
| D20 | 회차 화면: 회차 티켓 헤더(번호, 10칸 진행선과 비행기, 목적지, ⚙ 학습 범위 시트, 노선도 버튼), 카드 앞면(엽서)·뒷면(비자: 정답·발음·실제 발음·예문, PRD FR-SWIPE-02) | AC-01·11·12 📱 |
| D21 | 🧪 여행 노선 도메인: `Region`, `Stop`, `StopCatalog`(order 정렬·표시 번호), `StopRecord`, `TripProgress`(정거장 id 기준), `StarRule`, `nextStop`·완주 판정. 유스케이스 `FinishRound`·`RetryRound`·`NextFlight`·`GetRouteMap`. 정거장 40곳 `content/stops.yaml`(order 100 간격)과 선화 그림 40개를 프로토타입에서 옮김, `PackValidator` 정거장·카테고리 규칙(색 대비 포함) | AC-46·47·48 단위 테스트 |
| D22 | 🧪 자유 여행과 정거장 추가: `chooseStop`, `ChooseStop`, `ReconcileTrip`(새 정거장 NEW, 빠진 정거장 처리), RoundPlanner 자유 여행 ②단계(DESIGN 3.10). 테스트용 팩 픽스처 3개(중간 삽입 / 뒤쪽 추가 / 현재 정거장 삭제) | AC-54~57 단위 테스트 |
| D23 | 도착 화면(엽서·별·다음 정거장 또는 Trip complete·Retry/Next flight)과 노선도(지그재그 경로, 지역 띠, 지난 정거장 별, NEW 배지·새 정거장 띠, 현재 위치 스크롤, Fly to 버튼, 비행 애니메이션, 자유 여행 모드의 정거장 선택) | AC-47·48 위젯 테스트 📱 |
| D24 | 디자인 E 토큰(`ThemeExtension<GanpanTokens>`, DESIGN 7.7), 라이트 G6 / 다크 G2 배경과 도시 실루엣, 다크 종이 D1, 장식(여권 무늬·에어메일·도장), 다크 대비 점검, 설정의 화면 테마(라이트 / 다크 / 기기 설정에 맞춤, `Settings.themeMode` 저장) | AC-49, 골든 라이트/다크 |
| D25 | Claude가 사전 50항목 초안(en)과 지역 카드 120장 데이터(프로토타입 → YAML) 작성. 실기기 전체 점검, 버그 수정, 골든 테스트(카드 앞뒤 × en/zh × 라이트/다크, 도착, 노선도) | **체크포인트 A: 여행 노선 스와이프 학습 데모 👤. M1 병합 확인 👤** |

### M2 카메라 (D26~D43)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D26 | `camera`, `google_mlkit_text_recognition`, `permission_handler` 추가(설치 승인 👤). 권한 설명 화면, 거부 처리, 프리뷰 화면, 생명주기(dispose와 재초기화) | AC-13 📱 |
| D27 | `MlKitSignTextRecognizer`: NV21 → InputImage, 회전 계산, 줄(TextLine) 단위 출력과 cornerPoints, 백프레셔(busy + 150ms), 계측 로그 | 실기기에서 줄 단위 로그 확인 📱 |
| D28 | 🧪 `Quad`, `RecognizedLine`, `FrameResult`, `ViewMapping`(cover, 꼭짓점), 정규화(회전 후 크기) | 테스트 10개 |
| D29 | 🧪 `StableLineTracker`: 줄 단위 추적, IoU, 텍스트 동일성(자모 1), 다수결과 TextChanged, 0.4초, 1회, 1초 lost | AC-14 단위 테스트 |
| D30 | 🧪 `ResolveSignText`(LRU 캐시), `LinePicker`(한글 없음·2.5% 제외, 사전 먼저, 상위 10), `OverlayPlanner`(DESIGN 3.5 표 전체) | AC-37·38 단위 테스트 |
| D31 | `google_mlkit_translation` 추가(설치 승인 👤). 🧪 `TextTranslator` 포트, `TableTranslator` 가짜, 계약 테스트 → `MlKitTextTranslator`(모델 관리, 직렬 큐), `TranslateLine`(LRU 500), `EnsureTranslationModel`(Wi-Fi만) | 실기기에서 ko→en, ko→zh 번역 로그, 모델 크기 실측 📱 |
| D32 | 🧪 `PlateStyle`(중앙값, 대비 4.5 보정), `TextFit`(축소, 두 줄, 판 확장), `RingSampler`(NV21 고리 표본) | AC-40 단위 테스트 |
| D33 | 판 레이어: `CustomPaint`로 회전 판 그리기, 꼭짓점 보간, 페이드아웃, 학습 간판 표시(📖, 밑줄), 원문 버튼, 출처 표기, 모델 없음 배너. `ScriptedRecognizer` 위젯 테스트 | AC-17·39·41·43 📱 |
| D34 | 상세 시트(원문 → 키워드, 뒷면 정보, 🔊, ☆), 간단 시트(기계 번역, Machine translation 표시, Save for later 자리) | |
| D35 | 🧪 `SimilarSigns`(DESIGN 3.9 ①~⑤, 6개, 정렬 고정), `FindSimilarSigns`(zh 사용자는 ko→en 한 번 더), 시트의 Similar signs 목록과 탭 이동. 콘텐츠 YAML `related` 필드와 검증 | AC-42 |
| D36 | 플래시, 일시정지(프레임 고정 + 판 유지 + 줄 수 제한 해제), 2분 무조작 정지 | |
| D37 | 성능 측정: 안정→판 표시 p90, 프레임당 번역 10줄 시간, OCR 처리량, 배터리 30분(NFR-BATT-01), 해상도 조정. ML Kit 인식 번들과 Play 서비스 방식의 앱 크기 측정 → 결정 기록(NFR-SIZE-01) | AC-18 측정값 기록 📱 |
| D38 | 🧪 평가 세트 형식(`signs.csv`), 평가 러너(`content/tools evaluate`), `baseline.json` | CI에서 평가 실행 |
| D39 | 사전 확장 ①: 음식, 쇼핑, 의료·약국(약 60항목, en) — Claude 초안 | |
| D40 | 사전 확장 ②: 생활 서비스, 교통·숙박, 금융·공공(약 60항목) | |
| D41 | 사전 확장 ③: 나머지 업종과 프랜차이즈 50 → **200항목**. 기본 표지(`basic`) 표시: 사전 40~50개 + 지역 카드의 생존 표지. 사용자 검토 👤. 🧪 음성 생성 도구: Typecast Dart SDK(설치 승인 👤, attribution `api-page`/`claude-code`), `content/voice.json`, `index.json` 해시 비교, afconvert m4a 변환 | `validate` 통과 |
| D42 | zh-Hans 번역 초안 → 검수 요청 👤. 320항목 음성 생성(640클립) → 청취 검수 요청 👤(잘못 읽은 항목은 `speechText`로 고쳐 재생성). 평가 세트 300건(실제 OCR 결과 수집 포함), 매칭 규칙 튜닝 | 성공률 70% 이상, 음성 640클립 |
| D43 | 거리 실전 테스트(간판 30개 이상, 판 깜빡임·잘못 덮음·기계 번역 오역 기록) 📱, 버그 수정 | **체크포인트 B: 실시간 번역 덮어쓰기 데모 👤. M2 병합 확인 👤. Play 계정 등록 시작 👤** |

### M3 연결 (D44~D54)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D44 | 🧪 `ImageStore` 포트, 인메모리, `FileImageStore`(backup/local 폴더). `Cropper`(isolate, NV21 → JPEG 1024 q80) | 크롭 결과 크기 120KB 이하 |
| D45 | 🧪 `AddSignToDeck`(중복이면 사진만 추가, streetAddedAt, 퀴즈 오답 우선). 상세 시트 버튼 연결 | AC-19·20 |
| D46 | Deck 화면: Decks(팩의 카테고리 칩·덱 + My Street), ★, Unknown 탭, 덱 상세 그리드, 카드 상세(사진 목록, 덱 제외·복원) | |
| D47 | 🧪 `QuizBuilder`(다른 카테고리, label 중복 없음), `BuildQuiz`, `AnswerQuiz`, quiz_logs | |
| D48 | 퀴즈 UI: 학습 간판 "?" 배지(판 덮어쓰기 끔), 4지선다 시트, 정답 공개, 오답 후 추가 시 큐 맨 앞 | AC-21·22 📱 |
| D49 | 🧪 `SaveUnknownSign`, `RematchUnknowns`. Unknown 탭 UI | AC-23 |
| D50 | 카드 이미지 순환(사용자 사진 우선), 키워드 강조 박스(keywordBox), 사진을 못 불러왔을 때의 플레이스홀더 | |
| D51 | 저작자 표시 화면, 오픈소스 라이선스, 카드 ⓘ. `PackValidator` 라이선스 화이트리스트(NC 거부) | AC-24 |
| D52 | 실제 간판 사진 수집 ①(사전 200항목): Claude가 Wikimedia Commons 등에서 **실제 간판 사진** 수집, `images.yaml` 작성(항목당 1장 이상, 저작자와 라이선스 기록). 프로토타입의 그린 간판(SVG)은 쓰지 않는다(PRD 9.2). 위키미디어 API는 연속 요청 시 429가 나므로 간격을 둔다. 못 찾은 항목 표시 → 직접 촬영 요청 👤 | 이미지 커버리지 보고(사진 없는 항목은 팩 제외), 내장 팩 사진은 800px WebP 평균 37KB 이하(크기 예산 12MB, validate 경고 0) |
| D53 | 실제 간판 사진 수집 ②(지역 카드 120장): 프로토타입 그린 간판 116장을 실사진으로 교체. 사진은 그 정거장에서 찍지 않아도 되고 카드 단어가 또렷이 보이면 된다(PRD 9.2). 끝내 없으면 단어 교체 또는 PRD O-16 결정대로. '의원' 사진 교체(PRD O-14). 못 찾은 항목은 직접 촬영 요청 👤, 사진이 없는 항목은 팩에서 뺌 | 이미지 커버리지 보고 |
| D54 | M3 회귀 테스트 📱, 버그 수정. **테스터 모집 공지 👤** | **M3 병합 확인 👤** |

### M4 출시 준비 (D55~D65)

| 일차 | 작업 | 완료 조건 |
|---|---|---|
| D55 | 🧪 `PackManifest.parse`(경로 순회 차단), `PackStore` 계약, `FilePackStore`(staging → rename → active, 손상 시 내장 팩) | 테스트 15개 이상 |
| D56 | 🧪 `SyncContentPack`(하루 1회, minAppVersion, 데이터 절약, 해시 실패), `HttpContentPackSource`, 팩 교체 후 Rematch와 archived 처리 | AC-26·27 |
| D57 | 콘텐츠 빌드 완성: cwebp(사전 빌드 바이너리, 설치 승인 👤), EXIF 제거, 음성 단계(5단계) 연결과 `reviewed` 검사, SHA-256, manifest, `server/public/packs`와 `app/assets/pack` 생성 | `build --release --version 1` 성공, 내장 음성 4MB 이하 |
| D58 | `server/public`: `_headers`, `privacy`(en/zh-Hans/ko), `delete-account`(MVP 안내). `wrangler login`(사용자 👤) → **배포 확인 👤** → `wrangler deploy` | 앱에서 manifest 수신 확인 📱 |
| D59 | Auto Backup 규칙 XML, 🧪 `BackupBudgetPolicy`와 `EnforceBackupBudget`, 백업 상태 화면. bmgr 복원 테스트 | AC-29 📱 |
| D60 | 첫 실행 안내 4장(`PageView`, 건너뛰기, 점 표시, 언어 칩)과 방문 경험 질문(라디오 3개 + Skip, Start), `/onboarding` 라우트와 첫 실행 판별, 설정의 "Trips to Korea"·"Show intro again", TalkBack 확인(DESIGN 7.6) | AC-50·53 위젯 테스트 📱 |
| D61 | 설정 화면 완성(언어 즉시 전환, 화면 테마, 안정 시간, 번역 모델 관리, 데이터 절약, 통계·진단 내보내기) | AC-28 |
| D62 | 다국어 점검(zh-Hans 레이아웃, 한글 글꼴 locale 지정), 접근성(TalkBack, 글꼴 200%, 대비) | NFR-A11Y 📱 |
| D63 | 릴리스 빌드: 업로드 키(`key.properties`, 저장소 밖), Play App Signing, targetSdk 확인, R8 규칙(ML Kit), AAB 크기 확인, 글꼴 부분집합 | 설치 크기 80MB 이하(예산: 설계서 6.1) |
| D64 | 스토어 등록정보(en, zh-Hans): "Ganpan: Learn Korean from Street Signs", 스크린샷, 기능 그래픽, Data safety(ML Kit 진단 데이터 포함, PRD REL-05·O-15), IARC, 정책 URL | 👤 검토 |
| D65 | 전체 회귀(AC-01~30, AC-37~61), 네트워크 로그 확인(AC-30), 비행기 모드 첫 실행(AC-25) → **내부 테스트 트랙 업로드 확인 👤** → 비공개 테스트 트랙에 테스터 등록 | **체크포인트 C. M4 병합 확인 👤** |

### 비공개 테스트 (달력 14일 이상)

- 매일: Play Console 크래시와 ANR 확인, 테스터 피드백 분류(버그 / 사전 오류 / 요청).
- 사전 오류는 **앱 업데이트 없이 콘텐츠 팩**으로 고친다(팩 v2, v3 …, 배포 전 확인 👤).
- 코드 수정: `dev/hotfix-<이름>` → 테스트 → 병합 확인 👤 → 비공개 트랙 업로드.
- 14일 뒤: Play Console의 프로덕션 액세스 신청 질문에 답변 → 심사.

---

## 4. 이후 버전 개요

### v1.1 로그인·동기화 (D66~D80, 약 15일)

| 묶음 | 내용 |
|---|---|
| 서버 기반(3일) | Hono, 공통 미들웨어(요청 ID, 속도 제한, JWT, zod), D1 마이그레이션, vitest 환경 |
| 인증(4일) | 🧪 Google ID 토큰 검증(JWKS 캐시), 세션과 리프레시 토큰 회전·재사용 감지, `/v1/account` 삭제. 앱: Credential Manager, `GoogleOidcProvider` |
| 동기화(5일) | 🧪 로그 합집합, 카드 LWW, server_seq 증분 pull. 앱: `HttpSyncGateway`, 게스트 데이터 첫 업로드, 백그라운드 동기화 시점(앱 시작과 세션 종료) |
| 출시 작업(3일) | Data safety 갱신, 계정 삭제 웹 페이지, 개인정보처리방침 개정, 회귀 테스트 |

### v1.2 LLM 하이브리드 + 음성 2단계 (D81~D95, 약 15일)

| 묶음 | 내용 |
|---|---|
| 서버(4일) | 🧪 `/v1/resolve`: 입력 검증(30자, 한글), llm_cache, 일일 예산, JSON 출력 강제, 실패 시 404 |
| 앱(3일) | `RemoteLlmResolver`를 체인 끝에 추가, "AI" 배지, 오프라인이면 건너뜀 |
| 운영(3일) | 검수 도구(캐시 목록 → curated 승격 → 다음 팩), 비용 모니터링 |
| 음성 서버(3일) | 🧪 `/v1/tts`: zod 검증, KV `TTS_CACHE`, D1 `tts_usage` 한도, Typecast 어댑터(8초 제한, attribution User-Agent), 429·503 매핑. `/v1/resolve`가 새 항목의 음성을 미리 생성해 KV에 저장 |
| 음성 앱(2일) | 🧪 `CachedRemoteSpeechSource`, `FileSpeechCache`(LRU 20MB), `HttpSpeechGateway`, 1.5초 제한과 10분 쉬기, 로그인 상태 연동. AC-34~36 |

---

## 5. 위험 대응 일정 여유

- 체크포인트마다 하루씩 여유를 둔다. 일정이 밀리면 **S 우선순위 FR**(FR-SWIPE-14·15, FR-CAM-07·08, FR-MT-06, FR-SIMILAR-05, FR-ROUTE-08, FR-DECK-06·07, FR-SRS-08, FR-CONTENT-05)을 v1.0.x로 미룬다.
- M2에서 OCR 품질이 기준(70%)에 못 미치면 D42~D43를 튜닝에 쓰고, 정지 프레임 재인식과 텍스트 직접 검색을 M3 앞에 넣는다.
