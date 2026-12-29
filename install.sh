#!/usr/bin/env bash
set -euo pipefail

TARGET="${HOME}/.gemini/config/plugins/fullstack-engineering"

if [ -d "${TARGET}/.git" ]; then
  echo "Updating existing fullstack-engineering plugin..."
  git -C "${TARGET}" pull --ff-only
else
  rm -rf "${TARGET}"
  mkdir -p "$(dirname "${TARGET}")"
  echo "Installing fullstack-engineering global plugin..."
  git clone https://github.com/Rakhmatovdev/antigravity-skills.git "${TARGET}"
fi

echo "Done! Installed globally at: ${TARGET}"
