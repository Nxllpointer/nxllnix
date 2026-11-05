{lib, ...}: {
  configuration = {globalconfig, ...}: {
    nixos = {pkgs, ...}: {
      environment.systemPackages = with pkgs; [file];
    };

    home = {pkgs, ...}:
      lib.mkMerge [
        {
          programs = {
            btop.enable = true;
            bat.enable = true;
          };
        }
        (lib.mkIf globalconfig.gui.enable {
          programs = {
            vesktop.enable = true;
            vscode.enable = true;
          };

          home.packages = with pkgs; [
            libreoffice
            cameractrls-gtk4
            jetbrains.idea
            kdePackages.ark
            kdePackages.elisa
            kdePackages.gwenview
            kdePackages.okular
            kdePackages.kate
            kdePackages.dolphin
          ];

          persisted.directories = lib.mkIf globalconfig.impermanence.enable [
            ".config/vesktop"
            ".vscode"
            ".config/Code"
          ];
        })
      ];
  };
}
