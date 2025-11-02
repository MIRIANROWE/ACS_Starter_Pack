#!/usr/bin/env bash
set -euo pipefail

BRANCH="${1:-DEV}"
ENVIRONMENT="dev"
URL="http://localhost:8080"

case "$BRANCH" in
  QA) ENVIRONMENT="qa"; URL="http://localhost:8081" ;;
  PROD) ENVIRONMENT="prod"; URL="http://localhost:8082" ;;
esac

echo "[deploy] Target environment: $ENVIRONMENT ($URL)"

# Here you can add docker-compose or k8s apply commands per environment
# Example with docker-compose profiles:
if command -v docker-compose >/dev/null 2>&1; then
  echo "[deploy] Using docker-compose profile: $ENVIRONMENT"
  docker-compose --profile "$ENVIRONMENT" up -d --build
else
  echo "[deploy] No docker-compose found. Implement your deploy here."
fi

echo "[deploy] Done."
