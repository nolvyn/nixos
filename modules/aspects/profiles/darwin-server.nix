{ den, ... }:
{
  # Prepared macOS headless/build-server profile (e.g. a future Mac server):
  # reuses cross-platform CLI/AI tooling while excluding Astraeus's personal desktop apps,
  # gaming, browsers, and window manager. Keeps Xcode, iOS Simulator, and native Safari intact.
  den.aspects.darwinServer = {
    includes = with den.aspects; [
      ai.cli
      base
      determinate
      fish
      homebrew
    ];

    darwin =
      { host, ... }:
      {
        networking.computerName = host.hostName;

        # Keep Xcode declarative via Mac App Store; Safari ships with macOS.
        programs.mas = {
          enable = true;
          cleanup = false;
          update = false;
          packages = {
            "Xcode" = 497799835;
          };
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.packages =
          with pkgs;
          [
            nixd
            nixfmt
            nodejs
            python3
            uv
          ]
          ++ [
            (pkgs.writeShellScriptBin "astraeus-dev-setup" ''
              exec ${pkgs.python3}/bin/python3 ${../../../scripts/astraeus-dev-setup.py} "$@"
            '')
          ];

        programs.direnv = {
          enable = true;
          nix-direnv.enable = true;
        };
      };
  };
}
