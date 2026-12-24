locals {
  environments = toset(["dev", "qa", "perf", "uat", "pre-prod", "prod"])
}

resource "kubernetes_namespace" "cap01_envs" {
  for_each = local.environments

  metadata {
    name = "cap01-${each.key}"
    labels = {
      project     = "p11-cap01-ecommerce"
      environment = each.key
      managed-by  = "terraform"
      owner       = "srinutechguru"
    }
  }
}
