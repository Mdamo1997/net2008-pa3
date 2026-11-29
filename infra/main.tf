terraform {
  required_providers {
    docker = {
      source = "kreuzwerker/docker"
    }
  }
}

provider "docker" {}

resource "docker_network" "pa3_network" {
  name = "pa3-net"
}

resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

resource "docker_container" "pa3_app" {
  name     = "pa3-app"
  image    = "net2008-pa3:1.0"
  command  = ["/data/access.log", "/out"]
  must_run = false

  volumes {
    host_path      = abspath("${path.module}/../data")
    container_path = "/data"
    read_only      = true
  }

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }
}

resource "docker_container" "pa3_report" {
  name    = "pa3-report"
  image   = "debian:bookworm-slim"
  command = ["sleep", "infinity"]

  volumes {
    volume_name    = docker_volume.pa3_out.name
    container_path = "/out"
  }

  networks_advanced {
    name = docker_network.pa3_network.name
  }

  ports {
    internal = 80
    external = var.report_port
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  depends_on = [docker_container.pa3_app]
}
