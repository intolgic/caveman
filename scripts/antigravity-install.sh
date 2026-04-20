#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# caveman → Antigravity installer
#
# Installs caveman skills into any project so Antigravity
# picks them up via AGENTS.md / GEMINI.md @file references.
#
# Usage:
#   ./scripts/antigravity-install.sh /path/to/project
#   ./scripts/antigravity-install.sh /path/to/project --uninstall
#   ./scripts/antigravity-install.sh /path/to/project --no-gitignore
#
# Skills are DORMANT by default — user must say /caveman,
# /caveman-commit, /caveman-review, or /caveman:compress to activate.
# ──────────────────────────────────────────────────────────────

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# ── Resolve script location → caveman repo root ──────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAVEMAN_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DIST_DIR="$CAVEMAN_ROOT/dist/antigravity"

# ── Parse arguments ───────────────────────────────────────────
TARGET_DIR=""
UNINSTALL=false
ADD_GITIGNORE=true

usage() {
    echo -e "${BOLD}caveman → Antigravity installer${NC}"
    echo ""
    echo "Usage:"
    echo "  $0 <target-project-path> [options]"
    echo ""
    echo "Options:"
    echo "  --uninstall      Remove caveman skills from the target project"
    echo "  --no-gitignore   Don't add .caveman/ to .gitignore"
    echo "  --help           Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 ~/projects/my-app"
    echo "  $0 ~/projects/my-app --uninstall"
    echo "  $0 ~/projects/my-app --no-gitignore"
    exit 0
}

for arg in "$@"; do
    case "$arg" in
        --uninstall)  UNINSTALL=true ;;
        --no-gitignore) ADD_GITIGNORE=false ;;
        --help|-h)    usage ;;
        -*)           echo -e "${RED}Unknown option: $arg${NC}" >&2; exit 1 ;;
        *)            TARGET_DIR="$arg" ;;
    esac
done

if [ -z "$TARGET_DIR" ]; then
    echo -e "${RED}Error: No target project path provided.${NC}" >&2
    echo ""
    usage
fi

# Resolve to absolute path
TARGET_DIR="$(cd "$TARGET_DIR" 2>/dev/null && pwd)" || {
    echo -e "${RED}Error: Target directory does not exist: $TARGET_DIR${NC}" >&2
    exit 1
}

CAVEMAN_DIR="$TARGET_DIR/.caveman"
SKILLS_DIR="$CAVEMAN_DIR/skills"

# ── Skill files ───────────────────────────────────────────────
SKILLS=(
    "caveman.md"
    "caveman-commit.md"
    "caveman-review.md"
    "caveman-compress.md"
)

# The @file references that go into AGENTS.md / GEMINI.md
REFS=(
    "@./.caveman/skills/caveman.md"
    "@./.caveman/skills/caveman-commit.md"
    "@./.caveman/skills/caveman-review.md"
    "@./.caveman/skills/caveman-compress.md"
)

# ── Marker comments for idempotent insertion ──────────────────
MARKER_START="# >>> caveman skills"
MARKER_END="# <<< caveman skills"

# ── Uninstall ─────────────────────────────────────────────────
if [ "$UNINSTALL" = true ]; then
    echo -e "${CYAN}🪨 Uninstalling caveman from: ${BOLD}$TARGET_DIR${NC}"

    # Remove .caveman directory
    if [ -d "$CAVEMAN_DIR" ]; then
        rm -rf "$CAVEMAN_DIR"
        echo -e "  ${GREEN}✓${NC} Removed .caveman/"
    else
        echo -e "  ${YELLOW}⚠${NC} .caveman/ not found — skipping"
    fi

    # Remove caveman block from AGENTS.md and GEMINI.md
    for file in "AGENTS.md" "GEMINI.md"; do
        filepath="$TARGET_DIR/$file"
        if [ -f "$filepath" ]; then
            if grep -q "$MARKER_START" "$filepath" 2>/dev/null; then
                # Remove everything between markers (inclusive)
                sed -i.bak "/$MARKER_START/,/$MARKER_END/d" "$filepath"
                rm -f "$filepath.bak"

                # Remove file if it's now empty (only whitespace)
                if [ ! -s "$filepath" ] || ! grep -q '[^[:space:]]' "$filepath"; then
                    rm "$filepath"
                    echo -e "  ${GREEN}✓${NC} Removed $file (was empty after cleanup)"
                else
                    echo -e "  ${GREEN}✓${NC} Cleaned caveman references from $file"
                fi
            else
                echo -e "  ${YELLOW}⚠${NC} No caveman references in $file — skipping"
            fi
        fi
    done

    # Remove .caveman/ from .gitignore
    gitignore="$TARGET_DIR/.gitignore"
    if [ -f "$gitignore" ] && grep -q '^\.caveman/$' "$gitignore" 2>/dev/null; then
        sed -i.bak '/^\.caveman\/$/d' "$gitignore"
        rm -f "$gitignore.bak"
        echo -e "  ${GREEN}✓${NC} Removed .caveman/ from .gitignore"
    fi

    echo -e "${GREEN}${BOLD}🪨 Caveman uninstalled.${NC}"
    exit 0
