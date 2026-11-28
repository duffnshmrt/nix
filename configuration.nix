# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];


  nixpkgs.config.allowUnfree = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  zramSwap.enable = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;

  networking.hostName = "nixos"; # Define your hostname.

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  networking.networkmanager.enable = true;

  users.users.duffnshmrt = {
    isNormalUser = true;
    description = "Duff";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  services.desktopManager.plasma6.enable = true;
  # Default display manager for Plasma
  services.displayManager.plasma-login-manager.enable = true;

  programs.kde-pim.enable = false;

  programs.steam.enable = true;
  programs.bash.interactiveShellInit = "fastfetch";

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
 
  fileSystems."/home/duffnshmrt/Games" = {
    device = "/dev/disk/by-uuid/28192776-a19f-47c7-91c6-93bc2f909ea4";
    fsType = "ext4";
  };

  environment.systemPackages = with pkgs; [
    wget
    git
    firefox
    fastfetch
    gnome-disk-utility
    vesktop
    waydroid
  ];

  virtualisation.waydroid.enable = true;

  system.stateVersion = "26.11";

}

