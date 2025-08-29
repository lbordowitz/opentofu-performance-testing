run "test" {
  command = plan
  assert {
    condition     = module.eks_workload_cluster_apne1.cluster_name == "apne1-vpc"
    error_message = "Checking plan goes through end-to-end"
  }
}

mock_provider "aws" {
  // TODO possibly add things here
  alias = "ap-northeast-1"
}

mock_provider "aws" {
  // TODO possibly add things here
  alias = "ap-europe-1"
}

mock_provider "aws" {
  // TODO possibly add things here
  alias = "ap-useast-1"
}
