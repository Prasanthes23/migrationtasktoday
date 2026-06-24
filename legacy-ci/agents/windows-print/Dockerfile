# Legacy Windows PRINT agent — separate image (Piece 4 migration source)
FROM jenkins/inbound-agent:latest-jdk17

USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl python3 wine64 \
    && rm -rf /var/lib/apt/lists/*

USER jenkins
LABEL agent.role=print
LABEL agent.labels="windows print"
