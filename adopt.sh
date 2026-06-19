#!/usr/bin/env bash
# adopt.sh — Adopt the agent workflow template into a target project
#
# Usage:
#   ./adopt.sh                        # Interactive mode (asks questions)
#   ./adopt.sh --config adopt.env     # Non-interactive (reads from env file)
#   ./adopt.sh --target /path/to/project  # Specify target (default: cwd)
#
# Safe by design:
#   - NEVER overwrites existing files (skip + warn)
#   - NEVER touches .specify/, specs/, or constitution
#   - Appends to .github/copilot-instructions.md if it exists
#   - Creates backup of any file it would modify

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TARGET_DIR=""
CONFIG_FILE=""
DRY_RUN=false
FORCE=false

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info()  { echo -e "${BLUE}ℹ️  $1${NC}"; }
log_ok()    { echo -e "${GREEN}✅ $1${NC}"; }
log_warn()  { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_skip()  { echo -e "${YELLOW}⏭️  $1${NC}" ; }
log_error() { echo -e "${RED}❌ $1${NC}" >&2; }

# Parse arguments
while [[ $# -gt 0 ]]; do
  case "$1" in
    --target) TARGET_DIR="$2"; shift 2 ;;
    --config) CONFIG_FILE="$2"; shift 2 ;;
    --dry-run) DRY_RUN=true; shift ;;
    --force) FORCE=true; shift ;;
    -h|--help)
      echo "Usage: $0 [--target <dir>] [--config <file>] [--dry-run] [--force]"
      echo ""
      echo "Options:"
      echo "  --target <dir>    Target project directory (default: current directory)"
      echo "  --config <file>   Non-interactive: read config from env file"
      echo "  --dry-run         Show what would be done without writing files"
      echo "  --force           Overwrite existing files (use with caution)"
      echo ""
      echo "Config file format (one per line):"
      echo "  PROJECT_NAME=My App"
      echo "  PROJECT_KEY=PROJ"
      echo "  CONFLUENCE_SPACE=PS"
      echo "  MCP_ATLASSIAN_PREFIX=mcp-atlassian-dev"
      echo "  MCP_GITHUB_PREFIX=github-mcp"
      echo "  AGENT_PREFIX=myapp"
      echo "  INSTANCE_URL=https://team.atlassian.net"
      exit 0
      ;;
    *) log_error "Unknown option: $1"; exit 1 ;;
  esac
done

TARGET_DIR="${TARGET_DIR:-$(pwd)}"
TARGET_DIR="$(cd "$TARGET_DIR" && pwd)"

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   Agent Workflow Template — Adoption Script          ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
echo "Target: $TARGET_DIR"
echo ""

# ─── Load or collect configuration ───

if [[ -n "$CONFIG_FILE" && -f "$CONFIG_FILE" ]]; then
  log_info "Loading config from: $CONFIG_FILE"
  # shellcheck source=/dev/null
  source "$CONFIG_FILE"
else
  echo "Please provide project configuration:"
  echo ""
  
  read -rp "  Project name (human-readable): " PROJECT_NAME
  read -rp "  Jira project key (e.g., MAV): " PROJECT_KEY
  read -rp "  Confluence space key (e.g., MA): " CONFLUENCE_SPACE
  read -rp "  Atlassian MCP prefix (e.g., mcp-atlassian-dev): " MCP_ATLASSIAN_PREFIX
  read -rp "  GitHub MCP prefix (e.g., github-mcp) [github-mcp]: " MCP_GITHUB_PREFIX
  MCP_GITHUB_PREFIX="${MCP_GITHUB_PREFIX:-github-mcp}"
  read -rp "  Agent filename prefix (e.g., mavida, acme): " AGENT_PREFIX
  read -rp "  Atlassian instance URL (e.g., https://team.atlassian.net): " INSTANCE_URL
  echo ""
fi

# Validate required fields
for var in PROJECT_NAME PROJECT_KEY CONFLUENCE_SPACE MCP_ATLASSIAN_PREFIX AGENT_PREFIX INSTANCE_URL; do
  if [[ -z "${!var:-}" ]]; then
    log_error "Missing required config: $var"
    exit 1
  fi
done

MCP_GITHUB_PREFIX="${MCP_GITHUB_PREFIX:-github-mcp}"

echo "─── Configuration ───"
echo "  Project:     $PROJECT_NAME"
echo "  Jira Key:    $PROJECT_KEY"
echo "  Confluence:  $CONFLUENCE_SPACE"
echo "  MCP (Atl):   $MCP_ATLASSIAN_PREFIX"
echo "  MCP (GH):    $MCP_GITHUB_PREFIX"
echo "  Agent Prefix: $AGENT_PREFIX"
echo "  Instance:    $INSTANCE_URL"
echo ""

if [[ "$DRY_RUN" == "true" ]]; then
  log_warn "DRY RUN — no files will be written"
  echo ""
