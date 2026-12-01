{ config, lib, pkgs, ... }:
{

# sadly this is x11 because they hate me

  nixpkgs.overlays = [
    (final: prev: {
      pkgsX86 = import prev.path { system = "x86_64-linux"; };
      shellcheck-minimal = final.pkgsX86.shellcheck-minimal;
      rofi-unwrapped = prev.rofi-unwrapped.overrideAttrs (old: {
        nativeBuildInputs = map (
          p: if (p.pname or "") == "pandoc-cli" || (p.pname or "") == "pandoc" then final.pkgsX86.pandoc else p
        ) old.nativeBuildInputs;
      });

      jwm = prev.jwm.overrideAttrs (old: {
        buildInputs = lib.remove prev.librsvg old.buildInputs;
        configureFlags = (old.configureFlags or [ ]) ++ [ "--disable-rsvg" ];
        postInstall = (old.postInstall or "") + ''
          mkdir -p $out/etc
          substitute ${./jwmrc.xml} $out/etc/system.jwmrc \
            --replace-fail @NIX_ICON@ ${final.nixos-icons}/share/icons/hicolor/32x32/apps/nix-snowflake.png
        '';
      });
    })
  ];

  services.xserver = {
    enable = true;
    videoDrivers = [ "geode" ];
    dpi = 200; 
    displayManager.startx.enable = true; 
    windowManager.jwm.enable = true;
    excludePackages = [ pkgs.xterm ]; 
  };
  services.libinput.enable = true;

  fonts = {
    enableDefaultPackages = false;
	packages = [ pkgs.inter (import pkgs.path { system = "x86_64-linux"; }).jetbrains-mono ];
    fontconfig.defaultFonts = {
      sansSerif = [ "Inter" ];
      monospace = [ "JetBrains Mono" ];
    };
  };

  environment.systemPackages = with pkgs; [
    xterm
    rofi
    xsetroot
  ];

  environment.etc."X11/Xresources".text = ''
    XTerm*faceName: JetBrains Mono
    XTerm*faceSize: 9
    XTerm*internalBorder: 12
    XTerm*scrollBar: false
    XTerm*saveLines: 2000
    XTerm*background: #16161e
    XTerm*foreground: #e4e4ef
    XTerm*cursorColor: #6c8cff
    XTerm*color0:  #1f1f2b
    XTerm*color8:  #3b3b52
    XTerm*color1:  #ff6b81
    XTerm*color9:  #ff8fa0
    XTerm*color2:  #7ee0a1
    XTerm*color10: #a3edbd
    XTerm*color3:  #ffd479
    XTerm*color11: #ffe2a3
    XTerm*color4:  #6c8cff
    XTerm*color12: #95adff
    XTerm*color5:  #c792ea
    XTerm*color13: #dab4f3
    XTerm*color6:  #6fd3e8
    XTerm*color14: #9de4f1
    XTerm*color7:  #c8c8d8
    XTerm*color15: #e4e4ef
  '';
  services.xserver.displayManager.sessionCommands = ''
    ${pkgs.xrdb}/bin/xrdb -merge /etc/X11/Xresources
  '';

  environment.etc."xdg/rofi/config.rasi".text = ''
    configuration { font: "Inter 10"; show-icons: false; }
    * {
      bg: #1f1f2b; bg-alt: #2b2b3b; fg: #e4e4ef; sub: #8c8ca6; acc: #6c8cff;
      background-color: transparent; text-color: @fg;
    }
    window { background-color: @bg; border: 2px; border-color: @acc; border-radius: 10px; width: 50%; padding: 12px; }
    inputbar { background-color: @bg-alt; border-radius: 6px; padding: 8px; children: [ prompt, entry ]; }
    prompt { text-color: @acc; padding: 0 8px 0 0; }
    listview { lines: 8; padding: 8px 0 0 0; }
    element { padding: 6px 8px; border-radius: 6px; }
    element selected { background-color: @acc; text-color: @bg; }
    element-text { text-color: inherit; }
  '';
}
