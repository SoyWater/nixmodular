{ self, inputs, ... }:
{
  flake.nixosModules.audio =
  { pkgs, ... }:
  {
    environment.systemPackages = with pkgs; [
      playerctl
      pavucontrol
      alsa-utils
      pulseaudio
      pulseaudioFull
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
    };
  };
}
