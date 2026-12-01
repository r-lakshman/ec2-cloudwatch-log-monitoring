# Manual Setup Guide: EC2 Log Management with AWS CloudWatch

[← Back to Project Overview](../README.md) | [Switch to Automated Setup Guide →](automation_ec2_cloudwatch_guide.md)

**Built by:** R Lakshman Kumar

This guide walks through the manual, step-by-step setup of the Amazon CloudWatch Agent on an Ubuntu Amazon EC2 instance to stream application logs from `/var/log/myapp.log` to an AWS CloudWatch Log Group.

---

## Step 1: Create the IAM Role for CloudWatch Agent
1. Open the **AWS Management Console** and navigate to **IAM** → **Roles** → **Create role**.
2. Under **Trusted entity type**, select **AWS service**, choose **EC2** as the use case, and click **Next**.
3. Search for and attach the AWS-managed policy **`CloudWatchAgentServerPolicy`**, then click **Next**.
4. Enter **`EC2-CloudWatch-Logs-Role`** as the **Role name**, review the permissions, and click **Create role**.

---

## Step 2: Launch the Ubuntu EC2 Instance and Attach the IAM Role
1. Navigate to **EC2** → **Instances** → **Launch instances**.
2. Configure the instance:
   - **Name:** `Ubuntu-EC2-CloudWatch-Log-Monitoring`
   - **AMI:** Ubuntu Server 22.04 LTS or 24.04 LTS (`64-bit (x86)` / `amd64`)
   - **Instance type:** `t2.micro` or `t3.micro`
   - **Key pair:** Create or select an existing `.pem` key pair (for example, `my-key.pem`)
   - **Network / Security Group:** Allow inbound **SSH (TCP port 22)** from your IP address
3. Click **Launch instance**.
4. Select **`Ubuntu-EC2-CloudWatch-Log-Monitoring`** in the Instances list, click **Actions → Security → Modify IAM role**, select **`EC2-CloudWatch-Logs-Role`**, and click **Update IAM role**.

---

## Step 3: Connect to the EC2 Instance via SSH
1. Set read-only owner permissions on your private key file and connect via SSH:
   ```bash
   chmod 400 my-key.pem
   ssh -i my-key.pem ubuntu@<EC2-PUBLIC-IP>
   ```
2. Update Ubuntu system packages:
   ```bash
   sudo apt update && sudo apt upgrade -y
   ```

---

## Step 4: Download and Install the Amazon CloudWatch Agent
1. Download the official Ubuntu `amd64` `.deb` package:
   ```bash
   wget [https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb](https://amazoncloudwatch-agent.s3.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb)
   ```
2. Install the package and clean up the downloaded `.deb` file:
   ```bash
   sudo dpkg -i -E ./amazon-cloudwatch-agent.deb
   rm -f ./amazon-cloudwatch-agent.deb
   ```
3. Verify the installation:
   ```bash
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
   ```

---

## Step 5: Configure the CloudWatch Agent
1. Create and open the agent configuration file:
   ```bash
   sudo nano /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
   ```
2. Paste the following JSON configuration, then save and exit (`Ctrl + O`, `Enter`, `Ctrl + X`):
   ```json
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

---

## Step 6: Start the CloudWatch Agent with the Configuration
1. Load the JSON configuration file and start the agent:
   ```bash
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
     -a fetch-config \
     -m ec2 \
     -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
     -s
   ```
2. Confirm the agent status shows `"status": "running"`:
   ```bash
   sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status
   ```

---

## Step 7: Create Sample Application Logs
1. Create `/var/log/myapp.log` and write sample UTC-timestamped entries:
   ```bash
   sudo touch /var/log/myapp.log
   echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] Application started" | sudo tee -a /var/log/myapp.log
   echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] User logged in" | sudo tee -a /var/log/myapp.log
   echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] New request received" | sudo tee -a /var/log/myapp.log
   echo "[$(date -u +"%Y-%m-%dT%H:%M:%SZ")] Application completed successfully" | sudo tee -a /var/log/myapp.log
   ```
2. Verify the log file contents locally:
   ```bash
   cat /var/log/myapp.log
   ```

---

## Step 8: Verify Logs in AWS CloudWatch Console
1. Open the **AWS Management Console** and go to **CloudWatch** → **Logs** → **Log groups**.
2. Click the **`/ec2/myapp`** log group.
3. Open the log stream matching your EC2 **`{instance_id}`** and verify that all timestamped entries from `/var/log/myapp.log` are visible.

---

[← Back to Project Overview](../README.md) | [Switch to Automated Setup Guide →](automation_ec2_cloudwatch_guide.md)
