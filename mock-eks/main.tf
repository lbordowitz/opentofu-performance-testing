terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.95"
    }
  }
}

provider "aws" {
  alias  = "ap-northeast-1"
  region = "ap-northeast-1"
}
provider "aws" {
  alias  = "ap-europe-1"
  region = "eu-central-1"
}
provider "aws" {
  alias  = "ap-useast-2"
  region = "us-east-2"
}

module "eks_workload_cluster_apne1" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.36.0"

  providers = {
    aws = aws.ap-northeast-1
  }

  for_each = local.eks_workload_clusters

  cluster_name                             = each.value.cluster_name
  cluster_version                          = each.value.cluster_version
  cluster_endpoint_private_access          = each.value.cluster_endpoint_private_access
  cluster_endpoint_public_access           = each.value.cluster_endpoint_public_access
  cluster_security_group_additional_rules  = each.value.cluster_security_group_additional_rules
  node_security_group_additional_rules     = each.value.node_security_group_additional_rules
  enable_cluster_creator_admin_permissions = each.value.enable_cluster_creator_admin_permissions
  cluster_enabled_log_types                = each.value.cluster_enabled_log_types
  bootstrap_self_managed_addons            = each.value.bootstrap_self_managed_addons

  access_entries = each.value.eks_access_entries

  cluster_addons                  = each.value.cluster_addons
  vpc_id                          = each.value.vpc_id
  subnet_ids                      = each.value.subnet_ids
  control_plane_subnet_ids        = each.value.control_plane_subnet_ids
  eks_managed_node_group_defaults = each.value.eks_managed_node_group_defaults
  eks_managed_node_groups         = each.value.eks_managed_node_groups

  iam_role_use_name_prefix = false
  iam_role_name            = "harold"
}

module "vpc_apne1" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  providers = {
    aws = aws.ap-northeast-1
  }

  name = "apne1-vpc"
  cidr = "10.0.0.0/16"


  azs = ["apne1-az1", "apne1-az1", "apne1-az1"]
  private_subnets = [
    "10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24",
    "10.0.5.0/24", "10.0.6.0/24", "10.0.7.0/24", "10.0.8.0/24",
    "10.0.9.0/24", "10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24",
    "10.0.12.0/24", "10.0.13.0/24", "10.0.14.0/24", "10.0.15.0/24",
  ]
  public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  enable_nat_gateway = true
  enable_vpn_gateway = true
}

module "vpc_euc1" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  providers = {
    aws = aws.ap-europe-1
  }

  name = "euc1-vpc"
  cidr = "10.0.0.0/16"

  azs = ["euw1-az1", "euw1-az2", "euw1-az3"]
  private_subnets = [
    "10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24",
    "10.0.5.0/24", "10.0.6.0/24", "10.0.7.0/24", "10.0.8.0/24",
    "10.0.9.0/24", "10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24",
    "10.0.12.0/24", "10.0.13.0/24", "10.0.14.0/24", "10.0.15.0/24",
  ]
  public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  enable_nat_gateway = true
  enable_vpn_gateway = true
}

module "vpc_use2" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "5.21.0"

  providers = {
    aws = aws.ap-useast-2
  }

  name = "use2-vpc"
  cidr = "10.0.0.0/16"

  azs = ["use2-az1", "use2-az2", "use2-az3"]
  private_subnets = [
    "10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24",
    "10.0.5.0/24", "10.0.6.0/24", "10.0.7.0/24", "10.0.8.0/24",
    "10.0.9.0/24", "10.0.10.0/24", "10.0.11.0/24", "10.0.12.0/24",
    "10.0.12.0/24", "10.0.13.0/24", "10.0.14.0/24", "10.0.15.0/24",
  ]
  public_subnets = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true
  enable_vpn_gateway = true
}

resource "aws_kms_key" "kms_ebs_eks_cluster_apne1" {
  provider = aws.ap-northeast-1

  description             = "An example symmetric encryption KMS key"
  enable_key_rotation     = true
  deletion_window_in_days = 20
}

resource "aws_kms_key" "kms_ebs_eks_cluster_euc1" {
  provider = aws.ap-europe-1

  description             = "An example symmetric encryption KMS key"
  enable_key_rotation     = true
  deletion_window_in_days = 20
}

resource "aws_kms_key" "kms_ebs_eks_cluster_use2" {
  provider = aws.ap-useast-2

  description             = "An example symmetric encryption KMS key"
  enable_key_rotation     = true
  deletion_window_in_days = 20
}

