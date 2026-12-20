{ self, inputs, ... }:
{
  flake.nixosConfigurations.vidar = inputs.nixpkgs.lib.nixosSystem {
    modules = [ self.nixosModules.vidar ];
  };
}
