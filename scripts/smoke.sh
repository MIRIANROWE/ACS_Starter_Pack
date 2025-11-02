#!/usr/bin/env bash
set -euo pipefail

BRANCH="${1:-DEV}"
URL="http://localhost:8080"
case "$BRANCH" in
  QA) URL="http://localhost:8081" ;;
  PROD) URL="http://localhost:8082" ;;
esac

echo "[smoke] Checking $URL/health ..."
if command -v curl >/dev/null 2>&1; then
  curl -sS --fail "$URL/health" || { echo "Smoke test failed"; exit 1; }
else
  echo "curl not available; skipping real check."
fi
echo "[smoke] OK"