locals {
  eks_defaults = {
    // TODO consider adding more values to maps
    eks_managed_node_group_defaults = {
      iam_role_use_name_prefix = false
    }
    eks_managed_node_groups = {}
    cluster_version                          = "1.33"
    cluster_endpoint_private_access          = true
    cluster_endpoint_public_access           = false
    cluster_security_group_additional_rules  = {}
    node_security_group_additional_rules     = {}
    enable_cluster_creator_admin_permissions = true
    cluster_enabled_log_types                = ["audit", "authenticator"]
    bootstrap_self_managed_addons            = false
    eks_access_entries                       = {}

  }
  short_env = "bordo"
  # Workload EKS cluster configurations by region
  eks_workload_clusters = {
    # EKS workload cluster in ap-northeast-1 (k8scl1)
    eks_k8scl1_apne1 = merge(local.eks_defaults, {
      cluster_name = "${local.short_env}-apne1-k8scl1-eks"
      vpc_id       = module.vpc_apne1.vpc_id
      vpc_name     = module.vpc_apne1.name
      subnet_ids = [
        module.vpc_apne1.private_subnets[12],
        module.vpc_apne1.private_subnets[13],
        module.vpc_apne1.private_subnets[14]
      ]
      control_plane_subnet_ids = [
        module.vpc_apne1.private_subnets[12],
        module.vpc_apne1.private_subnets[13],
        module.vpc_apne1.private_subnets[14]
      ]
      cluster_addons = {}

      eks_addon_versions = {
        aws-ebs-csi-driver     = "v1.42.0-eksbuild.1"
        kube-proxy             = "v1.32.3-eksbuild.7"
        vpc-cni                = "v1.19.4-eksbuild.1"
        coredns                = "v1.11.4-eksbuild.10"
        eks-pod-identity-agent = "v1.3.5-eksbuild.2"
      }

      eks_managed_node_group_defaults = merge(local.eks_defaults.eks_managed_node_group_defaults, {
        launch_template_name = "${local.short_env}-apne1-k8scl1-eks"
        enable_encryption    = true
        kms_key_id           = aws_kms_key.kms_ebs_eks_cluster_apne1.arn
        block_device_mappings = {
          # For Bottlerocket
          root = {
            device_name = "/dev/xvda"
            ebs = {
              volume_size           = 10
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
          container = {
            device_name = "/dev/xvdb"
            ebs = {
              volume_size           = 100
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
        }
      })

      eks_managed_node_groups = merge(local.eks_defaults.eks_managed_node_groups, {
        nodegroup01 = {
          name           = "${local.short_env}-apne1-k8scl1-eks-nodegroup-01"
          instance_types = ["m6i.large"]
          min_size       = 3
          max_size       = 6
          desired_size   = 3
          labels = {
            purpose = "generic-workload"
          }
        }
      })

    })
    # EKS workload cluster in eu-central-1 (k8scl1)
    eks_k8scl1_euc1 = merge(local.eks_defaults, {
      cluster_name = "${local.short_env}-euc1-k8scl1-eks"
      vpc_id       = module.vpc_euc1.vpc_id
      vpc_name     = module.vpc_euc1.name
      subnet_ids = [
        module.vpc_euc1.private_subnets[12],
        module.vpc_euc1.private_subnets[13],
        module.vpc_euc1.private_subnets[14]
      ]
      control_plane_subnet_ids = [
        module.vpc_euc1.private_subnets[12],
        module.vpc_euc1.private_subnets[13],
        module.vpc_euc1.private_subnets[14]
      ]
      cluster_addons = {}

      eks_addon_versions = {
        aws-ebs-csi-driver     = "v1.42.0-eksbuild.1"
        kube-proxy             = "v1.32.3-eksbuild.7"
        vpc-cni                = "v1.19.4-eksbuild.1"
        coredns                = "v1.11.4-eksbuild.10"
        eks-pod-identity-agent = "v1.3.5-eksbuild.2"
      }

      eks_managed_node_group_defaults = merge(local.eks_defaults.eks_managed_node_group_defaults, {
        launch_template_name = "${local.short_env}-euc1-k8scl1-eks"
        enable_encryption    = true
        kms_key_id           = aws_kms_key.kms_ebs_eks_cluster_euc1.arn
        block_device_mappings = {
          # For Bottlerocket
          root = {
            device_name = "/dev/xvda"
            ebs = {
              volume_size           = 10
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
          container = {
            device_name = "/dev/xvdb"
            ebs = {
              volume_size           = 100
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
        }
      })

      eks_managed_node_groups = merge(local.eks_defaults.eks_managed_node_groups, {
        nodegroup01 = {
          name           = "${local.short_env}-euc1-k8scl1-eks-nodegroup-01"
          instance_types = ["m6i.large"]
          min_size       = 3
          max_size       = 6
          desired_size   = 3
          labels = {
            purpose = "generic-workload"
          }
        }
      })

    })
    # EKS workload cluster in us-east-2 (k8scl1)
    eks_k8scl1_use2 = merge(local.eks_defaults, {
      cluster_name = "${local.short_env}-use2-k8scl1-eks"
      vpc_id       = module.vpc_use2.vpc_id
      vpc_name     = module.vpc_use2.name
      subnet_ids = [
        module.vpc_use2.private_subnets[12],
        module.vpc_use2.private_subnets[13],
        module.vpc_use2.private_subnets[14]
      ]
      control_plane_subnet_ids = [
        module.vpc_use2.private_subnets[12],
        module.vpc_use2.private_subnets[13],
        module.vpc_use2.private_subnets[14]
      ]
      cluster_addons = {}

      eks_addon_versions = {
        aws-ebs-csi-driver     = "v1.42.0-eksbuild.1"
        kube-proxy             = "v1.32.3-eksbuild.7"
        vpc-cni                = "v1.19.4-eksbuild.1"
        coredns                = "v1.11.4-eksbuild.10"
        eks-pod-identity-agent = "v1.3.5-eksbuild.2"
      }

      eks_managed_node_group_defaults = merge(local.eks_defaults.eks_managed_node_group_defaults, {
        launch_template_name = "${local.short_env}-use2-k8scl1-eks"
        enable_encryption    = true
        kms_key_id           = aws_kms_key.kms_ebs_eks_cluster_use2.arn
        block_device_mappings = {
          # For Bottlerocket
          root = {
            device_name = "/dev/xvda"
            ebs = {
              volume_size           = 10
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
          container = {
            device_name = "/dev/xvdb"
            ebs = {
              volume_size           = 100
              volume_type           = "gp3"
              delete_on_termination = true
              encrypted             = true
            }
          }
        }
      })

      eks_managed_node_groups = merge(local.eks_defaults.eks_managed_node_groups, {
        nodegroup01 = {
          name           = "${local.short_env}-use2-k8scl1-eks-nodegroup-01"
          instance_types = ["m6i.large"]
          min_size       = 3
          max_size       = 6
          desired_size   = 3
          labels = {
            purpose = "generic-workload"
          }
        }
      })

    })
  }
}