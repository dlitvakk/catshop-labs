# The front door: the ONE published port, and the network the two environments'
# proxies join. It is its own state so that destroying an environment cannot
# take the door with it.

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
}

# Each environment's proxy joins this network; the door reaches them by name.
resource "docker_network" "edge" {
  name = "${var.name}-edge"
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# The only container in lab 5 with a `ports` block, bound to loopback.
resource "docker_container" "edge" {
  name  = "${var.name}-edge"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.edge.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/edge.conf.tftpl", { environments = ["integration", "prod"], name = var.name })
  }

  restart = "unless-stopped"
}
