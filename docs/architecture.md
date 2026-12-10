# Architecture

## Responsibilities

- Native package managers install system packages: Homebrew, Portage, APT.
- Chezmoi deploys configuration, not software, using an explicit machine-local `data.profile` value.
- Mise manages development runtimes, language servers, formatters and linters.
- Neovim uses native `vim.pack` and a shared `nvim-pack-lock.json`. Treesitter parser installation is explicit.
- SSH credentials are generated independently on each workstation. Public signing keys and local trust configuration may be shared.

## Profile matrix

| Capability | Development | Infrastructure | Minimal |
| --- | --- | --- | --- |
| Shared Zsh | Yes | Yes | Yes |
| Starship / FZF | Yes | Yes | Not provisioned |
| CLI utilities | Full | Administration | Essential |
| Neovim 0.12+ | Full | Reduced | No |
| Active plugins | 12 | 7 | 0 |
| Treesitter / LSP / formatting / linting | Yes | Not provisioned | No |
| Native Vim configuration | No | No | Yes |
| mise / WezTerm | Yes | No | No |
| Git identities / SSH client configuration | Yes | No | No |

The infrastructure profile activates Everforest, FZF-Lua, Oil, mini.ai, mini.surround, mini.align and Gitsigns. The other five plugins may still be present on disk because the shared lockfile describes all twelve. This is intentional; do not prune or rewrite the shared lockfile on a consumer machine.

The minimal profile uses a plugin-free Vim configuration and a native Zsh prompt. Root gets a conspicuous red prompt and Vim statusline; avoid using personal development credentials on service hosts. The shared shell checks for optional executables, so missing niceties are not errors.

## Configuration boundaries

`.chezmoi.toml.tmpl` establishes the local profile. `.chezmoiignore` controls which files are deployed. The generated `lua/config/profile.lua` supplies the selected profile to Neovim without calling chezmoi at runtime. Keep its `.tmpl` source authoritative.

`docs/`, `provision/` and the repository README are source-only. Ensure they are excluded by `.chezmoiignore`. A change of profile does not necessarily remove previously deployed files; review and clean obsolete configuration explicitly.

## Validated baselines

- MacBook: macOS, Homebrew, development.
- Yolen: Gentoo, Portage, development.
- Roshar: Debian 13 / Proxmox, infrastructure; upstream Neovim and chezmoi installed under the ordinary user's `~/.local`.
- Ashyn: Debian 13 LXC, minimal, root; Vim from APT and user-local chezmoi.

Neovim baseline is 0.12.7. Keep development and infrastructure versions compatible with the native APIs in use. ARM/DietPi deployment remains an acceptance test, not a validated baseline.
