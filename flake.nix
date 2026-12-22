{
  description = "Native aarch64 LAN network plugin for Bambu Studio and OrcaSlicer";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-linux" ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # The package, as a function of a nixpkgs set, so it also works as an overlay.
      #
      # Prebuilt release tarball, built in the freedesktop 26.08 SDK to match the
      # Bambu Studio flatpak runtime ABI (glibc >= 2.38, GCC >= 13 libstdc++).
      # The .so files must NOT be patchelf'ed or relinked against the Nix store
      # (the flatpak sandbox cannot see /nix/store; a Nix OrcaSlicer already has
      # OpenSSL and libcurl loaded when it dlopen()s them).
      bambuLanPluginFor = pkgs:
        let
          inherit (pkgs) lib;
          version = "0.5.0";
          # OrcaSlicer loads libbambu_networking_<orcaPluginVersion>.so and saves
          # the loaded version as its configured one; the <base>-lan copy is what
          # Preferences lists. Keep in sync with src/networking/version.hpp and
          # third_party/orca/UPSTREAM.
          orcaPluginBase = "02.03.00";
          orcaPluginVersion = "02.03.00.99";
          # Plugin ABI of the release, checked against the tarball's COMPAT file.
          compat = ''
            plugin=v${version}
            studio_tag=v02.09.02.65
            studio_plugin_version=02.09.02.99
            orca_tag=v2.5.4
            orca_plugin_base=${orcaPluginBase}
            orca_plugin_version=${orcaPluginVersion}
          '';
        in
        pkgs.stdenvNoCC.mkDerivation rec {
          pname = "bambu-lan-plugin";
          inherit version;

          src = pkgs.fetchurl {
            url = "https://github.com/cyrinux/${pname}-aarch64/releases/download/v${version}/${pname}-v${version}-aarch64.tar.gz";
            hash = "sha256-cn9p6RHqQj84giiHyLXUdxVDQWUdn67AKxjaI6xn3uM=";
          };

          dontConfigure = true;
          dontBuild = true;
          dontFixup = true; # keep the .so files byte-identical

          installPhase = ''
            runHook preInstall
            sha256sum -c SHA256SUMS
            printf '%s' '${compat}' | cmp -s - COMPAT \
              || { echo "COMPAT does not match this flake (update flake.nix for the new release):"; diff -u - COMPAT || true; exit 1; }
            install -Dm644 -t $out/lib/bambu-studio/plugins libbambu_networking.so libBambuSource.so
            install -Dm644 -t $out/lib/orca-slicer/plugins libBambuSource.so
            for name in ${orcaPluginVersion} ${orcaPluginBase}-lan; do
              install -Dm644 libbambu_networking_orca.so $out/lib/orca-slicer/plugins/libbambu_networking_$name.so
            done
            install -Dm644 -t $out/share/doc/bambu-lan-plugin README.md LICENSE COMPAT
            runHook postInstall
          '';

          passthru = {
            pluginDir = "lib/bambu-studio/plugins";
            orcaPluginDir = "lib/orca-slicer/plugins";
            orcaNetworkVersion = orcaPluginVersion;
          };

          meta = {
            description = "Native aarch64 LAN network plugin for Bambu Studio and OrcaSlicer (Bambu Lab A1/P1/X1)";
            homepage = "https://github.com/cyrinux/bambu-lan-plugin-aarch64";
            license = lib.licenses.agpl3Only;
            sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
            platforms = [ "aarch64-linux" ];
          };
        };
    in
    {
      packages = forAllSystems (pkgs: rec {
        bambu-lan-plugin = bambuLanPluginFor pkgs;
        default = bambu-lan-plugin;
      });

      overlays.default = final: _prev: { bambu-lan-plugin = bambuLanPluginFor final; };

      formatter = forAllSystems (pkgs: pkgs.nixpkgs-fmt);
    };
}
