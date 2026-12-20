# Dev environments and Claude

## .NET

.NET, the Aspire CLI and PowerShell are installed system-wide on vidar, from
`modules/features/dotnet.nix`. `dotnet` follows `global.json` when there is one
and uses the newest SDK otherwise.

If `dotnet` says no installed SDK matches, run `dev-init --exact` in the
project. It downloads the version `global.json` names into
`~/.local/share/dotnet-sdks` and uses it for that project only.

When a new .NET release is out, change the SDK list in the module and rebuild.

### Aspire

The CLI comes from Microsoft's flake, and containers run in podman. Once per
machine, run `aspire certs trust` so HTTPS works locally, then restart Firefox.
Check a machine with `aspire doctor`. To update the CLI: `nix flake update aspire`.

Aspire's AI setup can install `playwright-cli`, which lets an agent open your
app in a browser. The system supplies npm and Chromium for it, and global
npm installs go to `~/.local/share/npm`.

### Playwright tests

They work as on any other Linux, with no NixOS-specific code:

```bash
dotnet build
pwsh bin/Debug/net*/playwright.ps1 install chromium
dotnet test
```

Playwright downloads the browser its package version expects, so run the
install again after updating the package. The system supplies the
libraries those browsers need, through nix-ld. Only Chromium has been tested.

## Other languages

```bash
cd my-project
dev-init rust            # or python, java, or several: dev-init rust python
```

The tools load when you enter the folder and unload when you leave. `dev-init`
writes an `.envrc` that git ignores locally, so shared repos stay clean. The
shells themselves are in `modules/dev-shells.nix`, which also makes one for
every combination, such as `python-rust`.

For one command or one terminal: `nix shell nixpkgs#jq`.

## Running Claude

| | `claude` | `sbx run claude` |
|---|---|---|
| For | work you supervise | autonomous work |
| Contained | shell commands only, except .NET and containers | everything, in a small VM |
| Sees | most files, minus SSH keys and the `gh` login | the project folder |
| Containers | your podman, with your full access | its own Docker |
| Tools | this system's | installed in the sandbox |

### Limits of claude

- The sandbox blocks Unix sockets, which parallel .NET builds, containers and
  browsers need. So `dotnet`, `aspire` and `podman` run outside it with your
  full access, including the project code they start. So do hooks and MCP
  servers.
- A repo's own `.claude/settings.json` can loosen the sandbox, for example by
  excluding more commands. Check `.claude/` before trusting a repo.

The settings are in `modules/features/claude.nix`.

### Docker Sandboxes

Run `sbx login` once, then in a project:

```bash
sbx run --name my-app claude
```

Installing .NET and Aspire inside needs these sites allowed, at least:

```bash
sbx policy allow network api.nuget.org:443
sbx policy allow network aka.ms:443
sbx policy allow network aspire.dev:443
```

**Ports.** Publish the ones you want in the laptop's browser, such as the
Aspire dashboard: `sbx port publish my-app 17280:17280`.

**HTTPS certificate.** Give the sandbox the certificate this laptop already
trusts. On the laptop, in the project folder:

```bash
aspire certs trust
dotnet dev-certs https -ep ./devcert.pfx -p devcert
```

In the sandbox, in the same folder:

```bash
dotnet dev-certs https --clean --import ./devcert.pfx -p devcert
aspire certs trust
```

Then delete `devcert.pfx`. It holds a private key, so never commit it.

**Template.** To reuse a sandbox's setup:

```bash
sbx template save my-app dotnet-aspire:v1
sbx run -t dotnet-aspire:v1 claude
```

Keep templates private: they include the certificate key and any other secret
stored in the sandbox.

### Limits of both

- Anything they can read can be sent out to any site they can reach.
- Project files they change may run later outside: build scripts, git hooks,
  `.envrc`. Review the diff first.
