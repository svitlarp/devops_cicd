resource "aws_eks_addon" "metrics_server" {
  cluster_name = aws_eks_cluster.lesson7_eks.name
  addon_name = "metrics-server

  tags = {
    Name = var.eks_cluster_name
  }
  
  depends_on = [aws_eks_node_group.lesson7_node_gr]
}

# Creating EKS-кластера
resource "aws_eks_cluster" "lesson7_eks" {
  name = var.eks_cluster_name  

  access_config {
    authentication_mode = "API"  # Автентифікація через API
    bootstrap_cluster_creator_admin_permissions = true   # Надає адміністративні права користувачу, який створив кластер
  }

  role_arn = aws_iam_role.lesson7_cluster.arn
  version  = "1.36"

  vpc_config {
    endpoint_private_access = true   # Включає приватний доступ до API-сервера
    endpoint_public_access  = true   # Включає публічний доступ до API-сервера
    subnet_ids = var.subnet_ids
  }

  tags = {
    Name = var.eks_cluster_name
  }

  # Ensure that IAM Role permissions are created before and deleted
  # after EKS Cluster handling. Otherwise, EKS will not be able to
  # properly delete EKS managed EC2 infrastructure such as Security Groups.
  depends_on = [
    aws_iam_role_policy_attachment.lesson7_cluster_policy_attach,
  ]
}

resource "aws_iam_role" "lesson7_cluster" {
  name = var.eks_cluster_iam_role_name
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
        Effect = "Allow"
        Principal = {
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lesson7_cluster_policy_attach" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.lesson7_cluster.name
}