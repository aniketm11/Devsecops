output "instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.devsecops_server.id
}

output "instance_type" {
  description = "EC2 instance type"
  value       = aws_instance.devsecops_server.instance_type
}

output "ami_id" {
  description = "AMI used by EC2"
  value       = aws_instance.devsecops_server.ami
}

output "public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.devsecops_server.public_ip
}

output "private_ip" {
  description = "EC2 private IP"
  value       = aws_instance.devsecops_server.private_ip
}

output "jenkins_url" {
  description = "Jenkins dashboard"
  value       = "http://${aws_instance.devsecops_server.public_ip}:8080"
}

output "application_url" {
  description = "Secure Shop application"
  value       = "http://${aws_instance.devsecops_server.public_ip}:30080"
}

output "ssh_command" {
  description = "SSH connection command"
  value       = "ssh -i <your-key.pem> ubuntu@${aws_instance.devsecops_server.public_ip}"
}