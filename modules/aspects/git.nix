{ ... }:
{
  den.aspects.git = {
    nixos =
      { host, lib, ... }:
      lib.optionalAttrs host.persistence.enable {
        environment.persistence.${host.persistence.path}.users.${host.userName}.directories = [
          {
            directory = ".config/gh";
            mode = "0700";
          }
        ];
      };

    homeManager = { host, pkgs, ... }: {
      home.packages = with pkgs; [
        gh
      ];
      programs.git = {
        enable = true;
        lfs.enable = true;
        settings = {
          user.name = host.git.userName;
          user.email = host.git.userEmail;
          init.defaultBranch = "main";
          safe.directory = [ host.flakeDir ];
          credential."https://github.com".helper = [
            ""
            "${pkgs.gh}/bin/gh auth git-credential"
          ];
        };
      };
    };
  };
}
