variable "aws_region" {
  description = "AWS region for VPC, EKS, and RDS"
  type        = string
  default     = "ap-south-1"
}

variable "cluster_name" {
  description = "Name prefix for EKS cluster, VPC, and RDS"
  type        = string
  default     = "cap01-srinutechguru"
}

variable "db_password" {
  description = "Master password for Amazon RDS MySQL 8.0"
  type        = string
  sensitive   = true
}
