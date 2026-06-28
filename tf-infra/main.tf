terraform {
  required_version = ">= 1.9.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.45.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

resource "tls_private_key" "deploy" {
  algorithm = "ED25519"

  lifecycle {
    ignore_changes = all
  }
}


resource "aws_key_pair" "deploy" {
  key_name_prefix = var.key_name != "" ? var.key_name : "terraform-deploy-key-"
  public_key      = tls_private_key.deploy.public_key_openssh

  lifecycle {
    create_before_destroy = false
    ignore_changes        = [public_key]
  }
}


resource "aws_instance" "web_server" {
  ami                         = var.AMI_ID != "" ? var.AMI_ID : "ami-0bc7aabcf58d1e02a"
  instance_type               = var.instance_type
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true
  key_name                    = aws_key_pair.deploy.key_name
  iam_instance_profile        = aws_iam_instance_profile.web_profile.name

  user_data = <<-EOF
              #!/bin/bash
              dnf update -y
              dnf install -y nginx
              systemctl start nginx
              systemctl enable nginx
              EOF

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.instance_type == "t2.nano"
      error_message = "Instance type must be t2.nano"
    }

    postcondition {
      condition     = self.public_ip != ""
      error_message = "EC2 instance did not receive a public IP"
    }
  }

  tags = {
    Name = var.instance_name
  }
}

#