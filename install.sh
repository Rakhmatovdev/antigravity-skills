#!/usr/bin/env bash
# Installs or updates the fullstack-engineering Antigravity plugin globally.
# Works with `curl -fsSL <url> | bash`. Optional environment variables:
#   AGY_SKILLS_REF     branch or tag to install (default: main)
#   AGY_SKILLS_TARGET  install directory (default: ~/.gemini/config/plugins/fullstack-engineering)
set -euo pipefail

REPO="https://github.com/Rakhmatovdev/antigravity-skills.git"
REF="${AGY_SKILLS_REF:-main}"
TARGET="${AGY_SKILLS_TARGET:-${HOME}/.gemini/config/plugins/fullstack-engineering}"

if ! command -v git >/dev/null 2>&1; then
  echo "Error: git is required. Install it and re-run." >&2
  exit 1
fi

if [ -d "${TARGET}/.git" ]; then
  echo "Updating fullstack-engineering (${REF}) in ${TARGET} ..."
  git -C "${TARGET}" fetch --quiet origin "${REF}"
  git -C "${TARGET}" checkout --quiet "${REF}"
  git -C "${TARGET}" pull --ff-only --quiet origin "${REF}"
else
  if [ -e "${TARGET}" ]; then
    BACKUP="${TARGET}.bak-$(date +%Y%m%d%H%M%S)"
    mv "${TARGET}" "${BACKUP}"
    echo "Warning: existing non-git folder moved to ${BACKUP}" >&2
  fi
  mkdir -p "$(dirname "${TARGET}")"
  echo "Installing fullstack-engineering (${REF}) into ${TARGET} ..."
  git clone --quiet --branch "${REF}" "${REPO}" "${TARGET}"
fi

echo "Done. Skills and rules are active globally from the next agent turn."
