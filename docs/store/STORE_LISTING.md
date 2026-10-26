# Play 스토어 등록정보 초안 (D64)

| 항목 | 내용 |
|---|---|
| 상태 | 초안 — 사용자 검토 👤 후 Play Console에 입력 |
| 기준 | PRD REL-05·06·08·09, NFR-PRIV-02, 개인정보처리방침 `server/public/privacy/` |
| 작성일 | 2026-10-26 |

## 1. 앱 이름 (30자 이하)

계획서의 "Ganpan: Learn Korean from Street Signs"는 38자라 Play 한도(30자)를 넘는다. 제안:

| 언어 | 이름 | 글자 수 |
|---|---|---|
| en | Ganpan: Korean Street Signs | 27 |
| zh-Hans | Ganpan：韩国街头招牌学韩语 | 15 |

## 2. 간단한 설명 (80자 이하)

- en: `For people who can read Hangul: learn the Korean signs you'll see on your trip.` (79)
- zh-Hans: `适合会读韩文字母的人：学会旅途中会看到的韩国招牌。` (25)

## 3. 자세한 설명 (4000자 이하)

### en

For people who can read Hangul. Ganpan teaches you the Korean you actually meet on the street: shop signs, station signs, menus and notices, using real photos of signs in Korea.

LEARN IN SHORT ROUNDS
• 10 cards per round. Tap a card to flip it, swipe right if you knew it, left to see it again in a few cards.
• Spaced repetition brings each sign back right before you would forget it.
• Every round flies you to the next stop on a 40-stop trip around Korea, from Incheon Airport to Jeju, with local signs at each stop.

POINT YOUR CAMERA AT A SIGN
• Translations appear right on top of the Korean text, like a live overlay.
• Signs in our dictionary show the meaning, pronunciation and a phrase you can use there.
• Other text is machine translated on your phone. Translation powered by Google Translate.
• Add any sign to your deck with the photo you just took, or quiz yourself: turn on Quiz and guess what each sign means.

MADE FOR TRAVEL
• Works offline after install. The camera text recognition and translation run on your phone.
• No account, no ads. Your progress stays on your phone.
• English and Simplified Chinese.

Sign photos are from Wikimedia Commons under Creative Commons licenses (credits in Settings). Brand names appear for education only.

### zh-Hans

适合会读韩文字母的人。Ganpan 用韩国街头的真实招牌照片，教你旅途中真正会遇到的韩语：店铺招牌、车站标志、菜单和告示。

短轮学习
• 每轮10张卡。点卡片翻面，认识就往右滑，往左滑过几张后会再出现。
• 间隔重复会在你快忘记之前再次出现。
• 每完成一轮，就飞往韩国之旅的下一站：从仁川机场到济州共40站，每站都有当地招牌。

用相机对准招牌
• 翻译直接显示在韩文上方，就像实时覆盖。
• 词典里的招牌会显示意思、读音和在那里能用的一句话。
• 其他文字在手机上机器翻译。翻译由 Google 翻译提供。
• 可以把招牌连同刚拍的照片加入卡组，或打开测验模式猜一猜招牌的意思。

为旅行设计
• 安装后可离线使用。相机文字识别和翻译都在手机上完成。
• 无需账号，没有广告。学习进度只保存在你的手机上。
• 支持英文和简体中文。

招牌照片来自 Wikimedia Commons，按知识共享许可使用（设置中可查看来源）。品牌名称仅用于教学。

## 4. 데이터 보안 (REL-05)

근거: Google [ML Kit Android 데이터 공개](https://developers.google.com/ml-kit/android-data-disclosure) (2026-10-26 확인). ML Kit은 모든 기능에서 기기 정보, 앱 정보, 기기 또는 기타 식별자(번들 기능은 "사용자·기기를 고유하게 식별하려는 것이 아닌 설치별 식별자"), 성능 지표, API 설정, 기능 입출력 크기·버전, 이벤트 유형, 오류 코드를 **진단·사용 분석** 목적으로 수집하고, **제3자에게 넘기지 않으며**, **HTTPS로 암호화**해 보낸다. 번역 API는 설정한 원문·대상 언어도 보낸다. 원격 설정에 Firebase remote config·installations를 쓴다(Firebase 공개 항목도 확인 필요).

| Play 질문 | 답(초안) |
|---|---|
| 데이터를 수집하거나 공유하나요? | 예 — 앱이 아니라 포함한 SDK(ML Kit)가 수집 |
| 수집 데이터 유형 | **앱 활동 → 기타 사용자 생성 콘텐츠: 아니요**. **앱 정보 및 성능 → 진단**, **기타 앱 성능 데이터**. **기기 또는 기타 ID → 기기 또는 기타 ID**(설치별 식별자) |
| 수집 목적 | 분석(진단·사용 분석) |
| 공유 | 아니요(ML Kit이 제3자에게 넘기지 않음) |
| 전송 중 암호화 | 예 |
| 삭제 요청 | 앱에 계정이 없음. 앱 삭제·데이터 지우기로 기기 안 데이터 삭제(정책 페이지 delete-account) |
| 수집이 필수인가요? | 예(ML Kit이 끌 수 없음) — Play 양식의 "사용자가 선택 가능" 아님 |
| 카메라 사진·인식한 글자 | 수집하지 않음(기기 밖으로 안 나감, NFR-PRIV-01) |
| 사용자 사진 | 기기 안에만(Android 백업은 사용자 Google 계정, 앱 개발자가 받지 않음) |

> 확인 필요 👤: Firebase installations·remote config의 Play 데이터 공개 항목, 최종 Play 양식 문구.

## 5. 콘텐츠 등급 (REL-08)

IARC 설문: 카테고리 "참고·교육", 폭력·성적 콘텐츠·도박·약물 없음, **사용자 간 상호작용 없음**, 위치 공유 없음, 디지털 구매 없음. 예상 등급: 전체 이용가(3+ / PEGI 3).

## 6. 그래픽 (사용자 확인 👤)

| 자산 | 규격 | 준비 |
|---|---|---|
| 앱 아이콘 | 512×512 PNG | `design/app-icon/play-store-512.png` 있음 |
| 기능 그래픽 | 1024×500 | 만들 것(안내 화면 스타일: 하늘색 바탕 + 폰 목업) |
| 휴대폰 스크린샷 | 최소 2장(권장 4~8장), en·zh-Hans | 노트8에서 캡처: 학습 카드 앞·뒤, 노선도, 카메라 번역 판, 덱, 퀴즈 |

## 7. 기타

- 연락처: 이메일 `{{CONTACT_EMAIL}}`(PRD O-05), 개인정보처리방침 URL `https://<배포 주소>/privacy/`
- 카테고리: 교육. 태그: 언어 학습, 여행
- 광고 포함: 아니요. 인앱 구매: 아니요
- 대상 연령: 13세 이상(아동 대상 아님)
