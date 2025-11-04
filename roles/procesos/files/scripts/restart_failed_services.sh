#!/usr/bin/env bash
systemctl list-units --type=service --state=failed --no-legend | awk '{print $1}' | while read -r S; do
  systemctl restart "$S" || true
  systemctl is-active "$S" || echo "[WARN] $S sigue inactivo" >&2
done