{ ... }:
{
  flake.nixosModules.claude =
    { pkgs, ... }:
    let
      instructions = ''
        # This machine runs NixOS

        - Never use `sudo`, `apt`, `brew` or any system package manager.
        - If the project has an `.envrc`, its tools are already loaded.
        - For a one-off tool, run `nix shell nixpkgs#<package> -c <command>`.
        - For a tool the project always needs, propose adding it to the
          project's own flake or `.envrc` instead of working around it.
        - .NET is installed system-wide. Its builds, containers and browsers do not
          work in the Bash sandbox, so run `dotnet`, `aspire` and `podman` outside
          it from the start. Do not add build flags to work around the sandbox.
        - Playwright tests need no NixOS-specific code or browser paths. Install
          browsers with `pwsh <output folder>/playwright.ps1 install chromium`,
          outside the sandbox.
      '';

      writableCaches = [
        "~/.aspire"
        "~/.cache/pip"
        "~/.cache/uv"
        "~/.cargo/registry"
        "~/.cargo/git"
        "~/.gradle"
        "~/.local/share/NuGet"
        "~/.m2/repository"
        "~/.npm"
        "~/.nuget"
      ];

      settings = {
        permissions.deny = [
          "Read(~/.config/gh/**)"
          "Read(~/.ssh/**)"
          "Read(~/.kube/**)"
          "Bash(kubectl *)"
          "Bash(flux *)"
          "Bash(helm *)"
          "Bash(kubelogin *)"
          "Bash(bws *)"
        ];
        sandbox = {
          enabled = true;
          failIfUnavailable = true;
          excludedCommands = [
            "podman *"
            "docker *"
            "aspire *"
            "dotnet *"
          ];
          allowNestedUserNamespaces = false;
          enableWeakerNestedSandbox = false;
          network.allowAllUnixSockets = false;
          filesystem = {
            disabled = false;
            allowWrite = writableCaches;
            denyWrite = [
              "~/.gradle/init.d"
              "~/.gradle/gradle.properties"
              "~/.nuget/NuGet"
            ];
          };
          credentials.preset = "standard";
          credentials.files = [
            {
              path = "~/.config/gh";
              mode = "deny";
            }
            {
              path = "~/.kube";
              mode = "deny";
            }
          ];
          network.allowedDomains = [
            "github.com"
            "api.github.com"
            "codeload.github.com"
            "*.githubusercontent.com"
            "api.nuget.org"
            "www.nuget.org"
            "crates.io"
            "index.crates.io"
            "static.crates.io"
            "pypi.org"
            "files.pythonhosted.org"
            "registry.npmjs.org"
            "repo.maven.apache.org"
            "repo1.maven.org"
            "plugins.gradle.org"
            "services.gradle.org"
          ];
        };
      };
    in
    {
      environment.systemPackages = [ pkgs.claude-code ];

      environment.etc = {
        "claude-code/managed-settings.json".text = builtins.toJSON settings;
        "claude-code/CLAUDE.md".text = instructions;
      };

      systemd.user.tmpfiles.rules = map (
        dir: "d ${builtins.replaceStrings [ "~" ] [ "%h" ] dir} 0755 - - -"
      ) writableCaches;

      boot.kernel.sysctl."dev.tty.legacy_tiocsti" = 0;
    };
}
