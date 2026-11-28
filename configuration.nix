# NixOS configuration for Connor's desktop
# https://github.com/duffnshmrt/nix

{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    # Hardware scan results
    ./hardware-configuration.nix
  ];

  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Allow unfree packages (Steam, Spotify, etc.)
  nixpkgs.config.allowUnfree = true;

  # Automatic garbage collection, keep generations for 7 days
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Use zram for swap
  zramSwap.enable = true;

  # Latest kernel
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;

  # Hostname
  networking.hostName = "NIXOS";

  # Graphics (Mesa + 32-bit for Steam)
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # Network
  networking.networkmanager.enable = true;

  # User account
  users.users.nixos = {
    isNormalUser = true;
    description = "NixOS";
    extraGroups = [ "networkmanager" "wheel" ];
    initialPassword = "changeme";
  };

  # Desktop: Plasma 6 with Plasma Login Manager (Wayland-native, fixes display freeze)
  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  # Disable KDE PIM (removes kmail, kontact, merkuro)
  programs.kde-pim.enable = false;

  # Gaming
  programs.steam.enable = true;

  # Run fastfetch on terminal open
  programs.bash.interactiveShellInit = "fastfetch";

  # Spotify with Spicetify (adblock)
  programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      enabledExtensions = with spicePkgs.extensions; [
        adblock
      ];
    };

  # Games drive (WD_BLACK)
  fileSystems."/home/nixos/Games" = {
    device = "/dev/disk/by-uuid/28192776-a19f-47c7-91c6-93bc2f909ea4";
    fsType = "ext4";
  };

  # System packages
  environment.systemPackages = with pkgs; [
    wget
    git
    firefox
    fastfetch
    gnome-disk-utility
    vesktop
    waydroid
  ];

  # Android apps via Waydroid
  virtualisation.waydroid.enable = true;

  system.stateVersion = "26.11";
}
