#!/usr/bin/env bash
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/project space" "$tmp/other/project space"
export MOCK_LOG="$tmp/log" MOCK_ROOT="$tmp/project space" MOCK_EXISTS=0
export XDG_CONFIG_HOME="$tmp/config"
export MOCK_SESSION_NAME=no-ide-project-space
cat > "$tmp/bin/tmux" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' "$*" >> "$MOCK_LOG"
case "$1" in
    has-session) [[ $MOCK_EXISTS == 1 ]] ;;
    new-session|new-window) printf '%%1\n' ;;
    show-options) printf '%s\n' "$MOCK_ROOT" ;;
    display-message)
        if [[ ${*: -1} == '#{session_id}' ]]; then printf '$1\n'
        else printf '%s\n' "$MOCK_SESSION_NAME"; fi ;;
    respawn-pane)
        if [[ ${MOCK_EXEC:-0} == 1 ]]; then shift 6; "$@"; fi ;;
    split-window) if [[ $2 == -h ]]; then printf '%%2\n'; else printf '%%3\n'; fi ;;
    *) ;;
esac
MOCK
chmod +x "$tmp/bin/tmux"
export PATH="$tmp/bin:$PATH"
unset TMUX TMUX_PANE
go="$repo/bin/tmux-go"
"$go" "$MOCK_ROOT"
grep -Fx "new-session -d -s no-ide-project-space -n work -c $MOCK_ROOT -P -F #{pane_id}" "$MOCK_LOG"
grep -Fx "split-window -h -p 50 -t %1 -c $MOCK_ROOT -P -F #{pane_id}" "$MOCK_LOG"
grep -Fx "split-window -v -p 50 -t %2 -c $MOCK_ROOT -P -F #{pane_id}" "$MOCK_LOG"
grep -Fx 'attach-session -t =no-ide-project-space' "$MOCK_LOG"
: > "$MOCK_LOG"
"$go" "$MOCK_ROOT" --panes 2
if grep -qE 'split-window -v|respawn-pane' "$MOCK_LOG"; then exit 1; fi
: > "$MOCK_LOG"
export MOCK_EXISTS=1 TMUX=mock TMUX_PANE=%9
"$go" "$MOCK_ROOT" --panes 2
grep -Fx 'switch-client -t =no-ide-project-space' "$MOCK_LOG"
if grep -qE 'new-session|respawn-pane' "$MOCK_LOG"; then exit 1; fi
if "$go" "$tmp/other/project space"; then exit 1; fi
: > "$MOCK_LOG"
"$go" --window debug --panes 3
grep -Fx "new-window -t \$1: -n debug -c $MOCK_ROOT -P -F #{pane_id}" "$MOCK_LOG"
grep -Fx "split-window -v -p 50 -t %2 -c $MOCK_ROOT -P -F #{pane_id}" "$MOCK_LOG"
if grep -qE 'new-session|attach-session|switch-client' "$MOCK_LOG"; then exit 1; fi
export MOCK_EXISTS=0
unset TMUX TMUX_PANE
if "$go" --window debug; then exit 1; fi
if "$go" --panes 4; then exit 1; fi
if "$go" --session 'bad:name'; then exit 1; fi
if "$go" "$tmp/nonexistent"; then exit 1; fi

if command -v jq >/dev/null; then
    profile_dir="$XDG_CONFIG_HOME/no-ide/projects"
    mkdir -p "$profile_dir"
    profile="$profile_dir/no-ide-project-space.json"
    jq -n --arg dir "$MOCK_ROOT" '{
      directory: $dir,
      panes: [["printf","%s\n","literal ; $(false)","line1\nline2"],[],["printf","%s","third"]]
    }' > "$profile"
    printf '#!/usr/bin/env bash\nexit 0\n' > "$tmp/bin/mock-shell"
    chmod +x "$tmp/bin/mock-shell"
    export SHELL="$tmp/bin/mock-shell" MOCK_EXEC=1
    : > "$MOCK_LOG"
    output=$("$go" "$MOCK_ROOT")
    [[ $output == $'literal ; $(false)\nline1\nline2\nthird' ]]
    grep -F 'respawn-pane -k -t %1 ' "$MOCK_LOG" >/dev/null
    grep -F 'respawn-pane -k -t %3 ' "$MOCK_LOG" >/dev/null
    if grep -Fq 'respawn-pane -k -t %2 ' "$MOCK_LOG"; then exit 1; fi
    # Explicit blank layout overrides the personal profile.
    : > "$MOCK_LOG"
    "$go" "$MOCK_ROOT" --panes 2
    if grep -qE 'split-window -v|respawn-pane' "$MOCK_LOG"; then exit 1; fi
    # Same basename must not launch another project's profile.
    if "$go" "$tmp/other/project space"; then exit 1; fi
    # Files in a project checkout are ignored unless explicitly chosen.
    mkdir -p "$tmp/other-project"
    cp "$profile" "$tmp/other-project/.no-ide.json"
    : > "$MOCK_LOG"
    "$go" "$tmp/other-project"
    if grep -q 'respawn-pane' "$MOCK_LOG"; then exit 1; fi
    # New window can use the project profile.
    export TMUX=mock TMUX_PANE=%9
    : > "$MOCK_LOG"
    output=$("$go" --window investigation)
    [[ $output == $'literal ; $(false)\nline1\nline2\nthird' ]]
    grep -F 'new-window' "$MOCK_LOG" >/dev/null
    unset TMUX TMUX_PANE
    # Explicit profile may have two panes.
    jq -n --arg dir "$MOCK_ROOT" '{directory:$dir,panes:[[],[]]}' > "$tmp/pair.json"
    : > "$MOCK_LOG"
    "$go" "$MOCK_ROOT" --profile "$tmp/pair.json"
    if grep -qE 'split-window -v|respawn-pane' "$MOCK_LOG"; then exit 1; fi
    printf '{"directory":"/tmp","panes":[[],[],[],[]]}\n' > "$tmp/bad.json"
    if "$go" "$MOCK_ROOT" --profile "$tmp/bad.json"; then exit 1; fi
else
    printf 'Skipping profile tests: jq is not installed.\n'
fi
printf 'Launcher tests passed.\n'
