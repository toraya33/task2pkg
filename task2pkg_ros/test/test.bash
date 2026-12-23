#!/bin/bash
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

    echo "----- Service Response -----"
    echo "$result"
    echo "----------------------------"

    if ! echo "$result" | grep -Eiq 'success[[:space:]]*[:=][[:space:]]*true'; then
        echo "[ERROR] Failed to set $item"
        exit 1
    fi
done

echo "[TEST] Checking all belongings"

result=$(ros2 service call \
    /check_belongings \
    belongings_interfaces/srv/CheckBelongings \
    "{include_all: true}")

echo "$result"

if ! python3 -c "
import sys
result = sys.stdin.read()
sys.exit(0 if 'success=True' in result or 'success: true' in result.lower() else 1)
" <<< "$result"; then
    echo "[ERROR] Failed to set $item"
    exit 1
fi

echo "[OK] All belongings are ready"

echo "[TEST] Setting 鍵 to false"

ros2 service call \
    /set_belonging \
    belongings_interfaces/srv/SetBelonging \
    "{name: '鍵', is_present: false}"

echo "[TEST] Checking missing belongings"

result=$(ros2 service call \
    /check_belongings \
    belongings_interfaces/srv/CheckBelongings \
    "{include_all: true}")

echo "$result"

if ! python3 -c "
import sys
result = sys.stdin.read().lower()
sys.exit(0 if 'all_ready=true' in result or 'all_ready: true' in result else 1)
" <<< "$result"; then
    echo "[ERROR] Belongings check failed"
    exit 1
fi
if ! python3 -c "
import sys
result = sys.stdin.read().lower()
sys.exit(0 if 'all_ready=false' in result or 'all_ready: false' in result else 1)
" <<< "$result"; then
    echo "[ERROR] Missing item was not detected"
    exit 1
fi
echo "[OK] Missing item was detected"

echo "================================"
echo " ALL TESTS PASSED"
echo "================================"
