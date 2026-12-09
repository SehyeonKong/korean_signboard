# Ganpan — 간판으로 배우는 한국어

한글은 읽을 수 있지만 간판이 무슨 가게인지는 모르는 **방한 외국인 여행자**를 위한 Android 앱.
거리의 간판을 번역하고 끝내지 않고, 뜻·그 가게에서 쓰는 한 문장·실제 발음까지 익히고 복습하게 한다.

> 2026-2학기 「생성형 AI와 서비스 개발」 중간 프로젝트 · 최신 버전 `v1.0.2` · 실기기 갤럭시 노트8(Android 9)에서 확인 · 스토어 출시는 하지 않음

![학습 카드 · 도착 화면 · 여행 노선도 · 카메라 번역 · 설정](docs/screenshots/screens.jpg)

## 주요 기능

| 기능 | 내용 |
|---|---|
| 여행 노선 | 카드 10장 = 비행 한 번. 인천공항부터 한라산까지 정거장 40곳, 정거장마다 지역 간판 카드 3장(120장). 처음 맞힌 수로 별 1~3개, 완주하면 자유 여행 |
| 간판 풀이 | 뜻 + 그 가게에서 바로 쓰는 한 문장 + 실제 발음 표기([약꾹]) + AI 음성 644클립 + 비슷한 간판. 사전 202항목, 영어·중국어(간체) |
| 카메라 번역 덮어쓰기 | 기기 안에서 글자 인식(ML Kit) → 0.4초 안정 판정 → 주변 색으로 판을 칠하고 번역문을 씀. 오프라인, 노트8 실측 p90 641ms |
| 거리에서 앱으로 | 퀴즈 모드(먼저 맞혀 보기), 본 간판을 내 사진과 함께 덱에 담기, 다음 회차에 복습(간격 반복 FSRS) |
| 낮과 밤 | 라이트는 밝은 하늘, 다크는 노을 지평선 · 기기 설정에 맞춤 |

핵심 기능은 전부 인터넷 없이 동작한다.

## 구조

경량 헥사고날 구조: 도메인·유스케이스는 순수 Dart 패키지에 두고, 시간·ID·저장소·카메라는 포트로 분리해 테스트에서 바꿔 끼운다.

```
packages/ganpan_core/   도메인·유스케이스(순수 Dart, Flutter 의존 없음)
app/                    Flutter 앱(UI·어댑터: ML Kit, 저장소, 음성 재생)
content/                사전 항목(YAML)·정거장·이미지·음성 원본과 팩 빌드 도구(content/tools)
server/                 Cloudflare Workers 정적 자산(콘텐츠 팩, 정책 페이지)
prototype/              초기 HTML 프로토타입
docs/                   PRD·SRS, 설계서, 구현 계획서, 회귀 점검표
```

## 실행

Flutter 3.41.4(Dart 3.11) 기준.

```sh
cd app
flutter pub get
flutter run                                  # Android 기기·에뮬레이터
flutter test --exclude-tags golden           # 앱 테스트
cd ../packages/ganpan_core && dart test      # 도메인 테스트
cd ../../content/tools && dart test && dart run bin/ganpan_content.dart evaluate   # 콘텐츠 검증·간판 인식 평가(300건)
```

GitHub Actions(CI)가 push마다 `analyze`·테스트·콘텐츠 검증·인식 평가(기준선 99.7% 아래로 떨어지면 실패)를 돌린다.

## 문서

- [PRD + SRS](docs/PRD_SRS.md) — 기획·요구사항
- [설계서](docs/DESIGN.md)
- [구현 계획서](docs/IMPLEMENTATION_PLAN.md) — 1인 D01~D65, 마일스톤 M0~M4
- [회귀 점검표](docs/REGRESSION.md)

개발은 Claude Code와 함께 했다(문서 → 테스트 → 기능 순서, 마일스톤마다 `dev/*` 브랜치 → main 병합, 버전마다 태그).

## 출처

- 음성: [Typecast](https://typecast.ai) AI 성우 '시연'으로 미리 생성한 음성(비상업 수업 작품)
- 사진: Wikimedia Commons(사진마다 저자·라이선스는 `content/images/images.yaml`과 앱 설정 › 사진 출처 화면), 일부는 간판 글자를 바꾸거나 새로 그린 장면
- 글자 인식·기계 번역: Google ML Kit(기기 안에서 동작)
