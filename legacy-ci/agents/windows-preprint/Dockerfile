# Legacy Windows PREPRINT (ci) agent — separate image (Piece 4 migration source)
FROM jenkins/inbound-agent:latest-jdk17

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl zip unzip \
    && rm -rf /var/lib/apt/lists/*

USER jenkins
LABEL agent.role=preprint
LABEL agent.labels="windows preprint ci"
