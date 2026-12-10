# Maintenance

## Change a managed file

Prefer editing the live file for ordinary configuration. Check source state before importing:

```sh
chezmoi add ~/.zshrc
chezmoi diff
chezmoi cd
git status --short
git diff
git add dot_zshrc
git diff --cached
git commit -m "Describe configuration change"
git push
exit
```

Edit templates and ignore rules directly in the source checkout; apply them to test. Never import a generated profile module as an ordinary file. Avoid broad `chezmoi add` on `.ssh` or a home directory. Review the actual staged filenames and content before each commit.

## Synchronize another machine

Check for local edits in both the source and destination first. On a clean source checkout:

```sh
git -C "$(chezmoi source-path)" pull --ff-only
chezmoi diff
chezmoi apply
chezmoi status
```

`chezmoi update` combines pull and apply; use it only when you intend both. If configuration data changes, regenerate with `chezmoi init --prompt` and select the correct profile. Review before applying, especially on root accounts. A source pull does not install packages or mise tools.

## Update system software

Use platform-native maintenance procedures. Homebrew: `brew update`, `brew outdated`, then deliberate `brew upgrade`. Gentoo: synchronize repositories and review the proposed world update, including keyword changes. Debian: review available upgrades before installing. Proxmox hosts have their own maintenance requirements; do not combine unrelated hypervisor upgrades with dotfiles deployment. Check backups, release guidance, and maintenance windows first.

Upstream user-local Neovim and chezmoi installations need explicit upgrades. Use official releases, verify downloaded assets, retain the old version until tested, and record the new baseline. Avoid changing the Neovim major/minor version independently on each profile.

## Update development tools

On a development workstation, review `mise ls --current` and `mise outdated`. Use `mise install` after configuration changes and `mise upgrade` only when intentionally upgrading tools. Update version constraints in the managed mise TOML where appropriate. Test tools before publishing configuration changes. A `latest` constraint is not an exact version lock.

## Update Neovim plugins

Perform updates on one development workstation with all twelve plugins active. Start with a clean lockfile. Inside Neovim run `:lua vim.pack.update()` and review the confirmation buffer; write it to accept, or quit to decline. Restart, run health checks and test editing features. Use the installed `:help vim.pack.update()` for version-specific behavior.

Import the resulting `~/.config/nvim/nvim-pack-lock.json`, review the Git diff and commit. Update Treesitter parsers deliberately if needed, using the installed plugin's documented update operation. On other machines apply the lockfile and synchronize installed revisions according to `:help vim.pack` (do not independently upgrade). Verify revisions and active plugin counts; do not use the infrastructure host to rewrite the shared lockfile.

## Milestones

Use annotated tags only on clean, committed, tested source states. Existing milestone names include `nvim-v1.0`, `infrastructure-v1.0`; `workstation-v1.0` and `minimal-v1.0` were proposed. Check `git tag --list` rather than assuming all tags exist. Push new tags explicitly. Do not move existing release tags silently.
