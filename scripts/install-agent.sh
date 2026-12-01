#!/usr/bin/env bash
set -euo pipefail

echo "Updating system packages..."
sudo apt update && sudo apt upgrade -y

echo "Downloading Amazon CloudWatch Agent (.deb for amd64)..."
wget -q https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb

echo "Installing Amazon CloudWatch Agent..."
sudo dpkg -i -E ./amazon-cloudwatch-agent.deb

echo "Cleaning up installer..."
rm -f ./amazon-cloudwatch-agent.deb

echo "Current agent status:"
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
