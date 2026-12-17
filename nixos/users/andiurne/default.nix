{inputs, pkgs, ...}:{
  imports = [
    ./pass.nix
    ./home-manager.nix
    ../../desktop

    # Gaming
    ../../gaming/steam.nix

  ];

users.extraUsers.andiurne.shell = pkgs.fish;
users.users.andiurne = {
  isNormalUser = true;
  description = "Andiurne";
  extraGroups = [ "networkmanager" "wheel" "users" "wireshark" "keys"];

  # Local pkgs that AREN'T HM-compatible
  packages = with pkgs; [
    app2unit
    pear-desktop # YT Music
    fractal
    gimp
    (ani-cli.overrideAttrs (old: {src = inputs.ani-cli-src;}))
    ntfs3g

    # Office Utilities
    pandoc # Document conversion (md -> pdf)
    (texliveFull.withPackages (
      ps: with ps; [
        memoir
        setspace
      ]
    )) # LaTeX
    doxx # .docx opener
  ];

  };
}
