{ ... }:
{
  flake.nixosModules.terminalFish = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        fzf
        zmx
        ffmpegthumbnailer
        poppler-utils
        imagemagick
        resvg
        ouch
        mpv
      ];
      users.defaultUserShell = pkgs.fish;
      programs.fish = {
        enable = true;
        package = pkgs.fish;
        shellAliases = {
          ".." = "cd ..";
          "..." = "cd ../..";
          "...." = "cd ../../../";
          "....." = "cd ../../../../";
          configs = "cd ~/nixconfigs";
          cp = "cp -v";
          ddf = "df -h";
          mkdir = "mkdir -p";
          mv = "mv -v";
          rm = "rm -v";
          rr = "rm -rf";
          ncg = "nix-collect-garbage";
        };
        extraCompletionPackages = [
          pkgs.fzf
        ];
        interactiveShellInit = "fish_vi_key_bindings";
        shellFunctions = {
          y.body = ''
            set -l cwd_file (mktemp -t yazi-cwd.XXXXXX)
            command yazi $argv --cwd-file="$cwd_file"
            if read -z cwd < "$cwd_file"; and test -n "$cwd"; and test "$cwd" != "$PWD"
              builtin cd -- "$cwd"
            end
            command rm -f -- "$cwd_file"
          '';
          yy.body = ''
            y $argv
          '';
          shx.body = ''
            set -l tmp (mktemp --suffix=.sh)
            or return 1

            "$EDITOR" "$tmp"
            set -l exit_status $status
            if test $exit_status -eq 0
              ${pkgs.bash}/bin/bash "$tmp"
              set exit_status $status
            end

            command rm -f -- "$tmp"
            return $exit_status
          '';
        };
      };
      programs.direnv.enable = true;
      programs.fzf.keybindings = true;
      programs.yazi = {
        enable = true;
        plugins = {
          inherit (pkgs.yaziPlugins) mount smart-enter git ouch chmod diff;
        };
        initLua = pkgs.writeText "yazi-init.lua" ''
          require("git"):setup()
        '';
        settings.yazi.plugin = {
          prepend_fetchers = [
            { group = "git"; url = "*"; run = "git"; }
            { group = "git"; url = "*/"; run = "git"; }
          ];
          prepend_previewers = [
            { mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}"; run = "ouch"; }
          ];
        };
        settings.keymap.mgr.prepend_keymap = [
          {
            on = [ "c" "x" ];
            run = [
              "shell -- for path in %s; do echo \"file://$path\"; done | wl-copy -t text/uri-list"
            ];
          }
          { on = "M"; run = "plugin mount"; desc = "Mount and unmount drives"; }
          { on = "l"; run = "plugin smart-enter"; desc = "Enter dir or open file"; }
          { on = "C"; run = "plugin ouch"; desc = "Compress with ouch"; }
          { on = [ "c" "m" ]; run = "plugin chmod"; desc = "Chmod selected files"; }
          { on = "<C-d>"; run = "plugin diff"; desc = "Diff selected with hovered"; }
        ];
      };
      programs.zoxide.enable = true;
      programs.lazygit.enable = true;
  };
}