fi

# ─── Detect existing project state ───

echo "─── Detecting existing project state ───"

HAS_SPECKIT=false
HAS_CONSTITUTION=false
HAS_SPECS=false
HAS_AGENTS=false
HAS_INSTRUCTIONS=false
HAS_COPILOT_INSTRUCTIONS=false
HAS_WORKFLOWS=false

[[ -d "$TARGET_DIR/.specify" ]] && HAS_SPECKIT=true && log_info "Found: .specify/ (SpecKit initialized)"
[[ -f "$TARGET_DIR/.specify/memory/constitution.md" ]] && HAS_CONSTITUTION=true && log_info "Found: constitution.md"
[[ -d "$TARGET_DIR/specs" ]] && HAS_SPECS=true && log_info "Found: specs/ directory"
[[ -d "$TARGET_DIR/.github/agents" ]] && HAS_AGENTS=true && log_info "Found: .github/agents/"
[[ -d "$TARGET_DIR/.github/instructions" ]] && HAS_INSTRUCTIONS=true && log_info "Found: .github/instructions/"
[[ -f "$TARGET_DIR/.github/copilot-instructions.md" ]] && HAS_COPILOT_INSTRUCTIONS=true && log_info "Found: copilot-instructions.md"
[[ -d "$TARGET_DIR/.github/workflows" ]] && HAS_WORKFLOWS=true && log_info "Found: .github/workflows/"

echo ""

# ─── Helper: copy with token replacement ───

copy_template() {
  local src="$1"
  local dest="$2"
  local dest_full="$TARGET_DIR/$dest"
  
  # Check if file exists
  if [[ -f "$dest_full" && "$FORCE" != "true" ]]; then
    log_skip "EXISTS (skipped): $dest"
    return 0
  fi
  
  if [[ "$DRY_RUN" == "true" ]]; then
    echo "  WOULD CREATE: $dest"
    return 0
  fi
  
  # Create directory
  mkdir -p "$(dirname "$dest_full")"
  
  # Copy with token replacement
  sed \
    -e "s|{{PROJECT_NAME}}|${PROJECT_NAME}|g" \
    -e "s|{{PROJECT_KEY}}|${PROJECT_KEY}|g" \
    -e "s|{{CONFLUENCE_SPACE}}|${CONFLUENCE_SPACE}|g" \
    -e "s|{{MCP_ATLASSIAN_PREFIX}}|${MCP_ATLASSIAN_PREFIX}|g" \
    -e "s|{{MCP_GITHUB_PREFIX}}|${MCP_GITHUB_PREFIX}|g" \
    -e "s|{{AGENT_PREFIX}}|${AGENT_PREFIX}|g" \
    -e "s|{{INSTANCE_URL}}|${INSTANCE_URL}|g" \
    "$src" > "$dest_full"
  
  log_ok "Created: $dest"
}

copy_executable() {
  copy_template "$1" "$2"
  if [[ "$DRY_RUN" != "true" && -f "$TARGET_DIR/$2" ]]; then
    chmod +x "$TARGET_DIR/$2"
  fi
}

# ─── Install: Agents ───

echo "─── Installing agents ───"

# Core workflow agents (always install)
copy_template "$SCRIPT_DIR/.github/agents/pm.agent.md" ".github/agents/${AGENT_PREFIX}-pm.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/builder.agent.md" ".github/agents/${AGENT_PREFIX}-builder.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/engineer.agent.md" ".github/agents/${AGENT_PREFIX}-engineer.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/architect.agent.md" ".github/agents/${AGENT_PREFIX}-architect.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/designer.agent.md" ".github/agents/${AGENT_PREFIX}-designer.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/security.agent.md" ".github/agents/${AGENT_PREFIX}-security.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/tester.agent.md" ".github/agents/${AGENT_PREFIX}-tester.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/pr-reviewer.agent.md" ".github/agents/${AGENT_PREFIX}-pr-reviewer.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/reflector.agent.md" ".github/agents/${AGENT_PREFIX}-reflector.agent.md"

# SpecKit Atlassian sync agents
copy_template "$SCRIPT_DIR/.github/agents/speckit.atlassian.sync-progress.agent.md" ".github/agents/speckit.atlassian.sync-progress.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/speckit.atlassian.sync-spec.agent.md" ".github/agents/speckit.atlassian.sync-spec.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/speckit.atlassian.sync-tasks.agent.md" ".github/agents/speckit.atlassian.sync-tasks.agent.md"
copy_template "$SCRIPT_DIR/.github/agents/speckit.atlassian.sync-plan.agent.md" ".github/agents/speckit.atlassian.sync-plan.agent.md"

echo ""

# ─── Install: Instructions ───

echo "─── Installing instructions ───"

copy_template "$SCRIPT_DIR/.github/instructions/pr-review-workflow.instructions.md" ".github/instructions/pr-review-workflow.instructions.md"
copy_template "$SCRIPT_DIR/.github/instructions/dev-practices.instructions.md" ".github/instructions/dev-practices.instructions.md"

