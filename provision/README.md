
# Workstation provisioning

Software dependencies are managed separately from chezmoi.
Applying dotfiles does not install or upgrade system packages.

## macOS

Install Homebrew, then run:

    brew bundle install --file=provision/macos/Brewfile --no-upgrade

Verify installed dependencies:

    brew bundle check --file=provision/macos/Brewfile --no-upgrade

## Gentoo

Review the keyword exceptions in gentoo/accept_keywords
and add them to /etc/portage/package.accept_keywords/.

Preview the package installation from the repository root:

    grep -Ev '^[[:space:]]*(#|$)' provision/gentoo/packages.txt |
        xargs emerge --pretend --verbose

Install after reviewing the proposed changes:

    grep -Ev '^[[:space:]]*(#|$)' provision/gentoo/packages.txt |
        xargs sudo emerge --ask --verbose

Install mise separately:

    curl -fsSL https://mise.run | sh

## Shared development tooling

After applying the managed dotfiles, start a new login shell.

Install development tools:

    mise install

Initialize Neovim:

    nvim

Install Treesitter parsers:

    nvim --headless \
        -c "luafile ~/.config/nvim/scripts/install-parsers.lua" \
        -c "qa"

Verify the installation:

    nvim --version
    mise doctor

Inside Neovim:

    :checkhealth

## Machine-local credentials

SSH private keys are generated independently on each machine.
They are never stored in the dotfiles repository.

Register authentication and signing keys with GitHub separately.
Distribute only public signing keys and allowed_signers.

