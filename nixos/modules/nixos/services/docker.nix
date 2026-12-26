# modules/nixos/services/docker.nix — Docker daemon with Compose support
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.docker;
  allUsers = lib.unique ([ config.my.host.username ] ++ builtins.attrNames config.my.host.users);
in
{
  virtualisation.docker = lib.mkIf cfg {
    enable = true;
  };

  environment = lib.mkIf cfg {
    systemPackages = [ pkgs.docker-compose ];
    # Let the Docker CLI discover Compose as a plugin (`docker compose`).
    sessionVariables.DOCKER_CLI_PLUGIN_EXTRA_DIRS = "${pkgs.docker-compose}/libexec/docker/cli-plugins";
  };

  users.users = lib.genAttrs allUsers (_: {
    extraGroups = lib.mkIf cfg [ "docker" ];
  });
}
