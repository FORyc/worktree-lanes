#!/bin/sh
set -e

if [ -z "$MODULE_DIR" ]; then
  echo "ERROR: MODULE_DIR is required" >&2
  exit 1
fi

TARGET_DIR="/worktree/${MODULE_DIR}/target"
if [ ! -d "$TARGET_DIR" ]; then
  echo "ERROR: $TARGET_DIR not found. Run 'lane build <lane> <service>' on host first." >&2
  exit 1
fi

if [ -n "$APP_VERSION" ]; then
  JAR_PATH="${TARGET_DIR}/${MODULE_DIR}-${APP_VERSION}.jar"
else
  JAR_PATH=$(ls -t "${TARGET_DIR}/${MODULE_DIR}"-*.jar 2>/dev/null | grep -v -- '-sources\.jar$' | head -n 1 || true)
fi

if [ -z "$JAR_PATH" ] || [ ! -f "$JAR_PATH" ]; then
  echo "ERROR: No fat jar found in $TARGET_DIR" >&2
  exit 1
fi

echo "[lane:${LANE_NAME}] Starting ${MODULE_DIR} -> ${JAR_PATH}"

EXTRA_JVM="${EXTRA_JVM_OPTS:-}"
if [ -n "$RPC_SERVER_PORT" ]; then
  EXTRA_JVM="$EXTRA_JVM -Dhsf.server.port=${RPC_SERVER_PORT}"
fi
if [ -n "$RPC_HTTP_PORT" ]; then
  EXTRA_JVM="$EXTRA_JVM -Dhsf.http.port=${RPC_HTTP_PORT}"
fi

EXTRA_APP="${EXTRA_APP_ARGS:-}"
if [ "$ENABLE_JOBS" != "true" ]; then
  EXTRA_APP="$EXTRA_APP ${DISABLE_JOBS_ARGS:---xxl.job.executor.enabled=false}"
fi

exec java \
  $JAVA_OPTS \
  $EXTRA_JVM \
  -jar "$JAR_PATH" \
  --spring.profiles.active="${SPRING_PROFILES_ACTIVE:-test}" \
  $EXTRA_APP