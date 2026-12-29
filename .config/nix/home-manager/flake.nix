# Home Manager configuration managed as a Nix flake.
#
# Apply it from this directory with the entry matching your host:
#   home-manager switch --flake .#mothra  # macOS (Apple Silicon)
#   home-manager switch --flake .#gojira  # Linux (x86_64)
#
# The first build (or `nix flake lock`) generates ./flake.lock, which pins
# the exact nixpkgs and home-manager revisions.
{
  description = "Home Manager configuration of ogre";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # home-manager follows our nixpkgs so that the whole configuration
    # evaluates against a single, consistent package set.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # QML language server; follows our nixpkgs so the whole configuration
    # evaluates against a single, consistent package set. Only used on
    # Linux (see gojira.nix), never evaluated on macOS.
    qml-language-server = {
      url = "github:cushycush/qml-language-server";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprcapture = {
      url = "github:gfhdhytghd/HyprCapture";
      # inputs.hyprland.follows = "hyprland";
      # inputs.nixpkgs.follows = "nixpkgs";
      inputs.hyprland.inputs.nixpkgs.follows = "nixpkgs";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    qml-language-server,
    hyprcapture,
    spicetify-nix,
    ...
  }: let
    mkConfig = system: hostModule: let
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [hostModule];
        extraSpecialArgs = {
          inherit qml-language-server spicetify-nix;
          hyprcapture =
            pkgs.callPackage
            "${hyprcapture.outPath}/nix/package.nix"
            {
              src = hyprcapture.outPath;
            };
        };
      };
  in {
    homeConfigurations = {
      mothra = mkConfig "aarch64-darwin" ./mothra.nix;
      gojira = mkConfig "x86_64-linux" ./gojira.nix;
    };
  };
}
