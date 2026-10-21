# server — Cloudflare Workers 정적 자산

설계서 11장. MVP는 Worker 코드 없이 `public/`만 올린다.

- 로컬 확인: `cd server && wrangler dev` → `http://localhost:8787/packs/manifest.json`
- 배포: `wrangler deploy` (**사용자 확인 후에만**, 계정 로그인은 사용자가 직접)
- `public/packs/`는 콘텐츠 빌드 도구가 만든다(D57). 지금 들어 있는 v1은 샘플이다.
