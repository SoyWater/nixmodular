{ inputs, ... }:
{
  flake.nixosModules.applications = { pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      xdg.mime.defaultApplications = {
        "application/pdf" = "zen-beta.desktop";
        "inode/directory" = "org.gnome.Nautilus.desktop";
        "video/*" = "mpv.desktop";
        "audio/*" = "mpv.desktop";
        "image/*" = "org.gnome.Loupe.desktop";
      };

      services.gvfs.enable = true;
      services.gnome.sushi.enable = true;

      environment = {
        sessionVariables.LAUNCH_BROWSER = "zen-beta";
        systemPackages = [
          pkgs.bitwarden-desktop
          pkgs.nautilus
          pkgs.loupe
          pkgs.file-roller
          inputs.helium-flake.packages.${system}.helium-widevine
          pkgs.obsidian
          inputs.t3code-flake.packages.${system}.t3-code-nightly
          inputs.llm-agents.packages.${system}.codex
          inputs.llm-agents.packages.${system}.antigravity-cli
          inputs.llm-agents.packages.${system}.claude-code
          pkgs.vivaldi
          pkgs.gh
          pkgs.gh-dash
          pkgs.lutris
          pkgs.jetbrains.idea
          pkgs.temurin-bin-21
          pkgs.zed-editor
          inputs.factorio-flake.packages.${system}.default
          inputs.zen-browser.packages.${system}.default
          pkgs.wl-clipboard
          pkgs.aria2
        ];
      };
    };
}
