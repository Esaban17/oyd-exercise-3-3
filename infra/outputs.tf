output "cluster_name" {
  description = "EKS cluster name — use with aws eks update-kubeconfig --name"
  value       = module.eks_cluster.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API server endpoint"
  value       = module.eks_cluster.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data for kubectl authentication"
  value       = module.eks_cluster.cluster_certificate_authority_data
  sensitive   = true
}
