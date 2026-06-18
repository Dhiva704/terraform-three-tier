# AWS-CLI-CONFIGURATION.md

# Configuring AWS CLI for Terraform on Windows (Sandbox Environment)

## Overview

This guide explains how to configure AWS CLI on a Windows machine when using:

* AWS Sandbox
* AWS Academy
* Corporate Training Environment
* Temporary AWS Credentials

The goal is to allow Terraform running in VS Code to authenticate successfully with AWS.

---

# Prerequisites

Verify Terraform is installed:

```powershell
terraform -version
```

Expected:

```text
Terraform v1.15.5
```

Verify AWS CLI is installed:

```powershell
aws --version
```

Expected:

```text
aws-cli/2.x.x
```

---

# Step 1 - Verify AWS Access

Test AWS authentication:

```powershell
aws sts get-caller-identity
```

Expected:

```json
{
  "UserId": "...",
  "Account": "...",
  "Arn": "..."
}
```

If successful:

```text
AWS CLI is authenticated.
```

---

# Step 2 - Extract Temporary Credentials

In the sandbox terminal execute:

```bash
python3 -c "import boto3; s=boto3.Session(); c=s.get_credentials().get_frozen_credentials(); print(f'\nAWS_ACCESS_KEY_ID={c.access_key}\n\nAWS_SECRET_ACCESS_KEY={c.secret_key}\n\nAWS_SESSION_TOKEN={c.token}\n')"
```

Output:

```text
AWS_ACCESS_KEY_ID=ASIA...
AWS_SECRET_ACCESS_KEY=xxxxxxxxxxxx
AWS_SESSION_TOKEN=xxxxxxxxxxxx
```

Copy all three values.

---

# Step 3 - Configure AWS CLI

Run:

```powershell
aws configure
```

Enter:

```text
AWS Access Key ID [None]:
```

Paste:

```text
AWS_ACCESS_KEY_ID
```

Enter:

```text
AWS Secret Access Key [None]:
```

Paste:

```text
AWS_SECRET_ACCESS_KEY
```

Enter:

```text
Default region name [None]:
```

Example:

```text
ap-south-1
```

Enter:

```text
Default output format [None]:
```

Example:

```text
json
```

---

# Step 4 - Configure Session Token

Sandbox environments use temporary credentials.

Configure the session token:

```powershell
aws configure set aws_session_token "<AWS_SESSION_TOKEN>"
```

Example:

```powershell
aws configure set aws_session_token "IQoJb3JpZ2luX2VjE..."
```

---

# Step 5 - Verify Configuration Files

AWS CLI stores credentials in:

```text
C:\Users\<username>\.aws\
```

---

## Verify Directory

```powershell
dir $HOME\.aws
```

Expected:

```text
config
credentials
```

---

## View Credentials File

```powershell
type $HOME\.aws\credentials
```

Expected:

```ini
[default]
aws_access_key_id = ASIA...
aws_secret_access_key = xxxxxxxxx
aws_session_token = xxxxxxxxx
```

---

## View Config File

```powershell
type $HOME\.aws\config
```

Expected:

```ini
[default]
region = ap-south-1
output = json
```

---

# Step 6 - Verify AWS Configuration

Run:

```powershell
aws configure list
```

Expected:

```text
NAME       : VALUE                    : TYPE                    : LOCATION
profile    : <not set>                : None                    : None
access_key : ****************XXXX     : shared-credentials-file : ~/.aws/credentials
secret_key : ****************YYYY     : shared-credentials-file : ~/.aws/credentials
region     : ap-south-1               : config-file             : ~/.aws/config
```

---

# Step 7 - Verify Authentication

Run:

```powershell
aws sts get-caller-identity
```

Expected:

```json
{
  "UserId": "...",
  "Account": "...",
  "Arn": "..."
}
```

Authentication successful.

---

# Step 8 - Verify Terraform Access

Create test folder:

```powershell
mkdir C:\tf-test
cd C:\tf-test
```

Create:

```text
provider.tf
```

Contents:

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
}
```

---

Initialize Terraform:

```powershell
terraform init
```

Validate:

```powershell
terraform validate
```

Plan:

```powershell
terraform plan
```

Expected:

```text
Terraform initialized successfully.
```

No authentication errors should occur.

---

# Troubleshooting

## Credentials Not Found

Verify:

```powershell
aws configure list
```

If:

```text
access_key : <not set>
```

Re-run:

```powershell
aws configure
```

---

## Session Token Missing

Sandbox credentials require:

```text
AWS_SESSION_TOKEN
```

Without it:

```text
InvalidClientTokenId
ExpiredToken
```

errors will occur.

Verify:

```powershell
type $HOME\.aws\credentials
```

Contains:

```ini
aws_session_token = ...
```

---

## Terraform Authentication Error

Verify:

```powershell
aws sts get-caller-identity
```

If this command fails:

```text
Terraform will also fail.
```

Fix AWS CLI authentication first.

---

# Validation Checklist

```text
✓ Terraform Installed
✓ AWS CLI Installed
✓ Access Key Configured
✓ Secret Key Configured
✓ Session Token Configured
✓ Region Configured
✓ aws sts get-caller-identity Working
✓ terraform init Successful
✓ terraform validate Successful
✓ terraform plan Successful
```