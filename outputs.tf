output "onprem_servers" {
  description = "Private IPs and instance ids of the onprem 3-tier application"
  value = {
    web = { id = module.web.instance.id, private_ip = module.web.instance.private_ip, public_ip = module.web.instance.public_ip }
    app = { id = module.app.instance.id, private_ip = module.app.instance.private_ip }
    db  = { id = module.db.instance.id, private_ip = module.db.instance.private_ip }
  }
}

output "db_secret_arn" {
  description = "Secrets Manager secret with the PetClinic MySQL credentials"
  value       = aws_secretsmanager_secret.db.arn
}

output "petclinic_port_forwarding" {
  description = "Open PetClinic on http://localhost:8080 via SSM port forwarding to the web server"
  value       = "aws ssm start-session --region ${local.sites.onprem.region} --target ${module.web.instance.id} --document-name AWS-StartPortForwardingSession --parameters portNumber=80,localPortNumber=8080"
}

output "vpc_peering_connection_id" {
  description = "VPC peering connection between the onprem and aws VPCs"
  value       = aws_vpc_peering_connection.onprem_aws.id
}

output "discovery_tool" {
  description = "How to use the AWS Transform discovery tool"
  value = {
    instance_id     = module.discovery.instance.id
    port_forwarding = "aws ssm start-session --region ${local.sites.onprem.region} --target ${module.discovery.instance.id} --document-name AWS-StartPortForwardingSession --parameters portNumber=5000,localPortNumber=5000"
    ui              = "https://localhost:5000"
    credential      = "Name: onprem-ubuntu, user: ubuntu, SSH private key from the command below"
    get_ssh_key     = "aws secretsmanager get-secret-value --region ${local.sites.onprem.region} --secret-id ${aws_secretsmanager_secret.onprem_ssh_key.arn} --query SecretString --output text"
    install_log     = "/var/log/cloud-init-output.log on the discovery instance"
    stop_when_idle  = "aws ec2 stop-instances --region ${local.sites.onprem.region} --instance-ids ${module.discovery.instance.id}"
  }
}

output "discovery_servers_csv" {
  description = "Server import file for the AWS Transform discovery tool"
  value       = local.discovery_servers_csv
}
