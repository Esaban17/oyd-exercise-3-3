module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = var.cluster_name
  cluster_version = var.cluster_version

  cluster_endpoint_public_access = true

  vpc_id     = var.vpc_id
  subnet_ids = var.subnet_ids

  # Without this, the IAM user who ran apply has no kubectl access.
  # update-kubeconfig succeeds but every kubectl call returns 403.
  enable_cluster_creator_admin_permissions = true

  # Without this, EKS extended support billing starts after the standard window.
  cluster_upgrade_policy = {
    support_type = "STANDARD"
  }

  eks_managed_node_groups = {
    default = {
      instance_types = [var.node_instance_type]

      # Required for t4g nodes. Omit → x86_64 AMI → exec format error at kubelet.
      ami_type = "AL2023_ARM_64_STANDARD"

      min_size     = var.node_min_size
      max_size     = var.node_max_size
      desired_size = var.node_desired_size
    }
  }

  tags = {
    Environment = "dev"
    Exercise    = "3.3"
  }
}
