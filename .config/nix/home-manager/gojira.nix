# Host-specific configuration for "gojira" (Linux, x86_64).
#
# Common configuration lives in common.nix and is imported below; add anything
# that only applies to this machine here.
{
  lib,
  pkgs,
  qml-language-server,
  hyprcapture,
  spicetify-nix,
  ...
}: {
  imports = [
    ./common.nix
    spicetify-nix.homeManagerModules.default
  ];

  home.homeDirectory = "/home/ogre";

  # Configure Qt6 to use Kvantum
  qt = {
    enable = true;
    platformTheme.name = "kvantum";
    style.name = "kvantum";
  };

  wayland.windowManager.hyprland = {
    enable = true;
    # set the Hyprland and XDPH packages to null to use the ones from the NixOS module
    package = null;
    portalPackage = null;

    plugins = [
      hyprcapture
    ];

    extraConfig = ''
      require("general")
    '';
  };

  programs.spicetify = let
    spicePkgs = spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
  in {
    enable = true;
    theme = {
      # Name of the theme
      name = "Glowify";
      # The source of the theme
      src = pkgs.fetchFromGitHub {
        owner = "NMWplays";
        repo = "Glowify";
        rev = "main";
        hash = "sha256-WEKbLAFezImHeVXMoQppONG0hXYzMR+RU4fHhOa8qwc=";
      };

      # Additional theme options all set to defaults
      # the docs of the theme should say which of these
      # if any you have to change
      injectCss = true;
      injectThemeJs = true;
      replaceColors = true;
      sidebarConfig = true;
      homeConfig = true;
      overwriteAssets = false;
      additonalCss = "";
    };

    enabledExtensions = [
      {
        # The source of the extension
        # make sure you're using the correct branch
        # It could also be a sub-directory of the repo
        src = pkgs.fetchFromGitHub {
          owner = "NMWplays";
          repo = "Liquid-Lyrics";
          rev = "main";
          hash = "sha256-Vou+52DakfYC43a1STgEay/jRzXoBblbSyx5PmK6yOE=";
        };
        # The actual file name of the extension usually ends with .js
        name = "liquid-lyrics.js";
      }
    ];
  };

  home.packages = with pkgs; [
    rclone

    qt6.qtdeclarative
    qml-language-server.packages.${pkgs.stdenv.hostPlatform.system}.default

    whitesur-kde
    whitesur-gtk-theme

    (pkgs.colloid-icon-theme.override {
      colorVariants = ["pink"];
    })
  ];

  # # Set user environment variables
  # home.sessionVariables = lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
  #   QT_QPA_PLATFORM = "wayland;xcb";
  #   QT_QPA_PLATFORMTHEME = "kvantum";
  #   QT_STYLE_OVERRIDE = "kvantum";
  # };
}
