Terraform EC2 - Windows Quick Start

Prerequisites:
- Terraform installed
- AWS CLI installed
- AWS credentials configured with: aws configure
- EC2 Key Pair already created in AWS
- devops-key.pem available locally for SSH after the instance is created

IMPORTANT:
The PEM file is NOT referenced by Terraform for EC2 creation.
Terraform uses the AWS EC2 Key Pair name (for example, devops-key).
The PEM file is used later to SSH into the instance.

1. Open PowerShell in this folder.

2. Verify AWS authentication:
   aws sts get-caller-identity

3. Check available EC2 key pairs:
   aws ec2 describe-key-pairs --query "KeyPairs[*].KeyName" --output table

4. Copy terraform.tfvars.example to terraform.tfvars:
   Copy-Item terraform.tfvars.example terraform.tfvars

5. Edit terraform.tfvars:
   - Confirm aws_region
   - Replace ami_id with a valid AMI ID for that region
   - Confirm key_name matches your AWS EC2 Key Pair name

6. Initialize:
   terraform init

7. Validate:
   terraform validate

8. Preview:
   terraform plan

9. Create:
   terraform apply

10. Get the public IP:
    terraform output public_ip

11. SSH (Amazon Linux):
    ssh -i .\devops-key.pem ec2-user@<PUBLIC_IP>

    For Ubuntu:
    ssh -i .\devops-key.pem ubuntu@<PUBLIC_IP>

12. Destroy when finished:
    terraform destroy

Security:
- Never put AWS access keys or secret keys in .tf files.
- Never commit devops-key.pem to Git/Bitbucket/GitHub.
- Never commit terraform.tfvars if it contains secrets.

If terraform apply reports that the AMI is invalid, update ami_id in terraform.tfvars with a valid AMI for your selected region.
