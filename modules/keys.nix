{
  configuration = {
    nixos = { pkgs, ... }: {
      programs.yubikey-manager.enable = true;
      services.pcscd.enable = true;
    };

    home = {pkgs, ...}: {
      services.ssh-agent.enable = true;

      programs.gpg.enable = true;
      services.gpg-agent.enable = true;
      services.gpg-agent.pinentry.package = pkgs.pinentry-curses;

      home.packages = with pkgs; [ yubioath-flutter ];

      persisted.directories = [
        { directory = ".gnupg"; mode = "0700"; }
      ];
    };
  };
}
