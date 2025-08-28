resource "aws_vpc" "devopstest_private_vpc" {
    cidr_block = "10.0.0.0/16"

    tags = merge(
        {"Name" = "devopstest_private_vpc"},
        {"kubernetes.io/cluster/${local.cluster_name}" = "shared"},
        var.tags
    )
}

resource "aws_internet_gateway" "devopstest_internet_gateway" {
    vpc_id = aws_vpc.devopstest_private_vpc.id

    tags = merge(
        {"Name" = "devopstest_internet_gateway"},
        var.tags
    )
}

data "aws_availability_zones" "available" {}

resource "aws_subnet" "devopstest_eks_subnet" {
    count = 3
    vpc_id = aws_vpc.devopstest_private_vpc.id
    availability_zone = data.aws_availability_zones.available.names[count.index]
    cidr_block = cidrsubnet(aws_vpc.devopstest_private_vpc.cidr_block, 8, count.index)
    map_public_ip_on_launch = true

    tags = merge(
        {"Name" = "devopstest_eks_subnet"},
        {"kubernetes.io/cluster/${local.cluster_name}" = "shared"},
        var.tags
    )
}

resource "aws_route_table" "devopstest_route_table" {
    vpc_id = aws_vpc.devopstest_private_vpc.id

    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.devopstest_internet_gateway.id
    }

    tags = merge(
        {"Name" = "devopstest_route_table"},
        var.tags
    )
}

resource "aws_route_table_association" "devopstest_route_table_association" {
    subnet_id = aws_subnet.devopstest_eks_subnet.*.id[count.index]
    route_table_id = aws_route_table.devopstest_route_table.id
    count = 3
}