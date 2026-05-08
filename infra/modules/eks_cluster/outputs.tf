output "cluster_name" {
  description = "EKS cluster name — used to generate kubeconfig with aws eks update-kubeconfig"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API server URL"
  value       = module.eks.cluster_endpoint
}

output "cluster_certificate_authority_data" {
  description = "Base64-encoded certificate authority data required to authenticate kubectl against the cluster"
  value       = module.eks.cluster_certificate_authority_data
}
