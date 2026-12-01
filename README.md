# Centralized EC2 Log Management and Monitoring Using AWS CloudWatch on Ubuntu Linux

**Built by:** R Lakshman Kumar

A hands-on AWS Cloud & DevOps implementation demonstrating how to collect, forward, and centrally monitor application logs from an Ubuntu Amazon EC2 instance (`Ubuntu-EC2-CloudWatch-Log-Monitoring`) using the **Amazon CloudWatch Agent** and least-privilege **AWS IAM** roles (`EC2-CloudWatch-Logs-Role`).

---

## Table of Contents

1. [Architecture & Data Flow](#1-architecture--data-flow)
2. [Tech Stack & AWS Resources](#2-tech-stack--aws-resources)
3. [Repository Structure](#3-repository-structure)
4. [Documentation Guides](#4-documentation-guides)
5. [Quick Start (Automated Deployment)](#5-quick-start-automated-deployment)
6. [Configuration & Scripts Reference](#6-configuration--scripts-reference)
7. [Verification Screenshots](#7-verification-screenshots)
8. [Key Outcomes & Security Practices](#8-key-outcomes--security-practices)
9. [Project Metadata](#9-project-metadata)

---

## 1. Architecture & Data Flow

```text
┌──────────────────────────────────────────────────────────┐
│  AWS EC2: Ubuntu-EC2-CloudWatch-Log-Monitoring           │
│  IAM Role: EC2-CloudWatch-Logs-Role                      │
│                                                          │
│   /var/log/myapp.log                                     │
│          │                                               │
│          ▼                                               │
│   Amazon CloudWatch Agent                                │
│   (/opt/aws/amazon-cloudwatch-agent/etc/...json)         │
└──────────┼───────────────────────────────────────────────┘
           │  Encrypted HTTPS (IAM Instance Profile Auth)
           ▼
┌──────────────────────────────────────────────────────────┐
│  AWS CloudWatch Logs                                     │
│   └── Log Group:  /ec2/myapp                             │
│         └── Log Stream: {instance_id}                    │
└──────────────────────────────────────────────────────────┘
```

---

## 2. Tech Stack & AWS Resources

| Category | Component / Resource | Purpose |
| :--- | :--- | :--- |
| **Compute** | Amazon EC2 (`Ubuntu-EC2-CloudWatch-Log-Monitoring`) | Hosts the Ubuntu Server (22.04 / 24.04 LTS) workload and application logs |
| **Monitoring** | Amazon CloudWatch & CloudWatch Agent | Collects `/var/log/myapp.log` and streams events to `/ec2/myapp` |
| **Security & IAM** | `EC2-CloudWatch-Logs-Role` (`CloudWatchAgentServerPolicy`) | Grants least-privilege permissions for EC2 to write logs without hardcoded keys |
| **Automation** | Bash Shell Scripts (`scripts/*.sh`) | Automates agent installation, log generation, and health verification |
| **Version Control** | Git & GitHub CLI (`gh`) | Manages configuration templates, scripts, and documentation |

---

## 3. Repository Structure

```text
ec2-cloudwatch-log-monitoring/
├── .gitignore
├── README.md
├── docs/
│   ├── manual_ec2_cloudwatch_guide.md       # Step-by-step manual setup & journalctl/tail inspection
│   ├── automation_ec2_cloudwatch_guide.md   # Script-driven agent setup, configuration & verification
│   └── github_ubuntu_workflow_guide.md      # Ubuntu terminal Git/GitHub CLI flow & troubleshooting
├── config/
│   └── amazon-cloudwatch-agent.json         # CloudWatch Agent log collection configuration
├── scripts/
│   ├── install-agent.sh                     # Installs latest CloudWatch Agent (.deb for amd64)
│   ├── create-logs.sh                       # Appends UTC-timestamped test events to /var/log/myapp.log
│   └── check-agent.sh                       # Checks agent service status & recent agent logs
└── screenshots/
    ├── ubuntu-logs.png                      # Local application logs in Ubuntu terminal
    ├── agent-status.png                     # Running status of amazon-cloudwatch-agent
    └── cloudwatch-logs.png                  # Streamed log events inside AWS CloudWatch Console
```

---

## 4. Documentation Guides

Select the guide that matches your workflow:

* **[Manual Setup Guide](docs/manual_ec2_cloudwatch_guide.md)** — Complete step-by-step walkthrough covering EC2 launch, IAM role attachment, local log inspection (`tail -f`, `journalctl`), manual agent configuration, and CloudWatch verification.
* **[Automated Setup Guide](docs/automation_ec2_cloudwatch_guide.md)** — Streamlined deployment using `config/amazon-cloudwatch-agent.json` and the shell scripts in `scripts/`.
* **[GitHub Ubuntu Workflow Guide](docs/github_ubuntu_workflow_guide.md)** — End-to-end Ubuntu terminal instructions for Git configuration, `gh auth login`, pushing updates, and resolving common Git issues.

---

## 5. Quick Start (Automated Deployment)

> **Prerequisite:** Launch **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** and attach the **`EC2-CloudWatch-Logs-Role`** IAM role (`CloudWatchAgentServerPolicy`).

1. **Connect to your EC2 instance via SSH:**
   ```bash
   chmod 400 my-key.pem
   ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
   ```

2. **Clone the repository and make scripts executable:**
   ```bash
   git clone [https://github.com/](https://github.com/)<YOUR-USERNAME>/ec2-cloudwatch-log-monitoring.git
   cd ec2-cloudwatch-log-monitoring
   chmod +x scripts/*.sh
   ```

3. **Install the Amazon CloudWatch Agent:**
   ```bash
   ./scripts/install-agent.sh
   ```

4. **Apply the configuration and start the agent:**
   ```bash
   sudo cp config/amazon-cloudwatch-agent.json /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
     -a fetch-config \
     -m ec2 \
     -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
     -s
   ```

5. **Generate sample logs and verify delivery:**
   ```bash
   ./scripts/create-logs.sh
   ./scripts/check-agent.sh
   ```
   Open **AWS Console → CloudWatch → Logs → Log groups → `/ec2/myapp`** to view your `{instance_id}` log stream.

---

## 6. Configuration & Scripts Reference

| File | Description |
| :--- | :--- |
| `config/amazon-cloudwatch-agent.json` | Maps `/var/log/myapp.log` to CloudWatch Log Group `/ec2/myapp` and stream `{instance_id}` (UTC). |
| `scripts/install-agent.sh` | Updates Ubuntu packages, downloads `amazon-cloudwatch-agent.deb`, installs it, and removes the installer. |
| `scripts/create-logs.sh` | Creates `/var/log/myapp.log` and writes timestamped application lifecycle events. |
| `scripts/check-agent.sh` | Displays `amazon-cloudwatch-agent-ctl -a status` and tails the last 20 lines of the agent's internal log. |

---

## 7. Verification Screenshots

Verification captures stored in `screenshots/`:

* **`screenshots/ubuntu-logs.png`** — Application log entries generated and verified locally on Ubuntu.
* **`screenshots/agent-status.png`** — Confirmation that `amazon-cloudwatch-agent` is active and running.
* **`screenshots/cloudwatch-logs.png`** — Log group `/ec2/myapp` and `{instance_id}` stream displaying forwarded log events in AWS CloudWatch.

---

## 8. Key Outcomes & Security Practices

* **Zero Hardcoded Credentials:** Uses IAM instance profile authentication (`EC2-CloudWatch-Logs-Role` with `CloudWatchAgentServerPolicy`).
* **Centralized Observability:** Eliminates manual SSH log checks across instances by aggregating logs in AWS CloudWatch.
* **Repeatable Infrastructure Workflow:** Modular JSON configuration and idempotent Bash scripts support rapid reuse.

> **Security Note:** Never commit `.pem` private keys, `.env` files, or AWS credentials to this repository. Keep `*.pem` listed in `.gitignore`.

---

## 9. Project Metadata

* **Project Title:** Centralized EC2 Log Management and Monitoring Using AWS CloudWatch on Ubuntu Linux
* **Category:** AWS Cloud & DevOps
* **Built by:** R Lakshman Kumar
* **Repository:** `ec2-cloudwatch-log-monitoring`
* **EC2 Instance Name:** `Ubuntu-EC2-CloudWatch-Log-Monitoring`
* **IAM Role Name:** `EC2-CloudWatch-Logs-Role`
