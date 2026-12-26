# modules/nixos/desktop/ryoku.nix — Ryoku desktop (Ryoku-on-NixOS) with its niri session.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.ryoku.nixosModules.default ];

  config = lib.mkIf config.my.desktop.ryoku {
    programs.niri.package = lib.mkOverride 49 pkgs.niri;
    environment.systemPackages = lib.mkBefore [ pkgs.niri ];

    programs.ryoku = {
      enable = true;
      defaultCompositor = "niri";
      browser = "firefox";
      shell = "fish";

      hyperionNiriOnly.enable = true;

      optionalApps = [
        "fastfetch"
        "yazi"
        "cli-tools"
      ];

      updateFlake = config.my.system.flakeDir;
    };

    # Upstream ships `ConditionUser = "!@system"`; unitConfig strings do not
    # merge, so this override must outrank it explicitly.
    systemd.user.services.ryoku-rashin.unitConfig.ConditionUser = lib.mkForce config.my.host.username;

    systemd.user.services.ryoku-shell.serviceConfig.KillMode = lib.mkForce "process";
  };
}
