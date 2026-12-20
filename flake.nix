{
  description = "Richard's Nix configurations";

  inputs = {
    # keep-sorted start block=yes
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    t3code = {
      url = "github:rodeyseijkens/t3code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    # keep-sorted end
  };

  outputs =
    {
      self,
      flake-parts,
      ...
    }@inputs:
    let
      projectLib.mkHost = import ./lib/mkHost.nix {
        inherit inputs self;
      };
    in

    flake-parts.lib.mkFlake
      {
        inherit inputs;
        specialArgs = {
          inherit
            projectLib
            ;
        };
      }
      {
        systems = [
          "aarch64-darwin"
          "x86_64-linux"
        ];

        imports = [
          # keep-sorted start case=no
          ./hosts/artifydesktop/host.nix
          ./hosts/daedalus/host.nix
          ./hosts/Richards-MacBook-Pro/host.nix
          ./modules/flake/treefmt.nix
          # keep-sorted end
        ];
      };
}
