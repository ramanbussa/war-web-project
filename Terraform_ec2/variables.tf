variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "ami_id" {
  description = "AMI ID for the EC2 instance. Replace with a valid AMI in your selected region."
  type        = string
  default     = "ami-0f918f7e67a3323f0"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "AWS EC2 Key Pair name, not the PEM filename"
  type        = string
  default     = "devops-key"
}

variable "instance_name" {
  description = "EC2 Name tag"
  type        = string
  default     = "DevOps-Terraform-EC2"
}
