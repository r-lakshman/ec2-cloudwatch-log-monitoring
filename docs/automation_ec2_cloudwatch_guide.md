# Automated Setup Guide: EC2 Log Management with AWS CloudWatch

[← Back to Project Overview](../README.md) | [Switch to Manual Setup Guide →](manual_ec2_cloudwatch_guide.md)

**Built by:** R Lakshman Kumar

This guide covers the scripted setup, configuration, and log-generation workflow for shipping application logs from an Ubuntu Amazon EC2 instance to AWS CloudWatch.

## Step 1: Prerequisites (AWS & GitHub Setup)

1. **Create a GitHub Repository:**

   * Log in to **GitHub** and create a new repository named **`ec2-cloudwatch-log-monitoring`** (leave **Add a README file** unchecked if you are pushing an existing local project folder).

   * Ensure your project files (`README.md`, `docs/`, `config/`, `scripts/`, and `.gitignore`) are pushed to the `main` branch.

2. **Launch Ubuntu EC2 Instance:**

   * Open **EC2** in the AWS Management Console and launch an **Ubuntu Server (LTS, `amd64`)** instance named **`Ubuntu-EC2-CloudWatch-Log-Monitoring`**.

   * Configure the security group to allow inbound **SSH (TCP port 22)** from your IP address and create or select your `.pem` key pair (e.g., `my-key.pem`).

3. **Create and Attach IAM Role:**

   * Open **AWS IAM** → **Roles** → **Create role** for **EC2**.

   * Attach **`CloudWatchAgentServerPolicy`**, name the role **`EC2-CloudWatch-Logs-Role`**, and create it.

   * In **EC2**, select **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** → **Actions → Security → Modify IAM role**, and attach **`EC2-CloudWatch-Logs-Role`**.

## Step 2: Connect via SSH and Clone the Repository

1. Restrict permissions on your private key and connect to the instance:

   ```
   chmod 400 my-key.pem
   ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
   ```

2. Clone your GitHub repository and make the shell scripts executable:

   ```
   git clone https://github.com/<YOUR-USERNAME>/ec2-cloudwatch-log-monitoring.git
   cd ec2-cloudwatch-log-monitoring
   chmod +x scripts/*.sh
   ```

## Step 3: Install the Amazon CloudWatch Agent (`scripts/install-agent.sh`)

Run the installation script to update Ubuntu packages, download the latest `amd64` `.deb` installer, install the agent, and check its initial status:

```
./scripts/install-agent.sh
```

**Script reference (`scripts/install-agent.sh`):**

```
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
```

## Step 4: Apply Configuration and Start the Agent (`config/amazon-cloudwatch-agent.json`)

1. Copy the repository configuration file into the CloudWatch Agent directory:

   ```
   sudo cp config/amazon-cloudwatch-agent.json /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
   ```

2. Load the configuration and start the agent:

   ```
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
     -a fetch-config \
     -m ec2 \
     -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
     -s
   ```

**Configuration reference (`config/amazon-cloudwatch-agent.json`):**

```
{
  "agent": {
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/myapp.log",
            "log_group_name": "/ec2/myapp",
            "log_stream_name": "{instance_id}",
            "timezone": "UTC"
          }
        ]
      }
    }
  }
}
```

## Step 5: Generate Sample Application Logs (`scripts/create-logs.sh`)

Run the log generator script to create `/var/log/myapp.log` (if needed) and append a batch of UTC-timestamped test messages:

```
./scripts/create-logs.sh
```

**Script reference (`scripts/create-logs.sh`):**

```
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
```

## Step 6: Verify Agent Health and CloudWatch Log Delivery (`scripts/check-agent.sh`)

1. Run the verification script to confirm the agent is running and inspect recent internal agent logs:

   ```
   ./scripts/check-agent.sh
   ```

2. Open the **AWS Management Console → CloudWatch → Logs → Log groups → `/ec2/myapp`**, select the log stream matching your EC2 `{instance_id}`, and confirm the timestamped log entries appear.

**Script reference (`scripts/check-agent.sh`):**

```
#!/usr/bin/env bash
set -euo pipefail

echo "=== CloudWatch Agent Status ==="
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status

echo ""
echo "=== Recent Agent Log Entries ==="
sudo tail -n 20 /opt/aws/amazon-cloudwatch-agent/logs/amazon-cloudwatch-agent.log 2>/dev/null || echo "Agent log not found yet."
```

[← Back to Project Overview](../README.md) | [Switch to Manual Setup Guide →](manual_ec2_cloudwatch_guide.md)
