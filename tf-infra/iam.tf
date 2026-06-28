
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}


resource "aws_iam_role" "web_role" {
  name_prefix        = "web-ec2-role-"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  lifecycle {
    create_before_destroy = true # safe because name_prefix is used
  }
}


resource "aws_iam_policy" "web_policy" {
  name_prefix = "web-ec2-basic-policy-"
  description = "Basic permissions for the web EC2 instance"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeInstances"
        ]
        Resource = "*"
      }
    ]
  })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_iam_role_policy_attachment" "web_role_attach" {
  role       = aws_iam_role.web_role.name
  policy_arn = aws_iam_policy.web_policy.arn
}

resource "aws_iam_instance_profile" "web_profile" {
  name_prefix = "web-ec2-profile-"
  role        = aws_iam_role.web_role.name

  lifecycle {
    create_before_destroy = true
  }
}