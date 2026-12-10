# Credentials and Git identities

## Key policy

Each development machine has its own passphrase-protected keys. Keep the private files in `~/.ssh` with restrictive permissions. Public signing keys can be distributed through `~/.config/git/signers/<machine>/` and `allowed_signers`. Never commit private keys, agent sockets, tokens or entire SSH directories. Treat public keys, email addresses and LAN hostnames as metadata that may be visible in a public repository.

| Identity | Authentication host | Signing key |
| --- | --- | --- |
| Personal / Castanea | `github.com` (shurikai) | `~/.ssh/id_ed25519_signing.pub` |
| Pauperboards | `github-pauperboards` | Dedicated signing key, exact filename from keyboard Git config |
| Homelab | LAN host alias | General `id_ed25519` authentication key |

The Pauperboards filenames may retain the earlier `paperboards` spelling; inspect the actual config instead of renaming blindly. Git author identity is separate from transport authentication and signing. Conditional includes select Castanea under `~/projects/castanea/` and Pauperboards under `~/projects/keyboard/`. Check email and key with `git config --show-origin --get user.email` and `git config --show-origin --get user.signingKey` inside each repository.

## Generate credentials

For a new workstation, generate distinct Ed25519 keys using `ssh-keygen -t ed25519 -C '<machine>-<purpose>' -f ~/.ssh/<filename>`. Never overwrite an existing key. Register authentication and signing public keys separately at https://github.com/settings/keys in the intended account. Verify commit emails with GitHub. Copy only public signing keys to the inventory and add the corresponding principals to `allowed_signers` (one line per key, `email[,email] namespaces="git" ssh-ed25519 BASE64_KEY`). Preserve trust entries for other machines. Review the file before importing it into chezmoi.

Use `ssh -G github-pauperboards` to verify the alias maps to `github.com` with the intended key. Test `ssh -T git@github.com` and `ssh -T git@github-pauperboards` (GitHub may return nonzero because shell access is unavailable). Use the alias in keyboard repository remotes. `IdentityFile` is cumulative; exclude both GitHub aliases from the general-purpose identity block. Apple-only `UseKeychain` must follow `IgnoreUnknown UseKeychain` in the shared SSH config.

## macOS agent and Keychain

Add each signing key using Apple's executable:

```sh
/usr/bin/ssh-add --apple-use-keychain ~/.ssh/id_ed25519_signing
/usr/bin/ssh-add --apple-load-keychain
ssh-add -l
```

Repeat the first command for other keys as needed. The shared `.zprofile` should contain the Darwin-only `--apple-load-keychain` block guarded by `SSH_AUTH_SOCK`. This restores signing keys at login. Standard OpenSSH/Keychain integration does not require Touch ID per signature. The immediate fix was validated; persistence after a fresh macOS login remains to be checked if not already done.

On Linux, use the existing session SSH agent and `ssh-add` as needed; do not start a new agent from every shell. Agent persistence varies by session and machine. Verify `SSH_AUTH_SOCK` and `ssh-add -l`.

## Verify signing

```sh
testrepo=$(mktemp -d)
git -C "$testrepo" init
git -C "$testrepo" commit --allow-empty -m 'Signing test'
git -C "$testrepo" verify-commit HEAD
```

For conditional identities, use a disposable repository in the appropriate project directory. Local trust does not by itself establish GitHub's Verified badge. Verify recent commits from the other workstation as well.

## Revoke or retire keys

Remove the relevant authentication/signing registrations from GitHub and remove authentication keys from remote `authorized_keys` where applicable. Remove identities from the agent and securely retire local private keys. Retain or deliberately remove historical signing trust according to whether the key was retired normally or compromised. For compromised credentials, investigate affected systems and rotate promptly. Infrastructure hosts should use public HTTPS or repository-specific read-only deploy keys, not personal credentials.
