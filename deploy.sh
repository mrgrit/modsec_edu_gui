#!/usr/bin/env bash
# modsec_edu_gui 배포 — 대상 컨테이너에 단일 파일 앱 복사 후 기동.
#   사용:  ./deploy.sh [CONTAINER] [PORT]   기본 6v6-web 8080
set -uo pipefail
CONTAINER="${1:-6v6-web}"
PORT="${2:-8080}"
DST="/opt/modsec_edu_gui"
SRC="$(cd "$(dirname "$0")" && pwd)"
echo "[deploy] $CONTAINER:$PORT  <-  $SRC"
docker exec "$CONTAINER" mkdir -p "$DST/static"
docker cp "$SRC/server.py" "$CONTAINER:$DST/server.py"
docker cp "$SRC/static/."  "$CONTAINER:$DST/static/"
docker exec "$CONTAINER" pkill -f "$DST/server.py" 2>/dev/null || true
sleep 1
docker exec -d "$CONTAINER" python3 "$DST/server.py" "$PORT"
sleep 2
echo -n "[deploy] running pid: "
docker exec "$CONTAINER" pgrep -f "$DST/server.py" | head -1 || echo "WARN: 미확인"
echo "[deploy] done"
