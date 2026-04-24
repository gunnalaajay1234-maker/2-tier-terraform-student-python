output "public_ip" {
  value = aws_instance.web.public_ip
}

output "rds_hostname" {
  value = aws_db_instance.mysql.address
}