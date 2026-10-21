#!/usr/bin/env bash
# 계층 규칙 검사(설계서 2장).
#  1. ganpan_core는 dart:io, dart:ui, package:flutter를 import하지 않는다.
#  2. ganpan_core의 domain/은 application/을 import하지 않는다.
#  3. app/lib/ui/는 adapters/를 직접 import하지 않는다.
set -euo pipefail
cd "$(dirname "$0")/.."

fail=0
report() { # $1 = 규칙 설명, $2 = grep 결과
  local hits=$2
  if [[ -n "$hits" ]]; then
    echo "✗ $1"
    echo "$hits" | sed 's/^/    /'
    fail=1
  fi
}

core=packages/ganpan_core/lib
report "ganpan_core에서 금지된 import (dart:io / dart:ui / package:flutter)" \
  "$(grep -rnE "^\s*(import|export)\s+['\"](dart:io|dart:ui|package:flutter)" "$core" || true)"

if [[ -d "$core/src/domain" ]]; then
  report "domain/이 application/을 import함" \
    "$(grep -rnE "^\s*(import|export)\s+['\"][^'\"]*application/" "$core/src/domain" || true)"
fi

if [[ -d app/lib/ui ]]; then
  report "app/lib/ui/가 adapters/를 직접 import함 (유스케이스 프로바이더를 쓸 것)" \
    "$(grep -rnE "^\s*(import|export)\s+['\"][^'\"]*adapters/" app/lib/ui || true)"
fi

if [[ $fail -ne 0 ]]; then exit 1; fi
echo "✓ import 규칙 통과"
