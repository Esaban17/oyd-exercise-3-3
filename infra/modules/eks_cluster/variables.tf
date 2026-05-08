variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.35"
}

variable "vpc_id" {
  description = "VPC ID where the EKS cluster and node group will be deployed"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs used for the EKS managed node group"
  type        = list(string)
}

variable "node_instance_type" {
  description = "EC2 instance type for the EKS managed node group"
  type        = string
  default     = "t4g.small"
}

variable "node_min_size" {
  description = "Minimum number of nodes in the managed node group"
  type        = number
}

variable "node_max_size" {
  description = "Maximum number of nodes in the managed node group"
  type        = number
}

variable "node_desired_size" {
  description = "Desired number of nodes in the managed node group at steady state"
  type        = number
}
