# pc-config

Automated, idempotent setup scripts for syncing my **Oh My Posh** terminal theme across Windows, WSL, Linux desktops, and homelab servers using a GitHub Gist with automatic local caching and offline fallback.

* **Repository:** `https://github.com/jlyons789/pc-config.git`
* **SSH Clone:** `git@github.com:jlyons789/pc-config.git`
* **Oh My Posh Theme Gist:** [`jl789_craver.omp.json`](https://gist.github.com/jlyons789/84706232f38edb6e71ac43da45f5f0d9)

---

## Quick Start

### Windows (`pwsh` + `cmd` via Clink)
Run this in **PowerShell** (`pwsh`) to install Oh My Posh & Clink (if missing), enable Clink autorun for CMD, and configure automatic Gist caching with local fallback:

```powershell
irm [https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.ps1](https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.ps1) | iex
```

Open a new **PowerShell** or **Command Prompt** tab (or run `. $PROFILE`) to apply.

---

### Linux / WSL / Desktop (`pop-os`, Ubuntu, WSL)
Always loads Oh My Posh in `~/.bashrc` with Gist auto-caching and offline fallback:

```bash
curl -fsSL [https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.sh](https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.sh) | bash
```

Reload with `source ~/.bashrc` (or open a new terminal).

---

### Headless Servers & Proxmox (`pve`, `docker-host`)
Pass `--ssh-only` so Oh My Posh only initializes when `$SSH_TTY` is set—keeping the Proxmox web UI console (`vncterm`/noVNC) clean without broken Nerd Font glyphs:

```bash
curl -fsSL [https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.sh](https://raw.githubusercontent.com/jlyons789/pc-config/main/setup-terminal.sh) | bash -s -- --ssh-only
```

Reload with `source ~/.bashrc`.

---

## How It Works

1. **Auto-Cache from Gist:** On shell startup, fetches the latest `jl789_craver.omp.json` from the raw GitHub Gist URL into `~/.config/oh-my-posh/jl789_craver.omp.json` with a 2-second timeout.
2. **Atomic Writes & Offline Fallback:** Downloads to a temporary `.tmp` file first and only replaces the cached theme on success. If GitHub is unreachable or you're offline, the `.tmp` file is discarded and Oh My Posh falls back to your last cached copy.
3. **Idempotent Updates:** Uses `# >>> oh-my-posh gist-cache >>>` / `# <<< oh-my-posh gist-cache <<<` markers in `$PROFILE` and `~/.bashrc` so re-running either script updates the block cleanly without duplicating lines.

---

## Requirements & Notes

* **Nerd Font:** Set your terminal profile font (Windows Terminal, Pop!_OS terminal, etc.) to a Nerd Font (e.g., `CaskaydiaCove Nerd Font` or `MesloLGS NF`) so Powerline and icon glyphs render properly.
* **WSL Per-User Distros:** WSL distributions are registered per Windows user account. If a distro was installed under an Admin account, export/import it to your regular user account with `wsl --export` and `wsl --import`.
