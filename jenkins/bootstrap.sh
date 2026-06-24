#!/bin/bash
# Install plugins on first boot, then start Jenkins (no custom image build).
set -euo pipefail

MARKER="/var/jenkins_home/.plugins-installed"

if [ ! -f "${MARKER}" ]; then
  echo ">>> First boot: installing plugins from plugins.txt ..."
  jenkins-plugin-cli --plugin-file /usr/share/jenkins/ref/plugins.txt
  touch "${MARKER}"
  echo ">>> Plugins installed."
fi

exec /usr/local/bin/jenkins.sh
