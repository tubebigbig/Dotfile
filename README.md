# Dotfile

My macOS terminal setup: **Ghostty + tmux + LazyVim + Oh My Zsh + Claude Code**, installed with one line.

## New computer

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/tubebigbig/Dotfile/main/bootstrap.sh)"
```

That installs Homebrew (plus Xcode Command Line Tools), clones this repo to `~/Dotfile`, and runs `install.sh`.
It asks for your Mac password once (Homebrew) and for your git name/email if it can't find them.

Already cloned? Run it directly:

```bash
~/Dotfile/install.sh
```

Then:

1. Quit Ghostty (Cmd+Q) and open it again. Every window starts inside tmux.
2. Give Ghostty Accessibility access (System Settings > Privacy & Security > Accessibility) so the Cmd+` drop-down terminal works.
3. Run `claude` once to sign in.
4. Run `cheat` to see every shortcut ([CHEATSHEET.md](CHEATSHEET.md)).

## What `install.sh` does

Every step checks first and skips what is already done, so it is safe to run again (that's also how you update).

| Step | Details |
|------|---------|
| Homebrew packages | [Brewfile](Brewfile): tmux, neovim, lazygit, gh, ripgrep, fd, fzf, tree-sitter-cli, git-delta, bat, eza, zoxide, Ghostty, Iosevka Nerd Font |
| Git identity | Your existing `~/.gitconfig` is copied to `~/.gitconfig.local` (name, email, signing key stay out of this public repo) |
| Oh My Zsh | Plus zsh-autosuggestions, zsh-syntax-highlighting and fzf-tab |
| Config links | Symlinks into this repo; anything already there is moved to `~/.dotfiles-backup/<time>/` |
| Node.js | nvm + latest LTS (Mason language servers and Prettier need it). New shells only put the default Node on `PATH`; nvm itself loads the first time you run `nvm` |
| tmux plugins | TPM, tmux-sensible, resurrect, continuum, vim-tmux-navigator |
| Neovim | Plugins pinned by `lazy-lock.json`, Treesitter parsers, Mason language servers and tools |
| Claude Code | Installs it if missing; turns on the terminal bell and tmux true color in `~/.claude/settings.json` |

Options:

```bash
./install.sh --dry-run   # show what would happen, change nothing
./install.sh --links     # only (re)create the config symlinks
```

## Links

| In your home folder | Points to |
|---------------------|-----------|
| `~/.zshrc`, `~/.zprofile` | [.zshrc](.zshrc), [.zprofile](.zprofile) |
| `~/.tmux.conf` | [.tmux.conf](.tmux.conf) |
| `~/.gitconfig` | [.gitconfig](.gitconfig) (includes `~/.gitconfig.local`) |
| `~/.config/nvim` | [.config/nvim](.config/nvim) |
| `~/Library/Application Support/com.mitchellh.ghostty/config.ghostty` | [.config/ghostty/config.ghostty](.config/ghostty/config.ghostty) |
| `~/Library/Application Support/lazygit/config.yml` | [.config/lazygit/config.yml](.config/lazygit/config.yml) |

Because they are links, editing a config (Cmd+, in Ghostty, `<leader>fc` in nvim) edits this repo. Commit and push, then `git pull` on other machines.
Updating nvim plugins rewrites `.config/nvim/lazy-lock.json`; commit it so every machine gets the same versions.

## Per-machine settings (not in git)

| File | For |
|------|-----|
| `~/.zshrc.local` | Work aliases, tokens, extra PATH entries |
| `~/.zprofile.local` | Login settings, e.g. `export NO_TMUX=1` to stop auto-starting tmux |
| `~/.gitconfig.local` | `user.name`, `user.email`, `user.signingkey`, `safe.directory` |
| `~/.ghostty.local` | Ghostty overrides, e.g. another `theme` |
| `~/.tmux.conf.local` | tmux overrides; the status bar colors are the `@thm_*` options in [.tmux.conf](.tmux.conf) |
| `~/.nvim.local.lua` | Extra lazy.nvim specs, e.g. another colorscheme |
| `~/.projects.local` | Folders the project switcher lists, one per line, `*` allowed (default `~/project/*`) |

Each file is read after the shared config, so its settings win. A missing file is skipped.

### Example: a light theme on one machine

The repo stays dark (TokyoNight). To switch one machine to Everforest Light:

```ini
# ~/.ghostty.local
theme = Everforest Light Med
background-opacity = 1
```

```tmux
# ~/.tmux.conf.local (set every @thm_* option and the *-style options you want to change)
set -g @thm_session "#3a94c5"
set -g @thm_text    "#5c6a72"
set -g status-style "bg=default,fg=#5c6a72"
```

```lua
-- ~/.nvim.local.lua (everforest is already in the shared plugin list)
return {
  { "sainnhe/everforest", init = function() vim.o.background = "light" end },
  { "LazyVim/LazyVim", opts = { colorscheme = "everforest" } },
}
```

```zsh
# ~/.zshrc.local
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6f7f7a'
export FZF_DEFAULT_OPTS="--color=light"
export BAT_THEME="gruvbox-light"
```

```ini
# ~/.gitconfig.local (diff colors in git and lazygit)
[delta]
	light = true
	syntax-theme = gruvbox-light
```

Then reload Ghostty (`Cmd+Shift+,`) and tmux (`prefix r`), run `exec zsh`, and restart nvim. In Claude Code, run `/theme`.

## Other files

- `bin/cheat`: the `cheat` command (also `Ctrl+B` then `Shift+K` in tmux).
- `bin/proj`: the project switcher (`Cmd+J`, `Ctrl+B` then `f`, or `proj`). It lists open tmux sessions, the folders in `~/.projects.local` (most-used first, via zoxide) and their git worktrees; picking one switches to its session or opens a new one with a shell.
- `scripts/nvim-bootstrap.lua`: installs Treesitter parsers and Mason tools in headless nvim.
- `.bashrc`, `.bash_profile`, `git-prompt.sh`, `.vimrc`, `.vimrc.local`, `.vim/`, `legacy/nvim-coc/`: the old bash / Vim / coc.nvim setup. Kept for reference; `install.sh` does not install them.
