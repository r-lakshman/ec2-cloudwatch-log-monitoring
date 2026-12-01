#!/usr/bin/env bash
set -euo pipefail

LOG_FILE="/var/log/myapp.log"
sudo touch "$LOG_FILE"

MESSAGES=(
  "Application started"
  "User logged in"
  "New request received"
  "User session started"
  "Application completed successfully"
)

for msg in "${MESSAGES[@]}"; do
  TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
  echo "[$TIMESTAMP] $msg" | sudo tee -a "$LOG_FILE" > /dev/null
done

echo "Wrote ${#MESSAGES[@]} log entries to $LOG_FILE"
