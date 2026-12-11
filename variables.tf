variable "petclinic_version" {
  type        = string
  description = "Git tag of spring-petclinic/spring-framework-petclinic to deploy (v5.3.x = Java 8 / Spring 5)"
  default     = "v5.3.22"
}

variable "web_ingress_cidrs" {
  type        = list(string)
  description = <<-EOD
    CIDRs allowed to reach the onprem web server on port 80 via its public IP.
    Empty by default; use the SSM port forwarding command from the outputs instead.
  EOD
  default     = []
}

variable "tomcat_version" {
  type        = string
  description = "Apache Tomcat 9 version installed on the onprem app server (from archive.apache.org, runs on Java 8)"
  default     = "9.0.125"
}
