# backend.tf — remote state в Yandex Object Storage (S3-совместимый API)
# Создайте бакет в консоли Yandex Cloud и статический ключ доступа.
# В GitLab CI задайте BACKEND_BUCKET, BACKEND_KEY, AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY.
# Локально: terraform init -reconfigure -backend-config=bucket=ИМЯ_БАКЕТА -backend-config=key=devops/terraform.tfstate

terraform {
  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    region                      = "ru-central1"
    bucket                      = "terraform-state-placeholder"
    key                         = "devops/terraform.tfstate"
    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_get_ec2_platforms       = true
    use_path_style               = true
  }
}
