output "vpc_id" {
    value = aws_vpc.devopstest_private_vpc.id
}

output "eks_subnet_ids" {
    value = aws_subnet.devopstest_eks_subnet.*.id
}

output "cluster_name" {
    value = local.cluster_name
}