# 수락 기준(AC) 회귀 점검표 (D65)

| 항목 | 내용 |
|---|---|
| 기준 | PRD_SRS.md 10장 AC-01~61 (AC-34~36은 v1.2라 제외) |
| 자동 | `cd packages/ganpan_core && dart test` · `cd app && flutter test` · `cd content/tools && dart test` (2026-10-26: 473 · 156 · 47 통과 → 2026-10-27 main 2e50152: 478 · 162 · 47 통과, analyze 0) |
| 표기 | 🤖 자동 테스트가 확인 · 📱 실기기 확인 필요 · ✅ 실기기 확인함(날짜) · ⏳ 남음 |

| AC | 내용(요약) | 확인 방법 | 상태 |
|---|---|---|---|
| 01 | 앞면 탭 → 뒷면 구성(meaning 숨김) | 골든(카드 뒷면) 🤖 + 📱 | 🤖, ✅ 2026-10-27 노트8(짜장면 뒷면, meaning 없음) |
| 02 | 오른쪽으로 끌면 기울고 도장 진해짐 | 📱 | ⏳ |
| 03 | 29% 원위치·31% 날아감·햅틱 | `card_interaction` 🤖 + 📱 햅틱 | 🤖, 📱 ⏳ |
| 04 | 뒷면 오른쪽 → Good·due 미래 | `study_usecases` 🤖 | 🤖 |
| 05~10 | 왼쪽 밀기·다음 카드·Again 위치·↺·☆·위로 끌기 | `card_interaction`·`swipe_card_stack`·`round`·`study_usecases` 🤖 | 🤖 |
| 11 | TalkBack 버튼만으로 회차 완료 | 📱 TalkBack | ✅ 2026-10-26 노트8(사용자, 학습·카메라 화면 읽기) |
| 12 | 회차 도중 껐다 켜면 이어하기, 10장 뒤 도착 | `trip_flow` 🤖 + 📱 | 🤖, ✅ 2026-10-27 에뮬레이터(1장 뒤 종료·재실행 → 2번째 카드, 10장 뒤 도착), 노트8(강제 종료 후 같은 회차·카드) |
| 13 | 카메라 권한 거부 화면 | `camera_session`·`camera_screen` 🤖 | 🤖 |
| 14 | 0.4초 안정 → resolve·translate 1회 | `stable_line_tracker` 🤖 | 🤖 |
| 15·16 | 매칭(행복분식·새탁소·약굮·GS25 우선) | `sign_matcher` 🤖, 평가 세트 300건 99.7% | 🤖 |
| 17 | 기울여도 판이 줄을 덮음, 사라지면 1초 뒤 제거 | `camera_screen` 🤖 + 📱 | 🤖, 📱 판이 줄을 덮는 것만 확인(10/26), 기울임·가로 ⏳ |
| 18 | 안정→판 p90 1.0초 이하 | 노트8 실측: 사전 42ms·기계 번역 641ms(설계서 6.1) | ✅ 10/26 |
| 19·20 | 덱 추가(크롭 사진)·다시 추가는 사진만 | `deck_usecases`·`camera_screen` 🤖 | ✅ 10/26 노트8(한솥) |
| 21·22 | 퀴즈 "?"·4지선다·오답 후 추가 → 다음 회차 첫 카드 | `deck_usecases`·`camera_screen` 🤖 | ✅ 10/26 노트8(퀴즈) |
| 23 | Save for later → 팩 갱신 뒤 매칭 표시 | `deck_usecases`·`deck_screen` 🤖 | 🤖 |
| 24 | NC 라이선스 빌드 실패·출처 화면에 모든 cc 사진 | `images_and_build`·`pack_validator`·`credits` 🤖 | 🤖 |
| 25 | 비행기 모드로 첫 설치·실행 | 📱 (앱 삭제 후 재설치) | ✅ 2026-10-27 에뮬레이터(API 36, x86_64 릴리스): 안내 → 1회차 → 뒷면 → 카메라, '번역 다운로드' 배너, 오류 로그 없음. 노트8은 학습 기록이 지워져서 안 함 |
| 26·27 | 해시 틀린 팩 유지·항목 빠지면 보관 | `content_usecases`·`file_pack_store`·`content_boot` 🤖 | 🤖 (실서버 배포 후 📱) |
| 28 | fr 기기 → en UI, zh 빠지면 en 뜻 | `a11y_i18n`·`locale_pick` 🤖 | 🤖 |
| 29 | bmgr backupnow → 삭제·재설치 → 복원 | 📱 adb(기기의 학습 기록이 지워졌다 돌아오는 시험) | ✅ 2026-10-27 에뮬레이터(API 36, LocalTransport, data_extraction_rules): restoreAtInstall로 안내 없이 1회차 2번째 카드에서 이어짐. 주의: 강제 종료한 앱은 'Backup is not allowed'. 노트8(Android 9, backup_rules.xml)은 ⏳ |
| 30 | 네트워크 로그에 팩·ML Kit 외 요청 없음 | 📱 프록시 또는 `adb shell dumpsys netstats` | ✅ 2026-10-27 에뮬레이터(`-tcpdump` + 앱 UID netstats): 학습·카메라·덱·설정 1분 반 동안 앱 UID 수 KB, 새 DNS는 `firebaselogging.googleapis.com`(ML Kit 진단, REL-05)뿐. PACK_BASE_URL 없는 빌드라 팩 요청 없음(배포 뒤 다시) |
| 31~33 | 팩 음성·기기 TTS 대체·한국어 음성 없음 안내 | `speech`·`learn_screen` 🤖 | 🤖 (청취 검수는 출시 전 👤) |
| 37~43 | 판 내용·10줄·모델 없음 배너·대비·원문 버튼·비슷한 간판·출처 표기 | `overlay_planner`·`line_picker`·`plate_style`·`similar_signs`·`camera_screen` 🤖 | ✅ 10/26 노트8(37·43), 41 원문 버튼 📱 ⏳ |
| 44·45 | 회차 구성 순서·조기 복습 | `round_planner` 🤖 | 🤖 |
| 46~48 | 별·Retry/Next·완주와 자유 여행 | `trip_rules`·`trip_usecases`·`trip_flow` 🤖 | 🤖 |
| 49 | 다크 모드·테마 고정 | 골든·`app_smoke` 🤖 | 🤖 |
| 50 | 첫 실행 안내 → 질문 → 1회차, 두 번째부터 바로 학습 | `onboarding` 🤖 | ✅ 10/26 노트8 |
| 51·52 | 방문 경험별 순서·'두 번 이상' 이미 앎 | `round_planner`·`study_usecases` 🤖 | 🤖 |
| 53 | 설정에서 방문 경험 바꾸기 | `study_usecases`(SetVisitExperience) 🤖 | 🤖 |
| 54~57 | 팩 갱신과 노선(새 정거장·빠진 정거장·순번) | `trip_pack_update` 🤖 | 🤖 |
| 58 | 새 카테고리 팩 → 칩·범위·꼬리표 | `category_catalog` 🤖 + 📱(팩 배포 후) | 🤖 |
| 59 | kind별 앞면 질문 | 골든(카드 앞면) 🤖 | 🤖 |
| 60 | 범위 Food → 10장 모두 Food | `round_planner` 🤖 | 🤖 |
| 61 | 없는 카테고리·대비 미달 빌드 실패 | `pack_validator`·content 테스트 🤖 | 🤖 |

## 남은 실기기 확인(📱)

0. 스와이프 손맛(AC-02·03 햅틱), 기울임·가로(AC-17), 원문 버튼(AC-41) — ~~AC-01·12~~ ✅ 2026-10-27
1. ~~AC-11 TalkBack~~ ✅ 2026-10-26
2. ~~AC-25~~ ✅ 2026-10-27 에뮬레이터
3. AC-29 백업·복원 — ✅ 2026-10-27 에뮬레이터. 노트8(Android 9)은 학습 기록을 지웠다 되살리는 시험이라 시작 전에 사용자 확인
4. ~~AC-30~~ ✅ 2026-10-27 에뮬레이터(팩 서버 배포 뒤 팩 요청만 다시 확인)
5. 거리 실전 테스트(D43에서 미룸) — 간판 30개 이상, 판 깜빡임·잘못 덮음·오역 기록
6. 배터리 30분(NFR-BATT-01, 기본 카메라 미리보기와 비교)
