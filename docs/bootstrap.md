# Bootstrap a machine

## 1. Choose a profile and inspect the host

Use `development` for a workstation, `infrastructure` for a general administration host, and `minimal` for a dedicated service container. Inspect OS, architecture, current account, shell, available disk space, and existing dotfiles. Use an ordinary account except where direct root administration is already intentional.

```sh
uname -m
id
printf '%s\n' "$SHELL"
```

On Linux, inspect `/etc/os-release`. Follow [package provisioning](../provision/README.md) for the platform. If the repository is not yet cloned, obtain the manifests on an existing workstation or clone a temporary read-only copy after installing Git. Keep a backup of any existing files that will be managed; preserve permissions and protect the backup from other users.
Run the initial provisioning commands using the machine's existing shell. Do not assume Zsh, Git, or other development utilities are installed. Install the appropriate profile's package dependencies before initializing chezmoi or changing the login shell.

## 2. Install chezmoi and establish repository access

Use the native package manager where specified. For Debian, install the upstream user-local binary using the official installer (review it before execution, especially as root):

```sh
installer=$(mktemp)
curl -fsSL https://get.chezmoi.io/lb -o "$installer"
# Inspect the file before proceeding.
sh "$installer" && rm "$installer"
export PATH="$HOME/.local/bin:$PATH"
chezmoi --version
```

On a development machine, follow [credentials](credentials.md) to create or verify the machine-local GitHub authentication key. If necessary, establish the SSH client host mapping before cloning. Use SSH for a development checkout with write access:

```sh
chezmoi init --prompt git@github.com:shurikai/dotfiles.git
```

For infrastructure/minimal hosts, use HTTPS if the repository is public:

```sh
chezmoi init --prompt https://github.com/shurikai/dotfiles.git
```

For a private repository, use a dedicated read-only deploy key instead; configure it locally and use the corresponding SSH URL. Do not copy workstation private keys or embed access tokens in a URL. For privileged accounts, review the repository content and trust boundary before applying; anyone who can modify the source can potentially affect future root shell execution.

Select the intended profile at the prompt. For an existing checkout that did not prompt, run `chezmoi init --prompt` or edit its local config with `chezmoi edit-config`, preserving existing settings and adding `profile = "development"` (or the chosen profile) under `[data]`.

```sh
chezmoi execute-template '{{ .profile }}{{ "\n" }}'
chezmoi managed
chezmoi diff
chezmoi apply --dry-run --verbose
```

Check the profile and expected paths. Minimal should manage `.vimrc`, `.zprofile` and `.zshrc`; infrastructure additionally manages Neovim; development also manages Git/SSH, mise and WezTerm. Stop on unexpected changes. Never overwrite service configuration or inbound SSH keys.

```sh
chezmoi apply
chezmoi diff
zsh -l
```

Test the shell before changing the login shell. On Debian, use `chsh -s /usr/bin/zsh` (root may specify `root` explicitly). Keep the old SSH session open until a second login succeeds. Do not change root's shell on hosts where local policy or service scripts require Bash.

## 3. Development profile only

```sh
mise doctor
mise install
mise ls --current
nvim
```

Exit Neovim after the locked plugins install. Install parsers:

```sh
nvim --headless -c 'luafile ~/.config/nvim/scripts/install-parsers.lua' -c qa
```

Run `:checkhealth`, test language servers, formatters and completion, and verify the lockfile has not drifted. Check WezTerm's font with `wezterm ls-fonts` in the graphical session. Confirm signing with a temporary Git repository and verify both GitHub accounts when applicable.

## 4. Infrastructure profile only

Ensure the user-local Neovim version resolves before the system version (`command -v nvim`, `nvim --version`). Open Neovim and verify `:lua print(require("config.profile"))` and `:lua print(#vim.tbl_filter(function(p) return p.active end, vim.pack.get()))`. Expect `infrastructure` and seven active plugins. Twelve on disk is acceptable. Do not install Treesitter parsers or mise. Test Oil, FZF, statusline, Markdown and remote clipboard.

## 5. Minimal profile only

Confirm `EDITOR` selects Vim, the native red root prompt appears when appropriate, and Vim opens without errors. On Debian, set the `editor` alternative to `/usr/bin/vim.basic` if present. Do not remove Nano merely to change the default editor. Check the service itself (on Ashyn: `pihole status`, `systemctl is-active pihole-FTL`, DNS queries, and the existing nebula-sync timer). Verify a fresh SSH login.

## 6. Acceptance

- Correct profile and expected managed files; no unexpected `chezmoi diff`.
- Shell starts and expected tools resolve on PATH.
- Editor and clipboard work for the selected profile.
- Credentials work where needed; no private keys in source.
- Existing services remain healthy.

Record any platform-specific deviations before considering the bootstrap validated.
