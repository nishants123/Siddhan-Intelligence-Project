output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.web_server.id
}

output "public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.web_server.public_ip
}

output "instance_url" {
  description = "Instance URL"
  value       = "http://${aws_instance.web_server.public_ip}"
}

output "key_name" {
  description = "SSH key pair name"
  value       = aws_key_pair.deploy.key_name
}

output "private_key" {
  description = "Private SSH key for GitHub secret EC2_SSH_KEY"
  value       = tls_private_key.deploy.private_key_openssh
  sensitive   = true
}