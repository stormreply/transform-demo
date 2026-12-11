resource "aws_vpc_peering_connection" "onprem_aws" {
  region      = local.sites.onprem.region
  vpc_id      = module.site["onprem"].vpc.id
  peer_vpc_id = module.site["aws"].vpc.id
  auto_accept = true # same account, same region
  tags = {
    Name = "${local._deployment}-onprem-aws"
  }
}

resource "aws_route" "onprem_to_aws" {
  region                    = local.sites.onprem.region
  route_table_id            = module.site["onprem"].route-table.id
  destination_cidr_block    = local.sites.aws.cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.onprem_aws.id
}

resource "aws_route" "aws_to_onprem" {
  region                    = local.sites.aws.region
  route_table_id            = module.site["aws"].route-table.id
  destination_cidr_block    = local.sites.onprem.cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.onprem_aws.id
}
