#!/usr/bin/env bash
set -euo pipefail

repo_root=$(cd "$(dirname "$0")/.." && pwd)
temp_dir=$(mktemp -d)
trap 'rm -rf -- "$temp_dir"' EXIT
mkdir -p "$temp_dir/bin"

cat >"$temp_dir/bin/getprop" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "${HUB_TEST_PROP_PORT:-5555}"
EOF
cat >"$temp_dir/bin/logcat" <<'EOF'
#!/usr/bin/env bash
printf 'adbd: listening on port %s\n' "${HUB_TEST_LOGCAT_PORT:-54321}"
EOF
cat >"$temp_dir/bin/adb" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' "$*" >>"$HUB_TEST_CALLS"
printf '%s\n' "${HUB_TEST_ADB_RESPONSE:-connected to ${2:-}}"
EOF
cat >"$temp_dir/bin/gh" <<'EOF'
#!/usr/bin/env bash
printf '%s\n' 'GitHub auth check stubbed.'
EOF
chmod +x "$temp_dir/bin/"*

calls="$temp_dir/calls"
output=$(PATH="$temp_dir/bin:/usr/bin:/bin" HUB_TEST_CALLS="$calls" bash "$repo_root/hub.sh")
grep -Fxq 'connect 127.0.0.1:5555' "$calls"
grep -Fq 'GitHub auth check stubbed.' <<<"$output"

: >"$calls"
output=$(PATH="$temp_dir/bin:/usr/bin:/bin" HUB_TEST_CALLS="$calls" HUB_TEST_PROP_PORT=0 HUB_TEST_LOGCAT_PORT=54321 bash "$repo_root/hub.sh")
grep -Fxq 'connect 127.0.0.1:54321' "$calls"

if PATH="$temp_dir/bin:/usr/bin:/bin" HUB_TEST_CALLS="$calls" HUB_TEST_ADB_RESPONSE='failed to connect' bash "$repo_root/hub.sh" >"$temp_dir/failure.log" 2>&1; then
    echo "hub.sh accepted a failed adb connection" >&2
    exit 1
fi

echo "Hub smoke tests passed."
