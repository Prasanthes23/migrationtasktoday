# Consolidated Windows agent image — merges legacy "print" + "preprint (ci)" agents.
# Demo runs on Linux with Wine stub; production would be a Windows Server container on Nutanix.
#
# Labels (single pool): windows print preprint

FROM jenkins/inbound-agent:latest-jdk17

USER root

# Dependencies from legacy print agent Dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    python3 \
    wine64 \
    && rm -rf /var/lib/apt/lists/*

# Dependencies from legacy preprint (ci) agent Dockerfile
RUN apt-get update && apt-get install -y --no-install-recommends \
    zip \
    unzip \
    && rm -rf /var/lib/apt/lists/*

COPY simulate-windows-build.sh /usr/local/bin/simulate-windows-build.sh
RUN chmod +x /usr/local/bin/simulate-windows-build.sh

COPY entrypoint.sh /usr/local/bin/agent-entrypoint.sh
RUN chmod +x /usr/local/bin/agent-entrypoint.sh

USER jenkins
ENTRYPOINT ["/usr/local/bin/agent-entrypoint.sh"]
