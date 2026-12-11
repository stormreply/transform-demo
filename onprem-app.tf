locals {
  onprem_instance_defaults = {
    region                 = local.sites.onprem.region
    ami                    = data.aws_ami.ubuntu_jammy.id
    subnet_id              = module.site["onprem"].subnet.id
    vpc_security_group_ids = [module.site["onprem"].security-group.id]
  }
}

# --- database tier: MySQL 8.0 ------------------------------------------------

module "db" {
  # checkov:skip=CKV_TF_1: "Ensure Terraform module sources use a commit hash"
  # checkov:skip=CKV_TF_2: "Ensure Terraform module sources use a tag with a version number"
  # tflint-ignore: terraform_module_pinned_source
  source                 = "git::https://github.com/stormreply/ssm-managed-instance.git"
  name                   = "${local._deployment}-onprem-db"
  region                 = local.onprem_instance_defaults.region
  ami                    = local.onprem_instance_defaults.ami
  subnet_id              = local.onprem_instance_defaults.subnet_id
  vpc_security_group_ids = local.onprem_instance_defaults.vpc_security_group_ids
  instance_type          = "t3.small"
  root_volume_size       = 20
  key_name               = aws_key_pair.onprem.key_name # used by the AWS Transform discovery tool (user ubuntu)
  policies               = [data.aws_iam_policy.amazon_ssm_managed_instance_core.arn, aws_iam_policy.read_db_secret.arn]
  user_data = templatefile("${path.module}/templates/db.sh.tftpl", {
    region     = local.sites.onprem.region
    secret_arn = aws_secretsmanager_secret.db.arn
  })
  dependencies = [jsonencode(module.site["onprem"].route-table)]
}

# --- application tier: Tomcat 9 on Java 8 with Spring PetClinic -----------

module "app" {
  # checkov:skip=CKV_TF_1: "Ensure Terraform module sources use a commit hash"
  # checkov:skip=CKV_TF_2: "Ensure Terraform module sources use a tag with a version number"
  # tflint-ignore: terraform_module_pinned_source
  source                 = "git::https://github.com/stormreply/ssm-managed-instance.git"
  name                   = "${local._deployment}-onprem-app"
  region                 = local.onprem_instance_defaults.region
  ami                    = local.onprem_instance_defaults.ami
  subnet_id              = local.onprem_instance_defaults.subnet_id
  vpc_security_group_ids = local.onprem_instance_defaults.vpc_security_group_ids
  instance_type          = "t3.medium" # the WAR is built with Maven on the instance
  root_volume_size       = 20
  key_name               = aws_key_pair.onprem.key_name # used by the AWS Transform discovery tool (user ubuntu)
  policies               = [data.aws_iam_policy.amazon_ssm_managed_instance_core.arn, aws_iam_policy.read_db_secret.arn]
  user_data = templatefile("${path.module}/templates/app.sh.tftpl", {
    region            = local.sites.onprem.region
    secret_arn        = aws_secretsmanager_secret.db.arn
    db_host           = module.db.instance.private_ip
    petclinic_version = var.petclinic_version
    tomcat_version    = var.tomcat_version
  })
  dependencies = [jsonencode(aws_secretsmanager_secret_version.db.version_id)]
}

# --- web tier: Apache httpd 2.4 as reverse proxy ------------------------------

resource "aws_security_group" "web" {
  # checkov:skip=CKV2_AWS_5: "Ensure that Security Groups are attached to another resource"
  region      = local.sites.onprem.region
  name        = "${local._deployment}-onprem-web"
  vpc_id      = module.site["onprem"].vpc.id
  description = "HTTP access to the onprem web server"

  dynamic "ingress" {
    for_each = length(var.web_ingress_cidrs) > 0 ? [1] : []
    content {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = var.web_ingress_cidrs
      description = "HTTP from allowed CIDRs"
    }
  }

  tags = {
    Name = "${local._deployment}-onprem-web"
  }
}

module "web" {
  # checkov:skip=CKV_TF_1: "Ensure Terraform module sources use a commit hash"
  # checkov:skip=CKV_TF_2: "Ensure Terraform module sources use a tag with a version number"
  # tflint-ignore: terraform_module_pinned_source
  source                 = "git::https://github.com/stormreply/ssm-managed-instance.git"
  name                   = "${local._deployment}-onprem-web"
  region                 = local.onprem_instance_defaults.region
  ami                    = local.onprem_instance_defaults.ami
  subnet_id              = local.onprem_instance_defaults.subnet_id
  vpc_security_group_ids = concat(local.onprem_instance_defaults.vpc_security_group_ids, [aws_security_group.web.id])
  instance_type          = "t3.small"
  root_volume_size       = 20
  key_name               = aws_key_pair.onprem.key_name # used by the AWS Transform discovery tool (user ubuntu)
  policies               = [data.aws_iam_policy.amazon_ssm_managed_instance_core.arn]
  user_data = templatefile("${path.module}/templates/web.sh.tftpl", {
    app_host = module.app.instance.private_ip
  })
  dependencies = [jsonencode(module.site["onprem"].route-table)]
}
