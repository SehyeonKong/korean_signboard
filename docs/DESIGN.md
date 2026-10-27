# Ganpan 설계서

| 항목 | 내용 |
|---|---|
| 문서 버전 | v2.1 |
| 작성일 | 2026-10-07 (v2.1: 2026-10-26) |
| 기준 문서 | [PRD_SRS.md](PRD_SRS.md) v0.10.3 |
| 변경 | v1.1 (2026-10-07): 음성 3단계 대체 설계(15장) 추가, 포트·유스케이스·파이프라인·Worker·테스트 반영 |
| 변경 | v1.2 (2026-10-20): 카메라를 번역 덮어쓰기로 재설계(3.5), 비슷한 간판(3.9), `TextTranslator` 포트와 ML Kit 번역 어댑터(6.9), 판 색 추출(6.10), Camera 화면(7.4), 테스트 반영 |
| 변경 | v1.3 (2026-10-21): 회차(`Round`, `RoundPlanner`)와 여행 노선(`Trip`, 3.10), 카테고리 6개, 실제 발음·정거장 필드, Learn 화면(회차 티켓·도착·노선도, 7.2), 디자인 E 토큰과 라이트/다크(7.7), 콘텐츠 파이프라인의 정거장 데이터 |
| 변경 | v1.3.1 (2026-10-21): 화면 테마 설정 `Settings.themeMode`(라이트 / 다크 / 기기 설정에 맞춤) → `MaterialApp.themeMode`(7.6·7.7) |
| 변경 | v1.3.2 (2026-10-21): 외부 검토 반영 — 카드 뒷면에서 손글씨 메모 제거(7.2), 팩 음성 640클립·약 6.4MB(15.7·15.8), 정거장별 지역 카드 수 규칙 보류(3.7) |
| 변경 | v1.4 (2026-10-21): 첫 실행 안내와 방문 경험 — `VisitExperience`, RoundPlanner의 기본 표지 규칙(3.3), `ApplyVisitExperience`·`CompleteOnboarding`(5장), 안내 화면(7.6), `basic` 필드 |
| 변경 | v1.5 (2026-10-21): 여행 노선을 정거장 id 기준으로 재설계(3.10) — 완주 후 자유 여행, `StopCatalog`(팩 `stops.json`, order 정렬·중간 삽입), 팩 갱신 시 `ReconcileTrip`, `ChooseStop`, `stop_progress` 테이블 |
| 변경 | v1.6 (2026-10-21): 카테고리를 팩 데이터로 — `enum Category` 대신 `CategoryCatalog`(3.1), 학습 범위 `StudyScope`(3.3), 색 토큰을 팩에서(7.7), 덱·범위 시트(7.2·7.5), 검증과 테스트 |
| 변경 | v1.7 (2026-10-21): M1 구현 반영 — `Card` → `StudyCard`(Flutter Card와 이름 충돌), `ReviewState.step`·`ReviewScheduler.assumeKnown`, 조기 복습 규칙(3.3), `Round.grade`는 난수 함수를 받음(domain은 포트를 모른다), `DictionaryRepository.categories()/stops()`, `TripProgress.begin`·NEW 기준(3.10), `SetVisitExperience`, 학습 탭은 상태로 세 화면 전환(7.1), food·medical 라이트 색 대비 맞춤(7.7), 이미지 id는 항목별·라이선스에 PD(3.7), 개발용 팩 빌드(12), 골든 기준 macOS(10·13) |
| 변경 | v1.9 (2026-10-26): M4 구현 반영 — 팩: `PackManifest.parse`(경로 차단)·순수 `Sha256`·`PackStore`(내장 팩 위 설치, `.index.json`, 부분 설치)·`SyncContentPack`(데이터 절약은 사진·음성만 미룸)·`AfterPackChange`·`ContentPackBoot`, 빌드가 `pack_index.json`·manifest 생성(6.5). 백업 규칙은 `root` 도메인(`app_flutter`는 files 밑이 아님)·`PruneMissingPhotos`(6.6). 첫 실행 안내·설정 마무리(7.6). 판 글자는 시스템 배율 없이, `LinePicker` 겹침 제거(3.5·7.4, 노트8). 글꼴 부분집합 Ganpan Sans KR(6.1). 통계 `ExportStats`·Drift v3 counters. v1.8 (2026-10-26): M3 구현 반영 — `ImageStore`는 바이트만(read·delete 추가, 메타데이터는 StudyRepository의 image_assets), `SignPhotoCapture`·`CroppedPhoto`(인식기가 마지막 프레임에서 판 주변을 잘라 줌, 판 탭 순간 캡처), `CropPlan`(core, 순수), StudyRepository M3 메서드(사진·우선 큐·퀴즈·미등록), `SetInDeck`·`RemoveCardPhoto`·`DeleteUnknownSign`, `SaveUnknownSign`은 SaveResult(saved·photoAdded·alreadySaved)(4·5장). Drift v2 테이블과 v1→v2 마이그레이션(6.3), Cropper(6.2), 퀴즈 토글(7.4), Deck 화면(7.5), `PackValidator` 사진 라이선스 검사(3.7). v1.7.4: 노트8 번역 우선순위 재측정(6.1). v1.7.3: D42 — 매칭: brand가 아닌 항목의 라틴·숫자 단어 대조, OCR 오타 비용(비슷한 자모 짝 반값, 2음절도 짝 1개), 부분 포함과 겹치는 퍼지 창 제외(3.2). 평가 세트 300건 99.7%. v1.7.2: 앱 크기 목표 80MB와 항목별 예산, validate 예산 경고(6.1). v1.7.1 (2026-10-23): D41 — 음성 생성 도구 구현(15.7). D40 — 라틴 섞인 단어의 한글 조각 색인 제외, 별칭으로 우선순위 막기(3.2). D39 — 부분 포함보다 긴 퍼지 우선(3.2). D37 — 노트8 성능·앱 크기 실측과 번역 우선순위·동시 2줄, 모델 번들 결정(6.1). D38 — 평가 러너·signs.csv 형식·기준선(12). D36 — 플래시·일시정지·대기(7.4). D35 — SimilarSigns·FindSimilarSigns 구현 세부, 시트 안 이동(3.9). D34 — 상세·간단 시트(7.4). D33 — 판 레이어 구현(7.4), `PlateColorSampler` 포트. D31 — TextTranslator.close, TranslateLine·EnsureTranslationModel, CameraOverlayModel(6.9). D32 — PlateStyle·TextFit·RingSampler 구현 세부(3.5, 6.10). D30 — `Lru`, `ResolveSignText` 캐시 규칙, LinePicker 판 높이·잘린 줄, OverlayPlanner 입력 `MatchResult`(3.5, 5). D29 — StableLineTracker 구현 세부와 움직임 허용(`maxShift`·`maxSizeRatio`, 3.5). D28 — `ViewMapping.cover`·`isVisible`. D27 — `SignTextRecognizer.recognize(frame, timestamp)`, 백프레셔 `FrameGate`와 루프 `RecognizeFrames`(core), `NormRect`는 기존 사진 키워드 상자와 같은 형(x·y·w·h), `CameraFeed.frames`, 한국어 모델 번들(6.1). D26 — 카메라 권한 포트 `CameraPermission`(4), 프리뷰는 위젯이라 앱 UI 쪽 포트 `CameraFeed`, 상태 기계 `CameraSession`과 탭·앱 생명주기(7.4), 매니페스트 권한은 CAMERA만 |
| 변경 | v2.0 (2026-10-26): 임시 그린 간판(PRD 9.2 v0.11) — `ImageSource.drawn`(카드 출처 "Drawn sign · real photo coming soon"), `PackValidator`는 drawn에 경고만. 도구: `tool/draw_signs.py`(지역 카드는 프로토타입 SVG에서 영어 줄 제거, 나머지는 카테고리 틀 → 헤드리스 크롬 래스터 → cwebp q60 720px, 원본 `design/signs/*.svg`, 파일명 `<id>_drawn.webp`), `tool/replace_photo.py`(`content/photos_inbox/<id>.jpg` → 방향 보정·EXIF 제거·WebP q50 720px·Vision OCR로 keywordBox·`images.yaml` drawn→own·팩 다시 빌드). 실사진 교체는 데이터만 바뀌고 앱 코드는 그대로 |
| 변경 | v2.2 (2026-10-27): `ImageSource.edited`(PRD v1.0.2) — 위키미디어 사진의 간판 글자를 바꾼 임시 사진. 카드 ⓘ·출처 화면은 cc와 같이 다루고 뒷면 출처에 "sign text edited". `PackValidator`는 저작자 표시 필수 + 경고. 도구 `tool/swap_signs.py`(sheet: 후보 대조표, make: plan.json대로 글자 지우기(고른 판은 2차 곡면, 질감은 인페인트) → 원래 글자 색으로 키워드 → 4:3 자르기 → WebP q50 720px → Vision 확인 → images.yaml edited). `replace_photo.py`는 edited도 교체. 배경 사진은 한 번만 쓰고 나머지는 `tool/render_signs.py`(SVG 장면 → 헤드리스 크롬 → 카메라 효과(원근·피사계 심도·비네팅·노이즈) → Vision 확인 → drawn 기록)로 그린다 |
| 변경 | v2.1 (2026-10-26): v1.0.1 — 완주 전 다시 하기(`TripProgress.revisiting`·`frontier`·`canChoose`, `ChooseStop`은 열린 회차를 채점 여부와 상관없이 닫음, 노선도는 지나온 길을 마지막 별 정거장까지 그림), 자동 재생 기본 꺼짐(설정 키 `auto_play_on_flip`, 예전 `auto_play` 값은 무시) |
| 다음 문서 | [IMPLEMENTATION_PLAN.md](IMPLEMENTATION_PLAN.md) |

이 문서는 PRD_SRS의 요구사항(FR, NFR, AC)을 **어떻게 구현할지** 정한다. 요구사항 자체는 PRD_SRS가 원본이다.

---

## 1. 설계 원칙

| 원칙 | 이 프로젝트에서의 적용 |
|---|---|
| 변경에 강한 구조 | OCR 엔진, DB, TTS, 로그인 공급자, LLM이 바뀌어도 `ganpan_core`는 바꾸지 않는다 |
| 경량 헥사고날 | 계층은 Domain, Application, Adapters 3개뿐이다. Domain과 Application은 순수 Dart 패키지로 분리한다 |
| 의존성 주입 | 유스케이스는 생성자로 포트를 받는다. 조립은 `app/lib/bootstrap.dart` 한 곳에서 한다. 전역 싱글턴에 직접 접근하지 않는다 |
| TDD | core의 모든 클래스는 테스트를 먼저 쓴다. 어댑터는 포트 계약 테스트를 통과해야 한다 |
| 테스트 가능한 구조 | 시간, ID, 난수, OCR, 네트워크, 파일을 포트로 뺀다. 포트마다 인메모리 가짜와 픽스처 빌더를 둔다 |
| UI 로직도 순수하게 | 스와이프 카드의 상태 전이, 줄 안정 판정, 좌표 변환, 판 색·글자 맞춤처럼 UI에 가까운 규칙도 core의 순수 함수나 리듀서로 만들어 위젯 없이 테스트한다 |
| 변경 주기로 나누기 | 사전과 이미지(콘텐츠 팩)는 앱 릴리스와 분리해 배포한다 |
| 안전한 기본값 | 네트워크 전송, 동기화, 집계는 기본 꺼짐. 실패하면 마지막 정상 상태를 유지한다 |

---

## 2. 저장소와 패키지 구조

```
korean_signboard/
├─ packages/ganpan_core/                 # 순수 Dart (Flutter 의존 금지)
│  ├─ lib/
│  │  ├─ ganpan_core.dart                # 공개 API export
│  │  └─ src/
│  │     ├─ domain/
│  │     │  ├─ dictionary/               # SignEntry, Translation, ImageAsset, CategoryCatalog
│  │     │  ├─ matching/                 # Normalizer, Jamo, AhoCorasick, SignMatcher
│  │     │  ├─ study/                    # Card, ReviewState, ReviewLog, Rating, Round, RoundPlanner
│  │     │  ├─ trip/                     # Stop, TripProgress, StarRule(여행 노선)
│  │     │  ├─ interaction/              # CardInteraction(스와이프 상태 리듀서), UndoStack
│  │     │  ├─ camera/                   # RecognizedLine, StableLineTracker, ViewMapping, LinePicker, PlateStyle, TextFit, OverlayPlanner
│  │     │  ├─ similar/                  # SimilarSigns(글자 기준 후보 점수와 정렬)
│  │     │  ├─ quiz/                     # QuizBuilder
│  │     │  ├─ content/                  # PackManifest, PackValidator
│  │     │  └─ backup/                   # BackupBudgetPolicy
│  │     └─ application/
│  │        ├─ ports/                    # 포트 인터페이스 전부
│  │        └─ usecases/                 # 유스케이스 전부
│  └─ test/
│     ├─ fakes/                          # 인메모리 어댑터, FixedClock, SeqIdGenerator, ScriptedRandom
│     ├─ builders/                       # SignEntryBuilder, CardBuilder, BlockBuilder …
│     └─ contracts/                      # 포트 계약 테스트(앱 어댑터도 재사용)
├─ app/                                  # Flutter (com.sehyeonkong.ganpan)
│  ├─ lib/
│  │  ├─ main.dart                       # runApp(ProviderScope(overrides: bootstrap()))
│  │  ├─ bootstrap.dart                  # 조립 지점
│  │  ├─ adapters/
│  │  │  ├─ ocr/                         # MlKitSignTextRecognizer, FrameConverter, RingSampler(판 색 추출)
│  │  │  ├─ translate/                   # MlKitTextTranslator(모델 관리 포함)
│  │  │  ├─ db/                          # Drift 스키마, DriftStudyRepository, DriftSettingsRepository
│  │  │  ├─ content/                     # BundledPackSource, HttpContentPackSource, FilePackStore
│  │  │  ├─ images/                      # FileImageStore, Cropper(isolate)
│  │  │  ├─ srs/                         # FsrsReviewScheduler
│  │  │  ├─ voice/                       # PackAudioSource, FileSpeechCache, HttpSpeechGateway, JustAudioPlayer, FlutterDeviceTts
│  │  │  └─ system/                      # SystemClock, UuidGenerator, DartRandomSource
│  │  ├─ ui/
│  │  │  ├─ providers.dart               # 유스케이스 프로바이더(기본값은 throw → bootstrap에서 주입)
│  │  │  ├─ learn/ camera/ deck/ settings/ onboarding/
│  │  │  └─ common/                      # 테마, 스타일, 공용 위젯
│  │  └─ l10n/                           # app_en.arb, app_zh.arb, app_zh_Hans.arb
│  ├─ assets/pack/                       # 내장 콘텐츠 팩(빌드 도구가 생성)
│  ├─ test/                              # 위젯·어댑터 테스트
│  └─ integration_test/                  # 기기 통합 테스트
├─ content/
│  ├─ entries/*.yaml                     # 사전 원본(카테고리별 파일)
│  ├─ images/                            # 원본 이미지 + images.yaml(메타)
│  ├─ eval/signs.csv                     # 평가 세트
│  └─ tools/                             # Dart CLI (ganpan_core 의존)
├─ server/                               # Cloudflare Worker
│  ├─ wrangler.jsonc
│  ├─ public/                            # 정적 자산: packs/, privacy/, delete-account/, _headers
│  └─ src/                               # (v1.1~) API Worker
└─ .github/workflows/ci.yml
```

**계층 규칙**
- `ganpan_core`는 `dart:io`, `package:flutter`를 import하지 않는다. CI의 `tool/check_imports.sh`가 이를 검사한다.
- `domain/`은 `application/`을 import하지 않는다.
- `app/lib/ui/`는 `adapters/`를 직접 import하지 않는다. 유스케이스 프로바이더만 쓴다.

---

## 3. 도메인 모델

### 3.1 사전

