resource "random_password" "db" {
  length  = 24
  special = false # keeps shell/JDBC handling in user data simple
}

# trivy:ignore:AVD-AWS-0098 (LOW): Secrets Manager secret is not encrypted with a customer managed key.
resource "aws_secretsmanager_secret" "db" {
  # checkov:skip=CKV_AWS_149: "Ensure that Secrets Manager secret is encrypted using KMS CMK"
  # checkov:skip=CKV2_AWS_57: "Ensure Secrets Manager secrets should have automatic rotation enabled"
  region                  = local.sites.onprem.region
  name                    = "${local._deployment}/onprem/petclinic-db"
  description             = "Credentials of the onprem PetClinic MySQL database"
  recovery_window_in_days = 0 # allow immediate re-deployments of the demo
}

resource "aws_secretsmanager_secret_version" "db" {
  region    = local.sites.onprem.region
  secret_id = aws_secretsmanager_secret.db.id
  secret_string = jsonencode({
    engine   = "mysql"
    host     = module.db.instance.private_ip
    port     = 3306
    dbname   = "petclinic"
    username = "petclinic"
    password = random_password.db.result
  })
}

resource "aws_iam_policy" "read_db_secret" {
  name        = "${local._deployment}-read-db-secret"
  description = "Read the onprem PetClinic database secret"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["secretsmanager:GetSecretValue"]
      Resource = aws_secretsmanager_secret.db.arn
    }]
  })
}
