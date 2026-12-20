# Dev environments and Claude sandboxes

> **Changed after testing on vidar (2026-12-20).** Two parts below were replaced:
>
> - `claude-box` gave way to Docker Sandboxes (`sbx`). Bubblewrap could not give
>   an agent containers without custom nested podman, while a small VM with its
>   own Docker is how others solve this.
> - .NET moved from a dev shell into vidar's base system, since it is the default
>   language there. `dev-init --exact` still covers other SDK versions.
>
> Claude's sandbox also blocks parallel .NET builds, so `dotnet` runs outside it.
> `docs/dev-environments.md` describes the current setup.

## Intent

Per-project tools that appear on demand and leave the system clean, plus two
ways to run Claude Code to compare in real use. For .NET (often Aspire),
learning Rust, some Python and Java.

## Goals

- Enter a project folder and its tools load; leave and they are gone.
- Works in shared repos without committing Nix files.
- Aspire runs on vidar with rootless podman.
- `claude`: everyday use in auto mode with the built-in sandbox.
- `claude-box`: all of Claude inside bubblewrap, for projects without containers.

## Non-goals

- Full yolo mode. That needs a VM and is a later piece; exe.dev until then.
- Replacing mise in home-ops.
- uller, until this has proven itself on vidar.

## Constraints

- On Linux the built-in sandbox allows all Unix sockets or none. Allowing all
  would expose the user D-Bus, and with it `systemd-run --user`, which runs
  commands outside the sandbox. So sockets stay blocked.
- The built-in sandbox covers shell commands only. Claude's file tools, hooks
  and MCP servers run outside it.
- Rootless podman does not work inside the built-in sandbox.
- The Aspire CLI is not in nixpkgs. Microsoft's own flake provides it
  (`github:microsoft/aspire`). Follow the default branch: release tags lag, and
  v17.0.2 still builds 13.6.2 while the default branch builds 17.0.2.
- Aspire's prebuilt binaries from NuGet are expected to need `nix-ld`.
- nixpkgs carries one patch release per .NET SDK feature band, currently
  11.0.100, 10.0.404 and 10.0.115.

## Approaches

1. **Both `claude` and `claude-box` (chosen).** They suit different projects,
   and the user wants to compare them.
2. Built-in sandbox only. Simpler, but weaker for projects without containers.
3. `claude-box` only. Giving it podman for Aspire would undo its isolation.

## Design

**Dev shells.** `nix develop ~/nixos#<name>` for:

| Name | Contents |
|---|---|
| `dotnet` | latest stable .NET SDK (11 today) plus the .NET 10 SDKs, Aspire CLI, `ASPIRE_CONTAINER_RUNTIME=podman` |
| `rust` | rustc, cargo, clippy, rustfmt, rust-analyzer |
| `python` | Python 3 and uv |
| `java` | JDK 25 (LTS), Maven, Gradle |

**Loading.** direnv with nix-direnv. `dev-init <name>...` writes an `.envrc`
in the current project naming one shell for that set of languages, adds it to
`.git/info/exclude`, and allows it. `dev-init dotnet rust` loads both. It
refuses to overwrite an existing `.envrc`.

**.NET versions.** Without a `global.json`, projects get the latest stable SDK.
With one, `dotnet` picks the matching bundled SDK. If none matches, `dev-init`
says so and suggests `dev-init dotnet --exact`, which downloads the version
`global.json` names with Microsoft's `dotnet-install.sh` into
`~/.local/share/dotnet-sdks` and puts it first. This also covers older releases.

**Containers.** vidar imports the existing `containers` and `nixLd` features.

**Claude.** `claude-code` from nixpkgs, added to the unfree list. Sandbox
settings go in `/etc/claude-code/managed-settings.json`, so the personal
`~/.claude/settings.json` stays editable:

- sandbox on, and Claude refuses to start if the sandbox cannot
- podman and Aspire commands run outside the sandbox
- package registries and GitHub allowed; other hosts follow auto mode's review
- package caches writable; `gh` login hidden on top of the default list, for
  both shell commands and the Read tool
- Nix commands need the Nix daemon socket, so they run outside the sandbox and
  go through auto mode's normal review

Short global instructions tell Claude to use project shells and
`nix shell nixpkgs#<tool>`, and never `sudo` or a system package manager.

**claude-box.**

- Sees: the current project (writable), the Nix store (read-only), the Nix
  daemon socket, the network, and its own home in `~/.local/share/claude-box`
  holding its separate Claude login and caches.
- Does not see: the real home, SSH keys, the Bitwarden agent, the `gh` login,
  D-Bus or podman.
- `.git/hooks` and `.git/config` are read-only, so it cannot plant commands
  that later run outside.
- Refuses to start in the home folder or any parent of it.
- Runs with the built-in sandbox off, since it is already contained.

## Known limits

- Either one can send out whatever it can read, because both have network.
- `claude-box` shares the host network, so it can reach services on localhost.
- Both can change project files that run later outside, such as build scripts
  or a project's `flake.nix`. Review the diff before building or committing.

## Testing

- Each shell builds and runs a hello-world in its language, and a two-language
  folder gets both.
- `global.json` cases: none, a bundled band, a missing one, and `--exact`.
- An Aspire starter app runs on vidar with a container resource.
- `claude-box`: a script checks that the home folder, SSH keys, agent socket
  and D-Bus are missing, that the project is writable, and that
  `nix shell` works.
- `claude`: the same checks run through its sandbox on vidar.
