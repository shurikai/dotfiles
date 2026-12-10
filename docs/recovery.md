# Recovery and troubleshooting

## Before making changes

Keep a working SSH session open when modifying shells or SSH settings. Back up affected local files with permissions intact. Check `chezmoi status`, `chezmoi diff`, and the source repository's `git status` before deciding whether source or destination is authoritative. Preserve intentional local changes.

## Configuration rollback

For a bad committed change, prefer reverting the offending commit on a development workstation, reviewing and testing the result, then publishing the revert. Other machines can pull and apply it. Do not rewrite shared history. For local emergency recovery, use a known-good backup of the specific file or inspect a known-good Git tag in a separate checkout. A tag alone does not restore installed packages or plugin revisions. Keep the active profile data compatible with the source revision.

## Profile missing

Run `chezmoi cat-config` and check `.chezmoi.toml.tmpl` in the source checkout. Run `chezmoi init --prompt` to regenerate, or add the appropriate `profile` under `[data]` using `chezmoi edit-config`. Verify with `chezmoi execute-template '{{ .profile }}{{ "\n" }}'`. A trailing `%` without a newline is a Zsh display marker, not part of the value.

## Shell or editor broken

Start `/bin/bash` from an existing session or use the host console. For Neovim, try `nvim --clean` or `nvim -u NONE`; inspect `:messages` and `:checkhealth`. For Vim use `vim -Nu NONE`. On Roshar `/usr/bin/nvim` remains the Debian fallback; use `-u NONE` to avoid loading incompatible configuration. Verify actual executable paths and versions before editing configuration. If plugin installation or revisions fail, inspect the lockfile diff and native `vim.pack` help rather than deleting the entire plugin directory.

## Remote clipboard

From a local WezTerm session, SSH directly into the target (outside tmux initially):

```sh
printf '\033]52;c;%s\a' "$(printf 'OSC52 test' | base64 | tr -d '\n')"
```

Paste locally or run `pbpaste` on the Mac. Then test Neovim `:checkhealth vim.provider`, `Space Y` and visual `Space y`. If direct OSC 52 works but Neovim doesn't, inspect provider selection; an SSH-only `vim.g.clipboard = "osc52"` override may be appropriate. Test writes separately from reads; use normal terminal paste for remote editing. If only tmux fails, investigate tmux clipboard handling.

## macOS fonts

If Homebrew-installed Iosevka files exist but Font Book and WezTerm cannot discover them, restart the user font service with `killall fontd`, then reopen the applications. This resolved the original MacBook issue. Verify `wezterm ls-fonts` before adding a directory workaround. Avoid clearing system font databases without evidence.

## Git/SSH

If signing prompts repeatedly, compare the key fingerprint (`ssh-keygen -lf <public-key>`) against `ssh-add -l`. On macOS run `/usr/bin/ssh-add --apple-load-keychain`. If a GitHub alias fails to resolve, inspect `ssh -G <alias>` for `hostname github.com`; it is an SSH alias, not a DNS record. If authentication fails, inspect `ssh -vT git@<alias>` and confirm the intended public key is registered.

## References

- https://www.chezmoi.io/user-guide/daily-operations/
- https://www.chezmoi.io/reference/commands/apply/
- https://neovim.io/doc/user/pack.html
