### Storm Library for Terraform
# <!-- BEGIN_REPLACE -->SLT Repo Template<!-- END_REPLACE -->

<!-- BEGIN_REPLACE -->
A template to be used for Storm Library for Terraform repositories.
<!-- END_REPLACE -->

<!-- BEGIN_REPLACE
[![Check](https://github.com/stormreply/slt-member-example/actions/workflows/check.yaml/badge.svg)](https://github.com/stormreply/slt-member-example/actions/workflows/check.yaml)
[![Plan](https://github.com/stormreply/slt-member-example/actions/workflows/plan.yaml/badge.svg)](https://github.com/stormreply/slt-member-example/actions/workflows/plan.yaml)
[![Apply](https://github.com/stormreply/slt-member-example/actions/workflows/apply.yaml/badge.svg)](https://github.com/stormreply/slt-member-example/actions/workflows/apply.yaml)
[![Test](https://github.com/stormreply/slt-member-example/actions/workflows/test.yaml/badge.svg)](https://github.com/stormreply/slt-member-example/actions/workflows/test.yaml)
[![Destroy](https://github.com/stormreply/slt-member-example/actions/workflows/destroy.yaml/badge.svg)](https://github.com/stormreply/slt-member-example/actions/workflows/destroy.yaml)
END_REPLACE -->

This repository is a member of the SLT | Storm Library for Terraform,
a collection of Terraform modules for Amazon Web Services. The focus
of these modules, maintained in separate GitHub™ repositories, is on
building examples, demos and showcases on AWS. The audience of the
library is learners and presenters alike - people that want to know
or show how a certain service, pattern or solution looks like, or "feels".

[Learn more](https://github.com/stormreply/storm-library-for-terraform)

## Installation

This demo can be built using GitHub Actions. In order to do so

- [Install the Storm Library for Terraform](https://github.com/stormreply/storm-library-for-terraform/blob/main/docs/INSTALL-LIBRARY.md)
- [Deploy this member repository](https://github.com/stormreply/storm-library-for-terraform/blob/main/docs/DEPLOY-MEMBER.md)

Deployment of this member should take <!-- BEGIN_REPLACE --> _X_ <!-- END_REPLACE -->
minutes on GitHub resources.

## Architecture

![Architecture](assets/architecture.drawio.svg)

## Explore this demo

<!-- BEGIN_REPLACE -->
Follow these steps in order to explore this demo:

1. Provide a sequence of steps here that the user
   should follow in order to profit in the best way from this demo. In
   your description of steps, assume users have solid knowledge of the
   AWS Console, but not more.
1. ...
<!-- END_REPLACE -->

<details>
<summary><h2>Terraform Docs</h2></summary>

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6 |
| <a name="requirement_local"></a> [local](#requirement\_local) | >= 2 |
| <a name="requirement_random"></a> [random](#requirement\_random) | >= 3 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | >= 4 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6 |
| <a name="provider_local"></a> [local](#provider\_local) | >= 2 |
| <a name="provider_random"></a> [random](#provider\_random) | >= 3 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | >= 4 |

## Modules

| Name | Source | Version |
| ---- | ------ | ------- |
| <a name="module_app"></a> [app](#module\_app) | git::https://github.com/stormreply/ssm-managed-instance.git | n/a |
| <a name="module_db"></a> [db](#module\_db) | git::https://github.com/stormreply/ssm-managed-instance.git | n/a |
| <a name="module_discovery"></a> [discovery](#module\_discovery) | git::https://github.com/stormreply/ssm-managed-instance.git | n/a |
| <a name="module_site"></a> [site](#module\_site) | ./site | n/a |
| <a name="module_web"></a> [web](#module\_web) | git::https://github.com/stormreply/ssm-managed-instance.git | n/a |

## Resources

| Name | Type |
| ---- | ---- |
| [aws\_iam\_policy.read\_db\_secret](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws\_key\_pair.onprem](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/key_pair) | resource |
| [aws\_route.aws\_to\_onprem](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws\_route.onprem\_to\_aws](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws\_secretsmanager\_secret.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws\_secretsmanager\_secret.onprem\_ssh\_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret) | resource |
| [aws\_secretsmanager\_secret\_version.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws\_secretsmanager\_secret\_version.onprem\_ssh\_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/secretsmanager_secret_version) | resource |
| [aws\_security\_group.web](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws\_vpc\_peering\_connection.onprem\_aws](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection) | resource |
| [local\_file.discovery\_servers\_csv](https://registry.terraform.io/providers/hashicorp/local/latest/docs/resources/file) | resource |
| [random\_password.db](https://registry.terraform.io/providers/hashicorp/random/latest/docs/resources/password) | resource |
| [tls\_private\_key.onprem](https://registry.terraform.io/providers/hashicorp/tls/latest/docs/resources/private_key) | resource |
| [aws\_ami.ubuntu\_jammy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ami) | data source |
| [aws\_iam\_policy.amazon\_ssm\_managed\_instance\_core](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input__metadata"></a> [\_metadata](#input\_\_metadata) | Select metadata passed from GitHub Workflows | <pre>object({<br/>    actor      = string # Github actor (deployer) of the deployment<br/>    catalog_id = string # SLT catalog id of this module<br/>    deployment = string # slt-<catalod_id>-<repo>-<actor><br/>    ref        = string # Git reference of the deployment<br/>    ref_name   = string # Git ref_name (branch) of the deployment<br/>    repo       = string # GitHub short repository name (without owner) of the deployment<br/>    repository = string # GitHub full repository name (including owner) of the deployment<br/>    sha        = string # Git (full-length, 40 char) commit SHA of the deployment<br/>    short_name = string # slt-<catalog_id>-<actor><br/>    time       = string # Timestamp of the deployment<br/>  })</pre> | <pre>{<br/>  "actor": "",<br/>  "catalog_id": "",<br/>  "deployment": "",<br/>  "ref": "",<br/>  "ref_name": "",<br/>  "repo": "",<br/>  "repository": "",<br/>  "sha": "",<br/>  "short_name": "",<br/>  "time": ""<br/>}</pre> | no |
| <a name="input_petclinic_version"></a> [petclinic\_version](#input\_petclinic\_version) | Git tag of spring-petclinic/spring-framework-petclinic to deploy (v5.3.x = Java 8 / Spring 5) | `string` | `"v5.3.22"` | no |
| <a name="input_tomcat_version"></a> [tomcat\_version](#input\_tomcat\_version) | Apache Tomcat 9 version installed on the onprem app server (from archive.apache.org, runs on Java 8) | `string` | `"9.0.125"` | no |
| <a name="input_web_ingress_cidrs"></a> [web\_ingress\_cidrs](#input\_web\_ingress\_cidrs) | CIDRs allowed to reach the onprem web server on port 80 via its public IP.<br/>Empty by default; use the SSM port forwarding command from the outputs instead. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output__slt_config"></a> [\_slt\_config](#output\_\_slt\_config) | Map of SLT configuration |
| <a name="output__summary"></a> [\_summary](#output\_\_summary) | Key-value pairs to be published in the GITHUB\_STEP\_SUMMARY |
| <a name="output_artifact"></a> [artifact](#output\_artifact) | Artifact: server import file (servers.csv) for the AWS Transform discovery tool |
| <a name="output_db_secret_arn"></a> [db\_secret\_arn](#output\_db\_secret\_arn) | Secrets Manager secret with the PetClinic MySQL credentials |
| <a name="output_discovery_servers_csv"></a> [discovery\_servers\_csv](#output\_discovery\_servers\_csv) | Server import file for the AWS Transform discovery tool |
| <a name="output_discovery_tool"></a> [discovery\_tool](#output\_discovery\_tool) | How to use the AWS Transform discovery tool |
| <a name="output_onprem_servers"></a> [onprem\_servers](#output\_onprem\_servers) | Private IPs and instance ids of the onprem 3-tier application |
| <a name="output_petclinic_port_forwarding"></a> [petclinic\_port\_forwarding](#output\_petclinic\_port\_forwarding) | Open PetClinic on http://localhost:8080 via SSM port forwarding to the web server |
| <a name="output_vpc_peering_connection_id"></a> [vpc\_peering\_connection\_id](#output\_vpc\_peering\_connection\_id) | VPC peering connection between the onprem and aws VPCs |
<!-- END_TF_DOCS -->

</details>

## Credits

- <!-- BEGIN_REPLACE -->The Credits section is optional. But give credits
  where credit is due.<!-- END_REPLACE -->
