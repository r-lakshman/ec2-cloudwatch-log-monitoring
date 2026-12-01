# GitHub Workflow & Troubleshooting Guide (Ubuntu Terminal)

[← Back to Project Overview](../README.md) | [Automated Setup Guide →](automation_ec2_cloudwatch_guide.md) | [Manual Setup Guide →](manual_ec2_cloudwatch_guide.md)

**Built by:** R Lakshman Kumar

This guide provides a complete, step-by-step workflow for creating, authenticating, pushing, cloning, and troubleshooting a GitHub repository directly from an **Ubuntu Linux terminal** using generic placeholders (`<YOUR-USERNAME>`, `<YOUR-REPO-NAME>`, `<YOUR-NAME>`, and `<YOUR-EMAIL>`).

## Step 1: Create the Remote Repository on GitHub

1. Sign in to GitHub (`<YOUR-USERNAME>`) in your browser and click **`+` → New repository**.

2. Enter your repository name: `ec2-cloudwatch-log-monitoring` (or `<YOUR-REPO-NAME>`).

3. Choose **Public** or **Private** and add a short project description.

4. Leave **Add a README file**, **".gitignore"**, and **"Choose a license"** **unchecked** when pushing an existing local project directory first.

5. Click **Create repository** and note the repository URLs:

   * **HTTPS URL (Recommended if skipping SSH keys):** `https://github.com/<YOUR-USERNAME>/<YOUR-REPO-NAME>.git`

   * **SSH URL:** `git@github.com:<YOUR-USERNAME>/<YOUR-REPO-NAME>.git`

## Step 2: Configure Git Identity in Ubuntu Terminal

Open your Ubuntu terminal and configure your global Git author name, email, merge behavior, and credential storage:

```
git config --global user.name "<YOUR-NAME>"
git config --global user.email "<YOUR-EMAIL>"
git config --global pull.rebase false
git config --global credential.helper store
```

**Key Configuration Settings Explained:**

* **`user.name "<YOUR-NAME>"`:** Sets the author name attached to your commits.
  *Why?* Identifies who made each change in the repository's commit history.

* **`user.email "<YOUR-EMAIL>"`:** Sets the email address attached to your commits.
  *Why?* Links your terminal commits to your GitHub account profile and contribution graph.

* **`pull.rebase false`:** Configures Git to merge remote changes rather than rebase when running `git pull`.
  *Why?* Prevents `Need to specify how to reconcile divergent branches` errors when combining local and remote commits.

* **`credential.helper store`:** Saves your Git HTTPS credentials to disk (`~/.git-credentials`) after your first login.
  *Why?* Avoids re-entering your username and Personal Access Token on every `git push` or `git pull`.

Verify your Git configuration:

```
git config --global --list
```

## Step 3: Install and Authenticate GitHub CLI (`gh`) in Ubuntu Terminal

### 3.1 Install GitHub CLI (`gh`)

If `gh` is not already installed on your Ubuntu instance, run:

```
sudo mkdir -p -m 755 /etc/apt/keyrings \
  && wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg > /dev/null \
  && sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
  && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
  && sudo apt update \
  && sudo apt install gh -y
```

**Key Components Explained:**

* **`/etc/apt/keyrings`:** Stores repository signing keys.
  *Why?* To securely store the key used to verify GitHub CLI packages.

* **`githubcli-archive-keyring.gpg`:** Downloads and saves GitHub's official GPG public key.
  *Why?* Ensures `apt` only trusts authentic, untampered packages from GitHub.

* **`/etc/apt/sources.list.d/github-cli.list`:** Registers the official GitHub CLI package repository URL for your system architecture.
  *Why?* Ubuntu's default repositories do not always include the latest `gh` release.

* **`sudo apt update && sudo apt install gh -y`:** Refreshes the package index and installs `gh`.
  *Why?* Fetches package metadata from the newly added repository and installs the CLI tool.

### 3.2 Run `gh auth login` and Select the Prompts

Start the interactive authentication flow:

```
gh auth login
```

When prompted in the terminal, select the following options:

1. **What account do you want to log into?**

   * Select **`GitHub.com`**

2. **What is your preferred protocol for Git operations on this host?**

   * Select **`HTTPS`** *(Recommended if you do **not** want to create or manage an SSH key pair—`gh` handles token authentication automatically)*.

   * Or select **`SSH`** *(only if you already have or want to create an SSH key pair)*.

3. **Upload your SSH public key to your GitHub account?** *(only shown if **SSH** was selected)*

   * If you don't want to create a key pair, select **`Skip`** (or re-run `gh auth login` and choose **`HTTPS`** instead).

   * Otherwise, select an existing public key (e.g., `~/.ssh/id_ed25519.pub`) or generate a new one.

4. **Authenticate Git with your GitHub credentials?** *(shown when **HTTPS** is selected)*

   * Select **`Yes`** so `gh` automatically passes your authentication token to `git push` and `git pull`.

5. **How would you like to authenticate GitHub CLI?**

   * Select **`Login with a web browser`** *(or **`Paste an authentication token`** if you already have a `github_pat_...` / `ghp_...` token)*.

   * Copy the one-time 8-character code displayed in the terminal, open the verification URL in your browser, paste the code, and click **Authorize**.

