# wsl-ubuntu-setup

One script that turns a new WSL2 Ubuntu into a workstation: shell, languages, containers, SSH and GPG. `README.md` lists what it installs and its variables.

- Pull and push on Forgejo (`nicolas/wsl-ubuntu-setup`). Each push goes to the public GitHub copy at once. Keep that copy public, on `main`: the installers download `lib/`, `dotfiles/` and `scripts/` from `raw.githubusercontent.com`. So a push to `main` is a release, and no secret or private host name goes in.
- The tests run on GitHub, after the push (`gh run list -R nmarxer/wsl-ubuntu-setup`). Before it, run `bash -n wsl_ubuntu_setup.sh`, `shellcheck -s bash -S error wsl_ubuntu_setup.sh lib/*.sh` and `zsh -n dotfiles/zshrc`.
- Each step has its checkpoint, so a second run resumes. A new step gets one too. To run a step again, delete its line in `~/.wsl_ubuntu_setup_logs/.checkpoint`.
- Download with `retry_download()` into a `mktemp -d` folder. Print with `print_success`, `print_error`, `print_warning` and `print_info`.
- Eight install functions, such as `install_nodejs_env`, are in `lib/` and in `wsl_ubuntu_setup.sh`. The script loads `lib/` first, so its own copy runs: change that one.
