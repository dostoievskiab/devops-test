resource "aws_iam_role" "devopstest_eks_cluster_role" {
    name = "devopstest_eks_cluster_role"
    assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
        {
            Action = "sts:AssumeRole"
            Effect = "Allow"
            Principal = {
                Service = "eks.amazonaws.com"
            }
        },
        ]
    })

}

resource "aws_iam_role_policy_attachment" "devopstest_ekspolicy_cluster" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
    role = aws_iam_role.devopstest_eks_cluster_role.name
}

resource "aws_iam_role_policy_attachment" "devopstest_ekspolicy_service" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKSServicePolicy"
    role = aws_iam_role.devopstest_eks_cluster_role.name
}