### 3.3 Verify Authentication Status

```
gh auth status
```

Confirm the output shows `✓ Logged in to github.com account <YOUR-USERNAME>`, `Active account: true`, and your chosen protocol (`https` or `ssh`).

## Step 4: Initialize, Commit, and Push from Ubuntu Terminal

1. Navigate into your local project directory and create a `.gitignore` file to prevent sensitive keys from being committed:

   ```
   cd ~/<YOUR-REPO-NAME>
   cat << 'EOF' > .gitignore
   *.pem
   *.key
   *.ppk
   .env
   .DS_Store
   EOF
   ```

2. Check repository status, stage files, commit, and set the `main` branch:

   ```
   git init
   git status
   git add .
   git commit -m "Initial commit: Centralized EC2 CloudWatch log monitoring"
   git branch -M main
   ```

3. Add your `origin` remote matching the protocol selected in `gh auth login` and push:

   * **If using HTTPS (`Git operations protocol: https` — no SSH key pair needed):**

     ```
     git remote add origin https://github.com/<YOUR-USERNAME>/<YOUR-REPO-NAME>.git
     git push -u origin main
     ```

   * **If using SSH (`Git operations protocol: ssh`):**

     ```
     git remote add origin git@github.com:<YOUR-USERNAME>/<YOUR-REPO-NAME>.git
     git push -u origin main
     ```

## Step 5: Clone on a Fresh Ubuntu Machine or Pull Updates Later

### First-Time Clone (New Directory)

Run from a clean parent directory (such as `~`) where `<YOUR-REPO-NAME>` does not yet exist:

```
cd ~
git clone https://github.com/<YOUR-USERNAME>/<YOUR-REPO-NAME>.git
cd <YOUR-REPO-NAME>
chmod +x scripts/*.sh
```

*(Replace the HTTPS URL with `git@github.com:<YOUR-USERNAME>/<YOUR-REPO-NAME>.git` if cloning over SSH.)*

### Subsequent Updates (Existing Local Repository)

When already inside `~/<YOUR-REPO-NAME>`, pull the latest changes from `origin/main`:

```
cd ~/<YOUR-REPO-NAME>
git pull origin main
chmod +x scripts/*.sh
```

## Step 6: Ubuntu Terminal Troubleshooting Reference

| Terminal Error / Symptom | Root Cause | Ubuntu Terminal Resolution | 
| ----- | ----- | ----- | 
| `fatal: destination path '<YOUR-REPO-NAME>' already exists and is not an empty directory.` | `git clone` was executed while already inside `~/<YOUR-REPO-NAME>` or in a parent folder where the directory already exists. | Run `git pull origin main` inside the existing repo, or run `cd ~` first before cloning into a clean folder. | 
| `fatal: 'origin' does not appear to be a git repository` | The `origin` remote has not been added yet or its URL is missing/invalid. | Run `git remote -v`, then add or update it using `git remote add origin <REPO-URL>` or `git remote set-url origin <REPO-URL>`. | 
| `fatal: Need to specify how to reconcile divergent branches.` | Local `main` and remote `origin/main` contain separate commits without a configured merge strategy. | Run `git config pull.rebase false`, then `git pull origin main --allow-unrelated-histories --no-edit`, followed by `git push -u origin main`. | 
| `remote: Invalid username or token. Password authentication is not supported for Git operations.` | GitHub rejects regular account passwords over HTTPS. | Authenticate via `gh auth login` (choosing **HTTPS** and **Yes** to authenticate Git) or pass a Personal Access Token (`repo` scope). | 
| `! [rejected] main -> main (non-fast-forward)` | Remote `origin/main` has commits ahead of your local `main` branch. | Run `git pull origin main --no-edit`, resolve any conflicts if prompted, and run `git push -u origin main`. | 
| `Permission denied (publickey)` when using SSH | SSH was selected without creating/uploading an SSH key pair. | Re-run `gh auth login` choosing **HTTPS**, then switch `origin` to HTTPS: `git remote set-url origin https://github.com/<YOUR-USERNAME>/<YOUR-REPO-NAME>.git`. | 
| `Permission denied` when running `./scripts/*.sh` | Shell scripts in `scripts/` lack executable permissions (`+x`). | Run `chmod +x scripts/*.sh` inside the repository root before executing the scripts. | 

## Step 7: Quick Terminal Verification Checklist

```
git status
git remote -v
git log -n 3 --oneline
ls -la scripts/
```

* **`git status`:** Confirm the working tree is clean and no private `.pem` keys or secrets are tracked.

* **`git remote -v`:** Confirm `origin` matches your chosen protocol (`https://github.com/...` for HTTPS or `git@github.com:...` for SSH).

* **`git log -n 3 --oneline`:** Confirm your local commits and `origin/main` history are in sync.

* **`ls -la scripts/`:** Confirm shell scripts display executable permissions (`-rwxr-xr-x`).

[← Back to Project Overview](../README.md) | [Automated Setup Guide →](automation_ec2_cloudwatch_guide.md) | [Manual Setup Guide →](manual_ec2_cloudwatch_guide.md)
