# Centralized EC2 Log Management and Monitoring Using AWS CloudWatch on Ubuntu Linux

**Built by:** R Lakshman Kumar

## 1. Project Overview

This project implements centralized log management and monitoring for an Ubuntu-based Amazon EC2 instance using **AWS CloudWatch** and the **Amazon CloudWatch Agent**. Application logs written on the EC2 instance are collected and forwarded to CloudWatch Log Groups and Log Streams so administrators can monitor activity and troubleshoot issues centrally without manually connecting to individual servers.

## 2. Architecture

```
Ubuntu EC2 Instance
  └── /var/log/myapp.log
        └── Amazon CloudWatch Agent (authenticated via EC2 IAM Role)
              └── AWS CloudWatch (/ec2/myapp -> {instance_id})
```

## 3. Technologies & AWS Services Used

* **Operating System:** Ubuntu Linux

* **Compute:** Amazon EC2

* **Monitoring & Logging:** Amazon CloudWatch, Amazon CloudWatch Agent

* **Access & Security:** AWS IAM, SSH

* **Scripting & Version Control:** Linux Shell Scripting, Git, GitHub

## 4. Repository Structure

```
ec2-cloudwatch-log-monitoring/
├── README.md
├── docs/
│   ├── automation_ec2_cloudwatch_guide.md
│   └── manual_ec2_cloudwatch_guide.md
├── config/
│   └── amazon-cloudwatch-agent.json
├── scripts/
│   ├── install-agent.sh
│   ├── create-logs.sh
│   └── check-agent.sh
└── screenshots/
    ├── ubuntu-logs.png
    ├── agent-status.png
    └── cloudwatch-logs.png
```

## 5. Documentation & Implementation Guides

Choose either implementation approach in the `docs/` directory:

* [**Automated Setup Guide**](docs/automation_ec2_cloudwatch_guide.md) — Uses `config/amazon-cloudwatch-agent.json` and the shell scripts in `scripts/` (`install-agent.sh`, `create-logs.sh`, `check-agent.sh`) to install, configure, test, and verify the CloudWatch Agent.

* [**Manual Setup Guide**](docs/manual_ec2_cloudwatch_guide.md) — Walks through launching the EC2 instance, attaching the IAM role (`CloudWatchAgentServerPolicy`), updating Ubuntu, monitoring local logs with `tail -f` and `journalctl`, and configuring the CloudWatch Agent step by step.

## 6. Key Components

* **`config/amazon-cloudwatch-agent.json`** — Configures the CloudWatch Agent to monitor `/var/log/myapp.log` and ship entries to log group `/ec2/myapp` under the `{instance_id}` stream.

* **`scripts/install-agent.sh`** — Updates Ubuntu packages and installs the latest Amazon CloudWatch Agent `.deb` package.

* **`scripts/create-logs.sh`** — Appends timestamped sample application log entries to `/var/log/myapp.log`.

* **`scripts/check-agent.sh`** — Displays the current CloudWatch Agent status and recent agent log entries.

## 7. Screenshots

Captured verification screenshots in `screenshots/`:

* `ubuntu-logs.png` — Application logs displayed in the Ubuntu terminal

* `agent-status.png` — Amazon CloudWatch Agent running status

* `cloudwatch-logs.png` — CloudWatch `/ec2/myapp` log group and events

> **Security Note:** Never commit `.pem` private keys, AWS credentials, passwords, or sensitive information to GitHub.

## 8. Expected Outcomes

* Ubuntu EC2 instance configured with least-privilege IAM permissions (`CloudWatchAgentServerPolicy`).

* Real-time local log inspection and automated log forwarding to AWS CloudWatch.

* Centralized visibility into application logs through CloudWatch Log Groups and Log Streams.

## 9. Project Information

* **Project Title:** Centralized EC2 Log Management and Monitoring Using AWS CloudWatch on Ubuntu Linux

* **Project Category:** AWS Cloud and DevOps

* **Built by:** R Lakshman Kumar

* **Operating System:** Ubuntu Linux

* **AWS Services:** Amazon EC2, Amazon CloudWatch, AWS IAM

* **Tools:** Linux Shell, SSH, Git, GitHub

* **GitHub Repository Name:** `ec2-cloudwatch-log-monitoring`
