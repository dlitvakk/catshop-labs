terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {
  host = var.docker_host

  registry_auth {
    address  = "ghcr.io"
    username = var.registry_user
    password = var.registry_token
  }
}

module "stack" {
  source = "../../modules/stack"

  env_name     = "integration"
  edge_network = "catshop-edge"
  image        = var.image

  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting
}
