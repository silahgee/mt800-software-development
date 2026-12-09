#!/usr/bin/env bash

# cs - Fuzzy navigation for university modules
#
# Install/update:
#   bash scripts/croot.sh
#
# Usage:
#   cs
#   cs database
#   cs security
#   cs mobile

set -e

# --------------------------------------------------
# Detect user's default shell
# --------------------------------------------------

CURRENT_SHELL="${SHELL##*/}"

case "$CURRENT_SHELL" in
    bash)
        RC_FILE="$HOME/.bashrc"
        ;;
    zsh)
        RC_FILE="$HOME/.zshrc"
        ;;
    *)
        echo "Error: Unsupported shell: $CURRENT_SHELL"
        echo "Supported shells: Bash and Zsh."
        exit 1
        ;;
esac

# --------------------------------------------------
# University notes navigation function
# --------------------------------------------------

read -r -d '' CS_FUNCTION <<'EOF' || true
cs() {
    local root="$HOME/Projects/Academics/MT800"

    if ! command -v fzf >/dev/null 2>&1; then
        echo "Error: fzf is not installed."
        return 1
    fi

    if [[ ! -d "$root" ]]; then
        echo "Error: University notes directory not found: $root"
        return 1
    fi

    local selected

    selected=$(
        find "$root" \
            -mindepth 2 \
            -maxdepth 2 \
            -type d \
            -path "$root/Year*/*" \
            2>/dev/null |
        fzf --query="$*" \
            --select-1 \
            --exit-0 \
            --prompt="Find university module > "
    )

    if [[ -n "$selected" ]]; then
        cd "$selected" || return 1
        echo "Changed directory to: $selected"
    fi
}
EOF

# --------------------------------------------------
# Update shell configuration
# --------------------------------------------------

touch "$RC_FILE"

TEMP_FILE=$(mktemp)

awk '
    /^cs\(\)[[:space:]]*\{/ {
        skip = 1
    }

    skip && /^}/ {
        skip = 0
        next
    }

    !skip {
        print
    }
' "$RC_FILE" > "$TEMP_FILE"

{
    echo ""
    echo "# University module navigation"
    printf '%s\n' "$CS_FUNCTION"
} >> "$TEMP_FILE"

mv "$TEMP_FILE" "$RC_FILE"

echo "Successfully installed/updated cs!"
echo "Shell: $CURRENT_SHELL"
echo "Configuration: $RC_FILE"
echo ""
echo "Reload your configuration:"
echo "  source $RC_FILE"
