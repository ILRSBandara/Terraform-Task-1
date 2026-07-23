output "instance_public_ips" {
  description = "Public IPs of the created VMs"
  value       = aws_instance.this[*].public_ip
}

output "instance_ids" {
  description = "IDs of the created VMs"
  value       = aws_instance.this[*].id
}

output "security_group_id" {
  description = "ID of the created security group"
  value       = aws_security_group.this.id
}

output "private_key_path" {
  description = "Path to the generated private SSH key (use this to SSH into the VMs)"
  value       = local_file.private_key.filename
}

output "ssh_command_example" {
  description = "Example SSH command for the first VM"
  value       = "ssh -i ${var.key_name}.pem ec2-user@${aws_instance.this[0].public_ip}"
}
