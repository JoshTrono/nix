# This is your system's configuration file.
# Use this to configure your system environment (it replaces /etc/nixos/configuration.nix)
{
  inputs,
  lib,
  config,
  pkgs,
  vars,
  ...
}:
{
  # You can import other NixOS modules here
  imports = [
    ../common/base.nix
    ../common/nh.nix
    ../common/nix-caches.nix
    ../common/users.nix
    ../common/ssh.nix

    ./de.nix
    ./bootloader.nix
    ./programs.nix
    ./multiverse.nix
    ./vm.nix
    # ./netbird.nix
    ./netextender.nix

    inputs.hardware.nixosModules.framework-16-amd-ai-300-series

    ./features # this will be the future of this - just one module change at a time.

    ./hardware-configuration.nix
  ];
  hardware.framework.enableKmod = false;
  networking.networkmanager = {
    plugins = with pkgs; [
      networkmanager-openvpn
    ];
  };
  networking.networkmanager.wifi.powersave = false;

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 32 * 1024; # 32 GiB
    }
  ];

  nix.registry.dots.to = {
    type = "github";
    owner = "joshtrono";
    repo = "nix-templates";
  };

  # services.netbird.ui.enable = true;

  # No SSH server on the laptop until a key is added in variables.nix.
  services.openssh.enable = vars.sshKeys != [ ];

  environment.shellAliases = {
    r = "rider . &";
  };

  # Printing
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  services.printing = {
    enable = true;
    drivers = with pkgs; [
      cups-filters
      cups-browsed
    ];
  };

  programs.bash.interactiveShellInit = ''
    [ -f "$HOME/.config/work-aliases.sh" ] && . "$HOME/.config/work-aliases.sh"
  '';

  # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "26.05";
}
