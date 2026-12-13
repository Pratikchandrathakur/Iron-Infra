output "public_ip" {
  description = "Elastic IP of the VPS."
  value       = aws_eip.vps.public_ip
}

output "instance_id" {
  description = "Instance ID. Connect with: aws ssm start-session --target <instance_id>"
  value       = aws_instance.vps.id
}

output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}
