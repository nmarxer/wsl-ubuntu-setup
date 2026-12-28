#!/usr/bin/env bats

setup() {
    export HOME="$BATS_TEST_TMPDIR"
    export SKIP_KEY_DISPLAY=1
    source "$BATS_TEST_DIRNAME/../wsl_ubuntu_setup.sh"
    mkdir -p "$LOG_DIR"
    verify_installation() { return 0; }
}

@test "installation reports a passing BATS suite" {
    bats() { [ "$1" = "$SCRIPT_DIR/tests/" ]; }
    run finish_installation
    [ "$status" -eq 0 ]
    [[ "$output" == *"Installation Summary"*"BATS tests passed"* ]]
    grep -Fq '[SUCCESS] WSL configuration complete. BATS tests passed' "$LOG_FILE"
}

@test "installation reports the BATS exit code and continues after failure" {
    bats() { return 17; }
    run finish_installation
    [ "$status" -eq 0 ]
    [[ "$output" == *"Installation Summary"*"BATS tests failed (exit 17)"*"Next steps:"* ]]
    [[ "$output" != *"[SUCCESS]"* ]]
    grep -Fq '[WARNING] WSL configuration complete. BATS tests failed (exit 17)' "$LOG_FILE"
}

@test "installation reports missing tests without claiming success" {
    SCRIPT_DIR="$HOME"
    run finish_installation
    [ "$status" -eq 0 ]
    [[ "$output" == *"BATS tests skipped: tests directory not found"* ]]
    [[ "$output" != *"[SUCCESS]"* ]]
}

@test "installation reports missing BATS without claiming success" {
    mkdir "$HOME/bin"
    for cmd in tee date; do
        ln -s "$(command -v "$cmd")" "$HOME/bin/$cmd"
    done
    PATH="$HOME/bin" run finish_installation
    [ "$status" -eq 0 ]
    [[ "$output" == *"BATS tests skipped: BATS not installed"* ]]
    [[ "$output" != *"[SUCCESS]"* ]]
}

@test "--test returns the BATS exit code" {
    printf '#!/bin/sh\nexit 17\n' > "$HOME/bats"
    chmod +x "$HOME/bats"
    PATH="$HOME:$PATH" run bash "$SCRIPT_DIR/wsl_ubuntu_setup.sh" --test
    [ "$status" -eq 17 ]
    [[ "$output" != *"Script completed"* ]]
}

@test "clone_repos preserves URLs and expands the destination under HOME" {
    ssh() { echo "successfully authenticated"; }
    git() { echo "$@" >> "$HOME/git.args"; }
    REPO_LIST='demo:git@github.com:user/demo.git:~/demo,web:https://example.com/web.git:~/web'
    run clone_repos
    [ "$status" -eq 0 ]
    grep -Fxq "clone -- git@github.com:user/demo.git $HOME/demo" "$HOME/git.args"
    grep -Fxq "clone -- https://example.com/web.git $HOME/web" "$HOME/git.args"
    is_completed clone_repos
}

@test "clone_repos leaves existing files intact on failure and permits a retry" {
    ssh() { echo "successfully authenticated"; }
    git() { echo "$@" >> "$HOME/git.args"; return 128; }
    mkdir "$HOME/demo"
    echo keep > "$HOME/demo/local"
    REPO_LIST='demo:local:~/demo,other:local:~/other'
    run clone_repos
    [ "$status" -eq 1 ]
    [ "$(cat "$HOME/git.args")" = "clone -- local $HOME/other" ]
    [[ "$output" == *"Failed to clone other"* ]]
    [ "$(cat "$HOME/demo/local")" = keep ]
    run is_completed clone_repos
    [ "$status" -eq 1 ]
}

