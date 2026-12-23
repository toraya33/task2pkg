#!/bin/bash
# SPDX-FileCopyrightText: 2026 Toranosuke Hijiya
# SPDX-License-Identifier: BSD-3-Clause

set -eo pipefail

echo "================================"
echo " ROS 2 Service Test"
echo "================================"

source /opt/ros/jazzy/setup.bash
source install/setup.bash

ros2 run task2pkg check_server &
SERVER_PID=$!

cleanup() {
    kill "$SERVER_PID" 2>/dev/null || true
}
trap cleanup EXIT

echo "[TEST] Waiting for services..."

for i in {1..20}; do
    if ros2 service list | grep -q "/set_belonging" &&
       ros2 service list | grep -q "/check_belongings"; then
        break
    fi
    sleep 1
done

if ! ros2 service list | grep -q "/set_belonging"; then
    echo "[ERROR] set_belonging service not found"
    exit 1
fi

if ! ros2 service list | grep -q "/check_belongings"; then
    echo "[ERROR] check_belongings service not found"
    exit 1
fi

echo "[OK] Services are available"

for item in 財布 スマートフォン 鍵 定期券 イヤホン; do
echo "[TEST] Setting $item"
   result=$(ros2 service call \
   /set_belonging \
   belongings_interfaces/srv/SetBelonging \
   "{name: '$item', is_present: true}" 2>&1)

echo "$result"

if [[ "$result" != *"SetBelonging_Response"* ]] ||
   [[ "$result" != *"success=True"* ]]; then
    echo "[ERROR] Failed to set $item"
    exit 1
fi
done

echo "[TEST] Checking all belongings"

result=$(ros2 service call \
    /check_belongings \
    belongings_interfaces/srv/CheckBelongings \
    "{include_all: true}" 2>&1)

echo "$result"

if ! echo "$result" | grep -Eiq 'all_ready[=:][[:space:]]*true'; then
    echo "[ERROR] All belongings check failed"
    exit 1
fi

echo "[OK] All belongings are ready"

echo "[TEST] Setting 鍵 to false"

result=$(ros2 service call \
    /set_belonging \
    belongings_interfaces/srv/SetBelonging \
    "{name: '鍵', is_present: false}" 2>&1)

echo "$result"

if ! echo "$result" | grep -Eiq 'success[=:][[:space:]]*true'; then
    echo "[ERROR] Failed to update 鍵"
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

if ! echo "$result" | grep -q 'missing_items=.*鍵'; then
    echo "[ERROR] 鍵 was not listed as missing"
    exit 1
fi

echo "[OK] Missing item was detected"

echo "================================"
echo " ALL TESTS PASSED"
echo "================================"
