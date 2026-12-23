locals {
  templates = {
    901 = { name = "template-debian-13", url = "https://cloud.debian.org/images/cloud/trixie/latest/debian-13-generic-amd64.raw", file_name = "debian-13-amd64.raw", pre_enrolled_keys = true }
    902 = { name = "template-talos-1.15.0", url = "https://factory.talos.dev/image/d30235af7822d8ab9218631278e8cf545cdccb30650607f2211e4f670489587f/v1.15.0/nocloud-amd64-secureboot.raw", file_name = "talos-1.15.0-amd64.raw", pre_enrolled_keys = false }
  }

  vms = {
    110 = { name = "prod-dns-01", ip = "192.168.1.10/24", size = "sm", template_id = 901 }
    111 = { name = "prod-dns-02", ip = "192.168.1.11/24", size = "sm", template_id = 901 }

    120 = { name = "prod-controlplane-01", ip = "192.168.1.20/24", size = "md", template_id = 902 }
    121 = { name = "prod-controlplane-02", ip = "192.168.1.21/24", size = "md", template_id = 902 }
    122 = { name = "prod-controlplane-03", ip = "192.168.1.22/24", size = "md", template_id = 902 }

    130 = { name = "prod-worker-01", ip = "192.168.1.30/24", size = "lg", template_id = 902 }
    131 = { name = "prod-worker-02", ip = "192.168.1.31/24", size = "lg", template_id = 902 }
  }

  sizes = {
    sm = { cores = 1, memory = 1024, disk = 32 }
    md = { cores = 4, memory = 4096, disk = 64 }
    lg = { cores = 8, memory = 8192, disk = 128 }
  }
}

module "template" {
  source   = "../../modules/template"
  for_each = local.templates

  vm_id     = each.key
  node_name = var.proxmox_node_name

  name = each.value.name

  image_url         = each.value.url
  image_file_name   = each.value.file_name
  pre_enrolled_keys = each.value.pre_enrolled_keys

  user_name      = var.vm_user_name
  ssh_public_key = var.ssh_public_key
}

module "vm" {
  source   = "../../modules/vm"
  for_each = local.vms

  vm_id     = each.key
  node_name = var.proxmox_node_name

  name        = each.value.name
  template_id = module.template[each.value.template_id].vm_id

  cores  = local.sizes[each.value.size].cores
  memory = local.sizes[each.value.size].memory
  disk   = local.sizes[each.value.size].disk

  ip      = each.value.ip
  gateway = var.gateway_ip

  user_name      = var.vm_user_name
  ssh_public_key = var.ssh_public_key
}
