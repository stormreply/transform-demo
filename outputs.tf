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
    port_forwarding = "aws ssm start-session --region ${local.sites.onprem.region} --target ${module.discovery.instance.id} --document-name AWS-StartPortForwardingSession --parameters portNumber=5000,localPortNumber=15000"
    ui              = "https://127.0.0.1:15000"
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

locals {
  region = local.sites.onprem.region
  ssm_port_forward = {
    for name, m in { web = module.web, discovery = module.discovery } :
    name => "aws ssm start-session --region ${local.region} --target ${m.instance.id} --document-name AWS-StartPortForwardingSession"
  }
}

output "_summary" {
  description = "Key-value pairs to be published in the GITHUB_STEP_SUMMARY"
  value = {
    "Instructions" = ""

    # keys are sorted alphabetically in the summary, hence the step numbers
    "Step 1: Open the onprem PetClinic application" = <<-EOV
      # keep this session open, then browse to http://localhost:8080
      ${local.ssm_port_forward.web} \
        --parameters portNumber=80,localPortNumber=8080
    EOV

    "Step 2: Open a shell on the onprem servers" = <<-EOV
      # web  (Apache httpd 2.4, ${module.web.instance.private_ip})
      aws ssm start-session --region ${local.region} --target ${module.web.instance.id}
      # app  (Tomcat 9 / Java 8, ${module.app.instance.private_ip})
      aws ssm start-session --region ${local.region} --target ${module.app.instance.id}
      # db   (MySQL 8.0, ${module.db.instance.private_ip})
      aws ssm start-session --region ${local.region} --target ${module.db.instance.id}
      # discovery (AWS Transform discovery tool)
      aws ssm start-session --region ${local.region} --target ${module.discovery.instance.id}

      # on db: watch the traffic generator add a visit every minute
      sudo mysql petclinic -e "SELECT COUNT(*), MAX(id) FROM visits"
    EOV

    "Step 3: Open the AWS Transform Discovery tool" = <<-EOV
      # installation takes a few minutes after deployment; on the discovery
      # instance check: sudo tail -f /var/log/cloud-init-output.log
      # keep this session open, then browse to https://127.0.0.1:15000
      # (self-signed certificate)
      ${local.ssm_port_forward.discovery} \
        --parameters portNumber=5000,localPortNumber=15000

      # on first access, the Discovery tool asks you to set a login password;
      # there is no username, just this password for all future logins.
      # REMEMBER IT: there is no password recovery mechanism
    EOV

    "Step 4: Add the SSH credential in the Discovery tool" = <<-EOV
      # save the private key of user "ubuntu" (same key on web, app and db)
      aws secretsmanager get-secret-value \
        --region ${local.region} \
        --secret-id ${aws_secretsmanager_secret.onprem_ssh_key.name} \
        --query SecretString \
        --output text > onprem-ubuntu.pem

      # in the Discovery tool, add an SSH access credential under Configuration
      # -> OS access. Use
      #   Authentication type:        SSH Key
      #   Username:                   ubuntu
      #   SSH private key:            [the content of onprem-ubuntu.pem]
      #   Key passphrase:             [leave as-is; not set at the moment]
      #   Auto-connect:               [check the tooltip explanation]
      #   Credential name:            onprem-ubuntu
    EOV

    "Step 5: Import the onprem servers into the Discovery tool" = <<-EOV
      # import servers.csv in the Discovery tool: download it from the
      # artifacts of this workflow run, or save the lines below as servers.csv
      ${local.discovery_servers_csv}
    EOV

    "Step 6: Collect, export and upload to AWS Transform" = <<-EOV
      # let the Discovery tool collect for a few hours, so the dependencies
      # web -> app (8080) and app -> db (3306) are captured from live traffic;
      # then export the discovery data (ZIP) and upload it to your
      # AWS Transform workspace in ${local.region}
    EOV

    "Step 7: Stop the discovery instance when not needed" = <<-EOV
      # t3.xlarge; stopping keeps all collected data
      aws ec2 stop-instances --region ${local.region} --instance-ids ${module.discovery.instance.id}
      aws ec2 start-instances --region ${local.region} --instance-ids ${module.discovery.instance.id}
    EOV
  }
}

output "artifact" {
  description = "Artifact: server import file (servers.csv) for the AWS Transform discovery tool"
  value       = basename(local_file.discovery_servers_csv.filename) # plain file name: used as artifact name
}
