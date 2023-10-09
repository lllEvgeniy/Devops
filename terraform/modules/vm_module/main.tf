# main.tf — создание ВМ в Yandex Cloud

data "yandex_compute_image" "image" {
  family = var.image_family
}

resource "yandex_compute_instance" "vm" {
  name        = var.vm_name
  platform_id = "standard-v3"
  zone        = var.network.zone

  resources {
    cores  = var.resources.cores
    memory = var.resources.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.image.id
      size     = var.resources.disk_size
    }
  }

  network_interface {
    subnet_id = var.network.subnet_id
    nat       = var.network.nat
  }

  metadata = {
    user-data = <<-EOT
      #cloud-config
      datasource:
        Ec2:
          strict_id: false
      ssh_pwauth: no
      users:
        - name: ${var.auth.username}
          sudo: 'ALL=(ALL) NOPASSWD:ALL'
          shell: /bin/bash
          ssh_authorized_keys:
            - ${var.auth.public_ssh_key}
      EOT
  }
}
