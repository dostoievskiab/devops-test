terraform {
    required_version = "1.2.5"

    backend "s3" {
        region = "us-east-1"
        bucket = "terraform-state-devopstest"
        key = "production"
    }

    required_providers {
        aws = {
            source = "hashicorp/aws"
        }
    }
}

provider "aws" {
    region = "us-east-1"
}

module "network" {
    source = "./modules/network"
    tags = {
        Env = "production"
    }
}

module "cluster" {
    source = "./modules/cluster"
    vpc_id = module.network.vpc_id
    eks_subnet_ids = module.network.eks_subnet_ids
    cluster_name = module.network.cluster_name

    tags = {
        Env = "production"
    }
}

module "worknodes" {
    source = "./modules/worknodes"
    eks_subnet_ids = module.network.eks_subnet_ids
    cluster_name = module.cluster.cluster_name

    worknodes = 1
    worknode_desired_size = 8
    worknode_max_size = 8
    worknode_min_size = 2

    tags = {
        Env = "production"
    }
}

module "database" {
    source = "./modules/database"
    database_name = "devopstest"
}