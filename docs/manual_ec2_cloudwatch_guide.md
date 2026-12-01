# Manual Setup Guide: Centralized EC2 Log Management and Monitoring Using AWS CloudWatch on Ubuntu Linux

**Built by:** R Lakshman Kumar

[← Back to Project Overview](../README.md) | [Switch to Automated Setup Guide →](automation_ec2_cloudwatch_guide.md)

## 1. Overview

This guide walks through setting up centralized log management and monitoring for an Ubuntu-based Amazon EC2 instance using **AWS CloudWatch** and the **Amazon CloudWatch Agent** via step-by-step Linux commands and AWS Management Console actions.

## 2. Step-by-Step Implementation

### Step 1: Launch an Ubuntu EC2 Instance

1. Log in to the **AWS Management Console** and navigate to **EC2**.

2. Click **Launch instance** and enter the instance name: **`Ubuntu-EC2-CloudWatch-Log-Monitoring`**.

3. Select an **Ubuntu Server** AMI (e.g., Ubuntu 22.04 LTS or 24.04 LTS) and an appropriate instance type (e.g., `t2.micro` or `t3.micro`).

4. Configure the security group to allow inbound **SSH (TCP port 22)** from your IP address.

5. Create or select an existing SSH key pair (`my-key.pem`) and launch the instance.

### Step 2: Connect to EC2 Using SSH

Set restrictive permissions on your private key file:

```
chmod 400 my-key.pem
```

Connect to the **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** instance:

```
ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
```

### Step 3: Update Ubuntu Packages and Check Services

1. Refresh the Ubuntu package index:

   ```
   sudo apt update
   ```

2. Upgrade installed packages:

   ```
   sudo apt upgrade -y
   ```

3. Check whether any services or libraries require a restart:

   ```
   sudo needrestart
   ```

4. Restart individual services if recommended by `needrestart`:

   ```
   sudo systemctl restart <service-name>
   ```

5. Reboot the EC2 instance **only if required** (e.g., after a kernel update):

   ```
   sudo reboot
   ```

   After rebooting, wait for the instance status checks to pass and reconnect via SSH:

   ```
   ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
   ```

6. Verify recent boot logs:

   ```
   sudo journalctl -b -n 20
   ```

### Step 4: Create Application Log File

Create `/var/log/myapp.log`:

```
sudo touch /var/log/myapp.log
```

Append initial application log entries:

```
echo "Application started" | sudo tee -a /var/log/myapp.log
echo "User logged in" | sudo tee -a /var/log/myapp.log
echo "Application completed successfully" | sudo tee -a /var/log/myapp.log
```

### Step 5: Monitor Logs Locally

1. Display all stored application logs:

   ```
   cat /var/log/myapp.log
   ```

2. Open **Terminal 1** and monitor the log file in real time:

   ```
   sudo tail -f /var/log/myapp.log
   ```

3. Open **Terminal 2**, connect to the same **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** instance via SSH, and append new log entries:

   ```
   ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
   echo "New request received" | sudo tee -a /var/log/myapp.log
   echo "User session started" | sudo tee -a /var/log/myapp.log
   ```

4. Switch back to **Terminal 1** to confirm that the new lines appear automatically. Press `Ctrl + C` to stop following the file.

5. Inspect Ubuntu system and current boot logs:

   ```
   sudo journalctl -n 50
   sudo journalctl -b
   ```

### Step 6: Install Amazon CloudWatch Agent

Download the CloudWatch Agent `.deb` package for Ubuntu `amd64`:

```
wget https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
```

Install the package:

```
sudo dpkg -i -E ./amazon-cloudwatch-agent.deb
```

Check the initial agent status:

```
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

### Step 7: Create and Attach the IAM Role

1. Open **AWS IAM** in the AWS Management Console and go to **Roles → Create role**.

2. Select **AWS service** as the trusted entity and choose **EC2** as the use case.

3. Search for and attach the **`CloudWatchAgentServerPolicy`** managed permissions policy.

4. Name the IAM role **`EC2-CloudWatch-Logs-Role`** and click **Create role**.

5. Navigate back to **EC2**, select the **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** instance, and choose **Actions → Security → Modify IAM role**.

6. Select **`EC2-CloudWatch-Logs-Role`** from the dropdown and click **Update IAM role**.

### Step 8: Configure the CloudWatch Agent

Open the agent configuration file:

```
sudo vim /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
```

Add the following JSON configuration to collect `/var/log/myapp.log` and send it to the `/ec2/myapp` log group:

```
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/myapp.log",
            "log_group_name": "/ec2/myapp",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
```

Save and exit the editor (`:wq` in `vim`).

### Step 9: Start the CloudWatch Agent

Load the configuration and start the agent:

```
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s
```

Confirm the agent is running:

```
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
```

### Step 10: Verify Logs in AWS CloudWatch

1. Open the **AWS Management Console** and navigate to **CloudWatch**.

2. Select **Logs → Log groups** from the left navigation pane.

3. Click the **`/ec2/myapp`** log group and open the log stream matching your EC2 `{instance_id}`.

4. Confirm that your application log messages appear.

### Step 11: Generate Additional Application Logs

Append new events to `/var/log/myapp.log` on the Ubuntu instance:

```
echo "Application restarted" | sudo tee -a /var/log/myapp.log
echo "New user registered" | sudo tee -a /var/log/myapp.log
echo "Application stopped successfully" | sudo tee -a /var/log/myapp.log
```

Refresh the `/ec2/myapp` log stream in the CloudWatch console to verify that the new log entries appear automatically.

[← Back to Project Overview](../README.md) | [Switch to Automated Setup Guide →](automation_ec2_cloudwatch_guide.md)
