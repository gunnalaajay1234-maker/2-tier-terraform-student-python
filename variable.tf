variable "region" {
  default = "us-east-1"
}

variable "db_username" {
  default = "admin"
}

variable "db_password" {
  default = "Admin1234!" # In production, use a Secret Manager
}

variable "db_name" {
  default = "studentdb"
}