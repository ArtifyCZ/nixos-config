{
  inputs,
  ...
}:

{
  nixpkgs.overlays = [
    # Override because nixpkgs unstable doesn't have the latest openttd-jgrpp version yet
    # (final: prev: {
    #   openttd-jgrpp = prev.openttd-jgrpp.overrideAttrs (old: {
    #     version = "0.72.1";
    #     src = prev.openttd-jgrpp.src.override {
    #       hash = "sha256-gPLObFbBvvr6iH9EG1lRDDFxB/8ccwc63ZgpiMVNAYg=";
    #     };
    #   });
    # })

    (
      final: prev:
      let
        inherit (final)
          stoat-desktop
          stdenv
          writeShellScriptBin
          ;
        name = "velotown-stoat";
        desktopName = "Velotown Stoat";
        stoatInstanceUrl = "https://chat.infestednetwork.com/";
        exec = "${stoat-desktop}/bin/stoat-desktop --force-server=\"${stoatInstanceUrl}\"";
        script = (writeShellScriptBin "${name}" "${exec} \$@");
        stoatDesktopEntry = builtins.elemAt stoat-desktop.desktopItems 0;
        desktopEntry = stoatDesktopEntry.override {
          inherit name desktopName exec;
        };
      in
      {
        "${name}" = stdenv.mkDerivation {
          inherit name;
          buildCommand = ''
            mkdir -p $out/bin
            cp ${script}/bin/${name} $out/bin/
            mkdir -p $out/share/applications
            cp ${desktopEntry}/share/applications/${name}.desktop $out/share/applications/
          '';
          dontBuild = true;
        };
      }
    )

    inputs.t3code.overlays.default

    (final: prev: {
      # See: https://github.com/NixOS/nixpkgs/issues/587050
      # Remove once this gets to nixos-unstable: https://github.com/NixOS/nixpkgs/pull/596428
      discord = prev.discord.override {
        unwrappedDiscord = prev.discord.passthru.unwrappedDiscord.overrideAttrs (oldAttrs: {
          nativeBuildInputs = (oldAttrs.nativeBuildInputs or [ ]) ++ [ final.jq ];
          postInstall = (oldAttrs.postInstall or "") + ''
            jq --arg root "$out/opt/Discord/modules" \
              '. + { disableUpdater: true, localModulesRoot: $root }' \
              "$out/opt/Discord/resources/build_info.json" > "$out/opt/Discord/resources/build_info.json.tmp"
            mv "$out/opt/Discord/resources/build_info.json.tmp" "$out/opt/Discord/resources/build_info.json"
          '';
        });
      };
    })
  ];
}
