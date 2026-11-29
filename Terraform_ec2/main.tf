terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "aws_instance" "devops_ec2" {
  ami           = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  tags = {
    Name = var.instance_name
  }
}

output "instance_id" {
  value = aws_instance.devops_ec2.id
}

output "public_ip" {
  value = aws_instance.devops_ec2.public_ip
}

output "public_dns" {
  value = aws_instance.devops_ec2.public_dns
}
