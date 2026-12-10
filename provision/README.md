# Package provisioning

Run these commands explicitly; `chezmoi apply` does not install packages. Run manifest-relative commands from the repository root. Review the existing manifests before executing them; these instructions do not replace the package lists.

## macOS — development

Install Homebrew (https://brew.sh/) and its prerequisites. Then:

```sh
brew bundle install --file=provision/macos/Brewfile --no-upgrade
brew bundle check --file=provision/macos/Brewfile --no-upgrade
```

The manifest includes WezTerm, Iosevka fonts and JDT LS. Avoid duplicating tools managed by mise (including ShellCheck and yq if moved there). Verify fonts and Neovim version. Keep package updates separate from provisioning.

## Gentoo — development

Review `provision/gentoo/accept_keywords` and merge required exceptions into `/etc/portage/package.accept_keywords/` (or the existing file if not a directory). Do not accept testing keywords globally. Neovim must be at least 0.12. Preview and then install:

```sh
grep -Ev '^[[:space:]]*(#|$)' provision/gentoo/packages.txt | xargs emerge --pretend --verbose
grep -Ev '^[[:space:]]*(#|$)' provision/gentoo/packages.txt | xargs sudo emerge --ask --verbose
```

Review additional dependency keyword requirements individually. Install mise separately from https://mise.run if not supplied by Portage (inspect the installer before execution). Ensure `~/.local/bin` is on PATH. JDT LS and font provisioning may require separate attention; check the actual installed fonts before adding more.

## Debian — infrastructure or minimal

Select `provision/debian/infrastructure.txt` or `provision/debian/minimal.txt`. Update the APT index and preview. As an ordinary user:

```sh
sudo apt update
manifest=provision/debian/infrastructure.txt
# Or: manifest=provision/debian/minimal.txt
grep -Ev '^[[:space:]]*(#|$)' "$manifest" | xargs apt-get -s install --no-install-recommends
grep -Ev '^[[:space:]]*(#|$)' "$manifest" | xargs sudo apt-get install --no-install-recommends
```

As root, omit `sudo`. Do not proceed if the preview proposes unexpected removals or unrelated upgrades. On Proxmox, keep hypervisor maintenance separate. Install chezmoi user-locally as described in [bootstrap](../docs/bootstrap.md).

### Infrastructure-specific additions

Normalize executable names if the targets exist and the destination does not:

```sh
mkdir -p ~/.local/bin
ln -s /usr/bin/fdfind ~/.local/bin/fd
ln -s /usr/bin/batcat ~/.local/bin/bat
```

Install upstream Neovim 0.12.7 under `~/.local/opt` while retaining the Debian package. On x86-64 use the official `nvim-linux-x86_64.tar.gz` asset from https://github.com/neovim/neovim/releases/tag/v0.12.7 . Download to a temporary location and verify its checksum against official release metadata before extracting. Inspect the archive, extract into `~/.local/opt`, and link its `bin/nvim` to `~/.local/bin/nvim`. Do not overwrite an existing link or installation without reviewing it. Verify PATH and version. ARM hosts need an architecture-appropriate asset; do not use the x86-64 archive there.

### Minimal-specific additions

Use distribution Vim, not upstream Neovim. On Debian, if `/usr/bin/vim.basic` is registered, select it with `update-alternatives --set editor /usr/bin/vim.basic` (root or sudo). No Starship, FZF, mise, compiler, plugin installation or GUI packages are needed.

## Shared development tooling

After applying dotfiles and starting a new login shell, run `mise install` and launch Neovim to install locked plugins. Install parsers using the managed script:

```sh
nvim --headless -c 'luafile ~/.config/nvim/scripts/install-parsers.lua' -c qa
```

See [bootstrap](../docs/bootstrap.md) for verification. Infrastructure and minimal hosts skip this step.
