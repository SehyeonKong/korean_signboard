# Ganpan 설계서

| 항목 | 내용 |
|---|---|
| 문서 버전 | v1.0 |
| 작성일 | 2026-10-07 |
| 기준 문서 | [PRD_SRS.md](PRD_SRS.md) v0.3 |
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
| UI 로직도 순수하게 | 스와이프 카드의 상태 전이, 응시 판정, 좌표 변환처럼 UI에 가까운 규칙도 core의 순수 함수나 리듀서로 만들어 위젯 없이 테스트한다 |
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
│  │     │  ├─ dictionary/               # SignEntry, Translation, ImageAsset, Category
│  │     │  ├─ matching/                 # Normalizer, Jamo, AhoCorasick, SignMatcher
│  │     │  ├─ study/                    # Card, ReviewState, ReviewLog, Rating, StudySession
│  │     │  ├─ interaction/              # CardInteraction(스와이프 상태 리듀서), UndoStack
│  │     │  ├─ camera/                   # RecognizedBlock, DwellTracker, ViewMapping, OverlayPicker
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
│  │  │  ├─ ocr/                         # MlKitSignTextRecognizer, FrameConverter
│  │  │  ├─ db/                          # Drift 스키마, DriftStudyRepository, DriftSettingsRepository
│  │  │  ├─ content/                     # BundledPackSource, HttpContentPackSource, FilePackStore
│  │  │  ├─ images/                      # FileImageStore, Cropper(isolate)
│  │  │  ├─ srs/                         # FsrsReviewScheduler
│  │  │  ├─ tts/                         # FlutterTtsSpeaker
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
enum Category { food, shopping, medical, living, transportStay, financePublic, franchise }
enum EntrySource { curated, llm, user }
enum ReviewStatus { reviewed, unreviewed }

final class Translation {
  final String label;     // 짧은 이름(3단어 이내). 오버레이 1줄, 퀴즈 보기에 씀. 예: "Snack bar"
  final String meaning;   // 설명 1~2문장
  final String sentence;  // 한국어 한 문장의 번역
}

