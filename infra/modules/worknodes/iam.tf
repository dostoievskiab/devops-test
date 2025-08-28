resource "aws_iam_role" "devopstest_eks_node_role" {
    name = "devopstest_eks_node_role"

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

resource "aws_iam_role_policy_attachment" "devopstest_ekspolicy_worker" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
    role       = aws_iam_role.devopstest_eks_node_role.name
}

resource "aws_iam_role_policy_attachment" "devopstest_ekspolicy_cni" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
    role       = aws_iam_role.devopstest_eks_node_role.name
}

resource "aws_iam_role_policy_attachment" "devopstest_ekspolicy_registry" {
    policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
    role       = aws_iam_role.devopstest_eks_node_role.name
}