{ self, inputs, ... }:
{
  flake.nixosModules.audio =
  { pkgs, ... }:
  {
    environment.systemPackages = with pkgs; [
      playerctl
      pavucontrol
      alsa-utils
      pipewire
      pipewire.jack
    ];

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;

    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true;
      # The X11 bell module segfaults when Xwayland exits (e.g. on logout).
      extraConfig.pipewire."10-no-x11-bell"."context.properties"."module.x11.bell" = false;
    };
  };
}
