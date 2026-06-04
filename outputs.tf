#12.output
output "my_web1_public_ip" {
  value = aws_instance.web1.public_ip
}
output "my_web1_private_ip" {
  value = aws_instance.web1.private_ip
}
output "my_db1_private_ip" {
  value = aws_instance.db1.private_ip
}
