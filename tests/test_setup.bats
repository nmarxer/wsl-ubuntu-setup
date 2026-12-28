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
    git() { return 1; }
    mkdir "$HOME/demo"
    echo keep > "$HOME/demo/local"
    REPO_LIST='demo:local:~/demo'
    run clone_repos
    [ "$status" -eq 1 ]
    [ "$(cat "$HOME/demo/local")" = keep ]
    run is_completed clone_repos
    [ "$status" -eq 1 ]
}
