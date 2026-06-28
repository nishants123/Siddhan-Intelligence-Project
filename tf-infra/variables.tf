variable "aws_region" {
  description = "AWS region for the EC2 instance"
  type        = string
  default     = "ap-south-1"
}

variable "AMI_ID" {
  description = "AMI ID for the EC2 instance"
  type        = string
  default     = "ami-0bc7aabcf58d1e02a"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.nano"
}

variable "instance_name" {
  description = "Name tag for the instance"
  type        = string
  default     = "EC2-Web-Server"
}

variable "key_name" {
  description = "SSH key pair name for EC2 access"
  type        = string
  default     = "terraform-deploy-key"
}

