variable "region" {
  default     = "ap-northeast-1"
  description = "AWS リージョン"
}

variable "vpc_cidr" {
  default     = "10.0.0.0/16"
  description = "VPC CIDR ブロック"
}

variable "public_subnet_cidr" {
  default     = "10.0.1.0/24"
  description = "パブリックサブネット CIDR"
}

variable "private_subnet_cidr" {
  default     = "10.0.2.0/24"
  description = "プライベートサブネット CIDR"
}

variable "instance_type" {
  default     = "m5.xlarge"
  description = "EC2 インスタンスタイプ"
}

# CentOS 7 AMI (東京リージョンの例)
variable "centos7_ami" {
  default     = "ami-0fd48c6031f8700df"
  description = "CentOS7 AMI ID"
}

variable "key_name" {
  default     = "centos7-key"
  description = "既存の AWS キーペア名を指定してください"
}

