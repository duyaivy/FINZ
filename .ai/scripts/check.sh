#!/usr/bin/env bash
# Run actual configured checks and retain per-command exit codes. No blanket bypasses.
set -uo pipefail
root=$(git rev-parse --show-toplevel) || exit 1
cd "$root" || exit 1
area=${1:-}
case "$area" in api|admin|mobile|workflow) ;; *) echo 'Usage: bash .ai/scripts/check.sh api|admin|mobile|workflow' >&2; exit 2;; esac
logs="$root/.ai/local/checks/$(date -u +%Y%m%dT%H%M%SZ)-$area-$$"
mkdir -p "$logs"
failed=0
check() {
  name=$1; shift
  "$@" > "$logs/$name.log" 2>&1
  code=$?
  if [ "$code" -eq 0 ]; then status=PASS; else status=FAIL; failed=1; fi
  printf '%s\t%s\t%s\t%s\n' "$status" "$name" "$code" "$logs/$name.log" | tee -a "$logs/results.tsv"
}
case "$area" in
  api)
    if [ -z "${JAVA_HOME:-}" ] && command -v brew >/dev/null; then
      jdk_prefix=$(brew --prefix openjdk@21 2>/dev/null) || jdk_prefix=''
      if [ -d "$jdk_prefix/libexec/openjdk.jdk/Contents/Home" ]; then
        export JAVA_HOME="$jdk_prefix/libexec/openjdk.jdk/Contents/Home"
      fi
    fi
    if [ -z "${JAVA_HOME:-}" ] || ! "$JAVA_HOME/bin/java" -version 2>&1 | head -1 | grep -Eq 'version "21[."]'; then
      echo 'BLOCKED: set JAVA_HOME to Java 21'; exit 1
    fi
    cd apps/api || exit 1
    check test bash mvnw -B test
    check verify bash mvnw -B verify
    echo 'NOT RUN: separate API lint is not configured; PostgreSQL/HTTP integration tests run in the test lifecycle'
    ;;
  admin)
    cd apps/admin || exit 1
    check install npm ci
    if [ "$failed" -eq 0 ]; then
      check lint npm run lint
      check test npm test
      check build npm run build
    else
      echo 'BLOCKED: lint/build require successful locked dependency installation'
    fi
    echo 'NOT RUN: typecheck script is absent; inspect package.json for changes'
    ;;
  mobile)
    cd apps/mobile || exit 1
    if ! command -v flutter >/dev/null || ! command -v dart >/dev/null; then
      echo 'BLOCKED: Flutter and bundled Dart must be on PATH'; exit 1
    fi
    check dependencies flutter pub get
    if [ "$failed" -eq 0 ]; then
      check analyze flutter analyze
      check format dart format --output=none --set-exit-if-changed lib test
      check test flutter test
      check build flutter build apk --debug
    else
      echo 'BLOCKED: analyze/test/build require successful dependency resolution'
    fi
    ;;
  workflow)
    check guards python3 -m unittest discover -s .ai/tests -v
    check shell-syntax bash -c 'for script in .ai/scripts/*.sh; do bash -n "$script" || exit; done'
    check whitespace git diff --check
    ;;
esac
exit "$failed"
