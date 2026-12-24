output "vpc_id" {
  description = "VPC ID created for EKS and RDS"
  value       = module.vpc.vpc_id
}

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS API server endpoint"
  value       = module.eks.cluster_endpoint
}

output "rds_endpoint" {
  description = "Private Amazon RDS MySQL endpoint"
  value       = aws_db_instance.mysql.endpoint
}
