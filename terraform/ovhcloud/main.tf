# =============================================================================
# terraform/ovhcloud/main.tf — Servidor n8n en OVHcloud Public Cloud
# =============================================================================

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    ovh = {
      source  = "ovh/ovh"
      version = "~> 0.36"
    }
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 1.53"
    }
  }
}

provider "ovh" {
  endpoint = var.ovh_endpoint
  # OVH_APPLICATION_KEY, OVH_APPLICATION_SECRET, OVH_CONSUMER_KEY
}

provider "openstack" {
  # OS_AUTH_URL, OS_USERNAME, OS_PASSWORD, OS_TENANT_NAME, OS_REGION_NAME
}

# ── Data sources ──────────────────────────────────────────────────────────────

data "openstack_images_image_v2" "ubuntu" {
  name        = var.image_name
  most_recent = true
}

data "openstack_compute_flavor_v2" "n8n" {
  name = var.flavor_name
}

# ── Instancia ─────────────────────────────────────────────────────────────────

resource "openstack_compute_instance_v2" "n8n" {
  name      = "n8n-server-ovh"
  flavor_id = data.openstack_compute_flavor_v2.n8n.id
  image_id  = data.openstack_images_image_v2.ubuntu.id
  key_pair  = var.keypair_name
  metadata  = var.tags

  # Red pública
  network {
    name = "Ext-Net"
  }

  user_data = templatefile("${path.module}/../cloud-init.sh", {
    headscale_url      = var.headscale_url
    headscale_auth_key = var.headscale_auth_key
    node_name          = "n8n-server-ovh"
  })
}
