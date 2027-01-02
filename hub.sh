#!/usr/bin/env bash
set -u
export PATH="${PATH:-}:/usr/bin:/usr/local/bin:/system/bin:/system/xbin:/data/local/tmp"
echo "=========================================="
echo "    🚀 JOSIE-SINGULARITY WEB HUB 🚀       "
echo "        User: BossmanCryto Active         "
echo "=========================================="

if ! command -v getprop >/dev/null 2>&1; then
    echo "ERROR: Android getprop is unavailable; run this from Termux on Android." >&2
    exit 1
fi

PORT=$(getprop service.adb.tls.port 2>/dev/null || true)
if [ -z "$PORT" ] || [ "$PORT" = "0" ]; then
    if command -v logcat >/dev/null 2>&1; then
        PORT=$(logcat -d 2>/dev/null | grep "adbd" | sed -n 's/.*listening on port \([0-9]*\).*/\1/p' | tail -n 1 || true)
    fi
fi

if [[ ! "$PORT" =~ ^[0-9]+$ ]] || [ "${#PORT}" -gt 5 ] || (( 10#$PORT < 1 || 10#$PORT > 65535 )); then
    echo "ERROR: Wireless debugging port was not detected. Enable Wireless debugging and try again." >&2
    exit 1
fi

if ! command -v adb >/dev/null 2>&1; then
    echo "ERROR: adb is unavailable; install Termux android-tools (pkg install android-tools)." >&2
    exit 1
fi

if output=$(adb connect "127.0.0.1:$PORT" 2>&1); then
    printf '%s\n' "$output"
    case "$output" in
        *"connected to"*|*"already connected to"*) ;;
        *)
            echo "ERROR: adb did not confirm a connection to the detected port." >&2
            exit 1
            ;;
    esac
    echo "✅ Web-Port Detected: $PORT"
else
    printf '%s\n' "$output" >&2
    echo "ERROR: Could not connect to the Android debugging port." >&2
    exit 1
fi

echo "[*] Checking Web-Sync Status..."
if ! command -v gh >/dev/null 2>&1; then
    echo "ERROR: GitHub CLI (gh) is unavailable." >&2
    exit 1
fi
gh auth status
