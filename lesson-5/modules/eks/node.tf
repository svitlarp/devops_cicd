locals {
  node_policies = [
    "AmazonEKSWorkerNodePolicy",
    "AmazonEKS_CNI_Policy",
    "AmazonEC2ContainerRegistryPullOnly",
  ]
}

resource "aws_iam_role_policy_attachment" "node" {
  for_each   = toset(local.node_policies)
  policy_arn = "arn:aws:iam::aws:policy/${each.value}"
  role       = aws_iam_role.lesson7_node_gr_iam_role.name
}

resource "aws_eks_node_group" "lesson7_node_gr" {
  cluster_name    = aws_eks_cluster.lesson7_eks.name
  node_group_name = var.eks_node_group_name
  node_role_arn   = aws_iam_role.lesson7_node_gr_iam_role.arn
  subnet_ids      = var.subnet_ids

  scaling_config {
    desired_size = 2
    max_size     = 3
    min_size     = 1
  }

  update_config {
    max_unavailable = 1
  }

  # Ensure that IAM Role permissions are created before and deleted after EKS Node Group handling.
  # Otherwise, EKS will not be able to properly delete EC2 Instances and Elastic Network Interfaces.
  depends_on = [aws_iam_role_policy_attachment.node]
}

resource "aws_iam_role" "lesson7_node_gr_iam_role" {
  name = var.eks_node_group_iam_role_name

  assume_role_policy = jsonencode({
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
    Version = "2012-10-17"
  })
}
