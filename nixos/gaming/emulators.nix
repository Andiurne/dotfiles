uname: {pkgs, inputs, ...}:
let romFilenames =
[
  "Tomodachi-Life-LTD.nsp"
  "Fire-Emblem-Three-Houses.nsp"

  "Xenoblade-Chronicles-DE.nsp"
  "Xenoblade-Chronicles-2.nsp"
  "Xenoblade-Chronicles-3.xci"
  "Xenoblade-Chronicles-X-DE.xci"

  "Romancing-Saga-2-Revenge-of-the-Seven.xci"
  "Unicorn-Overlord.nsp"
  "OCTOPATH-TRAVELER-0.xci"
];
romAttrsetList = map (rawname:
  rec {
    filename = rawname;
    pkgName = builtins.replaceStrings [".xci" ".nsp"] ["" ""] filename;
    appName = builtins.replaceStrings ["-" "_"] [" " " "] pkgName;
  }
  ) romFilenames;
  in {
  # For each member of "users.users," include each rom icon in their packages
  # Yes this would be a lot simpler with just systemPackages, but ryubing
  # is a userspace package and this makes it more modular
  users.users.${uname}.packages = with pkgs; [
    (appimageTools.wrapType2 rec {
      pname = "vita3k";
      version = "4171";

      src = fetchurl {
        url = "https://github.com/Vita3K/Vita3K-builds/releases/download/${version}/Vita3K-x86_64.AppImage";
        sha256 = "sha256-D5lzHY1Z3G3NEmH/mSaPLvn60k0hsUk6Hc5P6unyfZo=";
      };

      nativeBuildInputs = [ makeWrapper ];

      extraPkgs = pkgs: [ pkgs.sdl3 pkgs.glibc ];
      extraInstallCommands =
        let
          appimageContents = appimageTools.extract { inherit pname version src; };
        in
        ''
          install -Dm444 ${appimageContents}/org.vita3k.vita3k.desktop -t $out/share/applications
          substituteInPlace $out/share/applications/org.vita3k.vita3k.desktop \
            --replace-fail "Exec=Vita3K" "Exec=vita3k"
          install -Dm554 ${appimageContents}/usr/bin/Vita3K -t $out/bin
          cp -r ${appimageContents}/usr/share/icons $out/share
          wrapProgram $out/bin/vita3k \
            --set APPIMAGE 1 \
            --unset QT_PLUGIN_PATH \
            --unset QML2_IMPORT_PATH
        '';

      passthru.updateScript = nix-update-script { };

      meta = {
        description = "Experimental PlayStation Vita emulator";
        homepage = "https://vita3k.org/";
        license = lib.licenses.gpl2Only;
        maintainers = with lib.maintainers; [ ekisu ];
        platforms = [ "x86_64-linux" ];
        mainProgram = "vita3k";
      };
    })
     (appimageTools.wrapType2
      rec {
        pname = "ryubing";
        version = "1.3.353";
        src = pkgs.fetchurl {
          url = "https://git.ryujinx.app/Ryubing/Canary/releases/download/${version}/ryujinx-canary-${version}-x64.AppImage";
          hash = "sha256-osi0VRjIzdb5dcqtES0Cf9ep27sF2x2pJLnof24Cx28=";
        };

        appImageContents = pkgs.appimageTools.extract {inherit pname version src; };

        extraInstallCommands = ''
          mkdir -p $out/share/applications
          mkdir -p $out/share/icons/hicolor/256x256/apps
          cp ${appImageContents}/app.ryujinx.Ryujinx.desktop $out/share/applications/ryubing.desktop
          cp ${appImageContents}/app.ryujinx.Ryujinx.png $out/share/icons/hicolor/256x256/apps/app.ryujinx.Ryujinx.png

          sed -i 's/Exec=Ryujinx.sh %f/Exec=ryubing %f/' $out/share/applications/ryubing.desktop
        '';

        extraPkgs = pkgs: [ pkgs.icu pkgs.openal ];
      }
    )
    (pkgs.stdenv.mkDerivation {
      pname = "ryubing-desktops";
      version = "v1.0";
      src = ./ryubingRomIcons;
      postInstall = ''
        mkdir -p $out/share/icons/hicolor/256x256/apps
        mkdir -p $out/share/applications
      '' + (builtins.foldl' (l: r: l + r) "" (map (rom: ''

        cp ${rom.pkgName}_256.png $out/share/icons/hicolor/256x256/apps/${rom.pkgName}.png
        echo -e "[Desktop Entry]
        Name=${rom.appName}
        Comment=Launch this game in Ryujinx
        Exec=ryubing /home/${uname}/Games/roms/Switch/Games/${rom.filename}
        Icon=${rom.pkgName}
        Terminal=false
        Type=Application
        Categories=Game
        " > $out/share/applications/${rom.pkgName}.desktop

      '') romAttrsetList));
    })
  ];
}
