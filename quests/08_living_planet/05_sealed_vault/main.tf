# ⚔️ Quest 8.5 — The Sealed Vault
# 📖 Read: book/src/08_living_planet/05_sealed_vault.md
#
# The colony's records go into PostgreSQL. The postgres image refuses to start
# without a superuser password, and that password must never be typed into a
# ritual, a tfvars file or git.
#
#   TODO 1: the output at the bottom uses a `random_password` named `vault` that
#           doesn't exist yet. Declare it: 24 characters, special = false
#           (special characters are a pain in connection URLs).
#   TODO 2: the Engine will then refuse the output. Read why, and do what it says.
#   TODO 3: give the container the environment variable
#             POSTGRES_PASSWORD=<the password's result>
#           (without it the database never becomes healthy, and the apply
#           fails after wait_timeout seconds).

terraform {
  required_version = ">= 1.7"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "docker" {}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "vault" {
  name  = "tfmars-vault"
  image = docker_image.postgres.image_id
  env = [
    "POSTGRES_USER=colonist",
    "POSTGRES_DB=colony",
  ]

  ports {
    internal = 5432
    external = 18085
    ip       = "127.0.0.1"
  }

  # Healthy = we can log in over TCP with the password, and run a query.
  healthcheck {
    test     = ["CMD-SHELL", "PGPASSWORD=$POSTGRES_PASSWORD psql -h 127.0.0.1 -U $POSTGRES_USER -d $POSTGRES_DB -c \"select 1\""]
    interval = "1s"
    timeout  = "3s"
    retries  = 30
  }
  wait         = true
  wait_timeout = 30
}

output "dsn" {
  description = "How the colony's services connect to the vault."
  value       = "postgresql://colonist:${random_password.vault.result}@localhost:18085/colony"
}