@test "default repositories skip the theme directory and retry until all destinations are ready" {
    ssh() { echo "successfully authenticated"; }
    git() { echo "$@" >> "$HOME/git.args"; }
    REPO_LIST=""
    install_ohmyposh_theme

    run clone_repos
    [ "$status" -eq 2 ]
    [[ "$output" == *"Skipping .config at $HOME/.config: destination is not empty"* ]]
    [[ "$output" != *"Check: SSH keys"* ]]
    [ "$(wc -l < "$HOME/git.args")" -eq 2 ]
    grep -Fq "$HOME/.claude" "$HOME/git.args"
    grep -Fq "$HOME/thoughts" "$HOME/git.args"
    cmp "$SCRIPT_DIR/dotfiles/ohmyposh/catppuccin_mocha.omp.json" "$HOME/.config/ohmyposh/catppuccin_mocha.omp.json"
    run is_completed clone_repos
    [ "$status" -eq 1 ]

    mkdir "$HOME/.config/.git"
    run clone_repos
    [ "$status" -eq 0 ]
    grep -Fxq -- "-C $HOME/.config pull --rebase" "$HOME/git.args"
    is_completed clone_repos
    run clone_repos
    [ "$status" -eq 0 ]
    [[ "$output" == *"already cloned, skipping"* ]]
    [ "$(wc -l < "$HOME/git.args")" -eq 6 ]
}

@test "clone_repos leaves links, files and worktree metadata untouched" {
    ssh() { echo "successfully authenticated"; }
    git() { echo "$@" >> "$HOME/git.args"; }
    mkdir -p "$HOME/target/.git" "$HOME/worktree" "$HOME/linked" "$HOME/hidden"
    ln -s "$HOME/target" "$HOME/link"
    ln -s "$HOME/missing" "$HOME/broken"
    ln -s "$HOME/target/.git" "$HOME/linked/.git"
    echo 'gitdir: ../target/.git' > "$HOME/worktree/.git"
    echo keep > "$HOME/file"
    echo hidden > "$HOME/hidden/.keep"
    REPO_LIST='a:local:~/link/,b:local:~/broken,c:local:~/linked,d:local:~/worktree,e:local:~/file,f:local:~/hidden'
    run clone_repos
    [ "$status" -eq 2 ]
    [[ "$output" == *"Skipped due to destination conflicts: 6"* ]]
    [ ! -e "$HOME/git.args" ]
    [ "$(readlink "$HOME/link")" = "$HOME/target" ]
    [ "$(readlink "$HOME/broken")" = "$HOME/missing" ]
    [ "$(readlink "$HOME/linked/.git")" = "$HOME/target/.git" ]
    [ "$(cat "$HOME/worktree/.git")" = 'gitdir: ../target/.git' ]
    [ "$(cat "$HOME/file")" = keep ]
    [ "$(cat "$HOME/hidden/.keep")" = hidden ]
    [ ! -e "$CHECKPOINT_FILE" ]
}

@test "clone_repos rejects a multiline REPO_LIST before SSH or Git" {
    ssh() { touch "$HOME/ssh-called"; }
    git() { touch "$HOME/git-called"; }
    REPO_LIST=$'a:local:~/a\nb:local:~/b'
    run clone_repos
    [ "$status" -eq 1 ]
    [[ "$output" == *"REPO_LIST must be a single line"* ]]
    [ ! -e "$HOME/ssh-called" ]
    [ ! -e "$HOME/git-called" ]
    [ ! -e "$CHECKPOINT_FILE" ]
}

@test "the partial installation summary reports both destination conflicts and BATS failures" {
    bats() { return 17; }
    run finish_installation 2
    [ "$status" -eq 0 ]
    [[ "$output" == *"Installation Summary"*"Partial installation"*"destination conflicts"*"BATS tests failed (exit 17)"* ]]
    [[ "$output" != *"WSL configuration complete"* ]]
}

@test "final_setup preserves a file at the default thoughts destination" {
    git() { return 0; }
    echo keep > "$HOME/thoughts"
    run final_setup
    [ "$status" -eq 0 ]
    [ "$(cat "$HOME/thoughts")" = keep ]
    is_completed final
}

@test "final_setup preserves a dangling link at the default thoughts destination" {
    git() { return 0; }
    ln -s "$HOME/missing" "$HOME/thoughts"
    run final_setup
    [ "$status" -eq 0 ]
    [ "$(readlink "$HOME/thoughts")" = "$HOME/missing" ]
    [ ! -e "$HOME/missing" ]
    is_completed final
}