```dart
enum MatchType { category, brand, exact }
// 카테고리는 팩 데이터다(PRD FR-CAT). 코드에 목록을 고정하지 않는다
enum CategoryKind { place, sign }                     // 카드 앞면 질문을 정한다
final class Category { String id; int order; Map<String,String> name; CategoryKind kind; bool essential; Color light, dark; }
final class CategoryCatalog {                         // 활성 팩의 categories.json
  List<Category> get ordered;                         // order 오름차순
  Category? byId(String id);
  Category get fallback;                              // 알 수 없는 id용(회색, kind place). 팩 검증이 막지만 앱은 죽지 않게
}
enum EntrySource { curated, llm, user }
enum ReviewStatus { reviewed, unreviewed }

final class Translation {
  final String label;     // 짧은 이름(3단어 이내). 정확 일치 판, 비슷한 간판 목록, 퀴즈 보기에 씀. 예: "Snack bar"
  final String meaning;   // 설명 1~2문장
  final String sentence;  // 한국어 한 문장의 번역
}

final class SignEntry {
  final String id;                  // 영문 슬러그, 팩 사이에서 불변
  final String keyword;             // 한글
  final List<String> aliases;       // 한글 별칭 또는 브랜드 원문(라틴 포함 가능)
  final MatchType matchType;
  final String categoryId;          // CategoryCatalog의 id
  final String romanization;
  final String? pronunciation;      // 실제 발음(표기와 다를 때만). 예: "약꾹"
  final String? stopId;             // 지역 카드면 정거장 id(3.10)
  final bool basic;                 // 기본 표지(PRD FR-ONBOARD-04). 기본 false
  final String sentenceKo;
  final Map<String, Translation> translations; // BCP-47 태그
  final List<String> imageIds;
  final List<String> related;       // 비슷한 간판으로 먼저 보여줄 entryId(선택, 큐레이션)
  final EntrySource source;
  final ReviewStatus reviewStatus;

  Translation translationFor(String localeTag); // 정확한 태그 → 언어 부분만 → "en"
}

final class ImageAsset {
  final String id;
  final ImageSource source;          // cc, own, user
  final String? license, author, sourceUrl, attribution;
  final NormRect? keywordBox;        // 0~1 정규화
  final String path;                 // 팩 상대 경로 또는 앱 내부 경로
}
```

> PRD 7.1에 `translations[*].label`을 추가한다(PRD v0.3에 반영).

### 3.2 매칭

```
SignMatcher.build(List<SignEntry>) → SignMatcher
SignMatcher.match(String raw) → MatchResult?   // (entry, kind, matchedText, span)
```

1. **브랜드 선행 대조**: `raw`를 대소문자 무시, 공백 제거한 형태로 바꾸고 brand 항목의 별칭(라틴 포함)과 부분 포함 대조한다. 예: "GS25 편의점"이면 GS25가 걸린다.
   - **낱말 대조(D42)**: brand가 아닌 항목의 라틴·숫자가 섞인 단어(`119안전센터`, `108계단`, `COFFEE`)도 같은 방식으로 통째로 대조한다. 브랜드가 하나라도 걸리면 브랜드가 먼저다("EDIYA COFFEE" → 이디야). 이런 단어의 한글 조각('안전센터', '계단')은 색인하지 않으므로(D40), 이 단계가 없으면 '119안전센터'가 아무것도 못 찾고 '108계단'이 '계단'으로 잡혔다. 결과 종류는 전체가 그 단어면 exact, 아니면 partial.
2. **정규화**(`Normalizer`): NFC, 공백·기호 제거, 라틴·숫자 제거 → 한글 문자열 `h`.
3. **정확 일치**: `h == keyword` 또는 `h == alias`.
4. **부분 포함 최장 일치**: 모든 키워드와 한글 별칭으로 Aho-Corasick 오토마톤을 만든다. `h`에서 걸린 후보 중 다음 순서로 고른다. ① matchType 우선순위(brand > category > exact), ② 길이가 긴 것, ③ 뒤쪽에 나온 것(한국 간판은 업종이 상호 뒤에 붙는 경우가 많다. 예: "행복분식").
5. **자모 퍼지**: `h`의 길이 k 슬라이딩 창(k = 키워드 음절 수)을 자모 열로 분해하고, **OCR 오타 비용**(`Jamo.ocrCost`, 반 단위 정수)이 한도 안인 첫 후보를 고른다. 비용은 Levenshtein에서 치환만 차등: 획 하나 차이로 OCR이 헷갈리는 짝(ㄱ/ㄲ·ㄷ/ㄸ·ㅂ/ㅃ·ㅅ/ㅆ·ㅈ/ㅉ·ㄱ/ㅋ·ㄷ/ㅌ·ㅈ/ㅊ·ㅇ/ㅎ, ㅏ/ㅑ·ㅓ/ㅕ·ㅗ/ㅛ·ㅜ/ㅠ·ㅐ/ㅒ·ㅔ/ㅖ·ㅐ/ㅔ, 같은 자리끼리)은 1, 나머지 치환·삽입·삭제는 2. 한도는 **3음절 이상 3**(자모 1개 + 비슷한 짝 1개: 실제 OCR '삼접살' → 삼겹살), **2음절 1**(비슷한 짝 1개만: '약굮' → 약국, '붐식'·'식단'은 아님). ㅂ/ㅍ은 갈비/갈피처럼 낱말이 갈려 짝에서 뺀다. DP 전에 다른 음절이 3음절 이상은 2개, 2음절은 1개를 넘는 창은 버린다(D42 실측: 평가 300건 평균 0.29ms/줄, 최악 1.9ms — 퍼지를 넓히기 전 0.27ms·2.5ms). **4단계에서 후보가 있어도, 그보다 긴 키워드가 퍼지로 맞으면 퍼지를 고른다**(D39: '식당'을 넣자 OCR 오타 '산겹살식당'이 Restaurant로 바뀐 회귀 방지). 단, **4단계 후보의 글자와 겹치는 창은 보지 않는다**(D42: '어린이공원'의 '이공원'이 이용원으로 잡힘 — 바르게 읽힌 '공원'을 오타로 다시 읽지 않는다).
6. 아무것도 없으면 `null`.

- `Jamo.decompose`: 가(U+AC00)~힣(U+D7A3)을 초성 = (c − 0xAC00) ÷ 588, 중성 = (c − 0xAC00) % 588 ÷ 28, 종성 = (c − 0xAC00) % 28로 나눈다. 종성이 0이면 생략한다.
- `exact` 유형은 3단계에서만 매칭한다(오탐 방지용. 예: 너무 일반적인 단어). 예: 마트('스마트폰' 안에 들어 있음, D39).
- 라틴·숫자가 섞인 키워드·별칭(PC방, 지에스25)은 한글 조각을 3·4·5단계 색인에 넣지 않는다. '방' 같은 짧은 조각이 다방·세탁방에 걸리기 때문이다(D40). 그런 단어는 brand 유형으로 두고 1단계로만 찾는다.
- 같은 길이·같은 순위면 뒤쪽을 고르므로, 업종 단어 뒤에 일반 단어가 붙는 간판은 긴 별칭으로 막는다(내과의원 → 내과, 택시 타는 곳 → 택시).
- 규모: 항목 수천 개까지 메모리 색인으로 충분하다. 빌드는 앱 시작이나 팩 교체 때 한 번 한다(isolate 불필요, 200항목에서 10ms 미만 목표).

### 3.3 학습

```dart
enum Rating { again, good }
enum SrsPhase { fresh, learning, review, relearning }

final class StudyCard {        // Flutter의 Card 위젯과 이름이 겹치지 않게(v1.7)
  String entryId;
  bool favorite;
  bool inDeck;              // false = 사용자가 덱에서 뺌(FR-DECK-06)
  bool archived;            // true = 콘텐츠 팩에서 사라진 entry(FR-CONTENT-04)
  DateTime? streetAddedAt;  // 카메라에서 덱에 추가한 시각. null이 아니면 My Street에 속함
  DateTime updatedAt;
}
final class ReviewLog { String id; String entryId; Rating rating; DateTime reviewedAt; String roundId; bool undone; }
final class ReviewState { String entryId; SrsPhase phase; double? stability, difficulty; int? step; DateTime due; int reps, lapses; DateTime? lastReview; }  // step = FSRS learning 단계
```

**카드 지연 생성**: 내장 entry는 모두 처음부터 카테고리별 기본 덱에 속한다. `Card` 행은 처음으로 채점하거나, ☆를 누르거나, 덱에서 빼거나, 카메라에서 추가할 때 만든다. 행이 없는 entry는 `favorite=false, inDeck=true, archived=false`로 본다. 새 카드 후보는 학습 범위 안에서 ReviewState가 없고 `inDeck && !archived`인 entry이다.

**Round**(회차, 불변 값 객체, 모든 연산이 새 인스턴스를 반환. v1.2까지의 StudySession을 대체)

| 필드 | 설명 |
|---|---|
| `id`, `no` | 회차 ID, 회차 번호(01, 02…) |
| `stopId` | 이 회차의 정거장 |
| `queue` | 남은 entryId 목록. 맨 앞이 현재 카드 |
| `entryIds` | 처음에 뽑은 10장(Retry에 씀) |
| `done` | 처리된 entryId 집합 |
| `firstPass` | entryId → 첫 채점 결과(별 계산용) |
| `history` | 되돌리기 스택(최대 20) |

| 연산 | 규칙 |
|---|---|
| `grade(rating, random)` | good: 맨 앞 제거, done에 추가. again: 맨 앞 제거, 남은 개수가 n일 때 `min(n, 3 + random.nextInt(3))` 위치에 다시 넣음(n = 0이면 바로 다시 맨 앞) |
| `undo()` | history에서 꺼내 queue, done, firstPass를 복원 |
| `isFinished` | queue가 비면 true |
| `firstGood` | 처음 채점이 good인 수(별 계산, 도착 화면) |

**RoundPlanner**(순수, PRD FR-SRS-02): `plan({scope, stops, currentStop, now, priority, visit}) → List<entryId>(10장)`
1. 후보 = 학습 범위 안에서 `inDeck && !archived`인 entry. 범위는 `sealed class StudyScope = All | Essentials | Category(id) | Favorites | MyStreet`이다. `Essentials`는 `catalog`에서 `essential`인 카테고리의 합집합이다.
2. 순서: ① priority(퀴즈 오답 후 추가) ② 현재 정거장의 새 지역 카드 ③ 만기 복습(due ≤ now, 오래된 순) ④ 지나온 정거장의 새 지역 카드 ⑤ `stopId`가 없는 새 카드(추가 순).
2a. 범위가 `All`이 아니면 ⑤ 뒤에 ⑥ 아직 안 간 정거장의 새 지역 카드(order 순)를 붙인다(고른 범위가 비지 않게, PRD FR-SRS-08).
3. 앞에서부터 10장. 1~9장이면 **이미 채점한 카드(reps > 0)** 중 due가 가까운 순으로 채운다(조기 복습). 0장이면 조기 복습 없이 빈 목록(노선도에 "All caught up", 프로토타입과 같음). '이미 앎'으로 시작해 한 번도 채점하지 않은 카드는 만기 전에 꺼내지 않는다(AC-52).
   - `Round.grade(rating, nextInt)`: domain은 포트를 import하지 않으므로 `RandomSource.nextInt`를 함수로 받는다.
4. `ROUND_SIZE = 10`은 상수다(설정 없음).
5. **방문 경험**(`enum VisitExperience { first, once, repeat }`, 답 없음 = `once`)으로 새 카드 순서를 조정한다(PRD FR-ONBOARD-04).
   - `first`: 2의 ④⑤에서 `basic` 카드를 먼저 모아 ③ 바로 뒤에 둔다 → ① → ② → ③ → 기본 표지(④⑤에서) → ④ 나머지 → ⑤ 나머지.
   - `once`, `repeat`: ⑤ 안에서 `basic`이 아닌 카드를 먼저, `basic`을 뒤로(안정 정렬, 원래 추가 순 유지).
   - 현재 정거장 카드(②)와 복습(③)의 순서는 방문 경험과 상관없이 그대로다.

### 3.4 스와이프 상호작용 리듀서 (`CardInteraction`)

스와이프 위젯이 어떤 효과를 낼지는 순수 리듀서가 정한다. 위젯은 결과 효과를 애니메이션으로 실행하기만 한다.

```
상태: face ∈ {front, back}, preGraded ∈ {none, again}
이벤트: tap, swipeRight, swipeLeft, tapGood(✓), tapAgain(✕)
효과: flip, grade(Rating), dismiss(direction), springBack, stamp(kind)
```

| 상태 | 이벤트 | 효과 | 다음 상태 |
|---|---|---|---|
| front, none | tap | flip | back, none |
| front, none | swipeRight / ✓ | grade(good), dismiss(right) | (다음 카드) |
| front, none | swipeLeft / ✕ | grade(again), springBack, flip | back, again |
| back, none | tap | flip | front, none |
| back, none | swipeRight / ✓ | grade(good), dismiss(right) | (다음 카드) |
| back, none | swipeLeft / ✕ | grade(again), dismiss(left) | (다음 카드) |
| back, again | swipeRight / swipeLeft / ✓ / ✕ | dismiss(방향, ✓/✕는 각각 right/left) — **채점 없음** | (다음 카드) |
| back, again | tap | flip | front, again |
| front, again | 모든 스와이프·버튼 | dismiss(방향) — 채점 없음 | (다음 카드) |
| front, again | tap | flip | back, again |

- 드래그 중 도장: `preGraded == again`이면 방향과 상관없이 "NEXT →"를 보여준다. 아니면 오른쪽 "GOT IT ✓", 왼쪽 "AGAIN ✕".
- 세로 드래그는 이벤트를 만들지 않는다(FR-SWIPE-12).
- 되돌리기: `UndoStack` 항목 = (round 스냅샷, 그 카드의 face와 preGraded, 무효화할 ReviewLog id). 아직 dismiss하지 않은 `back, again` 상태에서 ↺를 누르면 그 카드의 Again 기록을 무효화하고 `front, none`으로 돌아간다.

### 3.5 카메라 (번역 덮어쓰기, PRD v0.6)

아이폰 번역 앱처럼 **한글 줄을 판으로 덮고 그 위에 번역문을 쓴다.** 규칙은 모두 core의 순수 함수로 두고, 앱은 그리기만 한다.

```dart
final class Quad { Point tl, tr, br, bl; }                 // 0~1 정규화, 똑바로 세운 이미지 기준
final class RecognizedLine { String text; Quad quad; NormRect box; double? confidence; }
final class FrameResult { Duration timestamp; List<RecognizedLine> lines; Size imageSize; }
```

- 인식 단위는 ML Kit의 **줄(TextLine)**이다. 블록은 여러 줄을 묶어 판이 너무 커지므로 쓰지 않는다. `quad`는 ML Kit `cornerPoints`이고 `box`는 그 외접 사각형이다.
- 각도 `angle = atan2(tr.y − tl.y, tr.x − tl.x)`. 판은 같은 각도로 돌려 그린다.

**StableLineTracker**(순수, 시간은 `FrameResult.timestamp`로만 받음. v1.1의 DwellTracker를 대체)

| 파라미터 | 기본값 |
|---|---|
| `stableFor` | 400ms (설정 200 / 400 / 800) |
| `iouThreshold` | 0.5 |
| `lostAfter` | 1000ms |
| `voteWindow` | 최근 5프레임 |
| `maxShift` | 1.0 (IoU가 모자랄 때 중심 이동 한도 = 트랙 상자 긴 변 × 1.0, 픽셀 기준. 0이면 끔) |
| `maxSizeRatio` | 1.5 (위 경우 가로·세로 크기 비 한도) |

- `update(FrameResult)` → `List<TrackEvent>`. 이벤트: `TrackStarted`, `TrackMoved(quad)`, `StableReached(trackId, text)`, `TextChanged(trackId, text)`, `TrackLost(trackId)`.
- 같은 트랙 판정: (정규화 텍스트가 같음 **또는** 자모 편집거리 ≤ 1) **그리고** (IoU ≥ 0.5 **또는** 크기 비 ≤ 1.5이고 중심 이동 ≤ 긴 변 × `maxShift`). 짝짓기 점수는 IoU로 맞으면 1 + IoU, 거리로 맞으면 1 − 이동/한도라 겹침으로 맞는 쌍이 먼저다. 노트8에서 OCR 한 번에 0.2~0.5초라 폰을 돌리면 IoU만으로는 트랙이 자주 끊겼다(안정 23회에 lost 68회, PRD v0.10.2).
- 트랙의 텍스트는 최근 5프레임 다수결이다. 다수결 결과가 바뀔 때만 `TextChanged`를 낸다(판 깜빡임 방지, FR-OVERLAY-07).
- `StableReached`는 트랙마다 한 번만 낸다.
- 구현 세부(D29): 정규화는 `Normalizer.brandKey`(공백·기호 제거, 소문자), 자모 비교는 트랙의 다수결 글자와 최근 글자 둘 다와 한다. 한 프레임에서 여러 줄이 한 트랙을 노리면 IoU가 큰 쌍부터 짝짓는다. `StableReached`는 그 줄이 보인 프레임에서만(첫 관측 후 `stableFor` 이상) 낸다. 다수결 동률이면 가장 최근 글자. `TextChanged`는 안정 뒤에만 낸다(안정 전 변화는 `StableReached`의 글자에 반영). 잃은 뒤 다시 보이면 새 트랙(id 새로)

**ViewMapping**: `mapToView(Point p, Size image, Size view, BoxFit.cover) → Offset`(꼭짓점마다 적용)
- `scale = max(view.w / image.w, view.h / image.h)`
- `offset = ((view.w − image.w × scale) / 2, (view.h − image.h × scale) / 2)`
- `p′ = (p.x × image.w × scale + offset.x, p.y × image.h × scale + offset.y)`
- 후면 카메라만 쓰므로 좌우 반전은 없다. 회전은 OCR 단계에서 이미 똑바로 세운 좌표다(6.1).

