data "aws_ami" "ubuntu_jammy" {
  # Ubuntu 22.04 still ships openjdk-8, tomcat9 and mysql-server 8.0
  most_recent = true
  owners      = ["099720109477"] # Canonical
  region      = local.sites.onprem.region
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd*/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

data "aws_iam_policy" "amazon_ssm_managed_instance_core" {
  arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
