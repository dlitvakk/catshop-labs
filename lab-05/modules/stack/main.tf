# One environment: its own network, its own database, N copies of the
# application from ONE resource, and a proxy. Used twice, with different values.

terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

locals {
  prefix           = "${var.name}-${var.env_name}"
  db_password_file = "/run/secrets/db_password"
  digest           = regex("sha256:[0-9a-f]{64}$", var.image)
  db_password = trimspace(var.db_password)
  app_secret  = trimspace(var.app_secret)
}

data "docker_network" "edge" {
  name = var.edge_network
}

# This environment's own network. The other environment's containers are not on
# it, so this database's name does not resolve from there.
resource "docker_network" "env" {
  name = "${local.prefix}-net"
}

resource "docker_volume" "db" {
  name = "${local.prefix}-db-data"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

# Pulled by digest: the bytes that were tested are the bytes that run.
resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

# No `ports` block: reachable only by name, on this environment's network.
resource "docker_container" "db" {
  name  = "${local.prefix}-db"
  image = docker_image.postgres.image_id

  networks_advanced {
    name = docker_network.env.name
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
    content = local.db_password
  }

  restart = "unless-stopped"
}

# ONE resource, var.replicas copies.
resource "docker_container" "app" {
  count = var.replicas

  name     = "${local.prefix}-app-${count.index}"
  hostname = "${local.prefix}-app-${count.index}"
  image    = docker_image.app.image_id

  networks_advanced {
    name = docker_network.env.name
  }

  env = [
    "APP_ENV=${var.env_name}",
    "CAT_GREETING=${var.cat_greeting}",
    "LOG_LEVEL=${var.log_level}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${local.app_secret}",
    "DATABASE_URL=postgresql://catshop:${local.db_password}@${docker_container.db.name}:5432/catshop",
    "IMAGE_DIGEST=${local.digest}",
    "INSTANCE_ID=${local.prefix}-app-${count.index}",
    "PORT=8080",
  ]

  # nginx drops a copy that does not answer; this is what tells docker the
  # copy is unwell. /health, not /ready: it says nothing about the database.
  healthcheck {
    test     = ["CMD", "python", "-c", "import urllib.request;urllib.request.urlopen('http://localhost:8080/health')"]
    interval = "10s"
    retries  = 3
  }

  restart = "unless-stopped"
}

# No `ports` block either. It is on this environment's network, and on the
# front door's, so the door can reach it by name.
resource "docker_container" "proxy" {
  name  = "${local.prefix}-proxy"
  image = docker_image.nginx.image_id

  networks_advanced {
    name = docker_network.env.name
  }

  networks_advanced {
    name = data.docker_network.edge.name
  }

  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/proxy.conf.tftpl", {
      backends = docker_container.app[*].name
    })
  }

  lifecycle {
    replace_triggered_by = [docker_container.app]
  }

  restart = "unless-stopped"
}
