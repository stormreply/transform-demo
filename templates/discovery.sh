#!/bin/bash
# AWS Transform discovery tool, standalone Linux installation
# https://docs.aws.amazon.com/transform/latest/userguide/discovery-tool-deploy-linux.html
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive

# The installer runs the service as the user who invoked it via sudo (SUDO_USER) and
# keeps its data in that user's ~/.local/share/DiscoveryTool. It refuses to install for
# root, which is who runs user data. So create a dedicated service user and pass it on.
SERVICE_USER=atx-discovery
id "$SERVICE_USER" > /dev/null 2>&1 || useradd --create-home --shell /usr/sbin/nologin "$SERVICE_USER"

mkdir -p /opt/aws-transform-discovery
cd /opt/aws-transform-discovery
curl -fsSLO https://s3.us-east-1.amazonaws.com/atx.discovery.collector.bundle/releases/latest/AWS-Transform-discovery-tool.sh
chmod 755 AWS-Transform-discovery-tool.sh

# no unattended flag is documented; stdin is closed so a prompt fails instead of hanging
export SUDO_USER="$SERVICE_USER"
./AWS-Transform-discovery-tool.sh check < /dev/null || true
./AWS-Transform-discovery-tool.sh install --install-deps < /dev/null
./AWS-Transform-discovery-tool.sh start < /dev/null
./AWS-Transform-discovery-tool.sh status < /dev/null || true
