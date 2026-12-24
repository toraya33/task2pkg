#!/bin/bash
# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

set -eo pipefail
ITEMS=("財布" "スマートフォン" "鍵" "定期券" "イヤホン")

MISSING_ITEM="鍵"

echo "================================"
echo " ROS 2 Service Test"
echo "================================"

source /opt/ros/jazzy/setup.bash
source install/setup.bash

echo "[TEST] Starting server..."

ros2 run task2pkg check_server > /tmp/server.log 2>&1 &
SERVER_PID=$!
cleanup() {
    kill "$SERVER_PID" 2>/dev/null || true
}
trap cleanup EXIT

echo "[TEST] Waiting for services..."

SERVICE_READY=false

for i in {1..30}; do

    # サーバーが終了していないか確認
    if ! kill -0 "$SERVER_PID" 2>/dev/null; then
        echo "[ERROR] Server process stopped"
        cat /tmp/server.log
        exit 1
    fi

    if ros2 service list | grep -q "/set_belonging" &&
       ros2 service list | grep -q "/check_belongings"; then

        SERVICE_READY=true
        break
    fi

    sleep 1
done

if [ "$SERVICE_READY" = false ]; then
    echo "[ERROR] Services were not found"
    echo "===== Server Log ====="
    cat /tmp/server.log
    echo "======================"
    exit 1
fi

echo "[OK] Services are available"
for item in "${ITEMS[@]}"; do
    echo "[TEST] Setting $item"

    result=$(ros2 service call \
        /set_belonging \
        belongings_interfaces/srv/SetBelonging \
        "{name: '$item', is_present: true}" 2>&1)

    echo "$result"

    if ! echo "$result" | grep -Eiq 'success[=:][[:space:]]*true'; then
        echo "[ERROR] Failed to set $item"
        exit 1
    fi
done
echo "[TEST] Checking all belongings"

if result=$(ros2 service call \
    /check_belongings \
    belongings_interfaces/srv/CheckBelongings \
    "{include_all: true}" 2>&1); then
    echo "$result"
else
    echo "$result"
    echo "===== Server Log ====="
    cat /tmp/server.log
    echo "======================"
    echo "[ERROR] CheckBelongings service call failed"
    exit 1
fi
if ! echo "$result" | grep -Eiq 'all_ready[=:][[:space:]]*true'; then
    echo "[ERROR] All belongings check failed"
    exit 1
fi

echo "[OK] All belongings are ready"
echo "[TEST] Setting $MISSING_ITEM to false"

result=$(ros2 service call \
    /set_belonging \
    belongings_interfaces/srv/SetBelonging \
    "{name: '$MISSING_ITEM', is_present: false}" 2>&1)

echo "$result"

if ! echo "$result" | grep -Eiq 'success[=:][[:space:]]*true'; then
    echo "[ERROR] Failed to update $MISSING_ITEM"
    exit 1
fi
echo "[TEST] Checking missing belongings"

result=$(ros2 service call \
    /check_belongings \
    belongings_interfaces/srv/CheckBelongings \
    "{include_all: true}" 2>&1)

echo "$result"

if ! echo "$result" | grep -Eiq 'all_ready[=:][[:space:]]*false'; then
    echo "[ERROR] Missing item was not detected"
    exit 1
fi

if ! echo "$result" | grep -Fq "$MISSING_ITEM"; then
    echo "[ERROR] $MISSING_ITEM was not listed as missing"
    exit 1
fi

echo "[OK] Missing item was detected"

echo "================================"
echo " ALL TESTS PASSED"
echo "================================"
