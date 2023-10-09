# Нормализация SSH-ключа: если в переменной только base64 (без пробелов/типа) — подставляем "ssh-ed25519 "
locals {
  public_ssh_key_full = startswith(var.public_ssh_key, "ssh-") ? var.public_ssh_key : "ssh-ed25519 ${var.public_ssh_key}"
}

module "vm_1" {
  source = "git::https://github.com/EvgenijMihievich/terraform.git//vm_module?ref=main"

  vm_name = var.vm_1_name
  resources = {
    cores     = var.vm_1_cores
    memory    = var.vm_1_memory
    disk_size = var.vm_1_disk_size
  }
  network = {
    subnet_id = var.subnet_id
    zone      = var.yc_zone
    nat       = true
  }
  auth = {
    public_ssh_key = local.public_ssh_key_full
    username       = var.ssh_username
  }
}

module "vm_2" {
  source = "git::https://github.com/EvgenijMihievich/terraform.git//vm_module?ref=main"

  vm_name = var.vm_2_name
  resources = {
    cores     = var.vm_2_cores
    memory    = var.vm_2_memory
    disk_size = var.vm_2_disk_size
  }
  network = {
    subnet_id = var.subnet_id
    zone      = var.yc_zone
    nat       = true
  }
  auth = {
    public_ssh_key = local.public_ssh_key_full
    username       = var.ssh_username
  }
}
