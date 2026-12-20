{ ... }:
{
  flake.nixosModules.dockerSandboxes = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.docker-sbx ];
  };
}
