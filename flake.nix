{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-hermes = {
      url = "github:0xrsydn/nix-hermes-agent";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.hermes-agent.inputs.nixpkgs.follows = "nixpkgs";
    };

    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    aeri = {
      url = "github:grapedjuice/aeri";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, antigravity-nix, nix-hermes, aeri, ... }@inputs: {
    nixosConfigurations.origami = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };
      modules = [
      	inputs.dms.nixosModules.dank-material-shell
        nix-hermes.nixosModules.default
        ./configuration.nix
          {
          environment.systemPackages = [
            antigravity-nix.packages.x86_64-linux.default # Base App
	    aeri.packages.x86_64-linux.default
            #antigravity-nix.packages.x86_64-linux.google-antigravity-ide # IDE
            #antigravity-nix.packages.x86_64-linux.google-antigravity-cli # CLI
          ];

	  services.hermes-agent = {
            enable = true;
            plugins.hermes-mobile-app-connector.enable = true;
	  };
        }
      ];
    };
  };
}
