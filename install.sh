#!/usr/bin/env bash
# Installs or updates the fullstack-engineering skills & global rule for
# Google Antigravity, OpenAI Codex CLI, and Claude Code.
# Works with `curl -fsSL <url> | bash` or run locally from the repo folder.
#
# Optional environment variables:
#   AGY_SKILLS_REF     branch or tag to install (default: main)
#   AGY_SKILLS_TARGET  git checkout dir (default: ~/.gemini/config/plugins/fullstack-engineering)
#   AGY_SKILLS_AGENTS  comma-separated targets: all, antigravity, codex, claude (default: all)
#   AGY_SKILLS_COPY    set to 1 to copy skill folders instead of symlinking
set -euo pipefail

REPO="https://github.com/Rakhmatovdev/antigravity-skills.git"
REF="${AGY_SKILLS_REF:-main}"
TARGET="${AGY_SKILLS_TARGET:-${HOME}/.gemini/config/plugins/fullstack-engineering}"
AGENTS_RAW="${AGY_SKILLS_AGENTS:-all}"
USE_COPY="${AGY_SKILLS_COPY:-0}"

ENABLE_ALL=0
ENABLE_CODEX=0
ENABLE_CLAUDE=0

IFS=',' read -r -a AGENT_LIST <<< "${AGENTS_RAW}"
for raw in "${AGENT_LIST[@]}"; do
  agent="$(printf '%s' "${raw}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
  case "${agent}" in
    all) ENABLE_ALL=1; ENABLE_CODEX=1; ENABLE_CLAUDE=1 ;;
    codex) ENABLE_CODEX=1 ;;
    claude) ENABLE_CLAUDE=1 ;;
    antigravity|"") ;;
    *) echo "Warning: unknown target '${agent}' ignored." >&2 ;;
  esac
done

has_explicit_agent() {
  local want="$1"
  [ "${ENABLE_ALL}" -eq 0 ] || return 1
  for raw in "${AGENT_LIST[@]}"; do
    local agent
    agent="$(printf '%s' "${raw}" | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
    [ "${agent}" = "${want}" ] && return 0
  done
  return 1
}

sync_skills() {
  local src_dir="$1"
  local dest_root="$2"
  local backup_root="$3"
  local count=0
  mkdir -p "${dest_root}"

  for skill_path in "${src_dir}"/*; do
    if [ ! -d "${skill_path}" ] || [ ! -f "${skill_path}/SKILL.md" ]; then
      continue
    fi
    local name dest
    name="$(basename "${skill_path}")"
    dest="${dest_root}/${name}"

    if [ -L "${dest}" ]; then
      rm -f "${dest}"
    elif [ -e "${dest}" ]; then
      if [ "${USE_COPY}" = "1" ]; then
        rm -rf "${dest}"
      else
        mkdir -p "${backup_root}"
        local backup_path
        backup_path="${backup_root}/${name}.bak-$(date +%Y%m%d%H%M%S)"
        mv "${dest}" "${backup_path}"
        echo "Warning: existing non-linked skill moved to ${backup_path}" >&2
      fi
    fi

    if [ "${USE_COPY}" = "1" ]; then
      cp -R "${skill_path}" "${dest}"
    else
      ln -sfn "${skill_path}" "${dest}"
    fi
    count=$((count + 1))
  done
  printf '%s' "${count}"
}

update_managed_rule() {
  local src_file="$1"
  local dest_file="$2"
  mkdir -p "$(dirname "${dest_file}")"

  local start_marker="<!-- fullstack-engineering:start -->"
  local end_marker="<!-- fullstack-engineering:end -->"
  local tmp_file
  tmp_file="$(mktemp)"

  if [ -f "${dest_file}" ] && grep -qF "${start_marker}" "${dest_file}" && grep -qF "${end_marker}" "${dest_file}"; then
    awk -v start="${start_marker}" -v end="${end_marker}" -v src="${src_file}" '
      $0 == start {
        print start
        while ((getline line < src) > 0) print line
        close(src)
        skip = 1
        next
      }
      $0 == end {
        print end
        skip = 0
        next
      }
      !skip { print }
    ' "${dest_file}" > "${tmp_file}" || { rm -f "${tmp_file}"; return 1; }
  else
    {
      if [ -f "${dest_file}" ] && [ -s "${dest_file}" ]; then
        cat "${dest_file}"
        printf '\n\n'
      fi
      printf '%s\n' "${start_marker}"
      cat "${src_file}"
      printf '\n%s\n' "${end_marker}"
    } > "${tmp_file}" || { rm -f "${tmp_file}"; return 1; }
  fi

  mv "${tmp_file}" "${dest_file}"
}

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

SKILLS_SRC="${TARGET}/skills"
RULE_SRC="${TARGET}/rules/AGENTS.md"
MODE_LABEL="symlinked"
if [ "${USE_COPY}" = "1" ]; then
  MODE_LABEL="copied"
fi

echo "  [Antigravity] Active globally at: ${TARGET}"

if [ "${ENABLE_CODEX}" -eq 1 ]; then
  count="$(sync_skills "${SKILLS_SRC}" "${HOME}/.agents/skills" "${HOME}/.agents/.skill-backups")"
  echo "  [Codex / Open standard] ${count} skills ${MODE_LABEL} -> ${HOME}/.agents/skills"
  if [ -d "${HOME}/.codex" ] || has_explicit_agent codex; then
    update_managed_rule "${RULE_SRC}" "${HOME}/.codex/AGENTS.md"
    echo "  [Codex] Global rule synced -> ${HOME}/.codex/AGENTS.md"
  fi
fi

if [ "${ENABLE_CLAUDE}" -eq 1 ]; then
  if [ -d "${HOME}/.claude" ] || has_explicit_agent claude; then
    count="$(sync_skills "${SKILLS_SRC}" "${HOME}/.claude/skills" "${HOME}/.claude/.skill-backups")"
    update_managed_rule "${RULE_SRC}" "${HOME}/.claude/CLAUDE.md"
    echo "  [Claude Code] ${count} skills ${MODE_LABEL} -> ${HOME}/.claude/skills"
    echo "  [Claude Code] Global rule synced -> ${HOME}/.claude/CLAUDE.md"
  else
    echo "  [Claude Code] Skipped (~/.claude not found; set AGY_SKILLS_AGENTS=claude to force)"
  fi
fi

echo "Done! Restart any open Codex / Claude sessions to pick up new skills."
