#!/usr/bin/env bash
# detect-tools.sh — sensor for the ship skill.
# Outputs JSON to stdout. Always exits 0.
# Re-run on every ship skill entry; never trust cached state.
#
# Usage:
#   ./scripts/detect-tools.sh                    # auto-detect project root (parent of scripts/)
#   PROJECT_ROOT=/path/to/proj ./scripts/detect-tools.sh

set -u
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Default project root: where the user is running the script from (their pwd).
# Falls back to parent of the script's directory only if pwd is unusable.
PROJECT_ROOT="${PROJECT_ROOT:-$(pwd)}"

# --- helpers ---------------------------------------------------------------
has_cmd() { command -v "$1" >/dev/null 2>&1 && echo true || echo false; }
has_env() { [ -n "${!1:-}" ] && echo true || echo false; }

mcp_figma() {
  if [ -n "${FIGMA_TOKEN:-}" ] || [ -f "$HOME/.config/figma-mcp/config.json" ]; then
    echo true
  else
    echo false
  fi
}
mcp_github() {
  if [ -n "${GITHUB_TOKEN:-}" ] || [ -n "${GH_TOKEN:-}" ] || [ -f "$HOME/.config/gh/hosts.yml" ]; then
    echo true
  else
    echo false
  fi
}
mcp_linear()    { has_env LINEAR_API_KEY; }
mcp_jira()      { has_env JIRA_API_TOKEN; }
mcp_notion()    { has_env NOTION_API_KEY; }
mcp_context7()  { has_env CONTEXT7_API_KEY; }
mcp_postman()   { has_env POSTMAN_API_KEY; }
mcp_bruno()     { has_cmd bru; }
mcp_actions()   { mcp_github; }   # GitHub Actions rides on GitHub MCP
mcp_docker()    { has_cmd docker; }
mcp_playwright() {
  if command -v playwright >/dev/null 2>&1 || command -v npx >/dev/null 2>&1; then
    echo true
  else
    echo false
  fi
}
mcp_pencil() {
  if find "$PROJECT_ROOT" -maxdepth 3 -name "*.pen" -print -quit 2>/dev/null | grep -q .; then
    echo true
  else
    echo false
  fi
}

is_git() {
  if [ -d "$PROJECT_ROOT/.git" ]; then echo true; else echo false; fi
}
has_package_json() {
  if [ -f "$PROJECT_ROOT/package.json" ]; then echo true; else echo false; fi
}
has_dockerfile() {
  if [ -f "$PROJECT_ROOT/Dockerfile" ] \
     || [ -f "$PROJECT_ROOT/docker-compose.yml" ] \
     || [ -f "$PROJECT_ROOT/docker-compose.yaml" ]; then
    echo true
  else
    echo false
  fi
}
has_github_workflows() {
  if [ -d "$PROJECT_ROOT/.github/workflows" ]; then echo true; else echo false; fi
}
has_ship_state() {
  if [ -f "$PROJECT_ROOT/.ship-state.json" ]; then echo true; else echo false; fi
}

# --- emit JSON -------------------------------------------------------------
# Use a fixed UTC timestamp; no $RANDOM to keep output diff-friendly.
TS="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

cat <<EOF
{
  "detected_at": "$TS",
  "project_root": "$PROJECT_ROOT",
  "is_git_repo": $(is_git),
  "mcps": {
    "figma": $(mcp_figma),
    "github": $(mcp_github),
    "linear": $(mcp_linear),
    "jira": $(mcp_jira),
    "notion": $(mcp_notion),
    "context7": $(mcp_context7),
    "postman": $(mcp_postman),
    "bruno": $(mcp_bruno),
    "github_actions": $(mcp_actions),
    "docker": $(mcp_docker),
    "playwright": $(mcp_playwright),
    "pencil": $(mcp_pencil)
  },
  "clis": {
    "gh": $(has_cmd gh),
    "docker": $(has_cmd docker),
    "kubectl": $(has_cmd kubectl),
    "vercel": $(has_cmd vercel),
    "netlify": $(has_cmd netlify),
    "playwright": $(has_cmd playwright),
    "tsc": $(has_cmd tsc),
    "node": $(has_cmd node),
    "python3": $(has_cmd python3)
  },
  "project": {
    "has_package_json": $(has_package_json),
    "has_dockerfile": $(has_dockerfile),
    "has_github_workflows": $(has_github_workflows),
    "has_ship_state": $(has_ship_state)
  }
}
EOF
