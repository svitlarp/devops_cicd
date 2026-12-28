# EKS cluster
output "eks_cluster_name" {
  description = "The Name of EKS Cluster"
  value       = aws_eks_cluster.lesson7_eks.name
}

output "eks_cluster_id" {
  description = "The Name of EKS Cluster"
  value       = aws_eks_cluster.lesson7_eks.cluster_id
}

output "eks_cluster_endpoint" {
  value = aws_eks_cluster.lesson7_eks.endpoint
}

output "eks_cluster_iam_role_name" {
  description = "The Name of EKS IAM Role"
  value       = aws_iam_role.lesson7_cluster.name
}

output "eks_cluster_iam_role_id" {
  description = "The ID of EKS IAM Role"
  value       = aws_iam_role.lesson7_cluster.unique_id
}


# EKS Node Group
output "eks_node_group_name" {
  description = "The Name of EKS Node Group"
  value       = aws_eks_node_group.lesson7_node_gr.node_group_name
}

output "eks_node_group_id" {
  description = "The ID of EKS Node Group"
  value       = aws_eks_node_group.lesson7_node_gr.id
}

output "eks_node_group_iam_role_name" {
  description = "The Name of EKS Node Group IAM Role"
  value       = aws_iam_role.lesson7_node_gr_iam_role.name
}

output "eks_node_group_iam_role_id" {
  description = "The ID of EKS Node Group IAM Role"
  value       = aws_iam_role.lesson7_node_gr_iam_role.id
}


# Jenkins
output "eks_cluster_endpoint" {
  description = "EKS API endpoint for connecting to the cluster"
  value       = aws_eks_cluster.eks.endpoint
}

output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.eks.name
}

output "eks_node_role_arn" {
  description = "IAM role ARN for EKS Worker Nodes"
  value       = aws_iam_role.nodes.arn
}
output "oidc_provider_arn" {
  value = aws_iam_openid_connect_provider.oidc.arn
}

output "oidc_provider_url" {
  value = aws_iam_openid_connect_provider.oidc.url
}
