variable "aws_region" {
  default = "ap-south-1"
}

variable "project_name" {
  default = "prod-three-tier"
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

variable "key_name" {
  description = "Existing EC2 key pair name"
  type        = string
}

variable "admin_cidr" {
  description = "Admin public IP CIDR for SSH. Example: 49.x.x.x/32"
  type        = string
  default     = "0.0.0.0/0"
}

variable "db_username" {
  default = "admin"
}

variable "db_password" {
  description = "RDS password"
  type        = string
  sensitive   = true
}

variable "db_name" {
  default = "prodmysqldb"
}

variable "instance_type" {
  default = "t3.micro"
}