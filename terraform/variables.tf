variable "aws_region" {
  description = "AWS Mumbai region"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
  default     = "devsecops-jenkins-lab"
}

variable "ami_id" {
  description = "Ubuntu AMI ID in Mumbai"
  type        = string
  default     = "ami-0a0081a88111d4715"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.large"
}

variable "key_name" {
  description = "Existing EC2 key pair name in Mumbai"
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Your public IP address with /32 for SSH"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_ssh_cidr, 0))
    error_message = "Provide a valid IPv4 CIDR, preferably your IP with /32."
  }
}

variable "allowed_web_cidr" {
  description = "Your public IP address with /32 for Jenkins and application access"
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_web_cidr, 0))
    error_message = "Provide a valid IPv4 CIDR, preferably your IP with /32."
  }
}

variable "root_volume_size" {
  description = "EC2 root EBS volume size in GB"
  type        = number
  default     = 35
}