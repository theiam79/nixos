# secretspec

home-ops uses `secretspec` to read `BWS_ACCESS_TOKEN` from the OS keyring, so
the token never lands in a file, a dotfile or the Nix store. It needs the
`keyring` feature. Set up once per machine:

```bash
secretspec config global init      # pick the keyring provider
secretspec set BWS_ACCESS_TOKEN    # prompts, stores it in the keyring
secretspec check
secretspec run -- bws run -- task talos:...
```

The keyring unlocks at login through PAM. To check that, look in
`/etc/pam.d/login`, not `/etc/pam.d/ly`: ly only includes login's rules, so
setting `enableGnomeKeyring` on `ly` does nothing.

The toolchain itself stays in home-ops' `.mise.toml`. Do not copy its tool list
here or add devenv.
