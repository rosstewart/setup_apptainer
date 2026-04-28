#!/bin/bash
# Onboarding script for devshell access. Run as the user being onboarded (not root).
set -e

if [ "$EUID" -eq 0 ]; then
    echo "Run this as your normal user, not root."
    exit 1
fi

PROFILE="$HOME/.bash_profile"
MARKER="# === devshell auto-enter (managed) ==="

if grep -qF "$MARKER" "$PROFILE" 2>/dev/null; then
    echo "Devshell hook already present in $PROFILE — nothing to do."
    exit 0
fi

# Backup existing bash_profile
[ -f "$PROFILE" ] && cp "$PROFILE" "$PROFILE.bak.$(date +%s)"

# Prepend the hook (preserve any existing content below)
TMP=$(mktemp)
cat > "$TMP" << 'EOF'
# === devshell auto-enter (managed) ===
if [ -n "$SSH_CONNECTION" ] && [ -z "$INSIDE_DEVSHELL" ]; then
    export INSIDE_DEVSHELL=1
    /data/containers/start-devshell-instance.sh >/dev/null 2>&1
    exec apptainer exec instance://devshell /bin/bash
fi
# === end devshell auto-enter ===

EOF

if [ -f "$PROFILE" ]; then
    cat "$PROFILE" >> "$TMP"
fi

mv "$TMP" "$PROFILE"
chmod 644 "$PROFILE"

# Start the instance now so the user doesn't have to wait on first VS Code connect
/data/containers/start-devshell-instance.sh

echo "Devshell setup complete."
echo "Test from your laptop with:  ssh -t $USER@thebigdiesel.khoury.northeastern.edu 'cat /etc/os-release | head -2'"
echo "Should print Ubuntu 22.04."
