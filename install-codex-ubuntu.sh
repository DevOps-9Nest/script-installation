#!/usr/bin/env bash
set -euo pipefail

echo "==> Update package index"
sudo apt-get update

echo "==> Install base dependencies"
sudo apt-get install -y \
  curl \
  ca-certificates \
  gnupg \
  git \
  build-essential \
  bubblewrap

echo "==> Install Node.js 22 LTS from NodeSource"
if ! command -v node >/dev/null 2>&1 || ! node -v | grep -Eq '^v(20|22|23|24)\.'; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | sudo -E bash -
  sudo apt-get install -y nodejs
else
  echo "Node.js already installed: $(node -v)"
fi

echo "==> Show Node/npm version"
node -v
npm -v

echo "==> Remove old Codex binary if it exists and is not npm-managed"
if command -v codex >/dev/null 2>&1; then
  CODEX_PATH="$(command -v codex)"
  echo "Existing codex found at: $CODEX_PATH"
  echo "Existing version: $(codex --version || true)"

  # Only remove common manual/global binary locations if npm install would conflict
  if [ "$CODEX_PATH" = "/usr/local/bin/codex" ] || [ "$CODEX_PATH" = "/usr/bin/codex" ]; then
    echo "Renaming old codex binary to ${CODEX_PATH}.old"
    sudo mv "$CODEX_PATH" "${CODEX_PATH}.old.$(date +%Y%m%d%H%M%S)"
  fi
fi

echo "==> Install / update OpenAI Codex CLI"
sudo npm install -g @openai/codex@latest --force

echo "==> Verify Codex"
hash -r
which codex
codex --version

echo "==> Check bubblewrap"
which bwrap || true
bwrap --version || true

echo "==> Done"
echo "Run: codex"
