resource "aws_eks_cluster" "devopstest_cluster" {
    name = var.cluster_name
    role_arn = aws_iam_role.devopstest_eks_cluster_role.arn
    version = "1.32"

    tags = var.tags

    access_config {
        authentication_mode = "API_AND_CONFIG_MAP"
    }

    vpc_config {
        subnet_ids = var.eks_subnet_ids
    }

    depends_on = [
        aws_iam_role_policy_attachment.devopstest_ekspolicy_cluster,
        aws_iam_role_policy_attachment.devopstest_ekspolicy_service
    ]
}

data "aws_caller_identity" "current" {}

resource "aws_eks_access_entry" "devopstest_entry" {
    cluster_name = aws_eks_cluster.devopstest_cluster.name
    principal_arn = data.aws_caller_identity.current.arn
    type = "STANDARD"
}

resource "aws_eks_access_policy_association" "devopstest_associate_user_cluster" {
    cluster_name = aws_eks_cluster.devopstest_cluster.name
    policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
    principal_arn = data.aws_caller_identity.current.arn

    access_scope {
        type = "cluster"
    }
}