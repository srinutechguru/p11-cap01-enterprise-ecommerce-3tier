output "created_namespaces" {
  description = "List of Terraform-managed Kubernetes namespaces for Cap01"
  value       = [for ns in kubernetes_namespace.cap01_envs : ns.metadata[0].name]
}
