FROM jenkins/inbound-agent:latest-jdk17

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    docker.io \
    git \
    curl \
    python3 \
    python3-pip \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --break-system-packages ruff black

# osv-scanner for vulnerability scanning
RUN curl -fsSL https://github.com/google/osv-scanner/releases/download/v1.9.0/osv-scanner_1.9.0_linux_amd64.tar.gz \
    | tar -xz -C /usr/local/bin osv-scanner

COPY entrypoint.sh /usr/local/bin/agent-entrypoint.sh
RUN chmod +x /usr/local/bin/agent-entrypoint.sh

USER jenkins
ENTRYPOINT ["/usr/local/bin/agent-entrypoint.sh"]
