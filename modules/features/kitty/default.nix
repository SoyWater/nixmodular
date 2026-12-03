{ moduleWithSystem, inputs, ... }:
{
  flake.nixosModules.kitty = moduleWithSystem (
    { packages, ... }: {
      environment = {
        systemPackages = [ packages.kitty ];
        sessionVariables.TERMINAL = "kitty";
        sessionVariables.LAUNCH_TERMINAL = "kitty --single-instance";
        sessionVariables.UPDATE_SYSTEM = "kitty --single-instance nsf";
      };
    }
  );

  perSystem = { pkgs, ... }: {
    packages.kitty = inputs.wrappers.lib.wrapPackage (
      { ... }: {
        inherit pkgs;
        package = pkgs.kitty;
        env = {
          KITTY_CONFIG_DIRECTORY = "${./config}";
        };
        
      }
    );
  };
}
