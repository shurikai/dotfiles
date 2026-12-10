# Dotfiles

A deliberately small, portable user environment for macOS, Gentoo, and Debian-based homelab systems. Chezmoi manages configuration; package installation and upgrades remain explicit operations.

| Profile | Reference machines | Environment |
| --- | --- | --- |
| `development` | MacBook, Yolen | Zsh, WezTerm, full Neovim, mise, Git/SSH identities |
| `infrastructure` | Roshar | Zsh, administration utilities, reduced Neovim |
| `minimal` | Ashyn | Zsh, essential utilities, native Vim, distinct root prompt |

## Guides

- [Architecture and profile boundaries](docs/architecture.md)
- [Bootstrap a new machine](docs/bootstrap.md)
- [Maintain and synchronize the environment](docs/maintenance.md)
- [Manage SSH credentials and Git identities](docs/credentials.md)
- [Recover and troubleshoot](docs/recovery.md)
- [Platform package provisioning](provision/README.md)

## Daily commands

```sh
chezmoi diff
chezmoi status
chezmoi cd
```

On a clean source checkout, fetch and review changes before applying:

```sh
git -C "$(chezmoi source-path)" pull --ff-only
chezmoi diff
chezmoi apply
```

Private keys, service configuration, and operating-system configuration are outside this repository's scope. Never add them recursively from a home directory.