final class SignEntry {
  final String id;                  // 영문 슬러그, 팩 사이에서 불변
  final String keyword;             // 한글
  final List<String> aliases;       // 한글 별칭 또는 브랜드 원문(라틴 포함 가능)
  final MatchType matchType;
  final Category category;
  final String romanization;
  final String sentenceKo;
  final Map<String, Translation> translations; // BCP-47 태그
  final List<String> imageIds;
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
2. **정규화**(`Normalizer`): NFC, 공백·기호 제거, 라틴·숫자 제거 → 한글 문자열 `h`.
3. **정확 일치**: `h == keyword` 또는 `h == alias`.
4. **부분 포함 최장 일치**: 모든 키워드와 한글 별칭으로 Aho-Corasick 오토마톤을 만든다. `h`에서 걸린 후보 중 다음 순서로 고른다. ① matchType 우선순위(brand > category > exact), ② 길이가 긴 것, ③ 뒤쪽에 나온 것(한국 간판은 업종이 상호 뒤에 붙는 경우가 많다. 예: "행복분식").
5. **자모 퍼지**: 3음절 이상 키워드만 대상이다. `h`의 길이 k 슬라이딩 창(k = 키워드 음절 수)을 자모 열로 분해하고, 편집거리 ≤ 1인 첫 후보를 고른다. 편집거리는 밴드 1의 Levenshtein으로 계산한다.
6. 아무것도 없으면 `null`.

- `Jamo.decompose`: 가(U+AC00)~힣(U+D7A3)을 초성 = (c − 0xAC00) ÷ 588, 중성 = (c − 0xAC00) % 588 ÷ 28, 종성 = (c − 0xAC00) % 28로 나눈다. 종성이 0이면 생략한다.
- `exact` 유형은 3단계에서만 매칭한다(오탐 방지용. 예: 너무 일반적인 단어).
- 규모: 항목 수천 개까지 메모리 색인으로 충분하다. 빌드는 앱 시작이나 팩 교체 때 한 번 한다(isolate 불필요, 200항목에서 10ms 미만 목표).

### 3.3 학습

```dart
enum Rating { again, good }
enum SrsPhase { fresh, learning, review, relearning }

final class Card {
  String entryId;
  bool favorite;
  bool inDeck;              // false = 사용자가 덱에서 뺌(FR-DECK-06)
  bool archived;            // true = 콘텐츠 팩에서 사라진 entry(FR-CONTENT-04)
  DateTime? streetAddedAt;  // 카메라에서 덱에 추가한 시각. null이 아니면 My Street에 속함
  DateTime updatedAt;
}
final class ReviewLog { String id; String entryId; Rating rating; DateTime reviewedAt; String sessionId; bool undone; }
final class ReviewState { String entryId; SrsPhase phase; double stability, difficulty; DateTime due; int reps, lapses; DateTime? lastReview; }
```

**카드 지연 생성**: 내장 entry는 모두 처음부터 카테고리별 기본 덱에 속한다. `Card` 행은 처음으로 채점하거나, ☆를 누르거나, 덱에서 빼거나, 카메라에서 추가할 때 만든다. 행이 없는 entry는 `favorite=false, inDeck=true, archived=false`로 본다. 새 카드 후보는 학습 범위 안에서 ReviewState가 없고 `inDeck && !archived`인 entry이다.

**StudySession**(불변 값 객체, 모든 연산이 새 인스턴스를 반환)

| 필드 | 설명 |
|---|---|
| `id` | 세션 ID |
| `queue` | 남은 entryId 목록. 맨 앞이 현재 카드 |
| `done` | 처리된 entryId 집합 |
| `firstPass` | entryId → 첫 채점 결과(요약용) |
| `history` | 되돌리기 스택(최대 20) |

| 연산 | 규칙 |
|---|---|
| `StudySession.plan(due, fresh, priority, newLimit)` | priority(퀴즈 오답 후 추가) → due(만기 오래된 순) → fresh(추가 순, newLimit개) |
| `grade(rating, random)` | good: 맨 앞 제거, done에 추가. again: 맨 앞 제거, 남은 개수가 n일 때 `min(n, 3 + random.nextInt(3))` 위치에 다시 넣음(n = 0이면 바로 다시 맨 앞) |
| `undo()` | history에서 꺼내 queue, done, firstPass를 복원 |
| `isFinished` | queue가 비면 true |
| `summary` | 처음에 맞힌 수, 다시 본 카드 수 |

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
- 되돌리기: `UndoStack` 항목 = (session 스냅샷, 그 카드의 face와 preGraded, 무효화할 ReviewLog id). 아직 dismiss하지 않은 `back, again` 상태에서 ↺를 누르면 그 카드의 Again 기록을 무효화하고 `front, none`으로 돌아간다.

### 3.5 카메라

```dart
final class RecognizedBlock { String text; NormRect box; double? confidence; } // box는 똑바로 세운 이미지 기준 0~1
final class FrameResult { Duration timestamp; List<RecognizedBlock> blocks; Size imageSize; }
```

**DwellTracker**(순수, 시간은 `FrameResult.timestamp`로만 받음)

| 파라미터 | 기본값 |
|---|---|
| `dwell` | 800ms (설정 500 / 800 / 1200) |
| `iouThreshold` | 0.5 |
| `lostAfter` | 1000ms |

- `update(FrameResult)` → `List<TrackEvent>`. 이벤트 종류: `TrackStarted`, `TrackMoved(box)`, `DwellReached(trackId, text)`, `TrackLost(trackId)`.
- 같은 트랙 판정: IoU ≥ 0.5 **그리고** (정규화 텍스트가 같음 **또는** 자모 편집거리 ≤ 1).
- 트랙의 텍스트는 최근 5프레임 중 가장 많이 나온 값으로 정한다(OCR 흔들림 완화).
- `DwellReached`는 트랙마다 한 번만 낸다.

**ViewMapping**: `mapToView(NormRect r, Size image, Size view, BoxFit.cover) → Rect`
- `scale = max(view.w / image.w, view.h / image.h)`
- `offset = ((view.w − image.w × scale) / 2, (view.h − image.h × scale) / 2)`
- `rect = (r.x × image.w × scale + offset.x, …)`
- 후면 카메라만 쓰므로 좌우 반전은 없다. 회전은 OCR 단계에서 이미 똑바로 세운 좌표다(6.1).

**OverlayPicker**: 활성 트랙 중 `점수 = 박스 넓이 × (1 − 화면 중앙까지 정규화 거리)`가 큰 상위 3개를 고른다.

**말풍선 배치**: 박스 위쪽에 공간이 있으면 위, 없으면 아래에 둔다. 화면 밖으로 나가지 않게 x를 자른다. 위치는 지수 이동 평균(α = 0.35)으로 보간한다.

### 3.6 퀴즈 (`QuizBuilder`)

- 입력: 정답 entry, 전체 entry, locale, RandomSource.
- 오답 3개: **정답과 다른 카테고리**의 entry에서 고르되, label이 서로 겹치지 않게 한다. 카테고리가 부족하면 같은 카테고리에서 label이 다른 것으로 채운다.
- 보기 4개를 섞어 `Quiz{options[4], correctIndex}`로 반환한다.
- PRD FR-QUIZ-02 문구를 "label 4지선다"로 바꾼다(PRD v0.3).

### 3.7 콘텐츠 팩

- `PackManifest.parse(json)`: 필수 필드, 버전 > 0, 경로 형식(`v{n}/…`, `..` 금지), sha256 형식을 검증한다.
- `PackValidator`(빌드 도구와 앱이 공유):
  - entry 필수 필드, 지원 로케일 번역 완비, id 중복, 키워드·별칭 충돌(서로 다른 entry가 같은 문자열을 가짐)
  - 이미지 참조 무결성
  - 라이선스 화이트리스트: `CC0-1.0`, `CC-BY-4.0`, `CC-BY-SA-4.0`, `CC-BY-2.0/3.0`, `CC-BY-SA-2.0/3.0`, `own`

### 3.8 백업 예산 (`BackupBudgetPolicy`)

Android Auto Backup은 앱 데이터가 **25MB를 넘으면 백업 자체를 건너뛴다**. 그래서 사용자 사진을 두 폴더로 나눈다.
- `user_images/backup/`(백업 포함)과 `user_images/local/`(백업 제외)
- 정책: backup 폴더 합계가 **15MB를 넘으면** 오래된 사진부터 local로 옮긴다. 나머지 10MB는 DB와 설정 몫이다.
- 입력은 (파일 목록, 크기, 추가 시각), 출력은 옮길 파일 목록이다. 순수 함수로 테스트한다.
- PRD FR-BACKUP-02 문구를 이 방식으로 바꾼다(PRD v0.3).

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
  Future<void> saveSession(StudySession s);
  Future<StudySession?> openSession();
  Future<void> appendQuizLog(QuizLog log);
  Future<void> addUnknown(UnknownSign u);
  Future<List<UnknownSign>> unknowns();
  Future<void> updateUnknown(UnknownSign u);
}
abstract interface class ReviewScheduler {
  ReviewState initial(String entryId, DateTime now);
  ReviewState next(ReviewState s, Rating r, DateTime now);
  // 기록으로 상태를 다시 만든다. undone 기록은 건너뛴다(기본 구현은 fold)
  ReviewState replay(String entryId, List<ReviewLog> logs, DateTime createdAt);
}
abstract interface class SettingsRepository { Future<Settings> load(); Future<void> save(Settings s); }

