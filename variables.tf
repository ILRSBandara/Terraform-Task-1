variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "us-east-1"
}

variable "vpc_id" {
  description = "ID of the EXISTING VPC to use"
  type        = string
}

variable "subnet_id" {
  description = "ID of the EXISTING subnet to launch instances into"
  type        = string
}

variable "instance_count" {
  description = "Number of Linux VMs to create"
  type        = number
  default     = 2
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "project_name" {
  description = "Prefix used to name/tag all resources"
  type        = string
  default     = "terraform-task"
}

variable "key_name" {
  description = "Name to give the AWS key pair created from the generated SSH key"
  type        = string
  default     = "terraform-task-key"
}
