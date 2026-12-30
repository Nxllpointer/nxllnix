{
  configuration = {
    nixos = { pkgs, ... }: {
      programs.yubikey-manager.enable = true;
      services.pcscd.enable = true;
    };

    home = { pkgs, ... }: {
      services.ssh-agent.enable = true;

      programs.gpg = {
        enable = true;
        scdaemonSettings = {
          disable-ccid = true;
          pcsc-shared = true;
        };
      };
      services.gpg-agent = {
        enable = true;
        pinentry.package = pkgs.pinentry-curses;
      };

      home.packages = with pkgs; [ yubioath-flutter ];

      persisted.directories = [
        {
          directory = ".gnupg";
          mode = "0700";
        }
      ];
    };
  };
}
