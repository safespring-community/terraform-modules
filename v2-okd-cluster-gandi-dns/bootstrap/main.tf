data "openstack_compute_flavor_v2" "bootstrap_flavor" {
  name = var.flavor_name
}

locals {
  boot_disk_size = length(regexall("^l.*", var.flavor_name)) > 0 ? 0 : 50
}

resource "openstack_compute_instance_v2" "bootstrap" {
  name            = "boot-${var.cluster_name}.${var.domain_name}"
  flavor_id       = data.openstack_compute_flavor_v2.bootstrap_flavor.id
  count           = var.instance_count
  image_id        = var.base_image_id
  security_groups = var.master_sg_names
  user_data = var.bootstrap_shim_ignition
  dynamic "block_device" {
    for_each = local.boot_disk_size > 0 ? [var.base_image_id] : []
    content {
      uuid                  = var.base_image_id
      source_type           = "image"
      volume_size           = local.boot_disk_size
      destination_type      = "volume"
      delete_on_termination = true
      boot_index            = 0
    }
  }

  network {
    name = var.network_name
  }

  metadata = {
    role             = "boot"
    cluster_name     = "${var.cluster_name}.${var.domain_name}"
  }
}
