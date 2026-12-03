{ inputs, ... }:
{
  flake.nixosModules.applications = { pkgs, ... }:
    let
      system = pkgs.stdenv.hostPlatform.system;
    in
    {
      xdg.mime.defaultApplications = {
        "application/pdf" = "zen-beta.desktop";
      };

      environment = {
        sessionVariables.LAUNCH_BROWSER = "zen-beta";
        systemPackages = [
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
