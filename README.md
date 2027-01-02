# JOSIE Core

## Android hub check

Run `bash hub.sh` from Termux on the Android device after enabling Wireless
debugging. The command needs Android `getprop`/`logcat`, Termux `android-tools`
(`adb`), and the GitHub CLI (`gh`) already authenticated.

The hub checks the Wireless debugging port, connects ADB to loopback, and checks
GitHub CLI authentication. It does not synchronize repository files or other
devices. The hardware-independent smoke test is `bash tests/hub-smoke.sh`.
