# server — Cloudflare Workers 정적 자산

설계서 11장. MVP는 Worker 코드 없이 `public/`만 올린다.

- 로컬 확인: `cd server && wrangler dev` → `http://localhost:8787/packs/manifest.json`
- 배포: `wrangler deploy` (**사용자 확인 후에만**, 계정 로그인은 사용자가 직접)
- `public/packs/`는 콘텐츠 빌드 도구가 만든다(D57). 지금 들어 있는 v1은 샘플이다.

## 정책 페이지(D58)

- `public/privacy/`(en·zh-Hans·ko), `public/delete-account/`. Play 등록정보와 앱 설정에서 링크한다(PRD REL-06).
- **배포 전에 `{{OPERATOR_NAME}}`·`{{CONTACT_EMAIL}}`·`{{EFFECTIVE_DATE}}`를 바꿔야 한다**(PRD O-05, 사용자). 남아 있으면 배포하지 않는다.
- 팩 올리기: `cd content/tools && dart run bin/ganpan_content.dart build --release --version N --out ../../server/public/packs/vN --manifest ../../server/public/packs/manifest.json`
