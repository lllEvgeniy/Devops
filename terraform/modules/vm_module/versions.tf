# versions.tf — провайдер для модуля (явный источник)
terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.98"
    }
  }
}
