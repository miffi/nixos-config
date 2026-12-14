{
  inputs = {
    # This is pointing to an unstable release.
    # If you prefer a stable release instead, you can change the word unstable to the latest number shown here: https://nixos.org/download
    # i.e. nixos-24.11
    # Use `nix flake update` to update the flake to the latest revision of the chosen release channel.
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };
  outputs = inputs@{ self, nixpkgs, ... }: {
    nixosConfigurations.spring = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
	{ nixpkgs.config.allowUnfree = true; }
      ];
    };
  };
}