**LinePicker**(FR-CAM-06)
1. 버린다: 한글이 한 글자도 없는 줄, 판 높이(화면 기준) < 화면 높이 × 2.5%.
2. 점수 = 박스 넓이 × (1 − 화면 중앙까지 정규화 거리).
3. 사전에 매칭된 줄을 먼저, 그다음 점수 순으로 최대 `maxLines`(10)개. 일시정지 프레임에서는 `maxLines = ∞`.
4. 구현(D30): 판 높이 = 판의 두 변(윗·아랫변 평균, 왼·오른변 평균) 중 짧은 쪽(세로 간판이면 글자 폭). 화면 밖으로 잘린 줄(`ViewMapping.isVisible` 거짓)도 뺀다. 중앙과의 거리는 화면 대각선 절반으로 나눠 0~1로 자른다.

**PlateStyle**(FR-OVERLAY-02, 순수)
- 입력: 줄 quad 바깥의 고리 3개(줄의 짧은 변 대비 12% / 25% / 40% 떨어진 곳)에서 각각 뽑은 RGB 표본 최대 64개(6.10).
- 고리마다 채널별 중앙값과 중앙 절대 편차를 구하고, **색이 가장 고른 고리**의 중앙값을 판 색으로 쓴다. 글자 테두리·그림자가 바로 옆 고리에 섞이는 간판(프로토타입의 '나도먹고너도먹고')에서 필요했다. 표본이 8개 미만이면 반투명 검정(#000000, 알파 0.72).
- 표본은 화면에 보이는 색과 같은 sRGB로 변환한 값이어야 한다(Display P3 사진에서 값이 달라짐).
- 글자 색 후보 `#111111`, `#FFFFFF` 중 판 색과 WCAG 대비가 큰 것. 둘 다 4.5 미만이면 판 색을 명도 방향으로 20%씩 옮겨 4.5 이상이 될 때까지 반복(최대 3회).
- 구현(D32): 중앙값은 정렬 후 가운데(짝수면 위쪽) 값, 고름 = 채널별 중앙 절대 편차의 합. 명도 이동은 글자가 흰색이면 판을 ×0.8(어둡게), 어두운 글자면 흰색 쪽으로 20%.

**TextFit**(FR-OVERLAY-03, 순수, 글자 폭 측정은 함수로 주입)
- `fit(text, Size plate, double Function(String, double size) widthOf) → FitResult{size, lines, plate′, ellipsis}`
- 가로 줄: 시작 크기 = 판 높이 × 0.8. ① 원래 폭 안에서 줄여 보되 판 높이 × 0.5(최소 11sp)까지만 줄인다. ② 그래도 넘치면 **판을 가운데 기준으로 최대 1.6배 넓혀** 같은 크기 범위에서 다시 맞춘다(번역문이 원문보다 긴 경우가 많아 글자를 지나치게 줄이지 않기 위해). ③ 그래도 넘치면 11sp까지 줄이고 두 줄로 나눠(단어 경계) 판 높이를 늘린다. 끝에 말줄임.
- 세로 간판(높이 > 폭 × 1.5): 시작 크기 = 판 폭 × 0.6, 여러 줄 허용, 넓힐 때는 최대 2.2배.
- 앱은 `TextPainter`로 `widthOf`를 만든다. core 테스트는 고정 폭(글자당 0.55em) 가짜를 쓴다.
- 구현(D32, 프로토타입 `fitText`와 같은 수치): 여백 = max(2, 판 짧은 변 × 6%), 시작 크기 상한 64, 바닥 크기 = max(11, 판 높이(세로 간판은 폭) × 0.5), 줄 높이 1.12. ③단계는 판 높이를 1.5배까지 늘린다. 한 단어가 폭을 넘으면 CJK(띄어쓰기 없는 중국어 번역 등)는 글자 단위로 나누고 라틴 단어는 그 크기에서 실패로 본다. 말줄임은 11에서 글자 단위로 자르고 '…'.

**OverlayPlanner**(FR-OVERLAY-04·05, 순수): 트랙마다 판에 쓸 내용을 정한다.

| 사전 매칭 | 기계 번역 | 판 글 | 표시 | 탭하면 |
|---|---|---|---|---|
| 정확·별칭 일치 | 무관 | 사전 label | 📖 + 카테고리 밑줄 | 상세 시트 |
| 부분 포함(상호 + 키워드) | 있음 | 줄 전체 기계 번역 | 📖 + 카테고리 밑줄 | 상세 시트 |
| 부분 포함 | 없음(모델 없음) | 원문 나머지 + " · " + label (예: "행복 · Snack bar") | 📖 | 상세 시트 |
| 없음 | 있음 | 기계 번역 | 없음 | 간단 시트 |
| 없음 | 없음 | (덮지 않음) | — | — |
| 퀴즈 모드 | — | (덮지 않음) | 학습 간판만 "?" 배지 | 퀴즈 시트 |

- 원문 보기(FR-OVERLAY-08) 중에는 planner 결과를 그대로 두고 레이어만 숨긴다.
- 번역문이 원문과 같으면(예: 고유명사를 그대로 둔 경우, 정규화 비교) 번역이 없는 것으로 본다. 빈 번역도 같다.
- 구현(D30): 입력은 `MatchResult?`(domain이 application의 `Resolution`을 모르게). 부분 포함(`partial`)만 따로 다루고 brand·exact·fuzzy는 '정확·별칭 일치' 행. '원문 나머지'는 매칭 구간을 뺀 원문에서 앞뒤 공백·기호를 지운 것(비면 label만). 출력은 `NoPlate | TextPlate{text, source, tap, entry?, bookmark, underlineCategory?} | QuizMarker(entry)`.

**보간**: 꼭짓점 위치는 지수 이동 평균(α = 0.35). `TrackLost` 후 1초 페이드아웃.

### 3.6 퀴즈 (`QuizBuilder`)

- 입력: 정답 entry, 전체 entry, locale, RandomSource.
- 오답 3개: **정답과 다른 카테고리**의 entry에서 고르되, label이 서로 겹치지 않게 한다. 카테고리가 부족하면 같은 카테고리에서 label이 다른 것으로 채운다.
- 보기 4개를 섞어 `Quiz{options[4], correctIndex}`로 반환한다.
- PRD FR-QUIZ-02 문구를 "label 4지선다"로 바꾼다(PRD v0.3).

### 3.7 콘텐츠 팩

- `PackManifest.parse(json)`: 필수 필드, 버전 > 0, 경로 형식(`v{n}/…`, `..` 금지), sha256 형식을 검증한다.
- `PackValidator`(빌드 도구와 앱이 공유):
  - entry 필수 필드, 지원 로케일 번역 완비, id 중복, 키워드·별칭 충돌(서로 다른 entry가 같은 문자열을 가짐), `related`·`stop`이 없는 id를 가리킴
  - 카테고리: id·order 중복, 없는 카테고리를 가리키는 entry, 색 대비(라이트 `#FFFFFF`·다크 `#1F2748` 위 3:1 이상), 지원 로케일 이름 누락(PRD FR-CAT-04)
  - 정거장: 40곳 순서·id 중복, 정거장마다 지역 카드 3장(사진이 끝내 없을 때 1~3장 허용할지는 미정, PRD O-16), 그림 파일 존재, 이미지 출처가 cc·own·drawn 중 하나인지(drawn은 임시 그린 간판 — 경고만 내고 통과, PRD 9.2 v0.11)
  - 이미지 참조 무결성
  - 라이선스 화이트리스트: `CC0-1.0`, `CC-BY-4.0`, `CC-BY-SA-4.0`, `CC-BY-2.0/3.0`, `CC-BY-SA-2.0/3.0`, `PD`(퍼블릭 도메인), `own`
  - 이미지 id는 항목마다 따로 둔다(`img_<entry>_<n>`). 한 사진을 두 항목이 다른 키워드 상자로 쓸 수 있다(예: 출발·도착 전광판)

### 3.8 백업 예산 (`BackupBudgetPolicy`)

Android Auto Backup은 앱 데이터가 **25MB를 넘으면 백업 자체를 건너뛴다**. 그래서 사용자 사진을 두 폴더로 나눈다.
- `user_images/backup/`(백업 포함)과 `user_images/local/`(백업 제외)
- 정책: backup 폴더 합계가 **15MB를 넘으면** 오래된 사진부터 local로 옮긴다. 나머지 10MB는 DB와 설정 몫이다.
- 입력은 (파일 목록, 크기, 추가 시각), 출력은 옮길 파일 목록이다. 순수 함수로 테스트한다.
- PRD FR-BACKUP-02 문구를 이 방식으로 바꾼다(PRD v0.3).

### 3.9 비슷한 간판 (`SimilarSigns`, PRD FR-SIMILAR, 순수)

```
SimilarSigns.build(List<SignEntry> entries, String enLocale = "en") → SimilarSigns   // 색인을 한 번 만든다
SimilarSigns.find({MatchResult? match, String raw, String? mtEn, List<ImageRef> extraImages}) → List<SimilarItem> // 최대 6개
```

| 단계 | 후보 | 점수(높을수록 앞) |
|---|---|---|
| ① | 매칭된 항목의 **다른 사진**(팩 이미지 + 사용자 사진, 사용자 사진 먼저). 지금 카메라에 비친 사진은 빼기 위해 크롭이 아닌 저장된 것만. **합쳐 2장 이상일 때만**(1장이면 자기 자신만 다시 보여 뺌, PRD v0.11) | 1000 − 순번 |
| ② | 매칭된 항목의 `related` | 800 − 순번 |
| ③ | 원문 한글 bigram과 항목 키워드·별칭 bigram의 Jaccard ≥ 0.25 | 600 + 100 × Jaccard |
| ④ | `mtEn`(기계 번역 영어) 단어와 항목의 en label·meaning 단어의 겹침. label에서 겹치면 단어당 2점, meaning에서만 겹치면 1점(4글자 이상만). 불용어·지명(seoul, busan, korea 등)·2글자 이하 제외, 단수형으로 맞춤 | 400 + 25 × 점수 |
| ⑤ | 매칭된 항목과 같은 카테고리 | 200 |

- 같은 entry는 가장 높은 점수 하나만 남긴다. 동점은 entryId 사전순(FR-SIMILAR-03).
- ④는 앱 언어와 상관없이 **영어 번역**으로 대조한다. zh 사용자이면 `TextTranslator`로 ko → en을 한 번 더 부른다(캐시됨). 모델이 없으면 ④를 건너뛴다.
- 항목마다 대표 사진 1장(사용자 사진 우선 → 팩 첫 사진)을 붙인다.
- 구현(D35): ①은 사진마다 항목 하나(매칭 항목 자신, 사용자 사진 → 팩 사진 순), 나머지 단계는 매칭 항목을 빼고 항목당 최고 점수 하나. 단어 대조는 소문자 라틴 단어, 끝 s를 떼되 ss·ies는 그대로, label은 3글자 이상·meaning은 4글자 이상. `FindSimilarSigns`는 색인을 처음 쓸 때 만들고 팩 교체 때 버린다. 시트 안 이동은 페이지 스택(`DetailPage`·`MachinePage`, 비슷한 간판에서 연 상세는 키워드를 원문·정확 일치로 본다)과 Back 버튼.

### 3.10 여행 노선 (`Trip`, PRD FR-ROUTE, 순수)

정거장은 **콘텐츠 팩 데이터**이고 진행은 **정거장 id**로 저장한다. 그래서 팩 갱신으로 정거장을 추가·삭제·재배치해도 앱 코드와 진행 기록이 깨지지 않는다(PRD FR-ROUTE-10~13).

```dart
final class Region { String id; int order; Map<String,String> name; }
final class Stop { String id; int order; String regionId; Map<String,String> name, tag, blurb, city; String? illustration; int addedInPack; }
final class StopCatalog {            // 활성 팩의 stops.json. 팩이 바뀔 때마다 새로 만든다
  List<Stop> get ordered;            // order 오름차순(동점이면 id). 표시 번호 = 이 목록의 위치 + 1
  Stop? byId(String id);
  Stop? after(int order);            // order가 더 큰 첫 정거장
}
final class StopRecord { int bestStars; DateTime? clearedAt; DateTime firstSeenAt; DateTime? visitedAt; }
final class TripProgress { String currentStopId; int roundNo; DateTime? completedAt; Map<String,StopRecord> records; }
// TripProgress.begin(catalog, now): 여행 시작 때 모든 정거장에 같은 시각의 빈 기록(별 0)을 만든다.
// isNew = 아직 들르지 않았고 firstSeenAt이 그 시작 시각보다 늦은 정거장(이후 팩에 생긴 정거장만 NEW, v1.7)
```

| 연산 | 규칙 |
|---|---|
| `StarRule.of(firstGood, total)` | firstGood == total → 3, firstGood ≥ ceil(total × 0.8) → 2, 그 밖 → 1 |
| `finishRound(round)` | `records[stopId].bestStars = max(기존, 이번 별)`, `visitedAt = now`. 정거장은 바꾸지 않는다. 카탈로그의 모든 정거장에 별이 있고 `completedAt`이 비어 있으면 `completedAt = now` |
| `isComplete(catalog)` | `completedAt != null`. 완주 뒤 새 정거장이 추가돼도 완주는 유지한다(자유 여행 계속) |
| `nextStop(catalog)` | 완주 전: `order`가 현재보다 큰 정거장 중 별 없는 첫 정거장 → 없으면 처음부터 별 없는 첫 정거장 → 없으면 null(완주). 완주 후: null(사용자가 고름) |
| `nextFlight(catalog)` | `nextStop`이 있으면 `currentStopId`를 그것으로. null이면 그대로 두고 노선도에서 고르게 한다 |
| `chooseStop(id, catalog)` | `canChoose`면 `currentStopId = id`. `canChoose` = 완주 후 전부, 완주 전에는 별 받은 정거장과 `frontier`(지금 정거장에 별이 없으면 지금 정거장, 있으면 `nextStop`) — 안 간 정거장은 거부(v2.1, PRD FR-ROUTE-08b) |
| `revisiting` | 완주했거나 지금 정거장에 별이 있음(다시 하기). `StartRound`가 RoundPlanner `freeTravel`로 넘긴다 |
| `stateOf(id, catalog:)` | catalog를 주면 `frontier`도 open(노선도에서 원래 가던 곳으로 돌아가기) |
| `retry(round)` | 같은 `entryIds`로 새 Round(정거장 유지) |
| `stateOf(stop)` | 화면 표시용: `current` / `cleared`(별 있음) / `open`(완주 후, 별 없음) / `locked`(완주 전, 현재보다 뒤이고 별 없음) / `isNew`(`visitedAt == null && firstSeenAt > 완주 시각 또는 첫 실행 시각`) |
| `clearedCount`, `starSum` | **카탈로그에 있는 정거장만** 센다(빠진 정거장 기록은 보관만, PRD FR-ROUTE-13) |

**`ReconcileTrip(catalog)`**(팩 교체 직후 한 번, 순수 + 저장)
1. 카탈로그에 있는데 `records`에 없는 정거장 → `firstSeenAt = now`인 빈 기록을 만든다(NEW 표시의 근거).
2. `currentStopId`가 카탈로그에 없으면 → 예전 order 기준 다음 정거장(`after`)으로, 그것도 없으면 첫 정거장으로 옮긴다. 빠진 정거장의 기록은 지우지 않는다.
3. 완주 상태는 바꾸지 않는다. 결과로 `{newStops, movedCurrent}`를 돌려주고, 노선도는 `newStops`가 있으면 "N new stops added" 띠를 띄운다.

**RoundPlanner와의 관계**: 다시 하기(`revisiting`: 완주 후 자유 여행 또는 별 받은 정거장)에서는 ②단계 "현재 정거장의 새 지역 카드"를 "현재 정거장의 지역 카드 전부(새 카드 먼저, 본 카드는 due가 가까운 순)"로 바꾼다(PRD FR-ROUTE-08a). 그 밖의 순서는 같다.

- 노선도 좌표(지그재그, 지역 구분선)는 UI 계층에서 `catalog.ordered`로 계산한다. 정거장 수에 상관없이 그린다.
- 정거장을 고르면 비행 경로는 두 정거장 사이의 경로 조각(지나는 정거장 포함)이고, 시간은 `clamp(900 + 120 × 정거장 수 차이, 900, 3000)`ms다.

---

## 4. 포트

```dart
// 시스템
abstract interface class Clock        { DateTime now(); }
abstract interface class IdGenerator  { String newId(); }
abstract interface class RandomSource { int nextInt(int max); }

// 사전
abstract interface class DictionaryRepository {
  Future<List<SignEntry>> all();
  Future<SignEntry?> byId(String id);
  Future<CategoryCatalog> categories();      // 팩 categories.json
  Future<StopCatalog> stops();               // 팩 stops.json
  Future<ImageAsset?> image(String id);
  Stream<int> packVersionChanges();          // 팩 교체 알림
}
abstract interface class MeaningResolver {
  Future<Resolution?> resolve(String rawText); // Resolution{entry, match, source}
}

// 학습
abstract interface class StudyRepository {
  Future<T> transaction<T>(Future<T> Function() body);
  Future<Card?> card(String entryId);
  Future<List<Card>> cards({CardFilter filter});
  Future<void> upsertCard(Card card);
  Future<ReviewState?> state(String entryId);
  Future<List<ReviewState>> dueStates(DateTime now);
  Future<void> putState(ReviewState s);
  Future<void> appendLog(ReviewLog log);
  Future<void> markLogUndone(String logId);
  Future<List<ReviewLog>> logs(String entryId);
  Future<void> saveRound(Round r);
  Future<Round?> openRound();
  Future<TripProgress> trip();
  Future<void> saveTrip(TripProgress t);
  // M3(v1.8): 사진·우선 큐·퀴즈·미등록 간판
  Future<List<CardImage>> cardImages(String entryId);
  Future<Map<String, List<CardImage>>> allCardImages();
  Future<void> addCardImage(CardImage i);
  Future<void> removeCardImage(String entryId, String imageId);
  Future<ImageAsset?> userImage(String id);
  Future<void> putUserImage(ImageAsset a);
  Future<void> deleteUserImage(String id);
  Future<List<String>> priority();                       // 퀴즈 오답 후 추가(FR-SRS-04). StartRound가 회차에 넣으면 지운다
  Future<void> addPriority(String entryId, DateTime at);
  Future<void> removePriority(Iterable<String> entryIds);
  Future<void> appendQuizLog(QuizLog log);
  Future<List<QuizLog>> quizLogs();
  Future<void> putUnknown(UnknownSign u);                // 같은 id면 덮어씀
  Future<List<UnknownSign>> unknowns();
  Future<void> deleteUnknown(String id);
}
abstract interface class ReviewScheduler {
  ReviewState initial(String entryId, DateTime now);
  ReviewState next(ReviewState s, Rating r, DateTime now);
  ReviewState assumeKnown(String entryId, DateTime now, Duration interval); // '이미 앎'(방문 경험 repeat)
  // 기록으로 상태를 다시 만든다. undone 기록은 건너뛴다(기본 구현은 fold)
  ReviewState replay(String entryId, List<ReviewLog> logs, DateTime createdAt);
}
abstract interface class SettingsRepository { Future<Settings> load(); Future<void> save(Settings s); }

// 카메라와 이미지
enum CameraPermissionStatus { granted, denied, permanentlyDenied }   // restricted·limited → permanentlyDenied
abstract interface class CameraPermission {
  Future<CameraPermissionStatus> status();
  Future<CameraPermissionStatus> request();   // 영구 거부면 창 없이 바로 돌아온다
  Future<bool> openSettings();
}
abstract interface class SignTextRecognizer<F> { Future<FrameResult> recognize(F frame, Duration timestamp); Future<void> close(); }  // timestamp = 카메라를 켠 뒤 지난 시간
abstract interface class PlateColorSampler {             // 판 색용 고리 표본(6.10). 마지막 프레임을 든 인식기 어댑터가 함께 구현(D33)
  List<List<Rgb>> ringsAt(Quad quad);                    // 고리 3개 × 최대 64색
}
abstract interface class TextTranslator {
  Future<ModelState> modelState(String targetLang);    // ready | missing | downloading(progress)
  Future<ModelState> download(String targetLang, {bool wifiOnly});
  Future<String?> translate(String ko, String targetLang); // 모델 없으면 null. 예외 대신 null
  Future<void> deleteModel(String targetLang);
}
abstract interface class ImageStore {               // 바이트만. 메타데이터(ImageAsset)는 StudyRepository(image_assets)
  Future<ImageAsset> saveUserCrop(Uint8List jpegBytes);   // backup 폴더에 저장, source = user
  Future<Uint8List?> read(String id);
  Future<List<StoredFile>> userFiles();
  Future<void> moveToLocal(List<String> ids);
  Future<void> delete(String id);
}
final class CroppedPhoto { Uint8List jpeg; NormRect keywordBox; }   // 덱 추가·나중에 보기용 사진
abstract interface class SignPhotoCapture {              // PlateColorSampler처럼 마지막 프레임을 든 인식기 어댑터가 구현(v1.8)
  Future<CroppedPhoto?> capture(NormRect box);           // 세운 이미지 기준 상자 주변을 잘라 JPEG로
}
// 음성 포트는 15.3에 정의한다: SpeechSource, AudioPlayer, DeviceTts, Connectivity, SpeechSessionInfo

// 콘텐츠 팩
abstract interface class ContentPackSource {
  Future<PackManifest> fetchManifest();
  Future<Uint8List> fetchFile(String path);
}
abstract interface class PackStore {
  Future<int> activeVersion();                     // 0 = 내장 팩
  Future<void> install(PackManifest m, Map<String, Uint8List> files); // 원자적
  Future<void> rollbackToBundled();
}

// v1.1~
abstract interface class OidcProvider { String get id; Future<String> obtainIdToken(); Future<void> signOut(); }
abstract interface class SyncGateway { Future<SyncResult> push(SyncBatch b); Future<SyncBatch> pull(int sinceSeq); }
```

`F`(프레임 타입)를 제네릭으로 둬서 core는 `CameraImage`를 모른다. 테스트에서는 `F = FrameResult`인 `ScriptedRecognizer`를 쓴다.

---

## 5. 유스케이스

| 유스케이스 | 입력 → 출력 | 쓰는 포트 | 규칙과 실패 처리 | FR |
|---|---|---|---|---|
| `StartRound` | (scope) → Round? | Study, Dictionary, Settings, Clock, IdGen | 열린 회차가 있으면 그것을 반환(이어하기). 없으면 RoundPlanner로 10장을 뽑고 `roundNo += 1` 후 저장. 0장이면 null | SRS-02~04·07·08, ROUTE-02 |
| `SetVisitExperience` | (visit) → 바꾼 카드 수 | Study(profile) | 설정 → Trips to Korea. 답만 바꾸고(안내 완료 시각 유지) `ApplyVisitExperience` | ONBOARD-03·05 |
| `CompleteOnboarding` | (visit?) → () | Study(profile), Clock | `onboarded_at` 기록, 방문 경험 저장 후 `ApplyVisitExperience`. 건너뛰면 visit = null | ONBOARD-01·02 |
| `ApplyVisitExperience` | (visit) → 바꾼 카드 수 | Study, Dictionary, Scheduler, Clock | `repeat`일 때만: ReviewState가 없고 `stopId`가 없는 `basic` 카드에 '이미 앎' 상태를 만든다(phase review, due = now + 7일, 복습 기록은 남기지 않음). 다른 값은 저장만 한다. 이미 있는 상태는 건드리지 않는다 | ONBOARD-04·05 |
| `FinishRound` | (round) → {stars, firstGood, stop, nextStop} | Study | StarRule로 별 계산, 최고 별 저장, 회차 닫기 | SRS-05, ROUTE-03·04 |
| `RetryRound` / `NextFlight` | (round) → Round / () → TripProgress | Study, Dictionary(stops), Clock, IdGen | Retry는 같은 entryIds로 새 회차. NextFlight는 `nextStop` 규칙(3.10), 완주 후에는 정거장을 바꾸지 않음(40 다음은 0) | ROUTE-05·08 |
| `GetRouteMap` | () → {stops, current, bestStars, cleared, starSum, nextRound?} | Study, Dictionary | 노선도 화면용 | ROUTE-06 |
| `ChooseStop` | (stopId) → TripProgress | Study, Dictionary(stops) | 완주 후에만. 진행 중 회차가 있으면 거부(먼저 끝내거나 그만두기) | ROUTE-08 |
| `ReconcileTrip` | (catalog) → {newStops, movedCurrent} | Study, Dictionary(stops), Clock | 팩 교체 이벤트(`SyncContentPack` 뒤, `RematchUnknowns`와 함께)에서 실행 | ROUTE-12·13 |
| `GradeCard` | (round, entryId, rating) → round′ | Study, Scheduler, Clock, IdGen, Random | 하나의 트랜잭션에서 로그 추가, 상태 갱신, 회차 저장. 상태가 없으면 initial부터 | SWIPE-07~09, SRS-01·06 |
| `UndoLastGrade` | (round) → round′ | Study, Scheduler | 마지막 로그 undone=true → replay로 상태 재계산 → 회차 복원 | SWIPE-11 |
| `ToggleFavorite` | (entryId) → bool | Study, Clock | 카드 행이 없으면 만든다(지연 생성). 학습 화면과 카메라 상세 시트에서 같은 유스케이스를 쓴다 | SWIPE-13, OVERLAY-06 |
| `ResolveSignText` | (raw) → Resolution? | MeaningResolver | 세션 캐시(LRU 200, 키 = `Normalizer.brandKey`)를 먼저 확인. 없음(null)도 캐시하고 같은 글자 동시 요청은 한 번만 부른다. 팩 교체 때 `clear` | CAM-04·05, DICT |
| `AddSignToDeck` | (entryId, jpegBytes?, fromQuizWrong) → AddResult{added / photoAdded} | Study, ImageStore, Clock | `streetAddedAt`이 이미 있으면 사진만 추가(SRS 상태 유지). 없으면 설정하고 `inDeck=true`. fromQuizWrong이면 priority 큐에 등록 | DECK-03·04, QUIZ-04 |
| `BuildQuiz` / `AnswerQuiz` | entry → Quiz / (quiz, index) → 정오 | Dictionary, Random, Study | 퀴즈 로그만 남긴다 | QUIZ-02~04 |
| `SaveUnknownSign` / `RematchUnknowns` | (raw, mt, jpeg) / () → 새로 매칭된 수 | Study, ImageStore, MeaningResolver | 팩 교체 이벤트에서 Rematch 실행 | OVERLAY-06, DECK-07 |
| `TranslateLine` | (raw, lang) → String? | TextTranslator | LRU 500(정규화 텍스트 + 언어). 한 프레임 새 번역 10개 한도. 모델 없으면 null | MT-01·04 |
| `BuildTranslationOverlay` | (트랙 목록, 풀이, 번역, 모드) → List<PlateSpec> | (순수 규칙 조합) | LinePicker → OverlayPlanner → PlateStyle → TextFit 순서 | CAM-06, OVERLAY-01~05 |
| `EnsureTranslationModel` | (lang) → ModelState | TextTranslator, Settings, Connectivity | 데이터 절약이면 Wi-Fi만. 실패해도 카메라는 계속(배너만) | MT-02·03·06 |
| `FindSimilarSigns` | (match?, raw, mt?) → List<SimilarItem> | Dictionary, ImageStore, TextTranslator(en) | 3.9 규칙. 색인은 팩 교체 때 다시 만든다 | SIMILAR-01~04 |
| `SyncContentPack` | () → PackSyncResult | ContentPackSource, PackStore, Settings, Clock | 하루 1회, minAppVersion 확인, 데이터 절약 중 이미지 보류, 해시 불일치 시 설치 안 함. 설치 뒤 RematchUnknowns, 사라진 entry의 카드는 archived | CONTENT-02~05 |
| `EnforceBackupBudget` | () → 옮긴 수 | ImageStore | 앱 시작과 사진 추가 뒤에 실행 | BACKUP-02 |
| `ExportStats` | () → JSON | Study | 학습 세션 완료율 등 KPI 계산 | 1.5 KPI |
| `SpeakText` / `StopSpeaking` | (SpeechRequest) → SpeakResult / () | SpeechSource 체인, AudioPlayer, DeviceTts, Connectivity, Clock | 1 → 2 → 3단계 대체, 2단계 1.5초 제한과 실패 후 10분 쉬기(15.4) | VOICE-01~09 |

유스케이스는 예외 대신 `sealed` 결과 타입을 반환한다. 예: `PackSyncResult = upToDate | installed(v) | skipped(reason) | failed(error)`.

---

## 6. 어댑터 설계

### 6.1 OCR: `MlKitSignTextRecognizer` (`F = CameraImage`)

| 항목 | 설계 |
|---|---|
| 엔진 | `google_mlkit_text_recognition`, `TextRecognizer(script: TextRecognitionScript.korean)` |
| 카메라 | `camera` 패키지, 후면 카메라, `ResolutionPreset.high`(약 1280×720), `imageFormatGroup: ImageFormatGroup.nv21` |
| 출력 | `RecognizedText.blocks[].lines[]`를 펼쳐 `RecognizedLine`으로 만든다. `cornerPoints` 4개를 회전 후 크기로 나눠 `Quad`로 정규화 |
| 회전 | `InputImageRotation`은 센서 방향(`sensorOrientation`)과 기기 방향으로 계산한다(core `ocrRotation`). **ML Kit(Android)이 돌려주는 cornerPoints는 회전 전 프레임 좌표다**(노트8 실측 D27: 세로로 든 폰에서 x 0~1280, y 0~720, 가로 글줄이 y축을 따라감). core `toUpright`로 시계 방향 회전(90°: `(x, y) → (H − y, x)`)한 뒤 회전 후 크기(90°/270°면 가로와 세로를 바꿈)로 나눈다 |
| 백프레셔 | 처리 중 들어온 프레임은 버리고, 처리 시작 간격은 최소 150ms로 둔다(최대 약 6.6회/초). 규칙은 core `FrameGate`, 프레임 구독·인식·연속 실패 집계는 core `RecognizeFrames<F>`(끌 때 진행 중인 OCR이 끝난 뒤 인식기를 닫는다). 앱은 `CameraFeed.frames`(구독하면 이미지 스트림 시작, 끊으면 멈춤)와 `SignTextRecognizer<Object>`를 짝지어 `CameraSession`에서 돌린다 |
| 마지막 프레임 보관 | 덱 추가 크롭용으로 마지막 처리 프레임의 NV21 바이트와 메타를 1장만 보관한다 |
| 계측 | 디버그 빌드에서 프레임별 OCR 시간, 번역 시간, 안정→판 표시 시간을 기록한다(NFR-PERF-01·04 측정용) |
| 모델 배포 | 번들(앱 크기 증가, 즉시 사용)과 Play 서비스(설치 후 다운로드) 방식을 M2에서 측정해 정한다. 기본 후보는 번들(오프라인 첫 실행 보장, AC-25). D27: 번들 `com.google.mlkit:text-recognition-korean:16.0.1`로 시작 |
| 노트8 실측(D27, 디버그 빌드) | 1280×720 NV21, 회전 90°, OCR 약 100~240ms, 처리 약 3.6회/초 |
| 노트8 실측(D37, profile 빌드, 글자 많은 화면 1분) | OCR: 글자 있는 프레임 p50 692ms·p90 935ms(최대 46줄), 빈 프레임 약 150ms, 처리 2.2회/초(목표 5회/초는 기준 기기 2022 A5x급 기준, 노트8은 2017년 기기라 측정만). 안정→판 p90: 사전 105ms, 기계 번역 1.7초(46줄을 전부 직렬 큐에 넣어 작은 줄·사라진 줄이 앞을 막음) → 번역을 **동시 2줄, 이미지 기준 우선순위(`LinePicker.imagePriority`: 넓이 × 가운데 가까움, 글자 높이 2.5% 미만은 번역 안 함), 사전 풀이가 다 끝난 뒤 순서 결정**으로 바꿈. 해상도는 그대로(high) |
| 노트8 재측정(D42, 같은 조건, 최대 40줄) | OCR: 글자 있는 프레임 p50 710ms·p90 812ms, 빈 프레임 약 160ms, 처리 약 1.3회/초(글자 프레임 비율이 높아서 D37보다 낮음, 프레임당 OCR 시간은 그대로). 안정→판: 사전 p50 19ms·p90 42ms, 기계 번역 p50 134ms·**p90 641ms**(D37 1.7초). 번역 호출 자체는 p90 382ms. 4초 안팎으로 늦은 판은 "제"처럼 작은 줄이 우선순위에서 밀려 기다린 경우라 의도대로 동작 |
| 계측 로그 | `kPerfLog` = 디버그 빌드 또는 `--dart-define=GANPAN_PERF=true`(profile 실측용). `[ocr]` 프레임별, `[perf] plate #id Nms dictionary/machine`(안정→첫 판), `[mt] #id Nms`(대기 포함), `[ocr] stats`. 출시 빌드에는 넣지 않는다 |
| 앱 크기(D37, 릴리스 arm64 APK) | **58.4MB**(당시 목표 60MB 이하 → D42에 80MB로, 아래 예산): 번역 네이티브 `libtranslate_jni.so` 16.4MB(모델과 별개로 늘 포함), 인식 엔진 `libmlkit_google_ocr_pipeline.so` 11.1MB + 모델 2.4MB(한국어 모델 자체는 약 1MB), Flutter 엔진 11.3MB, 앱 7.8MB, 글꼴 6.0MB, 팩 사진 2.8MB·음성 0.4MB. **결정: 한국어 인식 모델은 번들 유지** — 플러그인이 기본 라틴 인식(번들)을 늘 넣어 엔진 11MB가 그대로 남으므로 Play 서비스 방식으로 바꿔도 약 1MB만 줄고, 오프라인 첫 실행(AC-25)을 잃는다. 여유가 1.6MB뿐이라 실사진·음성 640클립이 들어가면 넘친다 → 출시 준비(D57~)에서 글꼴 부분집합(약 4MB 절약 예상)과 사진 크기 재검토. 릴리스 R8은 플러그인이 참조하는 다른 문자 체계 옵션 클래스를 `-dontwarn`(app/android/app/proguard-rules.pro) |
| 크기 예산(D42, 목표 80MB) | 실측 68.3MB(음성 644클립 포함). 단위는 `flutter build` 출력과 같은 10진 MB, APK 안 압축 크기. 네이티브 엔진(번역·인식·Flutter·기타 .so) 현재 42.5 / 예산 43 · 앱 코드(libapp·dex·기타) 10.4 / 11.5 · **음성 10.1 / 11** · **사진 2.7 / 12** · 글꼴 2.2 / 1.5(D63 부분집합) · 팩 데이터 0.1 / 0.5 · 여유 0.5. **사진이 제일 큰 변수**: 지금 800px JPG 평균 128KB라 322장이면 41MB → 내장 팩 사진은 항목당 1장, 800px WebP로 평균 37KB 이하(D52·D53). 음성·사진 예산은 `validate`가 넘으면 경고(`content/tools/lib/src/size_budget.dart`), 전체는 D63 릴리스 빌드에서 확인 |

### 6.2 이미지 크롭: `Cropper`

- 입력: NV21 바이트, 크기, 회전, 박스(NormRect, 세운 이미지 기준).
- 계획(core `CropPlan`, 순수): 상자 긴 변의 20%를 사방 여백으로 더해 자르고, 긴 변 1024px 이하로 줄인다(키우지 않음). 결과 사진 안의 키워드 위치(`keywordBox`)도 계산한다.
- 처리(`Isolate.run`, v1.8): 결과 픽셀마다 원본 한 점만 YUV → RGB로 바꾼다(회전·크롭·축소를 한 번에, 프레임 전체 변환 없음) → JPEG(품질 80). `image` 패키지를 쓴다(순수 Dart, 테스트 쉬움).
- 판을 탭하는 순간 `SignPhotoCapture.capture(트랙 상자)`를 시작해 두고, 덱 추가·나중에 보기를 누르면 그 결과를 쓴다(실패하면 사진 없이).
- 사용자 사진은 JPEG로 저장한다. 콘텐츠 팩 이미지는 빌드 도구가 WebP로 만든다. PRD FR-DECK-03을 "JPEG, 약 120KB 이하"로 바꾼다(PRD v0.3).

### 6.3 DB: Drift

- 파일: `<appDocuments>/db/ganpan.sqlite`. 백업 규칙에서 `db/` 디렉터리를 통째로 포함하기 위해 하위 폴더에 둔다.
- 테이블: PRD 7.3의 `cards`, `review_states`, `review_logs`, `sessions`(회차), `trip`, `stop_progress`, `quiz_logs`, `unknown_signs`, `card_images`, `user_image_assets`, `settings`.
- 사전(entries)은 DB에 넣지 않는다. 활성 팩의 `entries.json`을 메모리로 올린다(수천 항목까지 충분). PRD 7.3의 `entries`, `entry_index`를 지운다(PRD v0.3).
- 마이그레이션: `schemaVersion` + `MigrationStrategy`. 버전마다 마이그레이션 테스트를 둔다. v1(M1) → v2(M3, v1.8): `card_images`·`image_assets`(사용자 사진만)·`priority_queue`·`quiz_logs`·`unknown_signs`를 만든다. 테스트는 v2 DB에서 새 테이블을 지우고 `user_version = 1`로 되돌린 뒤 다시 열어 확인한다(노트8 실기기 데이터도 그대로 올라감).
- 테스트: `NativeDatabase.memory()`로 core의 `StudyRepository` 계약 테스트를 그대로 돌린다.

### 6.4 SRS: `FsrsReviewScheduler`

- `fsrs` Dart 패키지를 감싼다. `Rating.again`과 `Rating.good`만 쓴다. desired retention은 0.9, 최대 간격은 365일이다.
- 패키지 API는 M1 착수 때 확인한다. 어댑터는 계약 테스트로 고정한다.
  - good을 연속으로 받으면 due가 늘어난다.
  - again이면 due가 짧아지고 lapses가 늘어난다.
  - `replay(logs)`는 순차 `next`와 같은 결과를 낸다.
  - undone 로그는 무시한다.
- 패키지에 문제가 있으면 같은 포트로 단순 Leitner(1, 3, 7, 14, 30일) 구현으로 바꿀 수 있다.

### 6.5 콘텐츠 팩: `BundledPackSource`, `HttpContentPackSource`, `FilePackStore`

```
<appDocuments>/packs/
├─ v3/                 # 활성 팩(entries.json, images/)
├─ .staging-v4/        # 다운로드 중(검증 전)
└─ active              # 활성 버전 번호 텍스트 파일(없으면 내장 팩 = 0)
```

1. manifest를 받는다 → `PackManifest.parse` → `version > active`이고 `minAppVersion ≤ 앱 버전`인지 확인한다.
2. 파일을 `.staging-v{n}/`에 받고 각 파일의 SHA-256을 확인한다. 하나라도 실패하면 staging을 지우고 `failed`를 반환한다.
3. `PackValidator`로 entries를 검증한다.
4. `rename(.staging-v{n} → v{n})` 뒤에 `active` 파일을 임시 파일 쓰기와 rename으로 원자적으로 교체한다.
5. 이전 버전 디렉터리를 지운다. 앱이 시작할 때 `active`가 가리키는 디렉터리가 없으면 내장 팩(assets)으로 되돌린다.

- 데이터 절약 모드(모바일 데이터): entries.json만 받는다. 이미지는 Wi-Fi에서 다시 받는다. 이미지가 없는 카드는 회색 간판 스타일 플레이스홀더로 보여준다.
- 내장 팩: `app/assets/pack/`(entries.json + **항목당 이미지 1장**)이다. 앱 크기를 줄이려고 추가 이미지는 원격 팩으로만 받는다. PRD FR-CONTENT-01에 반영한다(PRD v0.3).
- HTTP 기본 URL은 빌드 설정(`--dart-define=PACK_BASE_URL=…`)으로 넣는다.

### 6.6 백업: Android Auto Backup

`android/app/src/main/AndroidManifest.xml`: `android:allowBackup="true"`, `android:dataExtractionRules="@xml/data_extraction_rules"`(API 31+), `android:fullBackupContent="@xml/backup_rules"`(API 30 이하).

```xml
<!-- res/xml/data_extraction_rules.xml (backup_rules.xml도 같은 include/exclude) -->
<data-extraction-rules>
  <cloud-backup>
    <include domain="root" path="app_flutter/db/"/>
    <include domain="root" path="app_flutter/user_images/backup/"/>
  </cloud-backup>
  <device-transfer>
    <include domain="root" path="app_flutter/db/"/>
    <include domain="root" path="app_flutter/user_images/"/>
  </device-transfer>
</data-extraction-rules>
```

- `include`를 쓰면 나머지(packs/, user_images/local/)는 자동으로 빠진다. 기기 간 이전(device-transfer)은 용량 제한이 없어 사진 전체를 포함한다.
- 경로(v1.9): Flutter `getApplicationDocumentsDirectory()`는 Android에서 `<data>/app_flutter`라 `files/` 밑이 아니다 → `root` 도메인. 설정은 DB(settings 테이블)라 sharedpref는 필요 없다.
- 복원 후 처음 실행할 때 DB의 `card_images`·`unknown_signs`가 가리키는 파일이 없으면(local 사진) `PruneMissingPhotos`가 그 참조와 메타데이터를 지운다(앱 시작 때, 팩 사진으로 돌아감).
- 검증(AC-29): `adb shell bmgr enable true` → `adb shell bmgr backupnow com.sehyeonkong.ganpan` → 앱 삭제 → 재설치(`adb install`)하면 복원된다.

### 6.7 음성

음성 재생은 3단계 대체 구조다. 어댑터와 Worker를 포함한 전체 설계는 15장에 있다.

### 6.8 시스템 어댑터

`SystemClock`(DateTime.now), `UuidGenerator`(uuid v4), `DartRandomSource`(Random.secure 불필요, `Random()`).

### 6.9 번역: `MlKitTextTranslator`

| 항목 | 설계 |
|---|---|
| 패키지 | `google_mlkit_translation`. `OnDeviceTranslator(sourceLanguage: korean, targetLanguage: english/chinese)` |
| 모델 | `OnDeviceTranslatorModelManager`로 `isModelDownloaded`, `downloadModel(isWifiRequired)`, `deleteModel`. ko와 대상 언어 모델이 둘 다 있어야 ready. 크기는 언어당 약 30MB(공식 문서 기준). **실측(D31, 노트8): ko+en 약 50MB(no_backup/com.google.mlkit.translate.models/en_ko, 양방향+음역), Wi-Fi 19초**. zh 미측정 |
| 번역기 수명 | 언어별 번역기 1개를 Camera 화면에 있는 동안만 유지하고 떠나면 `close()`(메모리 30~150MB를 차지할 수 있음) |
| 동시성 | 번역 요청은 직렬 큐 하나로 처리한다. 새 프레임이 오면 아직 시작 안 한 오래된 요청은 버린다(백프레셔) |
| 경유 | ML Kit는 영어를 거쳐 번역한다. ko → zh는 품질이 떨어질 수 있다(PRD O-11) |
| 출처 표기 | 번역 판이 있을 때 화면 하단 왼쪽에 "powered by Google Translate"(PRD FR-MT-07, O-12) |
| 계약 테스트 | 인메모리 `TableTranslator`(고정 표)와 같은 계약: 모델 없음 → null, download 후 ready, 빈 문자열 → 빈 문자열 |
| 구현(D31) | 포트에 `close()` 추가(번역기만 닫고 모델은 남김, 카메라를 끌 때 호출). 대상 언어는 BCP-47 `en`·`zh`(앱 로케일 zh면 zh). 번역 요청은 Future 체인 하나로 직렬 처리. `TranslateLine`은 null(모델 없음·예외)을 캐시하지 않고, 한 프레임 새 번역 10개는 `newFrame()`으로 센다. 앱은 `CameraOverlayModel`(카메라를 켤 때마다 새로)이 추적 → 풀이 → 번역(사전에 없거나 부분 포함일 때만) → `OverlayPlanner`를 맡고, `CameraSession`은 생명주기와 모델 상태만. 모델을 받으면 이미 안정된 줄도 번역한다 |

### 6.10 판 색 추출: `RingSampler` (`FrameColorSampler<CameraImage>`)

- NV21 프레임에서 quad 바깥 고리의 픽셀 좌표를 뽑아(둘레를 따라 고르게 최대 64점) 그 점들만 YUV → RGB로 바꾼다. 프레임 전체를 변환하지 않으므로 줄당 0.1ms 수준이다.
- 줄이 안정될 때와 이후 1초마다만 다시 뽑는다(매 프레임 아님).
- 일시정지 프레임은 같은 함수로 처리한다.
- 구현(D32): 고리 계산·NV21 읽기·YUV→RGB(BT.601 전 범위)는 core 순수 함수(`RingSampler`, `Nv21Image`, `yuvToRgb`, `fromUpright`). 고리 = quad의 각 변을 바깥 법선으로 짧은 변 × 12/25/40%만큼 민 사각형, 둘레를 따라 64점, 이미지 밖 점은 버림. 세운 좌표를 `fromUpright`로 원래 프레임 좌표로 되돌려 읽는다.

---

## 7. 화면 설계

### 7.1 내비게이션

```
/onboarding (첫 실행만)
/ (ShellRoute, 하단 탭)
 ├─ /learn            회차 → 도착 → 노선도. 경로가 아니라 `LearnController` 상태(`LearnView`)로 전환한다(뒤로 가기 스택 없음, v1.7)
 ├─ /camera           (풀이/퀴즈 토글, 상세 시트·퀴즈 시트는 모달)
 ├─ /deck             → /deck/:deckId → /card/:entryId
 └─ /settings         → /settings/attribution, /settings/licenses, /settings/backup
```

### 7.2 Learn

- **회차 화면**(앱 시작 화면, 홈 없음): 상단 회차 티켓 = 왼쪽 주황 칸(회차 번호), 10칸 진행선과 비행기, 끝에 목적지 정거장 그림, ⚙(학습 범위 시트: 위 줄 All / Travel essentials / Favorites / My Street, 아래 "By category" 줄에 팩의 카테고리 칩을 색 점과 함께 순서대로), 노선도 버튼. 가운데 `SwipeCardStack`(카드 높이 430px, 위 여백 30px), 하단 Again / ↺ / Got it ✈. 배경 아래쪽에 스카이라인.
- **카드**: 앞면 = 엽서(에어메일 테두리, 사진, 카테고리 태그, 우표, "Spotted on your trip —" + 질문, ☆). 뒷면 = 비자 페이지(정답, How to say it, Say it here, 원형 도장, 아래쪽에 사진 출처와 기기 음성 표시). 손글씨 메모(설명)는 뒷면에 없고 상세 시트에만 있다. 뒷면 원칙은 PRD FR-SWIPE-02.
- **도착 화면**: 티켓(진행선 끝까지 날아감), 엽서(정거장 그림, Stop 번호·도시, 이름·태그, 소개, 처음에 맞힌 수, 별), 원형 도장 "ARRIVED", 다음 정거장 미리보기, Retry / Next flight.
- **노선도**: 위쪽 "Cleared n / 40" 막대와 ★ 합계, 지그재그 경로(지난 구간 실선, 앞 구간 점선), 지역 구분 띠, 정거장 원(그림, 번호, 이름, 한글, 지남 = ✓ + 별, 현재 = 비행기 배지 + "Next flight", 잠김 = 흐리게), 하단 고정 버튼 "Fly to …"(회차 n · 10 signs) / "Back to …". 열 때 현재 정거장으로 스크롤.
- **정거장 그림**: 40곳 선화 SVG(프로토타입 `illSVG`)를 콘텐츠 팩 자산으로 옮긴다.

### 7.3 `SwipeCardStack` 위젯 (핵심)

| 요소 | 구현 |
|---|---|
| 구조 | `Stack[ 다음 카드(scale), 현재 카드(Transform) ]`. 뒤 카드는 1장만 렌더링하고, 이미지는 2장 앞까지 `precacheImage` |
| 드래그 | `GestureDetector.onPan*`로 `Offset drag`를 갱신한다. 세로는 0.3배 저항으로 따라오고, 놓으면 원위치한다 |
| 회전 | `angle = (drag.dx / width).clamp(-1, 1) × 15°`. 회전 중심은 카드 아래쪽 중앙이다(틴더 느낌) |
| 진행도 | `p = (|drag.dx| / (0.3 × width)).clamp(0, 1)` |
| 도장 | 카드 위 좌상단(GOT IT)과 우상단(AGAIN)에 −15° 기울인 테두리 글자를 둔다. 불투명도 = p. `CardInteraction`이 정한 종류(GOT IT / AGAIN / NEXT)를 쓴다 |
| 뒤 카드 | `scale = 0.95 + 0.05 × p` |
| 놓기 | `|dx| ≥ 0.3w` 또는 `|vx| ≥ 800` → 리듀서에 swipeLeft/Right를 보낸다. 미만이면 `SpringSimulation(mass 1, stiffness 300, damping 20)`으로 원위치 |
| 날아가기 | 현재 위치에서 `±1.5w`까지 250ms `easeOut` + `HapticFeedback.lightImpact()`. 끝나면 유스케이스 결과로 다음 카드를 그린다 |
| 앞면에서 왼쪽 | springBack과 flip을 동시에 실행한다(300ms). 그 사이 입력은 막는다 |
| 플립 | `AnimationController(300ms)`, `Transform(Matrix4..setEntry(3,2,0.001)..rotateY(π × t))`. t > 0.5부터 뒷면을 그린다(뒷면은 rotateY(π)로 미리 뒤집어 둠) |
| ☆ 버튼 | 우상단 48×48dp 터치 영역에 자체 `GestureDetector(behavior: opaque)`를 둬서 카드 탭과 분리한다. 켜질 때 `ScaleTransition` 1.0 → 1.3 → 1.0(200ms), 색은 `amber`. 앞면과 뒷면에 같은 위치로 그린다 |
| 버튼 ✕ ✓ | 리듀서에 tapAgain/tapGood을 보낸다. 날아가기 애니메이션을 그대로 재사용한다 |
| ↺ | 직전 상태가 있을 때만 활성화한다. 되돌린 카드는 반대 방향에서 날아 들어온다(200ms) |
| 접근성 | `Semantics(customSemanticsActions: {Flip, Got it, Again, Favorite})`. 도장 글자와 아이콘을 함께 쓴다. `MediaQuery.textScaler`가 2.0이면 뒷면을 스크롤 가능하게 한다 |
| 테스트 | `tester.drag`와 `tester.fling`으로 임계값 29%/31%, 플링 속도, 앞면 왼쪽 자동 플립, ☆ 탭이 플립을 일으키지 않음, 버튼 동작을 검증한다. 골든: 앞면·뒷면 × en·zh-Hans |

### 7.4 Camera

- **레이어**: `CameraPreview(cover)` → `PlateLayer`(판 최대 10개, `CustomPaint`) → 상단 바(Quiz 토글, 플래시, 일시정지) → 하단 바(**원문** 버튼, 안내 문구) → 하단 왼쪽 출처 표기 → (모델 없음) 상단 다운로드 배너.
- **상태**: `permissionNeeded | initializing | running | paused(frozen frame) | idle(2분 무조작) | error`. (구현: paused는 단계가 아니라 running 안의 `paused` 값) 번역 모델 상태(`ready | missing | downloading`)는 따로 둔다.
- **판**: 회전한 사각형(모서리 반경 = 판 높이의 8%)을 판 색으로 칠하고, 그 위에 `TextFit` 결과대로 번역문을 쓴다. 학습 간판은 판 아래 가장자리에 3dp 카테고리 색 밑줄과 오른쪽 위 작은 📖 원(16dp). 탭 영역은 판보다 상하 8dp 넓게.
- **원문 버튼**: 누르고 있는 동안 `PlateLayer`의 불투명도를 0으로(120ms). 짧게 탭하면 토글로 동작하고 버튼이 강조된다.
- **상세 시트**(학습 간판, `DraggableScrollableSheet`): 원문 → 키워드("행복**분식** → 분식"), 뒷면 정보, 🔊, ☆, "+ Add to deck"(또는 "In deck ✓ · Add photo"), **Similar signs** 가로 목록(썸네일 72dp, 키워드, label).
- **간단 시트**(기계 번역): 원문, 기계 번역, "Machine translation · powered by Google Translate", 🔊(기기 음성), "Not in our dictionary yet", Similar signs(있으면), "Save for later".
- **비슷한 간판 탭**: 같은 시트 안에서 그 항목의 상세로 바뀐다(뒤로 버튼으로 돌아옴).
- **플래시·일시정지·대기(D36)**: 위 줄 오른쪽에 손전등(`CameraFeed.setTorch`, 지원 안 하면 꺼진 채)과 일시정지. 일시정지는 프리뷰 정지(`pausePreview`) + `RecognizeFrames.pause`(프레임은 받되 버림) + `CameraOverlayModel.freeze`(지금 줄을 `StableLineTracker.stabilizeAll`로 바로 안정, `TranslateLine(force)`로 한도 없이 번역, `LinePicker` 제한 없음). 2분 동안 화면에 손을 안 대면(`Listener` 포인터 다운으로 타이머 재시작) `goIdle` → 카메라를 닫고 `idle` 단계("Tap to resume"), 탭하면 `activate`. 카메라를 닫으면 일시정지·손전등은 꺼진다
- **시트 구현(D34)**: `showModalBottomSheet`(화면 82%). 상세 시트는 학습 카드 뒷면 `VisaBack`을 번호 없이(`visaNo: null`) 그대로 쓰고, 원문과 키워드가 정규화해서 다르면 위에 "Read as: 원문 → 키워드". ☆는 `ToggleFavorite`, 🔊는 `SpeakText`(키워드·문장, 팩 음성 → 기기). 간단 시트는 원문 + 🔊(`SpeechKind.raw`, 기기 음성), 기계 번역, "Machine translation · powered by Google Translate", "Not in our dictionary yet" 설명, "Save for later"(저장은 M3 `SaveUnknownSign`, 지금은 다음 업데이트 안내). "+ Add to deck"·Similar signs는 D35 이후.
- **퀴즈 시트**: 보기 4개 버튼 → 고르면 정답(✓ 초록)과 오답(✕ 빨강) 표시 → 뜻과 한 문장 공개 → "+ Add to deck"(틀렸으면 "+ Add and study it first"라는 문구로).
- **퀴즈 구현(v1.8)**: 위 줄 왼쪽 Quiz 토글(흰 알약 + 스위치, 켜면 강조색). `CameraSession.quiz`가 카메라를 다시 켜도 유지되고 `CameraOverlayModel.quiz`로 넘긴다. 켜져 있으면 판 대신 사전 줄에만 "?", 모델 배너를 숨기고 아래 안내를 "Tap a ? to guess what the sign means"로 바꾼다. 답은 `AnswerQuiz`로 quiz_logs에만 남는다
- **생명주기**: 탭을 떠나거나 앱이 백그라운드로 가면 카메라 컨트롤러와 번역기를 dispose하고, 돌아오면 다시 초기화한다.
- **구현(D26)**: 프리뷰는 위젯이라 core가 아닌 `app/lib/ui/camera/camera_feed.dart`의 `CameraFeed{open, preview, close}`를 포트로 두고, `cameraFeedFactoryProvider`가 켤 때마다 새 피드를 만든다(어댑터 `PluginCameraFeed`). `CameraSession`(ChangeNotifier)이 `off → checking → permissionNeeded ⇄ requesting → initializing → running | error`를 맡는다. 화면이 보이는지는 go_router 탭의 `TickerMode`로, 앱이 앞에 있는지는 `AppLifecycleState.resumed`로 판단해 `activate/deactivate`한다. 권한 창이 떠 있는 동안(requesting)과 설명 화면(permissionNeeded)에서는 생명주기 변화로 상태를 바꾸지 않고, 설명 화면에서 앱으로 돌아오면 권한을 다시 확인한다(설정에서 켠 경우). 여는 도중 꺼지면 세대 번호로 늦게 끝난 결과를 버리고 피드를 닫는다.
- **판 레이어 구현(D33)**: `PlateLayer`가 모델이 바뀔 때마다(프레임·풀이·번역) 안정 트랙의 `planFor` → `LinePicker`(사전 줄 먼저, 10개) → `TextFit`(`TextPainter`로 폭 측정, IBM Plex Sans KR Bold)로 판을 정하고, 화면 프레임마다 꼭짓점을 지수 이동 평균(α 0.35)으로 목표에 붙인다. 판은 `Positioned` + `Transform.rotate` 위젯(D34 시트 탭을 위해 CustomPaint 대신 위젯). 새 판은 0.22초 페이드인, 고르지 않게 된 판(추적 잃음·10개 밖)은 0.3초 페이드아웃(프로토타입 `.gone`). 판 색은 인식기 어댑터가 마지막 프레임을 들고 `PlateColorSampler.ringsAt(quad)`로 내주고, `CameraOverlayModel`이 안정된 트랙에 대해 처음과 이후 1초마다 `PlateStyle`을 다시 뽑는다(그전에는 반투명 검정). 원문 버튼은 0.25초 넘게 누르면 '누르고 있는 동안 숨김', 짧게 탭하면 토글. 출처 표기는 기계 번역 판이 하나라도 있을 때 아래 줄 왼쪽에 보인다(자리는 늘 차지해 원문 버튼이 움직이지 않게)
- **권한 화면(FR-CAM-01, AC-13)**: 처음 = 설명 + "Allow camera". 이번 실행에서 거부 = "Camera access is off" + "Allow camera" + "Open settings". 영구 거부 = "Open settings"만. Android는 한 번도 안 물은 상태도 `denied`라 거부 이력은 세션이 기억한다. `permission_handler`는 12.x(13.x는 AGP 9 필요)
- **매니페스트**: CAMERA만 선언하고 camera 플러그인이 넣는 RECORD_AUDIO·WRITE_EXTERNAL_STORAGE는 `tools:node="remove"`. `android.hardware.camera.any`는 required=false(카메라 없어도 학습 가능)

### 7.5 Deck

- 탭: **Decks**(팩의 카테고리 순서대로 칩과 덱 + My Street) | **★ Favorites** | **Unknown**. 카테고리 수가 늘면 칩 줄이 가로 스크롤된다.
- 덱 상세: 카드 그리드(썸네일, 키워드, label, 다음 복습일)와 "Study this deck" 버튼이 있다.
- 카드 상세: 뒷면 정보, 연결된 사진 목록(사용자 사진은 삭제 가능), Similar signs(FR-SIMILAR-05), "Remove from deck" / "Restore"가 있다.
- Unknown 탭: 원문, 저장 당시 기계 번역, 사진. 팩 갱신으로 매칭되면 배지.
- **구현(v1.8)**: 탭은 네 칸(Decks | ★ Favorites | My Street | Unknown, 프로토타입). 덱 데이터는 `deckDataProvider` 하나(항목·카드·상태·사진·미등록)를 읽고 바뀌면 invalidate한다. 열 때 `RematchUnknowns`를 먼저 돌린다(몇 개뿐이라 가볍고, 앱 업데이트로 내장 팩이 바뀐 경우도 잡음). 칸은 우표(톱니 가장자리 `_PerforationPainter`, ±1° 기울임): 사진(사용자 사진 먼저), ★, 키워드, 카테고리 점 + label, My Street·New/Due/in Nd. 덱에서 뺀 카드는 흐리게 남겨 되돌릴 수 있게 한다. 카테고리를 고르거나 ★·My Street 탭이면 "Study this deck" → 학습 범위를 그것으로 바꾸고 Learn으로. 카드 상세는 카메라 시트와 같은 `SignSheet`(`DeckCardPage`)라 비슷한 간판을 누르면 그 카드 상세로 바뀐다. 사용자 사진은 `StoreImage`(ImageStore → ImageProvider)로 그린다

### 7.6 Settings와 온보딩

- Settings: PRD FR-SET-01 항목. 화면 테마는 세 칸 선택(Light / Dark / Match device). 언어를 바꾸면 `MaterialApp.locale`을 즉시 바꾸고, 그 언어 번역 모델이 없으면 다음 Camera 진입 때 받는다. "Translation models" 화면에서 언어별 상태·크기·삭제.
- 백업 상태 화면: Auto Backup 안내, 백업 포함 사진 수와 제외 사진 수.
- 첫 실행 안내(`/onboarding`, `profile.onboarded_at`이 없을 때만): 가로로 넘기는 4장(`PageView`) + 질문 1장. **디자인 B '폰 목업 스토리'**(사용자 선택 2026-10-21): 위에 큰 제목과 한두 줄 설명, 가운데 휴대폰 목업 안에 **실제 앱 화면**(학습·노선도·카메라 위젯을 축소해 터치 막고 렌더링, 그림을 따로 그리지 않음), 목업 주변에 설명 칩(남색·주황·초록·흰 종이색), 아래에 Skip / 점 표시 / Next. 배경은 학습 화면과 같은 G6/G2.
  1. 앱 소개: 앱 아이콘, "Learn Korean from street signs", "For travelers who can read Hangul", 언어 칩(English / 简体中文).
  2. 뒤집고 밀기: 미니 카드가 뒤집히는 그림, 오른쪽 ✓ Got it / 왼쪽 ✕ Again.
  3. 여행 노선: 10칸 진행선과 비행기, "10 cards = one flight to the next stop".
  4. 카메라: 간판 위에 번역 판이 덮인 그림, "Point your camera at a sign". 카메라 권한은 카메라 탭을 처음 열 때 묻는다.
  5. 질문: "How many times have you been to Korea?" 라디오 3개(First time / Once before / Twice or more) + Start, 아래 Skip.
- 아래쪽에 점 표시(현재 장), Next / Skip. 마지막 장은 Start만 활성(답을 고르면). 시스템 뒤로 가기는 이전 장.
- 설정: "Trips to Korea" 세 칸 선택, "Show intro again"(안내 4장만 다시, 질문 없음).

### 7.7 디자인 토큰 (디자인 E '간판 여권', PRD K10)

| 토큰 | 라이트 | 다크 |
|---|---|---|
| 배경(그라운드) | G6 밝은 하늘 `#A9CFF2 → #DCEBF8 → #FCE6D4` 세로 그라데이션 | G2 노을 지평선 `#141B3A → #2E2550 → #6B3A6E → #C8576B → #F39A6B` + 도시 실루엣 |
| 종이(카드·시트·패널) | `#FFFFFF`, 글자 `#14213D`, 보조 `#5D6B85`, 선 `#D5DEEA` | D1 밤 종이 `#1F2748`, 보조 면 `#29325A`, 글자 `#F1F3FA`, 보조 `#A9B2CE`, 선 `#3D4874` |
| navy(잉크·주 버튼) | `#14213D` | 주 버튼은 흰 바탕 + `#14213D` 글자 |
| accent(도장·Again·강조) | `#E8553A` | 같음 |
| air(에어메일 파랑) | `#2A62C9` | `#8FB0FF` |
| good / fav / gold(별) | `#0E9F6E` / `#E9A100` / `#F2C14E` | 같음 |
| 카테고리 색 | **팩 `categories.json`의 `color.light`** (MVP: transit `#00A84D`, info `#0052A4`, food `#E97310`, medical `#009FD6`, services `#996CAC`, chain `#CD7C2F`, 서울 지하철 노선색. food·medical은 흰 바탕 대비 3:1을 맞추려고 원래 노선색(#EF7C1C 2.77, #00A5DE 2.82)보다 조금 어둡게) | **`color.dark`** (MVP: `#2EC16F`, `#6E9EEB`, `#F59A4A`, `#3DC0EE`, `#C29BD3`, `#E49C58`) |
| 장식 | 여권 지문 무늬(guilloche), 에어메일 줄무늬 테두리, 우표·원형 도장, 탑승권 진행선 | 같음(종이색만 바뀜) |
| 글꼴 | 본문·제목 IBM Plex Sans KR(Regular·Bold 번들), 라벨 IBM Plex Mono(대문자·자간, 한글은 Plex KR로 대체), 손글씨 Nanum Pen Script(영어 문구용 라틴 부분집합). zh UI의 간체자는 기기 글꼴로 대체. 한국어 학습 텍스트는 `Locale('ko')` 지정(9장) | 같음 |
| 카드 | 엽서 비율, 높이 430dp, 테두리 6dp 에어메일 | 같음 |

- **앱 아이콘**(PRD O-02, 시안 2 '단어장 여권'): `design/app-icon/`에 적응형 아이콘 레이어 `background.svg`(하늘색 `#A9CFF2`), `foreground.svg`(남색 수첩·금색 '가'·주황 끈, 66dp 안전 영역 안으로 86% 축소), `monochrome.svg`(Android 13+ 테마 아이콘, 무늬는 뚫린 모양), 미리보기 `icon.svg`, 스토어용 `play-store-512.png`(512×512). '가'는 IBM Plex Sans KR Bold 윤곽을 경로(path)로 바꿔 글꼴 없이도 같은 모양이다. 앱에는 수동 `mipmap-anydpi-v26/ic_launcher.xml`(배경 = 색 리소스, 전경·단색 = 밀도별 PNG)로 넣었다(D03, 새 도구 없음). SVG를 고치면 PNG를 다시 렌더링한다.
- 테마는 `Settings.themeMode`(`system` | `light` | `dark`, 기본 `system`)를 `MaterialApp.themeMode`에 그대로 넣는다. `system`일 때만 `MediaQuery.platformBrightness`를 따른다. 설정 화면에서 바꾸면 리빌드로 즉시 적용되고 `SettingsRepository`에 저장한다. 라이트·다크 `ThemeData`를 둘 다 만들어 두고, 토큰은 `ThemeExtension<GanpanTokens>` 하나에 모은다. 사진과 카메라 화면은 테마와 상관없이 그대로 둔다.
- 골든 테스트는 라이트·다크 두 벌을 둔다(AC-49).

---

## 8. 오류 처리와 로깅

| 상황 | 처리 |
|---|---|
| 카메라 초기화 실패 | error 상태 화면과 "Retry" 버튼. 학습 기능은 계속 쓸 수 있음 |
| OCR 예외(프레임 단위) | 그 프레임만 버리고 계속 진행. 연속 10회 실패하면 error 상태 |
| 번역 모델 다운로드 실패 | 배너에 "Couldn't download. Retry" 버튼. 사전 매칭 판은 계속 표시 |
| 번역 예외(줄 단위) | 그 줄은 덮지 않고 다음 안정 때 한 번 더 시도. 연속 실패해도 카메라는 계속 |
| 팩 갱신 실패 | 조용히 `failed`를 기록하고 다음 날 다시 시도. 사용자에게는 설정의 팩 버전 옆에만 표시 |
| DB 오류 | 트랜잭션 롤백, 스낵바 "Couldn't save. Try again". 세션 상태는 메모리에 유지 |
| 음성 재생 실패 | 다음 단계로 조용히 넘어간다(15.4). 3단계까지 실패하면 🔊 비활성화와 안내(FR-VOICE-08) |
| 예상 못 한 예외 | `FlutterError.onError`와 `PlatformDispatcher.onError`에서 기기 내 로그 파일에 기록(최근 1MB 순환). 외부로 보내지 않음(NFR-PRIV-02). 설정 → "Export diagnostics"로 사용자가 직접 공유 |

---

## 9. 다국어 구현

- `l10n.yaml`: `arb-dir: lib/l10n`, `template-arb-file: app_en.arb`.
- 파일: `app_en.arb`, `app_zh.arb`(zh 공통), `app_zh_Hans.arb`(간체). Flutter는 `zh_Hans` → `zh` 순서로 대체한다.
- `supportedLocales`는 `SupportedLocales.all`(설정 상수 하나)에서 만든다. 로케일을 추가하면 ARB 파일과 이 목록 한 줄만 바꾼다(FR-I18N-04).
- 콘텐츠 번역은 `SignEntry.translationFor(tag)`로 고른다. 순서는 `zh-Hans-CN` → `zh-Hans` → `zh` → `en`.
- 한국어 학습 텍스트는 항상 `Locale('ko')`의 `TextStyle`(`locale` 지정)로 그려 한자 글리프가 섞이지 않게 한다. zh UI에서 한글이 중국어 폰트로 그려지는 문제를 막기 위해서다.

---

## 10. 테스트 전략

### 10.1 층별 구성

| 층 | 위치 | 도구 | 비중 | 실행 |
|---|---|---|---|---|
| 도메인·유스케이스 단위 | `packages/ganpan_core/test` | `package:test` | 가장 많음 | CI (Linux) |
| 포트 계약 | `ganpan_core/test/contracts` (인메모리), `app/test/adapters` (Drift 등 같은 계약 재사용) | test, flutter_test | 포트마다 | CI |
| 위젯 | `app/test/ui` | flutter_test, 가짜 프로바이더 덮어쓰기 | 화면별 | CI |
| 골든 | `app/test/golden` | `matchesGoldenFile` | 카드 앞뒤 × 로케일 × 테마, 도착, 노선도 | 로컬 macOS(태그 `golden`) |
| 평가 세트 | `content/tools/test` | test (core 매칭기) | 300건 이상, 성공률 기준선 | CI |
| 기기 통합 | `app/integration_test` | integration_test | 핵심 흐름 | 실기기·에뮬레이터 수동 |
| 서버 | `server/test` | vitest (`@cloudflare/vitest-pool-workers`) | v1.1부터 | CI |

### 10.2 가짜와 빌더

| 가짜 | 용도 |
|---|---|
| `FixedClock` / `MutableClock` | 시간 고정과 이동(SRS, 하루 1회 팩 확인) |
| `SeqIdGenerator` | `id-1`, `id-2` … |
| `ScriptedRandom([2, 0, 1])` | 재삽입 위치, 퀴즈 보기 순서 고정 |
| `InMemoryStudyRepository`, `InMemoryDictionary`, `InMemoryImageStore`, `InMemoryPackStore` | 유스케이스 테스트 |
| `FakeContentPackSource` | manifest와 파일 응답, 해시 불일치, 네트워크 오류 주입 |
| `ScriptedRecognizer` | `F = FrameResult` 그대로 반환. 카메라 흐름 위젯 테스트 |
| `TableTranslator` | 고정 번역 표, 모델 상태 토글(missing/downloading/ready), 지연·실패 주입 |
| `FixedColorSampler` | quad마다 정해 둔 RGB 표본 반환(판 색·대비 테스트) |
| `FixedIntervalScheduler` | SRS를 단순화한 가짜(세션 로직 테스트용) |
| `FakeSpeechSource` | 단계별 응답(클립, 없음, 지연, 429, 503) 주입 |
| `RecordingAudioPlayer` / `RecordingDeviceTts` | 재생·정지 호출 기록, 한국어 음성 유무 토글 |
| `ToggleConnectivity` | 온라인·오프라인 전환 |

빌더: `SignEntryBuilder().keyword('분식').category('food').build()`처럼 기본값이 채워진 상태에서 필요한 필드만 바꾼다.

### 10.3 테스트 사례 카탈로그

| 모듈 | 대표 사례 | 수(목표) |
|---|---|---|
| Normalizer | NFC 결합, 공백·기호·라틴·숫자 제거, 빈 문자열 | 10 |
| Jamo | 종성 없는 글자, 쌍자음, 비한글 통과, 편집거리 0/1/2 | 10 |
| SignMatcher | 정확, 별칭, 브랜드 선행(GS25), 최장 일치, 뒤쪽 우선(행복분식), 복수 업종, 퍼지(새탁소), 2음절 퍼지 금지(붐식), exact 유형 부분 매칭 금지, 매칭 없음 | 30 |
| Round / RoundPlanner | 5단계 순서(AC-44), 10장 채우기(AC-45), 학습 범위 4종, 빈 회차, again 재삽입 3~5(남은 0/1/2/8장), undo 20회 한도, firstGood | 24 |
| CategoryCatalog / StudyScope | order 정렬, 새 카테고리 추가 시 덱·범위 목록 증가(AC-58), kind → 질문(AC-59), Essentials 합집합, Category 범위가 비면 안 간 정거장 카드로 채움(AC-60), 모르는 id → fallback, 빠진 카테고리 범위 → All | 12 |
| 방문 경험 | first면 기본 표지가 ④⑤보다 앞(AC-51), once는 ⑤에서 기본 표지가 뒤, repeat 적용 시 안 본 기본 표지만 '이미 앎'(만기 7일, AC-52), 이미 본 카드 불변, 답 없음 = once | 10 |
| Trip / StarRule / StopCatalog | 별 경계(AC-46), 최고 별 유지, Retry 정거장 유지, nextStop(뒤쪽 별 없는 정거장, 앞쪽 되돌아가기, 완주 → null), 완주 시각 기록, chooseStop(완주 전 안 간 정거장 거부, 별 받은 곳·frontier 허용), order 정렬·중간 삽입(AC-54·57), Reconcile(새 정거장 NEW, 현재 정거장 삭제 시 이동, 빠진 정거장 미집계, AC-55·56) | 22 |
| CardInteraction | 3.4 표의 모든 행, 세로 드래그 무시, 도장 종류 | 15 |
| ReviewScheduler 계약 | good 연속 증가, again 감소·lapses, replay 동등성, undone 무시 | 8 × 어댑터 2 |
| StableLineTracker | 0.39s 미발생 / 0.4s 발생, 1회만 발생, IoU 0.49/0.5, 다수결이 바뀔 때만 TextChanged, 1s lost, 다중 트랙 | 15 |
| ViewMapping | cover 가로·세로, 정사각형, 경계값, 기울어진 quad 꼭짓점 | 10 |
| LinePicker | 한글 없는 줄 제외, 2.5% 미만 제외, 사전 매칭 먼저, 상위 10개, 일시정지 무제한 | 8 |
| PlateStyle | 흰 바탕/빨강 바탕/어두운 네온, 표본 8개 미만 대체, 대비 4.5 보정 반복 | 8 |
| TextFit | 한 줄 맞춤, 축소, 11sp 두 줄, 판 확장, 말줄임 | 8 |
| OverlayPlanner | 3.5 표의 모든 행, 번역 = 원문이면 덮지 않음 | 10 |
| SimilarSigns | ①~⑤ 단계 순서, 중복 제거, 6개 한도, 동점 entryId 순, bigram Jaccard 경계(0.25), 영어 단어 겹침(불용어·복수형), 결과 없음 | 15 |
| QuizBuilder | 정답 1개, 다른 카테고리 우선, label 중복 없음, 카테고리 부족 대체, 순서 고정 | 8 |
| PackManifest / PackValidator | 필수 필드, 경로 순회 차단, 해시 형식, 번역 누락, 별칭 충돌, NC 라이선스 거부, 음성 파일 누락 | 16 |
| SpeechPlan / SpeakText / FileSpeechCache | 15.9의 사례 | 25 |
| Worker `/v1/tts` | 15.9의 사례 | 12 |
| BackupBudgetPolicy | 15MB 이하 이동 없음, 초과 시 오래된 순, 경계값 | 6 |
| 유스케이스 | GradeCard 트랜잭션, Undo 재계산, ToggleFavorite 지연 생성, AddSignToDeck 중복, SyncContentPack(최신/설치/해시 실패/minAppVersion/데이터 절약/하루 1회), Rematch, TranslateLine(캐시·10개 한도·모델 없음), EnsureTranslationModel(Wi-Fi만), FindSimilarSigns | 38 |
| Drift 어댑터 | StudyRepository 계약 + 마이그레이션 | 계약 수 + 3 |
| FilePackStore | 원자적 교체, staging 정리, active 손상 시 내장 팩으로 | 6 |
| 위젯 | SwipeCardStack(7.3 테스트 항목), 첫 실행 안내(4장 넘기기·건너뛰기·질문·Start 비활성), Learn 홈 빈 상태, Camera 권한 거부, 판 탭 → 상세/간단 시트, 원문 버튼, 모델 없음 배너, 비슷한 간판 탭, 퀴즈 시트, 설정 언어 즉시 전환 | 30 |
| 골든 | 카드 앞뒤 × en/zh-Hans × 라이트/다크, 도착 화면, 노선도, 판(밝은·어두운 바탕, 두 줄) | 14 |
| 통합(기기) | 첫 실행 오프라인(AC-25, AC-39), 세션 완주, 카메라(샘플 이미지 → 실제 ML Kit 인식 → 실제 번역 판), 덱 추가 후 세션 등장, 백업 복원(수동) | 7 |

### 10.4 TDD 작업 단위

하나의 기능 단위마다 다음 순서를 따른다: 실패하는 테스트 작성 → 최소 구현 → 리팩터 → 커밋.
- 커밋 메시지 예: `test: Round again 재삽입 위치`, `feat: Round.grade 재삽입 구현`.

---

## 11. Cloudflare 설계

### 11.1 MVP: 정적 자산만

```jsonc
// server/wrangler.jsonc
{
  "name": "ganpan",
  "compatibility_date": "2026-09-22",
  "assets": { "directory": "./public", "not_found_handling": "404-page" }
}
```

```
server/public/
├─ _headers
├─ packs/
│  ├─ manifest.json
│  └─ v1/ entries.json, images/*.webp
├─ privacy/index.html          # en, zh-Hans, ko 섹션
└─ delete-account/index.html   # v1.1부터 실제 안내. MVP는 "계정 없음" 안내
```

```
# _headers
/packs/manifest.json
  Cache-Control: public, max-age=3600
/packs/v*
  Cache-Control: public, max-age=31536000, immutable
/*
  X-Content-Type-Options: nosniff
  Referrer-Policy: no-referrer
```

- 주소: 무료 `ganpan.<계정>.workers.dev`(도메인 구입 없음). 앱에는 `PACK_BASE_URL`로 넣는다.
- 무료 플랜 한도: 정적 자산 요청은 무료이고 개수 제한이 없다. 버전당 파일 2만 개, 파일당 25MiB까지 가능하다. MVP 규모(파일 수백 개, 수십 MB)는 충분하다.
- 배포: `npx wrangler deploy`(사용자 확인 후). 팩 디렉터리는 버전별로 바꾸지 않고, manifest만 새 버전을 가리킨다. 한 번의 deploy가 원자적으로 반영된다.

### 11.2 v1.1~: API Worker

- `src/` 구조도 경량 헥사고날로 한다. `domain/`(토큰 규칙, 동기화 병합), `application/`(유스케이스, 포트: UserRepo, LogRepo, TokenSigner, JwksFetcher, Clock), `adapters/`(D1, WebCrypto, fetch), `http/`(Hono 라우터와 공통 미들웨어).
- 미들웨어 순서(앞단에서 한 번만): 요청 ID → 속도 제한 → 인증(JWT) → zod 검증 → 핸들러 → 오류 매핑.
- JWKS는 Worker 메모리와 Cache API에 캐시한다(`Cache-Control` 존중).
- 마이그레이션: `server/migrations/0001_init.sql`(PRD 7.5), `wrangler d1 migrations apply`.
- 정적 자산과 같은 Worker에서 서빙한다(`assets` + `main`, `run_worker_first: ["/v1/*"]`).
- v1.2: `/v1/tts`(15.6). KV 네임스페이스 `TTS_CACHE` 바인딩, 시크릿 `TYPECAST_API_KEY`.

---

## 12. 콘텐츠 파이프라인

```
content/stops.yaml(정거장·지역, order 100 간격) + stops/*.svg ─┐
content/entries/*.yaml ─┤
content/images/images.yaml + 원본 이미지 ─┼─▶ dart run tools/bin/ganpan_content.dart build --version N
content/eval/signs.csv ─┘          │
                                   ├─ 1. YAML 파싱 → SignEntry (core 모델)
                                   ├─ 2. PackValidator (core) — 실패하면 중단
                                   ├─ 3. 평가 세트 실행 (core SignMatcher) — 기준선 미달이면 중단
                                   ├─ 4. 이미지 변환: 긴 변 1024 WebP q80, EXIF 제거 (cwebp 사전 빌드 바이너리)
                                   ├─ 5. 음성 생성: 해시가 바뀐 항목만 Typecast(시연) → WAV → AAC 48kbps m4a (15.7)
                                   ├─ 6. SHA-256 계산 → manifest.json
                                   ├─ 7. server/public/packs/v{N}/ + manifest.json 쓰기
                                   └─ 8. app/assets/pack/ 쓰기 (entries + 항목당 첫 이미지 1장 + 전 항목 음성)
```

- YAML 예:

```yaml
- id: bunsik
  keyword: 분식
  aliases: [분식집]
  matchType: category
  category: food
  romanization: bunsik
  sentenceKo: 떡볶이 1인분 포장해 주세요.
  translations:
    en: { label: Snack bar, meaning: "Snack bar serving tteokbokki, gimbap and other quick Korean food", sentence: "One serving of tteokbokki to go, please." }
    zh-Hans: { label: 小吃店, meaning: "小吃店：卖炒年糕、紫菜包饭等简餐", sentence: "请给我打包一份炒年糕。" }
  images: [img_bunsik_01]
  related: [gimbap, tteokbokki]   # 선택. 비슷한 간판 ②단계
  # pronunciation: 약꾹            # 선택. 표기와 소리가 다를 때만
  # stop: myeongdong              # 선택. 지역 카드면 정거장 id
  # speechText: 지에스 이십오   # 라틴 문자·숫자가 섞인 키워드만
  reviewStatus: reviewed
```

- 개발용: `dart run bin/ganpan_content.dart build --out ../../app/assets/pack`은 1·2·7·8단계만 한다(이미지 원본 그대로, 음성은 있는 클립만, 해시·manifest 없음). 검사는 YAML 형식 → core `PackValidator` 순서이고 경고(지역 카드 수 등)는 빌드를 막지 않는다(M1).
- `cwebp`는 이 맥(Intel)에서 brew가 소스 빌드로 빠질 수 있으므로 Google의 사전 빌드 libwebp 바이너리를 쓴다. 경로는 `CWEBP` 환경변수로 받는다.
- 평가 기준선은 `content/eval/baseline.json`에 성공률을 기록한다. 기준선보다 떨어지면 실패한다. 기준선은 의도적으로 갱신할 때만 바꾼다.
- 구현(D38): `dart run bin/ganpan_content.dart evaluate [--update-baseline]`(CI content 작업에 포함). `signs.csv`는 머리줄 `raw,expected,source`, 큰따옴표 칸, `#` 주석, expected `-` = 어떤 항목에도 맞으면 안 됨(오탐 검사). expected는 매처 결과가 아니라 정답 기준이라 지금 틀리는 줄도 남긴다. 채점은 콘텐츠 원본을 `parseModels`로 읽어 앱과 같은 core `SignMatcher`로. 기준선은 성공률(소수 넷째 자리)·건수·날짜. 시작 세트 127건(synthetic 98 + 노트8 실제 OCR 29) 97.6%, 남은 실패: 키워드 안 자모 1 오타('약굮', '삼접살식당'), 라틴 'COFFEE' → D42 튜닝

---

## 13. CI (GitHub Actions, Linux 러너만)

```yaml
# .github/workflows/ci.yml (요약)
on: [push, pull_request]
jobs:
  core:    { runs-on: ubuntu-latest, steps: [checkout, setup-dart, "dart analyze", "dart test", "tool/check_imports.sh"] }
  app:     { runs-on: ubuntu-latest, steps: [checkout, setup-flutter, "flutter analyze", "flutter test"] }
  content: { runs-on: ubuntu-latest, steps: [checkout, setup-dart, "dart run tools/bin/ganpan_content.dart validate"] }
  # server: v1.1부터 npm test
```

- private 저장소 무료 한도(월 2,000분, Linux)를 고려해 macOS 러너는 쓰지 않는다. APK와 AAB 빌드는 로컬에서 한다.
- 골든 기준 이미지는 macOS에서 만든다(`flutter test --update-goldens --tags golden`). 글꼴 렌더링이 달라 CI(Linux)는 `--exclude-tags golden`으로 건너뛴다. 테스트 환경에는 시스템 대체 글꼴이 없어 간체자 확인용으로 macOS 유니코드 글꼴을 테스트에서만 대체 글꼴로 쓴다(v1.7).

---

## 14. PRD 반영 사항 (PRD v0.3)

설계 과정에서 정해진 내용을 PRD에 반영한다.

| PRD 위치 | 변경 |
|---|---|
| 7.1 SignEntry | `translations[*].label` 추가 |
| 7.3 로컬 DB | `cards` 컬럼을 `favorite, in_deck, archived, street_added_at, updated_at`으로 변경. `entries`, `entry_index` 삭제(사전은 메모리 로드) |
| FR-QUIZ-02 | 보기 = 정답 label 1개 + 다른 카테고리 항목의 label 3개 |
| FR-DECK-03 | 사용자 사진은 JPEG(품질 80), 약 120KB 이하 |
| FR-CONTENT-01 | 내장 팩은 항목당 이미지 1장. 추가 이미지는 원격 팩으로 |
| FR-BACKUP-02 | 백업 포함 사진 폴더를 15MB 이하로 유지(오래된 것부터 백업 제외 폴더로 이동). 25MB를 넘으면 백업 전체가 건너뛰어지기 때문 |

---

## 15. 음성: 3단계 대체 설계

### 15.1 흐름

```
🔊 탭 / 자동 재생
      │
      ▼
 SpeakText(SpeechRequest{text, kind, entryId?})
      │  SpeechPlan이 시도 순서를 정함 (순수 함수)
      ├─▶ 1단계 PackAudioSource ── 팩에 클립 있음? ──예──▶ AudioPlayer.play(file)   [시연, 오프라인]
      │                                  │아니오
      ├─▶ 2단계 CachedRemoteSpeechSource (v1.2, 로그인·온라인·쉬는 중 아님)
      │        ├─ FileSpeechCache 적중 ──────────────▶ AudioPlayer.play(file)   [시연, 오프라인]
      │        └─ HttpSpeechGateway → Worker /v1/tts (1.5초 제한)
      │                 ├─ 200 → 캐시에 저장 ────────▶ AudioPlayer.play(bytes)  [시연]
      │                 └─ 429·503·시간 초과 → 10분 쉬기 표시, 다음 단계로
      └─▶ 3단계 DeviceTts ── 한국어 음성 있음? ──예──▶ speak(text)  [기기 목소리, "device voice" 1회 표시]
                                          │아니오
                                          ▼
                              SpeakResult.unavailable → 🔊 비활성화 + 설치 안내
```

### 15.2 도메인 (`ganpan_core/domain/voice/`)

```dart
enum SpeechKind { keyword, sentence, raw }
enum SpeechStage { pack, remote, device }

final class SpeechRequest {
  final String text;        // 실제로 읽을 문장(speechText가 있으면 그것)
  final SpeechKind kind;
  final String? entryId;    // 사전 항목이면 팩 음성 조회에 사용
}

final class VoiceProfile {   // 팩 빌드와 Worker가 같은 값을 써야 같은 목소리가 난다
  final String provider;     // "typecast"
  final String voiceId;      // "tc_6568164fe05ddffee8b0e271" (시연)
  final String model;        // "ssfm-v30"
  final double tempo;        // 0.9
  final int targetLufs;      // -16
  String cacheKey(SpeechRequest r); // sha256(provider|voiceId|model|tempo|lufs|kind|normalize(text))
}

/// 어떤 단계를 어떤 순서로 시도할지 정한다. 입력만으로 결과가 정해지는 순수 함수.
final class SpeechPlan {
  static List<SpeechStage> stages({
    required bool hasPackClip,
    required bool remoteEnabled,   // v1.2 기능 플래그
    required bool online,
    required bool signedIn,
    required DateTime now,
    required DateTime? remoteCooldownUntil,
  });
}
```

| 조건 | 결과 |
|---|---|
| 팩 클립 있음 | `[pack, device]` (팩 파일이 손상됐을 때를 대비해 device를 남김) |
| 팩 클립 없음 + remoteEnabled + 온라인 + 로그인 + 쉬는 중 아님 | `[remote, device]` |
| 그 밖 | `[device]` |

- `normalize(text)`: NFC, 앞뒤 공백 제거, 연속 공백 1개로. 같은 문장이 다른 키로 저장되지 않게 하기 위해서다.
- `VoiceProfile` 값은 `content/voice.json` 한 곳에 두고, 빌드 도구·Worker·앱이 같은 값을 읽는다(앱은 캐시 키 계산에만 사용).

### 15.3 포트 (`ganpan_core/application/ports/`)

```dart
sealed class SpeechClip { }
final class FileClip  extends SpeechClip { final String path; }
final class BytesClip extends SpeechClip { final Uint8List bytes; final String mime; }

abstract interface class SpeechSource {          // 1·2단계 공통
  SpeechStage get stage;
  Future<SpeechClip?> find(SpeechRequest r, {required Duration timeout});
}
abstract interface class AudioPlayer { Future<void> play(SpeechClip clip); Future<void> stop(); }
abstract interface class DeviceTts {
  Future<bool> hasKoreanVoice();
  Future<void> speak(String text, {double rate});
  Future<void> stop();
}
abstract interface class Connectivity { Future<bool> isOnline(); }
abstract interface class SessionInfo { bool get signedIn; }        // v1.1 로그인 상태
abstract interface class SpeechCooldownStore {                      // 2단계 실패 후 쉬기
  DateTime? get until; void set(DateTime until);
}
```

`HttpSpeechGateway`는 `SpeechSource`의 2단계 구현 안에서만 쓰는 어댑터 세부라 포트로 노출하지 않는다.

### 15.4 유스케이스 `SpeakText`

```
SpeakText(request):
  stop current playback (AudioPlayer.stop, DeviceTts.stop)          # FR-VOICE-09
  stages = SpeechPlan.stages(...)
  for stage in stages:
    if stage == pack or remote:
      clip = await source[stage].find(request, timeout: stage==remote ? 1.5s : 300ms)
             on 429/503/timeout/network error (remote):
                cooldown.set(now + 10min); continue                 # FR-VOICE-06
      if clip != null:
        try await player.play(clip); return Played(stage)
        catch → continue                                            # 손상된 파일 등
    if stage == device:
      if await deviceTts.hasKoreanVoice():
        await deviceTts.speak(request.text, rate: 0.9)
        return Played(device, firstDeviceFallback: !settings.deviceVoiceNoticeShown)   # FR-VOICE-07
  return Unavailable                                                # FR-VOICE-08
```

- 결과 타입: `sealed SpeakResult = Played(stage, firstDeviceFallback) | Unavailable`.
- 재생 중 다른 🔊를 누르면 이전 요청은 취소된다(요청마다 토큰 증가, 늦게 도착한 2단계 응답은 버림).
- 화면 이탈(라우트 pop, 앱 백그라운드) 때는 `StopSpeaking`을 호출한다.

### 15.5 앱 어댑터 (`app/lib/adapters/voice/`)

| 어댑터 | 구현 |
|---|---|
| `PackAudioSource` | 활성 팩의 `entries.json`에 있는 `audio.keyword`/`audio.sentence` 경로를 `FileClip`으로 돌려준다. 활성 팩이 내장 팩이면 asset 경로를 쓴다. 파일이 없으면 `null` |
| `FileSpeechCache` | `getApplicationCacheDirectory()/speech/{cacheKey}.mp3`. LRU 20MB(접근 시각을 파일 mtime으로 기록, 넘으면 오래된 것부터 삭제). 캐시 디렉터리라 Auto Backup에 포함되지 않는다 |
| `HttpSpeechGateway` | `POST {API}/v1/tts`, `Authorization: Bearer <access token>`, 본문 `{text, kind}`. 응답 `audio/mpeg`를 `BytesClip`으로. 401이면 토큰 갱신 1회 후 재시도 |
| `CachedRemoteSpeechSource` | 캐시 → 게이트웨이 순서로 찾고, 받은 바이트를 캐시에 저장한다(2단계 `SpeechSource` 구현) |
| `JustAudioPlayer` | `just_audio`. `FileClip`은 파일·asset 소스, `BytesClip`은 메모리 소스로 재생 |
| `FlutterDeviceTts` | `flutter_tts`, `setLanguage("ko-KR")`, `isLanguageAvailable("ko-KR")`, 속도 0.45(flutter_tts 기준 약 0.9배) |

UI(🔊 버튼) 상태: 대기 → 불러오는 중(300ms가 넘으면 작은 진행 표시) → 재생 중(파형 아이콘) → 대기. 3단계로 처음 재생되면 버튼 옆에 "device voice" 툴팁을 2초 보여주고 다시는 보여주지 않는다. 사용 불가면 비활성화한다.

### 15.6 Worker `/v1/tts` (v1.2)

```
POST /v1/tts {text, kind}
  ├─ 공통 미들웨어: 요청 ID → 속도 제한 → JWT 인증 → zod 검증        # SEC-09
  │    text: 1~60자, /^[가-힣0-9\s.,?!~·()-]+$/u, kind: keyword|sentence|raw
  ├─ key = VoiceProfile.cacheKey(normalize(text), kind)
  ├─ KV TTS_CACHE.get(key) 적중 → 200 audio/mpeg, X-Speech-Cache: hit
  ├─ 사용량 확인(D1 tts_usage): 사용자 하루 30회·600자, 전체 생성 하루 500회     # SEC-10
  │    초과 → 429
  ├─ Typecast POST /v1/text-to-speech (8초 제한, 15.7과 같은 요청 본문, mp3)
  │    헤더 User-Agent: typecast-direct/1 fetch typecast-integration/1 (source=api-page; generated_by=claude-code)
  │    실패(402·429·5xx·시간 초과) → 503 (앱은 3단계로)
  ├─ KV put(key, bytes, metadata{chars, createdAt}), 사용량 증가
  └─ 200 audio/mpeg, X-Speech-Cache: miss
```

- 포트(Worker 쪽): `SpeechProvider`(Typecast 어댑터), `SpeechCacheStore`(KV), `UsageRepo`(D1), `Clock`. 공급자를 바꾸면 `SpeechProvider` 어댑터만 바꾼다.
- 로그에는 요청 ID, 캐시 적중 여부, 글자 수, 상태 코드만 남긴다. 텍스트와 키는 남기지 않는다(SEC-11).
- 사전 항목의 음성은 항상 팩(1단계)에서 나오므로, Worker가 만드는 것은 LLM 풀이 결과와 미등록 간판 원문뿐이다. 그래서 생성량이 작다.
- LLM 풀이(`/v1/resolve`)가 새 항목을 만들 때 키워드와 한 문장의 음성도 미리 생성해 KV에 넣어 둔다. 사용자가 🔊를 누르면 바로 캐시 적중이 된다.

### 15.7 콘텐츠 빌드의 음성 생성 (파이프라인 5단계)

```
for entry in entries:
  for (kind, text) in [(keyword, entry.speechText ?? entry.keyword), (sentence, entry.sentenceKo)]:
    key = VoiceProfile.cacheKey(text, kind)
    if content/audio/index.json[entry.id][kind].key == key and 파일 있음: 건너뜀
    wav = Typecast TTS(voice 시연, ssfm-v30, language kor,
                       prompt: keyword → preset normal / sentence → smart(맥락: 가게에서 점원에게 공손하게),
                       output: wav, tempo 0.9, target_lufs -16)
    afconvert -f m4af -d aac -b 48000 -c 1 → content/audio/{id}_{kw|ko}.m4a
    index.json 갱신(key, 글자 수, 생성 시각, reviewed=false)
```

- 호출은 공식 **Dart SDK**로 한다(빌드 도구가 Dart이므로). attribution은 `source: "api-page"`, `generatedBy: "claude-code"`이다. 패키지 이름과 API는 착수할 때 SDK 문서(typecast.ai/docs/sdk/dart)에서 확인한다.
- 키는 `TYPECAST_API_KEY` 환경변수나 저장소 루트의 `.env.local`(gitignore)에서 읽는다. CI에서는 음성을 생성하지 않는다. CI는 `index.json`과 파일이 맞는지만 검사한다.
- 생성한 m4a와 `index.json`은 **저장소에 커밋**한다. 맥북과 아이맥 어느 쪽에서 빌드해도 크레딧을 다시 쓰지 않게 하기 위해서다. 사전 200 + 지역 카드 120 = 320항목 기준 약 6.4MB다.
- `reviewed=false` 음성은 `validate`가 경고를 내고, `build --release`에서는 실패한다. 운영자가 들어보고 `reviewed=true`로 바꾼다.
- `afconvert`는 macOS 기본 도구라 따로 설치할 필요가 없다. 음성 생성은 맥에서만 한다.
- 프로토타입의 `prototype/tools/gen_audio.py`는 데모용이다. 실제 파이프라인은 위 Dart 도구로 다시 만든다.
- 구현(D41): 공식 SDK `typecast_dart` 0.1.15(`TypecastClient(source: 'api-page', generatedBy: 'claude-code')`, `PresetPrompt(normal)`/`SmartPrompt(previousText: 맥락)`, `Output(wav, audioTempo 0.9, targetLufs −16)`). `content/voice.json`이 설정 원본. 캐시 키는 sha256 대신 구성 문자열 그대로(`provider|voiceId|model|tempo|lufs|kind|정규화 글자`, 새 패키지를 들이지 않으려고). `dart run bin/ganpan_content.dart voice`는 계획만 출력하고, `--yes`일 때만 생성(크레딧 사용), `--limit`·`--only`·`--delay-ms`(기본 1.5초, 무료 계정 차단 경험), 클립마다 index.json을 바로 써서 중간에 끊겨도 진행이 남는다. `--mark-reviewed`로 청취 검수 표시, `validate`는 검수 전 개수를 경고. 프로토타입 때 같은 설정·같은 글자로 만든 12항목(24클립)은 `--adopt-existing --only`로 등록. 남은 생성 계획: 620클립·4,676자(요금제 확인 O-09 뒤에 실행)

### 15.8 비용과 한도

| 항목 | 규모 |
|---|---|
| 팩 음성(1단계) | 320항목(사전 200 + 지역 카드 120) × 2 = 640클립, 약 6,400자. Typecast 유료 플랜 여부를 먼저 확인한다(PRD O-09). 처음 1회 생성하고, 이후에는 바뀐 항목만 생성 |
| 서버 생성(2단계) | 하루 최대 500회 생성(캐시 미스), 사용자별 30회. KV 쓰기 무료 한도(하루 1,000회) 안 |
| 월 상한 | Typecast 요금제 확인 후 정한다(PRD O-09). 상한에 다가가면 전체 한도를 자동으로 낮추는 설정값을 Worker 환경변수로 둔다 |

### 15.9 테스트

| 대상 | 사례 |
|---|---|
| `SpeechPlan` | 팩 있음 → [pack, device] / 팩 없음 + 모든 조건 충족 → [remote, device] / 오프라인 · 로그아웃 · 쉬는 중 · 플래그 꺼짐 → [device] / 쉬기 끝난 직후 → remote 복귀 |
| `VoiceProfile.cacheKey` | 공백 차이·NFC 차이는 같은 키, 목소리·속도·kind가 다르면 다른 키 |
| `SpeakText` | 팩 적중 → player 1회 / 팩 파일 손상(play 예외) → device / remote 성공 → 캐시 저장 / remote 1.5초 초과 → device + 쉬기 설정 / 429 → 쉬기 / device 음성 없음 → Unavailable / 첫 device 재생만 알림 플래그 / 새 요청이 이전 재생을 멈춤 / 늦게 도착한 remote 응답 무시 |
| `FileSpeechCache` | 저장·적중, 20MB 초과 시 오래된 것부터 삭제, 손상 파일 무시 |
| `PackValidator` | 음성 경로 누락·해시 불일치 → 실패, reviewed=false → 경고(release 빌드는 실패) |
| Worker `/v1/tts` (vitest, Miniflare KV·D1, 가짜 fetch) | 토큰 없음 401 / 61자·허용되지 않은 문자 422 / 캐시 적중이면 Typecast를 호출하지 않음 / 미스 → 호출 1회와 KV 저장 / 사용자 한도 429 / 전체 한도 429 / Typecast 402·5xx·시간 초과 → 503 / User-Agent attribution 헤더 포함 / 로그에 텍스트 없음 |
| 통합(기기) | 비행기 모드에서 팩 음성 재생(AC-31), 팩 파일 삭제 후 기기 TTS(AC-32) |
