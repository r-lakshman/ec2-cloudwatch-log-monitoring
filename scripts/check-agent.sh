#!/usr/bin/env bash
set -euo pipefail

echo "=== CloudWatch Agent Status ==="
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status

echo ""
echo "=== Recent Agent Log Entries ==="
sudo tail -n 20 /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log 2>/dev/null || echo "Agent log not found yet."
