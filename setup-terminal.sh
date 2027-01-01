#!/usr/bin/env bash
# setup-terminal.sh
# Usage:
#   ./setup-terminal.sh             (desktop / Pop!_OS / WSL - always load oh-my-posh)
#   ./setup-terminal.sh --ssh-only  (Proxmox / servers - only load inside SSH sessions)

set -e

OMP_GIST="https://gist.githubusercontent.com/jlyons789/84706232f38edb6e71ac43da45f5f0d9/raw"
OMP_DIR="$HOME/.config/oh-my-posh"
OMP_THEME="$OMP_DIR/jl789_craver.omp.json"
SSH_ONLY=false

if [[ "${1:-}" == "--ssh-only" ]]; then
  SSH_ONLY=true
fi

echo "==> Setting up Linux Terminal Oh My Posh (Gist + Local Cache)..."

# 1. Ensure curl and unzip are installed (Debian/Ubuntu/Pop!_OS)
if command -v apt >/dev/null 2>&1; then
  MISSING=()
  command -v curl >/dev/null 2>&1 || MISSING+=(curl)
  command -v unzip >/dev/null 2>&1 || MISSING+=(unzip)
  if [ ${#MISSING[@]} -gt 0 ]; then
    echo "Installing missing packages: ${MISSING[*]}"
    if [ "$(id -u)" -eq 0 ]; then
      apt update && apt install -y "${MISSING[@]}"
    else
      sudo apt update && sudo apt install -y "${MISSING[@]}"
    fi
  fi
fi

# 2. Install Oh My Posh if missing
export PATH="$PATH:$HOME/.local/bin"
if ! command -v oh-my-posh >/dev/null 2>&1; then
  echo "Installing Oh My Posh..."
  curl -s https://ohmyposh.dev/install.sh | bash -s
else
  echo "Oh My Posh already installed."
fi

# 3. Create theme directory & pull initial cache
mkdir -p "$OMP_DIR"
curl -fsSL --max-time 5 "$OMP_GIST" -o "${OMP_THEME}.tmp" 2>/dev/null \
  && mv "${OMP_THEME}.tmp" "$OMP_THEME" \
  || { rm -f "${OMP_THEME}.tmp"; echo "Warning: Could not reach Gist now; using existing cache if present."; }

# 4. Prepare idempotent ~/.bashrc block
MARKER_START="# >>> oh-my-posh gist-cache >>>"
MARKER_END="# <<< oh-my-posh gist-cache <<<"

if [ "$SSH_ONLY" = true ]; then
  read -r -d '' BLOCK << EOF || true
$MARKER_START
export PATH="\$PATH:\$HOME/.local/bin"
if [ -n "\$SSH_TTY" ]; then
  OMP_THEME="\$HOME/.config/oh-my-posh/jl789_craver.omp.json"
  OMP_GIST="$OMP_GIST"
  mkdir -p "\$(dirname "\$OMP_THEME")"
  curl -fsSL --max-time 2 "\$OMP_GIST" -o "\${OMP_THEME}.tmp" 2>/dev/null && mv "\${OMP_THEME}.tmp" "\$OMP_THEME" || rm -f "\${OMP_THEME}.tmp"
  eval "\$(oh-my-posh init bash --config "\$OMP_THEME")"
fi
$MARKER_END
EOF
else
  read -r -d '' BLOCK << EOF || true
$MARKER_START
export PATH="\$PATH:\$HOME/.local/bin"
OMP_THEME="\$HOME/.config/oh-my-posh/jl789_craver.omp.json"
OMP_GIST="$OMP_GIST"
mkdir -p "\$(dirname "\$OMP_THEME")"
curl -fsSL --max-time 2 "\$OMP_GIST" -o "\${OMP_THEME}.tmp" 2>/dev/null && mv "\${OMP_THEME}.tmp" "\$OMP_THEME" || rm -f "\${OMP_THEME}.tmp"
eval "\$(oh-my-posh init bash --config "\$OMP_THEME")"
$MARKER_END
EOF
fi

# Remove any old managed block before appending the new one
touch "$HOME/.bashrc"
sed -i "/$MARKER_START/,/$MARKER_END/d" "$HOME/.bashrc"
printf "\n%s\n" "$BLOCK" >> "$HOME/.bashrc"

echo "Done! Run 'source ~/.bashrc' (or open a new terminal) to apply."

# Install CaskaydiaCove Nerd Font Mono on local Linux desktops (skip on --ssh-only and WSL)
if [ "$SSH_ONLY" = false ] && ! grep -qi microsoft /proc/version 2>/dev/null; then
  FONT_DIR="$HOME/.local/share/fonts"
  if ! fc-list 2>/dev/null | grep -qi "CaskaydiaCove Nerd Font Mono"; then
    echo "Installing CaskaydiaCove Nerd Font Mono..."
    mkdir -p "$FONT_DIR"
    TMP_ZIP="$(mktemp /tmp/CascadiaCode.XXXXXX.zip)"
    if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/CascadiaCode.zip" -o "$TMP_ZIP"; then
      unzip -qo "$TMP_ZIP" "CaskaydiaCoveNerdFontMono-*.ttf" -d "$FONT_DIR"
      rm -f "$TMP_ZIP"
      fc-cache -fv "$FONT_DIR" >/dev/null 2>&1 || true
      echo "Installed CaskaydiaCove Nerd Font Mono."
    else
      rm -f "$TMP_ZIP"
      echo "Warning: Could not download CaskaydiaCove Nerd Font Mono."
    fi
  else
    echo "CaskaydiaCove Nerd Font Mono is already installed."
  fi
fi