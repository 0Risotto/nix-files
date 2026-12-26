# modules/nixos/hardware/audio.nix — PipeWire audio stack
{
  config,
  lib,
  pkgs,
  ...
}:
lib.mkIf config.my.hardware.audio {
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    jack.enable = true;

    # The Synaptics CX31993 USB DAC times out on UAC2 clock negotiation when
    # PipeWire suspends and later resumes the node. Keep it always awake.
    wireplumber.extraConfig."51-cx31993-no-suspend" = {
      "monitor.alsa.rules" = [
        {
          matches = [
            { "node.name" = "~alsa_output.usb-Synaptics_CX31993_HIFI.*"; }
          ];
          actions = {
            update-props = {
              "session.suspend-timeout-seconds" = 0;
            };
          };
        }
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
    pulsemixer
    alsa-utils
    alsa-tools
    pamixer
    playerctl
  ];
}
