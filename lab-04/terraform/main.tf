# The place, declared: a network, a volume, a database, N copies of a web
# server from ONE resource, and a proxy in front. Public images only.

terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {
  host = var.docker_host
}

locals {
  db_password_file = "/run/secrets/db_password"
}

# Generated, never typed into the file. It does end up in the state in
# plaintext, which is why the state is a secret.
resource "random_password" "db" {
  length  = 24
  special = false
}

# Containers find each other by NAME only on a user-defined network.
resource "docker_network" "stack" {
  name = "${var.name}-net"
}

resource "docker_volume" "db" {
  name = "${var.name}-db-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# No `ports` block: only things on the network can reach it, by name.
resource "docker_container" "db" {
  name  = "${var.name}-db"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.stack.name
  }

  volumes {
    volume_name    = docker_volume.db.name
    container_path = "/var/lib/postgresql/data"
  }

  env = [
    "POSTGRES_DB=catshop",
    "POSTGRES_USER=catshop",
    "POSTGRES_PASSWORD_FILE=${local.db_password_file}",
  ]

  upload {
    file    = local.db_password_file
    content = random_password.db.result
  }
}

# ONE resource, var.replicas copies.
resource "docker_container" "web" {
  count = var.replicas

  name     = "${var.name}-web-${count.index}"
  hostname = "${var.name}-web-${count.index}"
  image    = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.stack.name
  }

  # nginx answers both endpoints itself: no application code in this lab.
  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = <<-CONF
      server {
          listen 80;
          location ~ /health$ { return 200 "ok\n"; }
          location /whoami { return 200 "$hostname\n"; }
          location /       { return 200 "$hostname\n"; }
      }
    CONF
  }
}

# The only container with a `ports` block.
resource "docker_container" "proxy" {
  name  = "${var.name}-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.stack.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  # Referencing docker_container.web[*].name is what orders the copies BEFORE
  # the proxy in the graph; nothing says "start them first".
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      backends = docker_container.web[*].name
    })
  }
}
