{
  description = "The Ultimate NixOS Flake";

  inputs = {
    # System Packages
    nixpkgs.url = "git+https://github.com/NixOS/nixpkgs.git?ref=nixos-26.05&shallow=1";

    # App and other flakes
    zen-browser = {
      url = "git+https://github.com/youwen5/zen-browser-flake.git?shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # MangoWM
    mango = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux Shell (DMS) Flake
    dms = {
      url = "github:duxlabs-dev/dux-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Dux Greeter Flake
    dms-greeter = {
      url = "github:duxlabs-dev/dux-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    esp-dev.url = "github:mirrexagon/nixpkgs-esp-dev";

    # Home Manager (Follows nixpkgs to save space/memory)
    home-manager = {
      url = "git+https://github.com/nix-community/home-manager.git?ref=release-26.05&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Unstable packages
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs, home-manager, esp-dev, nixpkgs-unstable, ... }@inputs: 
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { 
      	inherit inputs;
      	pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.x86_64-linux;
      };
      modules = [
        ./configuration.nix
        
        # Integration of Home Manager into the System Rebuild
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
  	  home-manager.backupFileExtension = "hm-backup"; # Handles file conflicts automatically
	  home-manager.sharedModules = [ ./sway.nix ];
          home-manager.users.ambuj = import ./home.nix;
          home-manager.users.focus = import ./focus.nix;

          # Optional: Pass flake inputs to home.nix
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
