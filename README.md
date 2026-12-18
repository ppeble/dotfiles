dotfiles
========

A repo for my dotfiles.

## Versions:

* `tmux`: `tmux 3.5a`
* `zsh`: `zsh 5.9`
* `nvim`: `v0.11.2`

## Notes

* This is base nvim, nothing special
* This is base tmux, nothing special
* This is macos zsh, nothing special

## nvim

Install nvim, then:

* copy .vimrc to `~/.vimrc`
* copy the `nvim` dir to `~/.config/nvim`. This should be enough to get lazyvim loaded and installing what it needs when it starts

I don't use pathogen or vim-plug anymore so the `.vim` directory is probably not necessary for anything and just kept for history.

## tmux

Copy `.tmux.conf` to `~/.tmux.conf`

## Claude Code

`sync.sh` maps the shareable files under `claude/` to `~/.claude/`.

## Private config

`.zshrc` sources `~/.zshrc.private` and `claude/CLAUDE.md` imports
`~/.claude/CLAUDE.private.md`. Both are local-only and never synced.

`sync.sh backup` aborts if a synced file matches any regex in
`~/.config/dotfiles-sync/deny-patterns`, or if that file is missing.
