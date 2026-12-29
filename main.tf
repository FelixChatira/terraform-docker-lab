terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
  backend "s3" {
    bucket = "terraform-state-lab"
    key    = "terraform-docker-lab/terraform.tfstate"
    region = "us-east-1"

    endpoints = {
      s3 = "http://localhost:4566"
    }

    use_path_style = true

    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true

    use_lockfile = true
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

variable "container_ports" {
  type = map(object({
    internal = number
    external = number
  }))

  default = {
    http = {
      internal = 80
      external = 8088
    }

    https = {
      internal = 443
      external = 8443
    }

    ssh = {
      internal = 22
      external = 2222
    }
  }
}


data "docker_image" "nginx_existing" {
  name = "nginx:1.27-alpine"
}
resource "docker_container" "data_source_test" {
  name    = "data-source-test"
  image   = data.docker_image.nginx_existing.id
  restart = "unless-stopped"
  memory  = local.container_memory

  dynamic "ports" {
    for_each = var.container_ports
    iterator = mapping

    content {
      internal = mapping.value.internal
      external = mapping.value.external
    }
  }
}

locals {
  nginx_image = "nginx:1.27-alpine"
  name_prefix = "terraform-${var.environment}"
}


module "nginx" {
  source = "./modules/nginx"

  for_each = {
    primary = {
      name           = "web-server"
      port           = 8085
      restart_policy = "always"
    }

    secondary = {
      name           = "web-server-2"
      port           = 8086
      restart_policy = "unless-stopped"
    }
  }

  image_name     = local.nginx_image
  container_name = each.value.name
  external_port  = each.value.port
  restart_policy = each.value.restart_policy

}

locals {
  nginx_summary = format("We have %d Nginx instances: %s",
    length(module.nginx),
    join("-", keys(module.nginx))
  )
}

locals {
  container_memory = var.environment == "production" ? 512 : 256
}