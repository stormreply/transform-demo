#!/bin/bash
# AWS Transform discovery tool, standalone Linux installation
# https://docs.aws.amazon.com/transform/latest/userguide/discovery-tool-deploy-linux.html
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

mkdir -p /opt/aws-transform-discovery
cd /opt/aws-transform-discovery
curl -fsSLO https://s3.us-east-1.amazonaws.com/atx.discovery.collector.bundle/releases/latest/AWS-Transform-discovery-tool.sh
chmod 755 AWS-Transform-discovery-tool.sh

# no unattended flag is documented; stdin is closed so a prompt fails instead of hanging
./AWS-Transform-discovery-tool.sh check < /dev/null || true
./AWS-Transform-discovery-tool.sh install --install-deps < /dev/null
./AWS-Transform-discovery-tool.sh start < /dev/null
./AWS-Transform-discovery-tool.sh status < /dev/null || true
