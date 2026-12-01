# 🔮 The Survey Sigil — picks a landing site. Complete; don't change it.

terraform {
  required_version = ">= 1.7"
  required_providers {
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

resource "random_pet" "site" {
  length    = 2
  separator = " "
}

resource "random_integer" "latitude" {
  min = -60
  max = 60
}

resource "random_integer" "longitude" {
  min = -180
  max = 180
}

output "site" {
  description = "The chosen landing site."
  value = {
    name      = title(random_pet.site.id)
    latitude  = random_integer.latitude.result
    longitude = random_integer.longitude.result
  }
}
