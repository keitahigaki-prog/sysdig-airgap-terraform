output "bastion_public_ip" {
  description = "踏み台サーバの Public IP"
  value       = aws_instance.bastion.public_ip
}

output "target_private_ip" {
  description = "Airgap 対象サーバの Private IP"
  value       = aws_instance.target.private_ip
}

