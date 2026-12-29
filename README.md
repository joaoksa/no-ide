# no-ide

Tmux, Vim, Git, and a few shell commands. Nothing revolutionary.

I stopped using bloated IDEs and moved my infrastructure engineering, observability, and AI-assisted development workflows entirely to the terminal.

It genuinely improved my quality of life. My computer stopped being an obstacle between me and the work I wanted to do.

This is not a framework, a development platform, or another productivity tool. It's just how I organize my terminal.

I keep this repository primarily as a personal reference. If someone else finds it useful, even better.

**Configuration is optional. Simplicity is the default.**

[Quick start](#quick-start) · [Profiles](#optional-profiles) · [tmux](#tmux) · [Vim](#vim) · [Git](#git) · [Reading and searching](#reading-and-searching) · [Browser and file manager](#browser-and-file-manager) · [Clipboard](#clipboard)

## Quick start

Requires Bash and tmux. Everything else is optional.

```sh
git clone https://github.com/joaoksa/no-ide.git
cd no-ide
mkdir -p ~/.local/bin
install -m 755 bin/tmux-go ~/.local/bin/tmux-go
```

Ensure `~/.local/bin` is in your PATH.

```sh
cd ~/Projects/my-project
tmux-go
```

By default, `tmux-go` creates three empty shells in a session named after the project (e.g. `no-ide-my-project`). Use `--panes 2` if you want two shells instead.

```text
+---------------------+---------------------+
|                     |       shell         |
|       shell         +---------------------+
|                     |       shell         |
+---------------------+---------------------+
```

Run the command again to reattach to the same session without rebuilding it. Inside tmux, it switches sessions rather than nesting them.

```sh
tmux-go ~/Projects/my-project
tmux-go --panes 2              # new project session with two empty shells
tmux-go --session another       # independent session, if needed
tmux-go --help
```

Optional examples for Vim and tmux live in [config/](config/). Review and merge only what you want; existing configuration files are never modified.

## Optional profiles

A profile defines how a particular project starts, not which AI vendor you use everywhere. No profile or jq is required for the default layout.

Store a profile in your own configuration directory, outside the project repository. The filename matches the session name.

```sh
mkdir -p "${XDG_CONFIG_HOME:-$HOME/.config}/no-ide/projects"
cp -n config/project.example.json "${XDG_CONFIG_HOME:-$HOME/.config}/no-ide/projects/no-ide-zabbix-pipeline.json"
vim "${XDG_CONFIG_HOME:-$HOME/.config}/no-ide/projects/no-ide-zabbix-pipeline.json"
```

For example, edit the file to describe your project (replace the directory with its real absolute path):

```json
{
  "directory": "/home/you/Projects/zabbix-pipeline",
  "panes": [
    ["codex"],
    []
  ]
}
```

Each pane is an array. An empty array opens an ordinary shell; otherwise the first string is the command and subsequent strings are arguments. Two panes are side by side. Three panes are left, top-right, and bottom-right. All panes begin in the project directory.

For a project using two agents, the pane list could be:

```json
{
  "directory": "/home/you/Projects/my-other-project",
  "panes": [
    ["codex"],
    ["claude"],
    []
  ]
}
```

The profile is loaded when a new session or window is created. The declared directory must match the project directory, so projects with the same basename cannot accidentally run another project's commands. Use `--session NAME` to select a unique session name if needed. If the program ends (including a missing command), its pane returns to an interactive shell.

```sh
tmux-go ~/Projects/zabbix-pipeline
tmux-go ~/Projects/zabbix-pipeline --panes 3  # ignore profile, empty shells
tmux-go ~/Projects/zabbix-pipeline --profile ~/my-trusted-profile.json
```

An existing session is always preserved. Options affect newly created sessions or windows only. Use a new session name or a new window to try a different layout. No file from a project checkout is automatically executed. Only select or create JSON profiles you trust; they explicitly launch programs. Arguments are passed as data, not evaluated as shell commands. jq is required only when loading a profile.

## tmux

A **session** represents a persistent project workspace. A **window** behaves like a tab in the tmux status bar (bottom or top, depending on your configuration). A **pane** is an individual shell or application inside a window.

```text
Session: no-ide-zabbix-pipeline
  Window 0: work          Codex | Terminal
  Window 1: investigation Terminal | Terminal | Terminal
  Window 2: docs          Vim | Terminal

Session: no-ide-data-quality
  Window 0: work          Terminal | Terminal | Terminal
```

One session per project is a useful default. Create additional windows for different activities *within* that project. Panes are for things you need to see simultaneously. Sessions keep running when you detach.

### New windows

Prefix then `c` opens a normal tmux window with one shell. For a ready-made multi-pane window, run from a shell **inside tmux**:

```sh
tmux-go --window investigation --panes 3
tmux-go --window review --panes 2
tmux-go --window experiments                 # project profile, or default
```

The new window belongs to the current session, starts in the project's root directory, and leaves existing windows intact. In a session not created by no-ide, the current directory is used unless you specify a directory.

### Key bindings

The default prefix is **Ctrl+b**. Release it, then press the next key.

| Keys after prefix | Action |
|---|---|
| `%` | Split left/right |
| `"` | Split top/bottom |
| Arrow keys | Move between panes |
| `o` | Next pane |
| `;` | Return to the previously active pane |
| `q` | Display pane numbers; press a number to select |
| `z` | Zoom/unzoom current pane |
| `x` | Close current pane (confirmation) |
| `!` | Move current pane into its own window |
| `Space` | Cycle pane layouts |
| `c` | Create a window |
| `n` / `p` | Next / previous window |
| `0`–`9` | Select a window by number |
| `,` | Rename window |
| `w` | Browse windows and sessions |
| `s` | Browse and select sessions |
| `[` | Enter copy/scroll mode |
| `d` | Detach without stopping processes |
| `?` | Show configured key bindings |

### Focus without changing the workspace

Press Ctrl+b, then `z`, to maximize the active pane. Press the same keys again to restore the original layout; the other panes and their processes are preserved. Use Ctrl+b, then `;`, to return to the previously active pane, or Ctrl+b, then `s`, to switch to a different session.

Use panes for simultaneous work, windows for separate activities, and zoom for uninterrupted reading, editing, or investigation.

With the optional vi copy mode: move with `h/j/k/l`, use `Space` to start selection, `Enter` to copy, `q` to leave. Prefix then `]` pastes the tmux buffer. System clipboard integration is terminal-dependent.

```sh
tmux ls
tmux attach -t my-session
tmux switch-client -t my-session   # from inside tmux
tmux list-panes -a
tmux resize-pane -L 10
tmux source-file ~/.tmux.conf
tmux kill-session -t my-session    # stops processes in that session
```

## Vim

Commands below are Normal mode unless prefixed by `:`. Press Esc to return to Normal mode.

### Navigate and search

| Command | Action |
|---|---|
| `/text`, `?text` | Search forward / backward |
| `n`, `N` | Repeat in same / opposite search direction |
| `*`, `#` | Search word under cursor forward / backward |
| `/\Vliteral text` | Very nomagic search (escape slash/backslash when needed) |
| `gg`, `G`, `42G` | First line, last line, line 42 |
| `0`, `^`, `$` | Start, first nonblank, end of line |
| `w`, `b`, `e` | Word forward, backward, end |
| `%` | Jump to matching bracket |
| `Ctrl+o`, `Ctrl+i` | Older / newer jump |
| `Ctrl+d`, `Ctrl+u` | Half page down / up |
| `zz` | Center current line |
| `:noh` | Clear search highlighting |

### Edit, select and copy

| Command | Action |
|---|---|
| `i`, `a`, `o`, `O` | Insert, append, new line below/above |
| `dd`, `5dd` | Delete one / five lines |
| `yy`, `5yy` | Yank one / five lines |
| `p`, `P` | Paste after / before |
| `v`, `V`, `Ctrl+v` | Select characters, lines, rectangular block |
| `ggVG` | Select entire buffer |
| `ggVGy` | Yank entire buffer |
| `:%d` | Delete entire buffer (undoable before saving) |
| `diw`, `ciw`, `yiw` | Delete/change/yank inner word |
| `ci"`, `di(`, `dap` | Change quoted text, delete inside parentheses, delete paragraph |
| `u`, `Ctrl+r`, `.` | Undo, redo, repeat last change |
| `qa` … `q`, `@a`, `10@a` | Record macro a, replay once / ten times |
| `:%s/old/new/gc` | Replace throughout buffer, confirming each match |
| `"+y`, `"+p` | System clipboard when supported by Vim |

### Windows, buffers, and projects

| Command | Action |
|---|---|
| `:w`, `:q`, `:wq` | Save, quit, save and quit |
| `:e path` | Open file |
| `:sp file`, `:vsp file` | Horizontal / vertical split |
| `Ctrl+w h/j/k/l` | Move between Vim splits |
| `Ctrl+w =`, `Ctrl+w o` | Equalize splits / keep only current |
| `:ls`, `:b 2` | List buffers / switch to buffer 2 |
| `:bn`, `:bp`, `:bd` | Next, previous, close buffer |
| `:tabnew file`, `gt`, `gT` | Open tab; next / previous tab |
| `:grep pattern .` | Search project (ripgrep with example config) |
| `:copen`, `:cn`, `:cp` | Open quickfix, next / previous match |
| `:help topic` | Built-in manual |
| `:syntax on` | Enable syntax highlighting |

## Git

Git has a good built-in manual. Learn to find the operation you need instead of memorizing long command lists.

```sh
git help -a          # available commands
git help -g          # conceptual guides
git help everyday    # everyday workflow
git help diff       # full manual for a command
git diff -h         # short usage and options
git help revisions   # understanding HEAD, branches and commits
```

Inside the usual terminal help pager, use `/pattern` to search, `n` and `N` for matches, and `q` to quit. The full manual may require installed man pages; `git <command> -h` gives short usage without them.

| I want to… | Useful starting point | Learn more |
|---|---|---|
| See what changed | `git status -sb` | `git help status` |
| Inspect changed lines | `git diff` | `git help diff` |
| See only changed lines, no context | `git diff -U0` | `git help diff` |
| Inspect staged changes | `git diff --staged` | `git help diff` |
| Inspect history and a commit | `git log --oneline`, `git show HEAD` | `git help log`, `git help show` |
| Stage only selected changes | `git add -p` | `git help add` |
| Start or switch an experiment branch | `git switch -c experiment` | `git help switch` |
| Synchronize with the remote | `git fetch`, `git pull --ff-only`, `git push` | `git help fetch`, `git help pull`, `git help push` |

Before publishing, check `git config user.name` and `git config user.email`. Use an actual email associated with your own GitHub account. Review staged changes, particularly in corporate environments. Do not commit credentials, private endpoints, logs, or company code to a personal public repository.

## Reading and searching

These tools are independent and optional. Install only what you need using your approved package manager.

| Tool | Purpose | Example |
|---|---|---|
| `cat` | Plain text without decoration | `cat README.md` |
| `bat` | Syntax-highlighted file reading | `bat script.py` |
| `glow` | Render Markdown in the terminal | `glow -p README.md` |
| `rg` | Fast text search | `rg -n 'pattern' .` |
| `fzf` | Interactive fuzzy selection | `vim "$(fzf)"` |
| `jq` | Format and query JSON | `jq . response.json` |
| `less` | Page through long output | `git log --oneline \| less` |

```sh
bat --style=plain --paging=never README.md
rg -n -g '*.py' 'function_name'
fzf --preview 'bat --color=always -- {}'
jq '.items[]' response.json
```

Some distributions name the bat executable `batcat`. If fzf selection is cancelled, don't pass an empty filename to Vim; use `file=$(fzf) && vim -- "$file"` instead.

## Browser and file manager

Use the native desktop applications when you need a browser or file manager. These commands require a graphical desktop or working Windows interop.

### Linux (Wayland or X11)

```sh
xdg-open 'https://github.com/'
xdg-open .
xdg-open README.md
google-chrome 'https://github.com/'   # if installed under this name
chromium 'https://github.com/'        # alternative, if installed
```

`xdg-open` uses the default desktop application. To explicitly use Chrome, select the installed executable instead.

### WSL

```sh
explorer.exe .                      # current Linux directory in Windows Explorer
explorer.exe "$(wslpath -w "$PWD")"  # explicit Windows-compatible path
wslview 'https://github.com/'        # optional wslu utility
powershell.exe -NoProfile -Command 'Start-Process "https://github.com/"'
```

`wslview` is optional (provided by wslu on supported distributions). The PowerShell example opens a fixed URL with the Windows default browser, without wslu. Windows interop must be enabled. Do not interpolate untrusted input into PowerShell or cmd command strings.

Optional Bash/Zsh aliases. Choose the appropriate set for your environment:

```sh
# Linux
alias browse='xdg-open'
alias files='xdg-open .'

# WSL (browse requires wslview)
alias browse='wslview'
alias files='explorer.exe .'
```

Examples: `browse 'https://github.com/'` or simply `files`.

## Clipboard

Copy plain text into the desktop clipboard without using a mouse.

| Environment | Copy | Paste into stdout |
|---|---|---|
| Linux / Wayland (wl-clipboard) | `wl-copy` | `wl-paste` |
| Linux / X11 (xclip) | `xclip -selection clipboard` | `xclip -selection clipboard -o` |
| WSL / Windows | `clip.exe` | `powershell.exe -NoProfile -Command Get-Clipboard` |

### Wayland (Omarchy / Hyprland)

```sh
wl-copy < README.md
cat README.md | wl-copy
git diff --no-color | wl-copy
pwd | wl-copy
jq . response.json | wl-copy
wl-paste
```

### X11

```sh
xclip -selection clipboard < README.md
git diff --no-color | xclip -selection clipboard
xclip -selection clipboard -o
```

### WSL

```sh
clip.exe < README.md
cat README.md | clip.exe
git diff --no-color | clip.exe
pwd | clip.exe
wslpath -w "$PWD" | clip.exe
powershell.exe -NoProfile -Command Get-Clipboard
```

For Unicode text, if `clip.exe` produces garbled characters, explicitly read UTF-8 through Windows PowerShell:

```sh
powershell.exe -NoProfile -Command '[Console]::InputEncoding = [System.Text.Encoding]::UTF8; Set-Clipboard -Value ([Console]::In.ReadToEnd())' < README.md
```

These are desktop clipboard commands, not tmux copy buffers. Clipboard behavior depends on the local session and Windows interop. Encoding and line endings may differ across Linux and Windows.

For the same pipe syntax on both machines, add **one** of the following aliases to your Bash/Zsh configuration:

```sh
# Linux / Wayland
alias ccopy='wl-copy'
alias cpaste='wl-paste'

# Linux / X11
alias ccopy='xclip -selection clipboard'
alias cpaste='xclip -selection clipboard -o'

# WSL
alias ccopy='clip.exe'
alias cpaste='powershell.exe -NoProfile -Command Get-Clipboard'
```

Then use:

```sh
cat README.md | ccopy
git diff --no-color | ccopy
cpaste
```

Use raw text rather than ANSI-colored output: `cat` or `bat --color=never --style=plain --paging=never`.

### tmux buffer (no desktop required)

```sh
tmux load-buffer README.md
git diff --no-color | tmux load-buffer -
tmux save-buffer -
```

Press prefix then `]` to paste the tmux buffer. Do not copy credentials, tokens, or sensitive corporate information into an unapproved/shared clipboard. Windows clipboard history or synchronization may retain copied text.

## Verification

```sh
bash -n bin/tmux-go
bash tests/test-launcher.sh
```

The test covers default layouts, reattachment, project-specific JSON profiles (with jq), directory collisions, argument handling, and new windows. It uses a mock tmux executable, so it does not attach to or terminate any real session. For an interactive check, run `tmux-go . --session no-ide-test --panes 3`, confirm three shells, run `tmux-go --window debug --panes 2` inside it, verify the new window and reattachment, then detach with Ctrl+b d. Stop only that test session using `tmux kill-session -t no-ide-test`.

## References

- [tmux manual](https://man.openbsd.org/tmux)
- [Vim documentation](https://vimhelp.org/)
- [Git reference](https://git-scm.com/docs)
- [Glow](https://github.com/charmbracelet/glow)
- [bat](https://github.com/sharkdp/bat)
- [ripgrep](https://github.com/BurntSushi/ripgrep)

MIT licensed.
