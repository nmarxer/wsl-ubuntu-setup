# WSL Ubuntu Development Environment Setup

[![CI](https://github.com/nmarxer/wsl-ubuntu-setup/actions/workflows/test.yml/badge.svg)](https://github.com/nmarxer/wsl-ubuntu-setup/actions/workflows/test.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![WSL2](https://img.shields.io/badge/WSL2-Ubuntu%2022.04%2F24.04-orange)](https://docs.microsoft.com/en-us/windows/wsl/)

One-click WSL2 development environment with modern shell, language runtimes, and Windows integration.

## Quick Start

### Fresh Windows PC (One Command!)

Run in **PowerShell as Administrator**:

```powershell
irm https://raw.githubusercontent.com/nmarxer/wsl-ubuntu-setup/main/scripts/Bootstrap-DevEnvironment.ps1 -OutFile $env:TEMP\bootstrap.ps1; & $env:TEMP\bootstrap.ps1
```

This single command installs everything: WSL2, Ubuntu, shell setup, Windows SSH, and Tailscale.

With custom config:

```powershell
irm https://raw.githubusercontent.com/nmarxer/wsl-ubuntu-setup/main/scripts/Bootstrap-DevEnvironment.ps1 -OutFile $env:TEMP\bootstrap.ps1; & $env:TEMP\bootstrap.ps1 -UserFullName "Your Name" -UserEmail "you@example.com"
```

---

### Already Have WSL? (Run in Ubuntu)

**Option 1: Clone from GitHub**

```bash
git clone https://github.com/nmarxer/wsl-ubuntu-setup.git
cd wsl-ubuntu-setup
./wsl_ubuntu_setup.sh --full
```

**Option 2: One-liner with curl**

```bash
curl -fsSL https://raw.githubusercontent.com/nmarxer/wsl-ubuntu-setup/main/wsl_ubuntu_setup.sh -o wsl_ubuntu_setup.sh && chmod +x wsl_ubuntu_setup.sh && ./wsl_ubuntu_setup.sh --full
```

**Option 3: With Custom Configuration**

```bash
git clone https://github.com/nmarxer/wsl-ubuntu-setup.git
cd wsl-ubuntu-setup
USER_FULLNAME="Your Name" USER_EMAIL="you@example.com" ./wsl_ubuntu_setup.sh --full
```

## Features

| Category | Tools Installed |
|----------|-----------------|
| **Shell** | Zsh, Oh My Posh (Catppuccin theme), zsh-autosuggestions, zsh-syntax-highlighting |
| **CLI Tools** | eza, bat, fd, ripgrep, fzf, zoxide, btop, ncdu, tldr, lazygit, lazydocker, atuin, delta |
| **Languages** | Python (pyenv + Poetry + uv), Node.js (nvm + pnpm + Bun), Go, Rust, PowerShell 7 |
| **Containers** | Docker Desktop integration, kubectl, helm, k9s |
| **Dev Tools** | Git (GPG signing), GitHub CLI, GitLab CLI, Claude Code, tmux (TPM) |
| **Security** | SSH keys (ed25519), GPG keys, nftables firewall |
| **Testing** | SIPp, k6, vegeta |

## Uninstall / Reset for Testing

Remove everything for a clean slate (PowerShell as Admin):

```powershell
irm https://raw.githubusercontent.com/nmarxer/wsl-ubuntu-setup/main/scripts/Uninstall-DevEnvironment.ps1 -OutFile $env:TEMP\uninstall.ps1; & $env:TEMP\uninstall.ps1
```

This removes (in order): Tailscale → Windows SSH → SSH keys → WSL distros → WSL feature

| Flag | Effect |
|------|--------|
| `-KeepTailscale` | Keep Tailscale installed |
| `-KeepSSH` | Keep Windows OpenSSH Server |
| `-KeepWSL` | Only remove distros, keep WSL feature |
| `-Force` | Skip confirmation prompts |

## Prerequisites

- Windows 10 (19041+) or Windows 11
- WSL2 with Ubuntu 22.04 or 24.04
- Internet connection
- ~25GB free disk space

### Quick WSL2 Setup (Windows)

```powershell
# Run in PowerShell as Administrator
wsl --install -d Ubuntu-24.04
```

## Usage

| Command | Description |
|---------|-------------|
| `./wsl_ubuntu_setup.sh --full` | Complete non-interactive installation |
| `./wsl_ubuntu_setup.sh` | Interactive menu with options |
| `./wsl_ubuntu_setup.sh --check` | Verify WSL prerequisites only |
| `./wsl_ubuntu_setup.sh --verify` | Verify installation health |
| `./wsl_ubuntu_setup.sh --test` | Run BATS from a checkout and return its exit status |
| `./wsl_ubuntu_setup.sh --help` | Show all options |

### Interactive Menu Options

```
1)  Full installation (recommended)
2)  Check WSL prerequisites only
3)  Enable systemd (requires restart)
4)  Interactive installation (by section)
5)  Resume interrupted installation
6)  Windows integration guide
7)  View installation log
8)  Reset checkpoints
q)  Quit
```

## Configuration

### Environment Variables

Set before running the script:

```bash
# Required for Git/SSH configuration
export USER_FULLNAME="Your Full Name"
export USER_EMAIL="your.email@example.com"
export USER_GITHUB="your-github-username"
export USER_GITLAB="your-gitlab-username"

# Optional: Non-interactive mode
export SUDO_PASSWORD="yourpassword"

# Optional: Corporate GitLab
export COMPANY_GITLAB="gitlab.company.com"

# Optional: Jumphost for SSH
export COMPANY_JUMPHOST="user@jumphost.company.com"

# Optional: Custom repos to clone
export REPO_LIST="project1:git@github.com:user/repo.git:~/projects/repo"

# Optional: Skip specific steps
export SKIP_SSH_VALIDATE=1    # Skip SSH key validation
export SKIP_GPG_SETUP=1       # Skip GPG key setup
export DOCKER_CHOICE=1        # 1=Docker Desktop, 2=Docker CE, 3=Skip
```

Use one line for `REPO_LIST`. Separate entries with commas. The full installation rejects line breaks before it processes any entry.

## Post-Install Checklist

After installation completes:

- [ ] **Restart WSL**: Run `wsl --shutdown` from PowerShell, then reopen Ubuntu
- [ ] **Set terminal font**: Windows Terminal → Settings → Ubuntu → Font face → JetBrainsMono Nerd Font
- [ ] **Authenticate GitHub CLI**: Run `gh auth login`
- [ ] **Authenticate GitLab CLI**: Run `glab auth login`
- [ ] **Authenticate Tailscale**: Run `sudo tailscale up` (WSL) and `tailscale up` (Windows)
- [ ] **Install tmux plugins**: Start tmux, press `Ctrl+B` then `I`
- [ ] **VS Code**: Install "Remote - WSL" extension
- [ ] **Docker Desktop**: Enable WSL integration in Docker Desktop settings

## Directory Structure

```
wsl-ubuntu-setup/
├── wsl_ubuntu_setup.sh              # Main setup script (2700+ lines)
├── dotfiles/                        # Configuration files
│   ├── zshrc                        # Main Zsh config
│   ├── zshrc.d/                     # Modular Zsh configs
│   │   ├── aliases.zsh              # Modern CLI aliases
│   │   ├── functions.zsh            # Utility functions
│   │   ├── personal.zsh             # Personal shortcuts
│   │   └── tmux.zsh                 # Tmux auto-start
│   ├── ohmyposh/
│   │   └── catppuccin_mocha.omp.json  # Oh My Posh theme
│   ├── tmux.conf                    # Tmux configuration
│   └── Microsoft.PowerShell_profile.ps1  # PowerShell profile
├── tests/                           # BATS test suite
│   ├── test_helpers.bats
│   ├── test_dotfiles.bats
│   ├── test_integration.bats
│   ├── test_setup.bats
│   └── test_security.bats
├── .github/workflows/
│   └── test.yml                     # CI pipeline
├── README.md                        # This file
├── CLAUDE.md                        # AI assistant context
└── FRESH_INSTALL_GUIDE.md           # Detailed installation guide
```

## Customization

### Adding Custom Aliases

Edit `dotfiles/zshrc.d/personal.zsh`:

```bash
# Add your custom aliases
alias myproject='cd ~/projects/myproject'
alias deploy='./scripts/deploy.sh'
```

### Modifying Shell Prompt

Edit `dotfiles/ohmyposh/catppuccin_mocha.omp.json` to customize the theme.

### Adding Custom Functions

Edit `dotfiles/zshrc.d/functions.zsh`:

```bash
myfunction() {
    # Your function here
}
```

## Troubleshooting

### "systemd not enabled" Warning

Run the script to configure `/etc/wsl.conf`, then restart WSL:

```powershell
# From PowerShell
wsl --shutdown
# Then reopen Ubuntu
```

### SSH Key Not Working

1. Verify key was added to GitHub/GitLab
2. Test connection: `ssh -T git@github.com`
3. Check SSH agent: `ssh-add -l`

### Fonts Not Displaying Correctly

1. Download [JetBrainsMono Nerd Font](https://www.nerdfonts.com/font-downloads)
2. Install on Windows (right-click → Install for all users)
3. Configure Windows Terminal:
   - Settings → Profiles → Ubuntu → Appearance → Font face → JetBrainsMono Nerd Font

### Permission Denied Errors

```bash
# Reset checkpoints and retry
./wsl_ubuntu_setup.sh
# Select option 8 (Reset checkpoints)
# Then option 1 (Full installation)
```

### View Installation Logs

```bash
./wsl_ubuntu_setup.sh
# Select option 7 (View installation log)

# Or directly:
cat ~/.wsl_ubuntu_setup_logs/setup_*.log | tail -100
```

### Verify Installation

```bash
./wsl_ubuntu_setup.sh --verify
```

## Idempotency

The script uses a checkpoint system. Running it multiple times is safe:

- Completed steps are skipped automatically
- Failed steps can be retried
- Checkpoints stored in `~/.wsl_ubuntu_setup_logs/.checkpoint`

### Repository destination conflicts

The full installation creates `~/.config/ohmyposh` before it tries to clone the default repositories.
If `~/.config` already contains files and has no `.git` directory, the script preserves it and skips that clone.
It also skips a destination that is a file or symbolic link, or whose `.git` is a file or symbolic link.

The script reports each conflict, continues the final steps and leaves the `clone_repos` checkpoint unset.
If verification passes, the installation summary reports a partial installation and the BATS result.
A Git clone or update failure still stops the full installation before the final steps, even if another destination has a conflict.

Keep the existing files. Set `REPO_LIST` to use suitable destinations for all required repositories, then rerun `./wsl_ubuntu_setup.sh --full`.
The script retries the repository list until it records the checkpoint.

### Cached libraries

A checkout uses its local `lib/` directory. Without that directory, `--full` downloads missing modules and reuses existing files in `~/.wsl_ubuntu_setup_libs/`.
Downloading a new main script alone does not update a cached `core.sh`. An older validator can still reject valid repository entries.
Use a checkout with the matching libraries to run this version.

### Force Reinstall of a Component

```bash
# View completed checkpoints
cat ~/.wsl_ubuntu_setup_logs/.checkpoint

# Remove specific checkpoint
sed -i '/python_env/d' ~/.wsl_ubuntu_setup_logs/.checkpoint

# Re-run script
./wsl_ubuntu_setup.sh --full
```

### Available Checkpoints

| Checkpoint | Description |
|------------|-------------|
| `wsl_environment` | WSL2 prerequisites verified |
| `systemd_enable` | systemd configured in wsl.conf |
| `backup` | Existing configs backed up |
| `system_update` | apt update/upgrade completed |
| `apt_repos` | GitHub CLI repo added |
| `packages` | Base packages installed |
| `fzf` | fzf installed from GitHub |
| `shell` | Zsh, Oh My Posh, eza configured |
| `zsh_files` | Dotfiles copied |
| `optimizations` | System limits configured |
| `nftables` | Firewall configured |
| `sshd` | SSH server (openssh-server) configured |
| `tailscale` | Tailscale VPN installed |
| `python_env` | pyenv, Python, Poetry, uv |
| `nodejs_env` | nvm, Node.js, pnpm, Bun |
| `go_env` | Go installed and configured |
| `powershell` | PowerShell 7 installed |
| `containers` | Docker configured |
| `k8s_tools` | kubectl, Helm installed |
| `claude_code` | Claude Code CLI installed |
| `modern_cli_tools` | lazygit, atuin, etc. |
| `tmux` | tmux and TPM configured |
| `ssh_validate` | SSH keys validated |
| `ssh_gpg` | SSH/GPG keys generated |
| `clone_repos` | Repositories cloned |
| `final` | Project directories created |

## Security Features

- **HTTPS Validation**: External scripts downloaded only via HTTPS with TLS 1.2+
- **Retry with Backoff**: Network operations retry with exponential backoff
- **Credential Hygiene**: `SUDO_PASSWORD` cleared from environment after use
- **SSH Keys**: Ed25519 with optional passphrase (interactive mode)
- **GPG Signing**: Automatic Git commit signing
- **Firewall**: nftables configured for development ports (RFC1918 only)
- **No Hardcoded Secrets**: All credentials via environment variables

## Testing

If an essential check fails, `verify_installation` prints the verification summary and returns 1.
The script stops before BATS and the installation summary. It keeps checkpoints already written.
If verification passes, the installation summary reports whether BATS passed, failed or was skipped.
A failure or a skipped suite produces a warning and does not change the installation exit status.
Run `./wsl_ubuntu_setup.sh --test` from a checkout to get the BATS exit status.
This command fails if BATS or the tests directory is missing.

```bash
# Install BATS (if not installed)
git clone https://github.com/bats-core/bats-core.git
cd bats-core && sudo ./install.sh /usr/local
cd ..

# Run tests
bats tests/

# Match the CI check (errors only)
shellcheck -s bash -S error wsl_ubuntu_setup.sh lib/*.sh

# Review warnings and other findings locally
shellcheck -s bash wsl_ubuntu_setup.sh lib/*.sh
```

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Make changes
4. Run the CI ShellCheck command: `shellcheck -s bash -S error wsl_ubuntu_setup.sh lib/*.sh`
5. Run tests: `bats tests/`
6. Commit: `git commit -m "feat: add my feature"`
7. Push: `git push origin feature/my-feature`
8. Submit a pull request

## License

MIT License - See [LICENSE](LICENSE) file for details.

## Acknowledgments

- [Oh My Posh](https://ohmyposh.dev/) - Prompt theme engine
- [Catppuccin](https://github.com/catppuccin) - Color palette
- [Nerd Fonts](https://www.nerdfonts.com/) - Icon fonts
- [BATS](https://github.com/bats-core/bats-core) - Bash testing framework
