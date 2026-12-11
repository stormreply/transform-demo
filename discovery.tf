# --- SSH access for the AWS Transform discovery tool -------------------------
# The discovery tool collects OS data and network connections agentlessly via SSH.
# All onprem servers get this key pair for the default user "ubuntu", which has
# passwordless sudo (needed for process attribution of network connections).

resource "tls_private_key" "onprem" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "onprem" {
  region     = local.sites.onprem.region
  key_name   = "${local._deployment}-onprem"
  public_key = tls_private_key.onprem.public_key_openssh
}

# trivy:ignore:AVD-AWS-0098 (LOW): Secrets Manager secret is not encrypted with a customer managed key.
resource "aws_secretsmanager_secret" "onprem_ssh_key" {
  # checkov:skip=CKV_AWS_149: "Ensure that Secrets Manager secret is encrypted using KMS CMK"
  # checkov:skip=CKV2_AWS_57: "Ensure Secrets Manager secrets should have automatic rotation enabled"
  region                  = local.sites.onprem.region
  name                    = "${local._deployment}/onprem/ssh-private-key"
  description             = "Private SSH key (user ubuntu) of the onprem servers, to be entered in the AWS Transform discovery tool"
  recovery_window_in_days = 0
}

resource "aws_secretsmanager_secret_version" "onprem_ssh_key" {
  region        = local.sites.onprem.region
  secret_id     = aws_secretsmanager_secret.onprem_ssh_key.id
  secret_string = tls_private_key.onprem.private_key_pem
}

# --- AWS Transform discovery tool -----------------------------------------------

module "discovery" {
  # checkov:skip=CKV_TF_1: "Ensure Terraform module sources use a commit hash"
  # checkov:skip=CKV_TF_2: "Ensure Terraform module sources use a tag with a version number"
  # tflint-ignore: terraform_module_pinned_source
  source                 = "git::https://github.com/stormreply/ssm-managed-instance.git"
  name                   = "${local._deployment}-onprem-discovery"
  region                 = local.onprem_instance_defaults.region
  ami                    = local.onprem_instance_defaults.ami
  subnet_id              = local.onprem_instance_defaults.subnet_id
  vpc_security_group_ids = local.onprem_instance_defaults.vpc_security_group_ids
  instance_type          = "t3.xlarge" # documented minimum: 4 vCPU, 16 GB RAM
  root_volume_size       = 50
  policies               = [data.aws_iam_policy.amazon_ssm_managed_instance_core.arn]
  user_data              = file("${path.module}/templates/discovery.sh")
  dependencies           = [jsonencode(module.site["onprem"].route-table)]
}

locals {
  # column names are case-sensitive; oracle/sql_server credentials stay empty
  discovery_servers_csv = join("\n", concat(
    ["hostname_or_ip,os_credential_name,oracle_credential_name,sql_server_credential_name"],
    [for m in [module.web, module.app, module.db] : "${m.instance.private_ip},onprem-ubuntu,,"]
  ))
  discovery_servers_csv_file = "servers.csv"
}

# written to the working directory; the SLT apply workflow uploads the file named
# by the "artifact" output as GitHub workflow artifact
resource "local_file" "discovery_servers_csv" {
  filename        = "${path.module}/${local.discovery_servers_csv_file}"
  content         = "${local.discovery_servers_csv}\n"
  file_permission = "0644"
}