fi

# ── Install ───────────────────────────────────────────────────
echo -e "${CYAN}🪨 Installing caveman skills into: ${BOLD}$TARGET_DIR${NC}"

# Verify dist files exist
if [ ! -d "$DIST_DIR" ]; then
    echo -e "${RED}Error: Distribution files not found at $DIST_DIR${NC}" >&2
    echo -e "${RED}Are you running this from the caveman repo?${NC}" >&2
    exit 1
fi

# 1. Create .caveman/skills/ directory
mkdir -p "$SKILLS_DIR"
echo -e "  ${GREEN}✓${NC} Created .caveman/skills/"

# 2. Copy skill files
for skill in "${SKILLS[@]}"; do
    src="$DIST_DIR/$skill"
    dst="$SKILLS_DIR/$skill"

    if [ ! -f "$src" ]; then
        echo -e "  ${YELLOW}⚠${NC} Skill not found: $skill — skipping"
        continue
    fi

    cp "$src" "$dst"
    echo -e "  ${GREEN}✓${NC} Copied $skill"
done

# 3. Insert @file references into AGENTS.md and GEMINI.md
insert_refs() {
    local file="$1"
    local filepath="$TARGET_DIR/$file"

    # Build the block to insert
    local block="$MARKER_START"
    for ref in "${REFS[@]}"; do
        block="$block"$'\n'"$ref"
    done
    block="$block"$'\n'"$MARKER_END"

    if [ -f "$filepath" ]; then
        # File exists — check if we already inserted
        if grep -q "$MARKER_START" "$filepath" 2>/dev/null; then
            # Idempotent update: delete old block with sed, then append fresh one
            sed -i.bak '/^# >>> caveman skills/,/^# <<< caveman skills/d' "$filepath"
            rm -f "$filepath.bak"
            # Remove trailing blank lines left by deletion
            sed -i.bak -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$filepath"
            rm -f "$filepath.bak"
            echo "" >> "$filepath"
            echo "$block" >> "$filepath"
            echo -e "  ${GREEN}✓${NC} Updated caveman references in $file"
        else
            # Append to existing file
            echo "" >> "$filepath"
            echo "$block" >> "$filepath"
            echo -e "  ${GREEN}✓${NC} Added caveman references to $file"
        fi
    else
        # Create new file
        echo "$block" > "$filepath"
        echo -e "  ${GREEN}✓${NC} Created $file with caveman references"
    fi
}

insert_refs "AGENTS.md"
insert_refs "GEMINI.md"

# 4. Add .caveman/ to .gitignore (optional)
if [ "$ADD_GITIGNORE" = true ]; then
    gitignore="$TARGET_DIR/.gitignore"
    if [ -f "$gitignore" ]; then
        if ! grep -q '^\.caveman/$' "$gitignore" 2>/dev/null; then
            echo "" >> "$gitignore"
            echo "# Caveman skills (installed via caveman/antigravity)" >> "$gitignore"
            echo ".caveman/" >> "$gitignore"
            echo -e "  ${GREEN}✓${NC} Added .caveman/ to .gitignore"
        else
            echo -e "  ${YELLOW}⚠${NC} .caveman/ already in .gitignore"
        fi
    else
        echo "# Caveman skills (installed via caveman/antigravity)" > "$gitignore"
        echo ".caveman/" >> "$gitignore"
        echo -e "  ${GREEN}✓${NC} Created .gitignore with .caveman/"
    fi
fi

# 5. Summary
echo ""
echo -e "${GREEN}${BOLD}🪨 Caveman installed successfully!${NC}"
echo ""
echo -e "${BOLD}Installed skills:${NC}"
echo -e "  • ${CYAN}caveman${NC}          — /caveman to activate terse mode"
echo -e "  • ${CYAN}caveman-commit${NC}   — /caveman-commit for terse commit messages"
echo -e "  • ${CYAN}caveman-review${NC}   — /caveman-review for one-line PR comments"
echo -e "  • ${CYAN}caveman-compress${NC} — /caveman:compress <file> to compress prose"
echo ""
echo -e "${BOLD}All skills are dormant until you activate them.${NC}"
echo -e "Open an Antigravity conversation in ${CYAN}$TARGET_DIR${NC} and say ${BOLD}/caveman${NC} to start."
echo ""
echo -e "${YELLOW}To uninstall:${NC} $0 $TARGET_DIR --uninstall"
