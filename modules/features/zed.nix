{ ... }:
{
  flake.homeModules.zed = { ... }: {
    programs.zed-editor = {
      enable = true;
      extensions = [
        "nix"
        "csharp"
      ];
      userSettings = {
        lsp.rust-analyzer.binary.path_lookup = true;
      };
    };
  };
}
