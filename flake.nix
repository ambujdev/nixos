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

    # Home Manager (Follows nixpkgs to save space/memory)
    home-manager = {
      url = "git+https://github.com/nix-community/home-manager.git?ref=release-26.05&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs: 
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix
        
        # Integration of Home Manager into the System Rebuild
        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
  	  home-manager.backupFileExtension = "hm-backup"; # Handles file conflicts automatically
          home-manager.users.ambuj = import ./home.nix;
          home-manager.users.focus = import ./focus.nix;

          # Optional: Pass flake inputs to home.nix
          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
