# Cheat Sheet: Ghostty + tmux + LazyVim + Claude Code

Open this anywhere with `cheat` (q to quit, / to search), or `Ctrl+B` then `Shift+K` inside tmux.
Search one topic from the shell: `cheat split`, `cheat claude`, `cheat diff`.

Notation: `Cmd` = ⌘, `Opt` = ⌥ (works as Alt), `C-x` = Ctrl+x, `<leader>` = Space (in nvim).

## Ghostty (Cmd keys are forwarded to tmux)

| Key | Action |
|-----|--------|
| `Cmd+T` | New tmux window (same folder) |
| `Cmd+W` | Close pane (tmux asks y/n) |
| `Cmd+D` / `Cmd+Shift+D` | Split right / split down (same folder) |
| `Cmd+Shift+Enter` | Zoom / unzoom the current pane |
| `Cmd+1` … `Cmd+9` | Go to tmux window N |
| `Cmd+Shift+[` / `Cmd+Shift+]` | Previous / next tmux window |
| `Cmd+K` | Clear screen and tmux scrollback |
| `Cmd+F` | Search the scrollback (`n`/`N` next/prev, `q` exits) |
| `Cmd+J` | Switch project: pick an open session, a project or a git worktree; a new one opens in its own session |
| ``Cmd+` `` | Drop-down terminal from any app (needs Accessibility permission) |
| `Cmd+,` / `Cmd+Shift+,` | Open / reload the Ghostty config |
| `Shift`+drag | Native text selection (plain drag selects inside tmux and copies on release) |
| `Cmd`+click | Open a URL |

## tmux (prefix = `C-b`, press it, release, then the key)

### Windows and panes

| Key | Action |
|-----|--------|
| `prefix c` | New window (same folder) |
| `prefix \|` or `prefix %` | Split right |
| `prefix -` or `prefix "` | Split down |
| `C-h` `C-j` `C-k` `C-l` | Move between panes **and** nvim splits (no prefix) |
| `prefix h/j/k/l` | Move between panes |
| `prefix z` | Zoom pane |
| `prefix x` | Kill pane |
| `prefix ,` / `prefix $` | Rename window / session |
| `prefix w` | Tree of all sessions and windows |
| `prefix f` | Project switcher (same as `Cmd+J`) |
| `prefix s` | Choose session (tmux's built-in tree) |
| `prefix d` | Detach (the session keeps running) |
| Mouse | Click a pane, drag a border to resize, scroll to browse history |

### Popups

| Key | Action |
|-----|--------|
| `prefix a` | Claude Code in a floating window (current folder) |
| `prefix g` | lazygit in a floating window (current folder) |
| `prefix K` | This cheat sheet |

### Copy mode (scrollback)

| Key | Action |
|-----|--------|
| `prefix [` | Enter copy mode (or just scroll up with the mouse) |
| `prefix /` | Search backwards (same as `Cmd+F`) |
| `v` / `r` / `y` | Start selection / rectangle / copy to the macOS clipboard |
| `q` | Leave copy mode |
| `prefix P` | Paste the tmux buffer |

### Config and plugins

| Key | Action |
|-----|--------|
| `prefix r` | Reload `~/.tmux.conf` |
| `prefix I` / `prefix U` | Install / update plugins (TPM) |
| `prefix C-s` / `prefix C-r` | Save / restore sessions now (also auto-saved every 15 min and restored on start) |

Status bar: `󰊓` = pane zoomed, red `󰂞` = that window rang the bell (usually Claude Code waiting for you).

## Neovim / LazyVim (`<leader>` = Space)

Press `<leader>` and wait to see every group. `<leader>sk` searches all keymaps, `<leader>?` shows keys for this buffer.

### Find and search (VS Code: Cmd+P / Cmd+Shift+F)

| Key | Action |
|-----|--------|
| `<leader><space>` or `<leader>ff` | Find file by name (project root) |
| `<leader>fF` | Find file (current folder only) |
| `<leader>fr` | Recent files |
| `<leader>,` | Open buffers |
| `<leader>/` or `<leader>sg` | Grep text in the project (`<leader>sG` = current folder only) |
| `<leader>sw` | Grep the word under cursor / selection |
| `<leader>ss` / `<leader>sS` | Symbols in file / in workspace (VS Code: Cmd+Shift+O / Cmd+T) |
| `<leader>sr` | Search and replace across files |
| `<leader>sR` | Reopen the last picker |
| `<leader>sb` | Lines in this buffer |

Inside a picker:

| Key | Action |
|-----|--------|
| `Opt+h` / `Opt+i` | Show hidden / git-ignored files |
| `C-g` | Grep: switch between live search and filtering results |
| `C-w` | Jump to the preview and back (custom) |
| `Tab` | Focus the next part of the picker (custom) |
| `Opt+p` | Toggle preview |
| `C-v` / `C-s` | Open in vertical / horizontal split |
| `C-q` | Send results to the quickfix list |
| `Esc` | Close |

### Code intelligence (VS Code: hover / F12 / Shift+F12)

| Key | Action |
|-----|--------|
| `K` | Hover: type, docs, Tailwind CSS with real px values |
| `K` `K` | Jump **into** the hover popup (then `V`/`y` to copy, `q` to close) |
| `gd` | Go to definition |
| `gD` | Go to source definition (TS: skips `.d.ts`) |
| `gr` | References |
| `gR` | File references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `gK` / `C-k` (insert) | Signature help |
| `gai` / `gao` | Incoming / outgoing calls |
| `]]` / `[[` | Next / previous reference of the word under cursor |
| `C-o` / `C-i` | Jump back / forward |
| `<leader>cs` | Outline (symbols sidebar) |

### Errors and diagnostics (VS Code: Problems panel)

| Key | Action |
|-----|--------|
| `<leader>cd` | Show the error on this line in a popup; press again to jump **into** it |
| `C-w d` then `C-w w` | Same, using the built-in keys |
| `]d` / `[d` | Next / previous diagnostic |
| `]e` / `[e` | Next / previous error |
| `]w` / `[w` | Next / previous warning |
| `<leader>xx` | All diagnostics (Trouble) |
| `<leader>xX` | Diagnostics in this buffer (Trouble) |
| `<leader>sd` | Diagnostics picker |
| `<leader>ct` | Type-check the whole project with `tsc` (custom) |
| `<leader>ud` | Toggle diagnostics |

Inside any popup: `V` + `y` copies to the clipboard, `q` closes.

### Edit and refactor

| Key | Action |
|-----|--------|
| `<leader>ca` | Code action (quick fix) |
| `<leader>cr` | Rename symbol (live preview) |
| `<leader>cR` | Rename file (updates imports) |
| `<leader>co` | Organize imports |
| `<leader>cM` | Add missing imports |
| `<leader>cD` | Fix all fixable diagnostics |
| `<leader>cf` | Format (also runs on save; toggle with `<leader>uf`) |
| `gcc` / `gc` (visual) | Toggle comment |
| `gsa` / `gsd` / `gsr` | Add / delete / replace surrounding, e.g. `gsaiw"` wraps a word in quotes |
| `Opt+j` / `Opt+k` | Move line or selection down / up |
| `C-Space` | Expand selection by syntax node |
| `<leader>rs` | Pick a refactoring |
| `<leader>rf` / `<leader>rx` / `<leader>ri` | Extract function / extract variable / inline variable |
| `<leader>rp` / `<leader>rc` | Insert debug print of variable / clean up debug prints |
| `<leader>su` | Undo tree |

### Completion (blink.cmp)

| Key | Action |
|-----|--------|
| `Tab` / `S-Tab` | Next / previous item (Tab also opens the menu after text) |
| `Enter` | Accept |
| `C-Space` | Open menu / docs |
| `C-e` | Close menu |
| `C-b` / `C-f` | Scroll docs |

### Files, buffers, windows

| Key | Action |
|-----|--------|
| `<leader>e` | File tree (nvim-tree); `<leader>E` reveals the current file |
| In the tree | `a` new, `r` rename, `d` delete, `x`/`c`/`p` cut/copy/paste, `H` dotfiles, `I` git-ignored, `g?` help |
| `<leader>fe` | Snacks explorer (alternative tree) |
| `<leader>fn` | New file |
| `C-s` | Save |
| `S-h` / `S-l` | Previous / next buffer (tab) |
| `` <leader>` `` | Switch to the last buffer |
| `<leader>bd` / `<leader>bo` | Close buffer / close all others |
| `<leader>bp` | Pin buffer |
| `<leader>\|` / `<leader>-` | Split right / below |
| `<leader>wd` | Close window |
| `<leader>wm` | Zoom window |
| `C-Arrow keys` | Resize window |
| `C-/` | Floating terminal |
| `<leader>qq` | Quit all |
| `<leader>qs` / `<leader>ql` | Restore session for this folder / last session |

### Git

| Key | Action |
|-----|--------|
| `<leader>gg` | lazygit (diffs shown by delta; the pipe key switches to git's plain diff) |
| `<leader>gv` | Review all uncommitted changes side by side (Diffview, `q` closes) (custom) |
| `<leader>gV` | History of this file (Diffview) (custom) |
| `]h` / `[h` | Next / previous changed hunk |
| `ghgh` / `gHgh` | Stage / reset the hunk under the cursor (`gh`/`gH` work on a selection too) |
| `<leader>go` | Show the diff inline |
| `<leader>gb` | Blame this line |
| `<leader>gB` / `<leader>gY` | Open / copy the GitHub URL of this line |
| `<leader>gf` | History of this file |
| `<leader>gl` | Git log |
| `<leader>gs` | Git status |
| `<leader>gp` / `<leader>gi` | GitHub pull requests / issues (needs `gh auth login`) |

### Test and debug

| Key | Action |
|-----|--------|
| `<leader>tt` / `<leader>tT` | Run tests in file / all files (Vitest) |
| `<leader>tr` | Run the nearest test |
| `<leader>tl` | Run the last test again |
| `<leader>ts` | Test summary panel |
| `<leader>to` / `<leader>tO` | Test output / output panel |
| `<leader>tw` | Watch mode |
| `<leader>td` | Debug the nearest test |
| `<leader>db` / `<leader>dB` | Toggle breakpoint / conditional breakpoint |
| `<leader>dc` | Start / continue |
| `<leader>dO` / `<leader>di` / `<leader>do` | Step over / into / out |
| `<leader>dC` | Run to cursor |
| `<leader>du` | Debugger UI |
| `<leader>de` | Evaluate expression |
| `<leader>dt` | Stop |

### Claude Code inside nvim

| Key | Action |
|-----|--------|
| `<leader>ac` | Open / close Claude on the right |
| `<leader>af` | Focus Claude |
| `<leader>ar` / `<leader>aC` | Resume / continue a conversation |
| `<leader>ab` | Add the current file to the conversation |
| `<leader>as` (visual) | Send the selection to Claude |
| `<leader>aa` / `<leader>ad` | Accept / reject the diff Claude proposed |

### Toggles and tools

| Key | Action |
|-----|--------|
| `<leader>uf` / `<leader>uF` | Format on save on/off (global / buffer) |
| `<leader>uw` | Word wrap |
| `<leader>uh` | Inlay hints |
| `<leader>uz` | Zen mode |
| `<leader>n` | Notification history |
| `<leader>l` | Lazy (plugins: `U` update, `S` sync) |
| `<leader>cm` | Mason (language servers and tools) |
| `<leader>cl` | LSP info |
| `<leader>fc` | Find a config file |
| `:LazyExtras` | Turn LazyVim extras (languages, features) on or off |

## Claude Code (terminal)

| Key / command | Action |
|---------------|--------|
| `Shift+Enter` or `Opt+Enter` | New line in the prompt |
| `Esc` | Stop Claude |
| `Esc` `Esc` | Go back to an earlier message |
| `Shift+Tab` | Cycle modes (normal / accept edits / plan) |
| `@path` | Mention a file |
| `!command` | Run a shell command |
| `C-v` | Paste an image (not Cmd+V) |
| `/ide` | Connect to the nvim running in this folder (see the diffs in nvim) |
| `/clear` / `/compact` | New conversation / summarize to free context |
| `/resume` / `/model` | Pick an older conversation / switch model |
| `claude --continue` | Continue the last conversation in this folder |
| `prefix a` (tmux) | Claude in a floating popup |

When Claude waits for you: the bell rings, the tmux window shows a red `󰂞`, and the Ghostty Dock icon bounces.

Typical layout: `Cmd+D` to split, `nvim` on the left, `claude` on the right, `/ide` once, `C-h`/`C-l` to move between them, `<leader>gv` to review all changes.

## zsh

| Key / command | Action |
|---------------|--------|
| `Tab` | Completion menu you can type to filter (fzf-tab); `<` / `>` switch groups |
| `C-r` | Fuzzy search command history (fzf) |
| `C-t` | Insert a file path, with a preview (fzf) |
| `Opt+c` | cd into a folder, with a preview (fzf) |
| `nvim **<Tab>` | Fuzzy-complete a path for any command |
| `z <word>` / `zi` | Jump to a folder you've visited (`z baha`) / pick one from a list (zoxide) |
| `proj` / `proj <folder>` | Project switcher / open that folder in its own tmux session (`proj .`) |
| `→` | Accept the grey autosuggestion |
| `cheat [word]` | This sheet, or only the lines matching a word |
| `vim` | Runs `nvim` |
| `ll` / `lt` | List files with git status and icons / two-level tree (eza) |
| `bat <file>` | Show a file with syntax highlighting |
| `gst` `ga` `gaa` `gcmsg` | git status / add / add all / commit -m |
| `gco` `gcb` `gsw` | git checkout / checkout -b / switch |
| `gl` `gp` `gpm` | git pull / push / push to main |
| `gd` `glg` `glog` | git diff / graph of all branches / short log graph |
| `git diff` / `git show` | Shown by delta: syntax colors, `n` / `N` jump between files |

## Maintenance

| Task | How |
|------|-----|
| Update everything | `cd ~/Dotfile && git pull && ./install.sh` |
| Reload configs | Ghostty `Cmd+Shift+,` · tmux `prefix r` · zsh `exec zsh` · nvim restart |
| Update nvim plugins | `<leader>l` then `U`, then commit `.config/nvim/lazy-lock.json` |
| Update Mason tools | `<leader>cm` then `U` |
| Update tmux plugins | `prefix U` |
| Machine-only settings | `~/.zshrc.local`, `~/.zprofile.local`, `~/.gitconfig.local` (not in git) |
| Machine-only theme | `~/.ghostty.local`, `~/.tmux.conf.local`, `~/.nvim.local.lua` (example in README) |
| Folders `Cmd+J` lists | `~/.projects.local`, one path per line, `*` allowed (default `~/project/*`) |
| Turn off auto-tmux | `export NO_TMUX=1` in `~/.zprofile.local` |
| Restore old configs | Backups are in `~/.dotfiles-backup/<time>/` |
