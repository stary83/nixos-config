{ config, pkgs, ... }:

{
  nixpkgs.overlays = [
    (final: prev:
      let
        # Keep the Android companion app exactly in sync with the Linux host.
        uscreenApk = prev.fetchurl {
          url = "https://github.com/majmichu1/UScreen/releases/download/v1.2.20/uscreen.apk";
          hash = "sha256-sDFt9fxNEiqs62i6xmRgrRvZ/8ObuuavyMVDe2RHzI0=";
        };
      in
      {
        # UScreen: Android tablet as a USB second display / graphics tablet.
        # Uses the upstream prebuilt Linux release; EVDI itself is installed
        # separately as a kernel module below.
        uscreen = prev.stdenv.mkDerivation (finalAttrs: {
        pname = "uscreen";
        version = "1.2.20";

        src = prev.fetchurl {
          url = "https://github.com/majmichu1/UScreen/releases/download/v${finalAttrs.version}/uscreen-${finalAttrs.version}-linux-x86_64.tar.gz";
          # SHA-256 digest published by GitHub for this exact release asset.
          hash = "sha256-7FLxaw+fWxneLjWQR2NXcSKuQN1psAelJQafZrkzzdE=";
        };

        sourceRoot = "uscreen-${finalAttrs.version}";

        nativeBuildInputs = [
          prev.autoPatchelfHook
          prev.makeWrapper
        ];

        # The release bundles libevdi beside evdi_helper. libdrm is needed
        # by that library; the C runtime supplies the remaining base libs.
        buildInputs = [
          prev.stdenv.cc.cc.lib
          prev.libdrm
          prev.libpciaccess
        ];

        dontBuild = true;
        dontConfigure = true;

        installPhase = ''
          runHook preInstall

          mkdir -p \
            "$out/bin" \
            "$out/share/applications" \
            "$out/share/icons/hicolor/scalable/apps" \
            "$out/share/uscreen"

          # Includes uscreen, uscreen-gui, evdi_helper and its bundled
          # libevdi.so.1.15.0. Keep them together: evdi_helper uses $ORIGIN.
          cp -a bin/. "$out/bin/"

          install -Dm644 scripts/uscreen.desktop \
            "$out/share/applications/uscreen.desktop"
          substituteInPlace "$out/share/applications/uscreen.desktop" \
            --replace-fail 'Exec=uscreen-gui' "Exec=$out/bin/uscreen-gui"

          install -Dm644 packaging/icons/uscreen.svg \
            "$out/share/icons/hicolor/scalable/apps/uscreen.svg"
          install -Dm644 packaging/icons/uscreen-pen.svg \
            "$out/share/icons/hicolor/scalable/apps/uscreen-pen.svg"

          # The Android companion app is version-coupled to the Linux host.
          install -Dm644 ${uscreenApk} "$out/share/uscreen/uscreen.apk"

          runHook postInstall
        '';

        preFixup = ''
          # The bundled libevdi is deliberately next to evdi_helper and the
          # helper carries an $ORIGIN rpath. Add that directory to the
          # auto-patchelf search path so the dependency is found during fixup.
          addAutoPatchelfSearchPath "$out/bin"
        '';

        postFixup = ''
          # UScreen starts adb and ffmpeg as child processes. Give both the
          # CLI and GUI a deterministic Nix runtime PATH.
          for program in uscreen uscreen-gui; do
            wrapProgram "$out/bin/$program" \
              --prefix PATH : "${prev.lib.makeBinPath [
                prev.android-tools
                prev.ffmpeg
                prev.systemd
              ]}:$out/bin"
          done
        '';

        meta = with prev.lib; {
          description = "Use an Android tablet as a USB second display and graphics tablet";
          homepage = "https://github.com/majmichu1/UScreen";
          license = [ licenses.mit licenses.lgpl21Plus ];
          platforms = [ "x86_64-linux" ];
          mainProgram = "uscreen";
        };
        });
      }
    )
  ];

  # Host-side userspace tools. NixOS's current systemd uaccess rules handle
  # Android USB access; android-tools supplies adb. UScreen's wrappers also
  # include the tools in their PATH.
  environment.systemPackages = with pkgs; [
    uscreen
    android-tools
    ffmpeg
  ];

  # EVDI creates the virtual monitor; uinput exposes the tablet's touch/pen
  # events. Use the module built for this exact NixOS kernel.
  boot.extraModulePackages = [ config.boot.kernelPackages.evdi ];
  boot.kernelModules = [ "evdi" "uinput" ];
  boot.extraModprobeConfig = ''
    options evdi initial_device_count=2
  '';

  # Allow the logged-in desktop user to open /dev/uinput without running
  # UScreen as root.
  services.udev.packages = [
    # Keep this rule at priority 60: TAG+="uaccess" must be present before
    # systemd's seat/uaccess rules are processed. services.udev.extraRules
    # would place it too late on NixOS.
    (pkgs.writeTextDir "lib/udev/rules.d/60-uscreen-uinput.rules" ''
      KERNEL=="uinput", SUBSYSTEM=="misc", TAG+="uaccess", OPTIONS+="static_node=uinput"
    '')
  ];

  # UScreen talks to the compositor, so start it with the graphical session,
  # not as a system/root service.
  systemd.user.services.uscreen = {
    description = "UScreen - USB Second Display Server";
    after = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    wantedBy = [ "graphical-session.target" ];

    serviceConfig = {
      Type = "simple";
      ExecStartPre = "-${pkgs.uscreen}/bin/uscreen stop";
      ExecStart = "${pkgs.uscreen}/bin/uscreen --helper ${pkgs.uscreen}/bin/evdi_helper start";
      KillMode = "mixed";
      Restart = "on-failure";
      RestartSec = 3;
      StandardOutput = "journal";
      StandardError = "journal";
    };
  };
}
