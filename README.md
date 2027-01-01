PowerShell setup command:
```Powershell
irm https://raw.githubusercontent.com/<your-user>/<your-repo>/main/setup-terminal.ps1 | iex
```

For pop-os / WSL / Desktop:
```bash
curl -fsSL https://raw.githubusercontent.com/<your-user>/<your-repo>/main/setup-terminal.sh | bash
```

For Proxmox pve / docker-host (SSH-only guard):
``curl -fsSL https://raw.githubusercontent.com/<your-user>/<your-repo>/main/setup-terminal.sh | bash -s -- --ssh-only`bash

```
