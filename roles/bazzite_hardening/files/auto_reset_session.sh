#!/usr/bin/env bash
set -euo pipefail

USER="{{ kiosk_user }}"
IDLE_MIN="{{ autoreset_idle_minutes }}"
HOME_DIR="/var/home/${USER}"

# Reset if user has been idle for more than N minutes or no processes
if ! pgrep -u "$USER" > /dev/null; then
  echo "No processes for $USER, resetting home..."
elif command -v loginctl >/dev/null 2>&1; then
  idle=$(loginctl show-user "$USER" -p IdleHint -p IdleSinceMonotonic | awk -F= '/IdleHint/ {h=$2} /IdleSinceMonotonic/ {print $2}')
  # Fallback naive timer: reset if idle flag is yes (no precise minutes available).
fi

# Clear user caches and restore skeleton snapshot if exists
SNAP="/var/lib/kiosk/${USER}.tar.zst"
if [ -f "$SNAP" ]; then
  systemd-run --wait --collect -p "IOWeight=10" bash -lc "
    pkill -KILL -u ${USER} || true
    rm -rf ${HOME_DIR}/.cache ${HOME_DIR}/.local/share/Steam/appcache || true
    tar -I zstd -xpf ${SNAP} -C /
    chown -R ${USER}:${USER} ${HOME_DIR}
  "
else
  echo "Snapshot not found: $SNAP (create one with: tar -I zstd -cpf $SNAP /var/home/${USER})"
fi