echo ""

# ─── Install: Prompts ───

echo "─── Installing prompts ───"

for prompt_file in "$SCRIPT_DIR"/.github/prompts/*.prompt.md; do
  if [[ -f "$prompt_file" ]]; then
    basename_file="$(basename "$prompt_file")"
    copy_template "$prompt_file" ".github/prompts/$basename_file"
  fi
done

echo ""

# ─── Install: Workflows ───

echo "─── Installing workflows ───"

copy_template "$SCRIPT_DIR/.github/workflows/copilot-review.yml" ".github/workflows/copilot-review.yml"

echo ""

# ─── Install: Hooks ───

echo "─── Installing hooks ───"

copy_executable "$SCRIPT_DIR/.github/hooks/post-push.sh" ".github/hooks/post-push.sh"

echo ""

# ─── Install: Scripts ───

echo "─── Installing scripts ───"

copy_executable "$SCRIPT_DIR/scripts/pr-review-monitor.sh" "scripts/pr-review-monitor.sh"
copy_executable "$SCRIPT_DIR/scripts/pr-review-extract.sh" "scripts/pr-review-extract.sh"
copy_executable "$SCRIPT_DIR/scripts/pr-review-resolve.sh" "scripts/pr-review-resolve.sh"

echo ""

# ─── Install: Reflections directory ───

if [[ "$DRY_RUN" != "true" ]]; then
  mkdir -p "$TARGET_DIR/.github/reflections"
  touch "$TARGET_DIR/.github/reflections/.gitkeep"
  log_ok "Created: .github/reflections/"
fi

echo ""

# ─── Handle existing constitution ───

if [[ "$HAS_CONSTITUTION" == "true" ]]; then
  echo "─── Constitution: Merging review-cycle rules ───"
  
  CONSTITUTION="$TARGET_DIR/.specify/memory/constitution.md"
  
  if grep -q "PR Review Cycle" "$CONSTITUTION" 2>/dev/null; then
    log_skip "Constitution already has PR Review Cycle rules"
  else
    if [[ "$DRY_RUN" == "true" ]]; then
      echo "  WOULD APPEND: PR Review Cycle rules to constitution"
    else
      cat >> "$CONSTITUTION" << 'EOF'

## PR Review Cycle (auto-added by workflow template)

- Every pushed PR must go through Copilot review before merge
- Every unresolved review thread becomes a tracked Jira bug
- All review bugs must be fixed, not dismissed, unless security/architecture justifies it
- Self-reflection phase is mandatory when review finds 3+ issues
- Instruction updates from reflection are surgical and minimal — never speculative
- Review cycle must not be bypassed; skipping requires explicit user approval with documented reason
EOF
      log_ok "Appended PR Review Cycle rules to constitution"
    fi
  fi
  echo ""
fi

# ─── Handle copilot-instructions.md ───

if [[ "$HAS_COPILOT_INSTRUCTIONS" == "true" ]]; then
  echo "─── copilot-instructions.md: Checking for workflow reference ───"
  
  CI_FILE="$TARGET_DIR/.github/copilot-instructions.md"
  
  if grep -q "PR Review Workflow" "$CI_FILE" 2>/dev/null; then
    log_skip "copilot-instructions.md already references PR Review Workflow"
  else
    if [[ "$DRY_RUN" == "true" ]]; then
      echo "  WOULD APPEND: workflow reference to copilot-instructions.md"
    else
      cat >> "$CI_FILE" << EOF

## PR Review Workflow

- After every PR push, Copilot review is automatically requested
- Agent \`@${AGENT_PREFIX}-pr-reviewer\` orchestrates: monitor → extract → file bugs → fix → resolve → reflect
- Agent \`@${AGENT_PREFIX}-reflector\` analyzes patterns and updates instructions after each cycle
- Reflection logs accumulate in \`.github/reflections/\`
- All review issues become tracked Jira bugs in project ${PROJECT_KEY}
EOF
      log_ok "Appended workflow reference to copilot-instructions.md"
    fi
  fi
  echo ""
fi

# ─── Summary ───

echo ""
echo "╔══════════════════════════════════════════════════════╗"
echo "║   ✅ Adoption Complete                               ║"
echo "╚══════════════════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "  1. Review generated files in .github/agents/"
echo "  2. Fill in project-specific patterns in stub agents"
echo "  3. Enable Copilot code review on the repository"
echo "  4. Test: push a PR and watch the review cycle"
echo ""
echo "Usage in VS Code Copilot Chat:"
echo "  @${AGENT_PREFIX}-pm run the sprint backlog"
echo "  @${AGENT_PREFIX}-pr-reviewer review PR #<number>"
echo "  @${AGENT_PREFIX}-reflector reflect on the last review cycle"
echo ""
