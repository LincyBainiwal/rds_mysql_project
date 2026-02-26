# Git Version Control Setup Guide

This guide will help you set up Git version control for your RDS MySQL infrastructure.

## Prerequisites

- Git installed on your system
- GitHub/GitLab account (optional, for remote repository)

## Step 1: Initialize Git Repository

```bash
# Navigate to your project directory
cd /Users/lincybainiwal/Desktop/terraform-infra/rds-mysql

# Initialize Git repository
git init

# Check status
git status
```

## Step 2: Configure Git (First Time Only)

```bash
# Set your name
git config --global user.name "Your Name"

# Set your email
git config --global user.email "your.email@example.com"

# Verify configuration
git config --list
```

## Step 3: Review .gitignore

The `.gitignore` file is already created and includes:
- Terraform state files (*.tfstate)
- Terraform directories (.terraform/)
- Sensitive files (*.tfvars)
- IDE files

**Important:** `terraform.tfvars` is ignored to protect your passwords and VPC IDs!

## Step 4: Stage and Commit Files

```bash
# Add all files (respects .gitignore)
git add .

# Check what will be committed
git status

# Create initial commit
git commit -m "Initial commit: RDS MySQL e-commerce infrastructure

- Add Terraform configuration for Aurora MySQL cluster
- Configure 2 instances (db.t3.medium) for high availability
- Set up security groups and subnet groups
- Configure parameter groups with max_connections=100
- Add comprehensive documentation"
```

## Step 5: Create GitHub Repository (Optional)

### Option A: Using GitHub CLI
```bash
# Install GitHub CLI (if not installed)
brew install gh

# Login to GitHub
gh auth login

# Create repository
gh repo create terraform-rds-mysql --private --source=. --remote=origin

# Push to GitHub
git push -u origin main
```

### Option B: Using GitHub Web Interface

1. Go to https://github.com/new
2. Repository name: `terraform-rds-mysql`
3. Description: "RDS Aurora MySQL cluster for e-commerce application"
4. Choose **Private** (recommended for infrastructure code)
5. Don't initialize with README (we already have files)
6. Click **Create repository**

Then connect your local repo:
```bash
# Add remote repository (replace YOUR_USERNAME)
git remote add origin https://github.com/YOUR_USERNAME/terraform-rds-mysql.git

# Verify remote
git remote -v

# Push to GitHub
git branch -M main
git push -u origin main
```

## Step 6: Create Additional Commits (Best Practices)

### Commit Structure
```bash
# Make changes to files
# Stage specific files
git add main.tf

# Commit with descriptive message
git commit -m "Update instance class to db.t3.medium for Aurora compatibility"

# Push to remote
git push
```

### Good Commit Messages
```
✅ Good:
- "Add RDS cluster with 2 instances for high availability"
- "Update security group to restrict access to VPC only"
- "Fix: Change instance class to db.t3.medium"

❌ Bad:
- "update"
- "fix stuff"
- "changes"
```

## Step 7: Branching Strategy

### Create Feature Branch
```bash
# Create and switch to new branch
git checkout -b feature/add-monitoring

# Make changes...

# Commit changes
git add .
git commit -m "Add CloudWatch alarms for RDS monitoring"

# Push branch
git push -u origin feature/add-monitoring

# Switch back to main
git checkout main

# Merge feature branch
git merge feature/add-monitoring

# Delete feature branch
git branch -d feature/add-monitoring
```

## Common Git Commands

### View History
```bash
# View commit history
git log

# View compact history
git log --oneline

# View changes in last commit
git show
```

### Check Status
```bash
# View current status
git status

# View differences
git diff

# View staged differences
git diff --staged
```

### Undo Changes
```bash
# Discard changes in working directory
git checkout -- filename

# Unstage file
git reset HEAD filename

# Undo last commit (keep changes)
git reset --soft HEAD~1

# Undo last commit (discard changes)
git reset --hard HEAD~1
```

### Update from Remote
```bash
# Fetch changes
git fetch origin

# Pull changes
git pull origin main
```

## Recommended Repository Structure

```
terraform-rds-mysql/
├── .git/                    # Git directory (auto-created)
├── .gitignore              # Ignore sensitive files
├── .terraform/             # Terraform plugins (ignored)
├── provider.tf             # AWS provider configuration
├── main.tf                 # Main infrastructure code
├── variables.tf            # Variable definitions
├── outputs.tf              # Output definitions
├── terraform.tfvars        # Variable values (IGNORED - sensitive)
├── terraform.tfvars.example # Template for tfvars
├── README.md               # Project documentation
├── SETUP_GUIDE.md          # Setup instructions
└── GIT_SETUP.md           # This file
```

## Security Best Practices

### ✅ DO:
- Commit infrastructure code (*.tf files)
- Commit documentation (*.md files)
- Commit .gitignore file
- Use private repositories for infrastructure
- Review changes before committing (`git diff`)

### ❌ DON'T:
- Commit terraform.tfvars (contains passwords/secrets)
- Commit .terraform/ directory
- Commit *.tfstate files (contain sensitive data)
- Commit AWS credentials
- Push to public repositories without review

## Protecting Sensitive Data

If you accidentally committed sensitive data:

```bash
# Remove file from Git history
git filter-branch --force --index-filter \
  "git rm --cached --ignore-unmatch terraform.tfvars" \
  --prune-empty --tag-name-filter cat -- --all

# Force push (use with caution!)
git push origin --force --all
```

**Better:** Use tools like:
- AWS Secrets Manager
- HashiCorp Vault
- Git-secrets (prevents committing secrets)

## Collaboration Workflow

### For Team Members:

1. **Clone repository:**
   ```bash
   git clone https://github.com/YOUR_USERNAME/terraform-rds-mysql.git
   cd terraform-rds-mysql
   ```

2. **Copy and configure tfvars:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your values
   ```

3. **Initialize Terraform:**
   ```bash
   terraform init
   ```

4. **Create feature branch:**
   ```bash
   git checkout -b feature/your-feature
   ```

5. **Make changes and commit:**
   ```bash
   git add .
   git commit -m "Description of changes"
   git push -u origin feature/your-feature
   ```

6. **Create Pull Request on GitHub**

## Useful Git Aliases

Add to `~/.gitconfig`:

```ini
[alias]
    st = status
    co = checkout
    br = branch
    ci = commit
    unstage = reset HEAD --
    last = log -1 HEAD
    visual = log --graph --oneline --all
```

Usage:
```bash
git st          # Instead of git status
git co main     # Instead of git checkout main
git visual      # View branch graph
```

## Next Steps

1. Initialize Git repository: `git init`
2. Configure Git user: `git config --global user.name "Your Name"`
3. Review files: `git status`
4. Create initial commit: `git add . && git commit -m "Initial commit"`
5. Create GitHub repository (optional)
6. Push to remote: `git push -u origin main`

## Resources

- Git Documentation: https://git-scm.com/doc
- GitHub Guides: https://guides.github.com/
- Terraform + Git: https://www.terraform.io/docs/cloud/vcs/
- Git Best Practices: https://www.git-tower.com/learn/git/ebook/en/command-line/appendix/best-practices

---

**Ready to start?** Run `git init` in your project directory!