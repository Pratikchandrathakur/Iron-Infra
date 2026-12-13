variable "name" {
  description = "Name prefix for every resource."
  type        = string
  default     = "iron-infra"
}

variable "region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "ap-south-1"
}

variable "availability_zone" {
  description = "Availability Zone for the subnet and VPS. Must be in the chosen region."
  type        = string
  default     = "ap-south-1a"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "public_subnet_cidr" {
  description = "CIDR block for the public subnet that holds the VPS."
  type        = string
  default     = "10.40.1.0/24"
}

variable "instance_type" {
  description = "EC2 instance type for the VPS."
  type        = string
  default     = "t3.small"
}

variable "root_volume_size" {
  description = "Root volume size in GiB."
  type        = number
  default     = 20
}

variable "ssh_allowed_cidrs" {
  description = "CIDRs allowed to reach SSH (port 22). Empty by default: use AWS Systems Manager Session Manager instead of SSH."
  type        = list(string)
  default     = []

  validation {
    condition     = !contains(var.ssh_allowed_cidrs, "0.0.0.0/0")
    error_message = "SSH must never be open to the whole internet (0.0.0.0/0)."
  }
}

variable "key_name" {
  description = "Optional EC2 key pair name. Only needed if you enable SSH."
  type        = string
  default     = null
}

variable "log_retention_days" {
  description = "Retention for VPC flow logs in CloudWatch."
  type        = number
  default     = 365
}