// 카메라와 이미지
abstract interface class SignTextRecognizer<F> { Future<FrameResult> recognize(F frame); Future<void> close(); }
abstract interface class ImageStore {
  Future<ImageAsset> saveUserCrop(Uint8List jpegBytes);
  Future<List<StoredFile>> userFiles();
  Future<void> moveToLocal(List<String> ids);
}
abstract interface class Speaker { Future<bool> isAvailable(); Future<void> speak(String ko); Future<void> stop(); }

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
| `GetTodayOverview` | () → {dueCount, newCount} | Study, Settings, Clock | archived 제외, 학습 범위 필터 적용 | SRS-02·08 |
| `StartStudySession` | (scope) → StudySession | Study, Settings, Clock, IdGen | 열린 세션이 있으면 그것을 반환(이어하기). 없으면 plan으로 만들고 저장 | SRS-02~04·07 |
| `GradeCard` | (session, entryId, rating) → session′ | Study, Scheduler, Clock, IdGen, Random | 하나의 트랜잭션에서 로그 추가, 상태 갱신, 세션 저장. 상태가 없으면 initial부터 | SWIPE-07~09, SRS-01·06 |
| `UndoLastGrade` | (session) → session′ | Study, Scheduler | 마지막 로그 undone=true → replay로 상태 재계산 → 세션 복원 | SWIPE-11 |
| `ToggleFavorite` | (entryId) → bool | Study, Clock | 카드 행이 없으면 만든다(지연 생성). 학습 화면과 카메라 상세 시트에서 같은 유스케이스를 쓴다 | SWIPE-13, OVERLAY-04 |
| `ResolveSignText` | (raw) → Resolution? | MeaningResolver | 세션 캐시(LRU 100)를 먼저 확인 | CAM-04·05, DICT |
| `AddSignToDeck` | (entryId, jpegBytes?, fromQuizWrong) → AddResult{added / photoAdded} | Study, ImageStore, Clock | `streetAddedAt`이 이미 있으면 사진만 추가(SRS 상태 유지). 없으면 설정하고 `inDeck=true`. fromQuizWrong이면 priority 큐에 등록 | DECK-03·04, QUIZ-04 |
| `BuildQuiz` / `AnswerQuiz` | entry → Quiz / (quiz, index) → 정오 | Dictionary, Random, Study | 퀴즈 로그만 남긴다 | QUIZ-02~04 |
| `SaveUnknownSign` / `RematchUnknowns` | (raw, jpeg) / () → 새로 매칭된 수 | Study, ImageStore, MeaningResolver | 팩 교체 이벤트에서 Rematch 실행 | OVERLAY-05, DECK-07 |
| `SyncContentPack` | () → PackSyncResult | ContentPackSource, PackStore, Settings, Clock | 하루 1회, minAppVersion 확인, 데이터 절약 중 이미지 보류, 해시 불일치 시 설치 안 함. 설치 뒤 RematchUnknowns, 사라진 entry의 카드는 archived | CONTENT-02~05 |
| `EnforceBackupBudget` | () → 옮긴 수 | ImageStore | 앱 시작과 사진 추가 뒤에 실행 | BACKUP-02 |
| `ExportStats` | () → JSON | Study | 학습 세션 완료율 등 KPI 계산 | 1.5 KPI |

유스케이스는 예외 대신 `sealed` 결과 타입을 반환한다. 예: `PackSyncResult = upToDate | installed(v) | skipped(reason) | failed(error)`.
