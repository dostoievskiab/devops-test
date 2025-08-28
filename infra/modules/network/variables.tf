locals {
    cluster_name = "devopstest-${var.tags["Env"]}"
}

variable "tags" {}