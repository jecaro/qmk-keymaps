{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    qmk_firmware = {
      url = "git+https://github.com/qmk/qmk_firmware?submodules=1&shallow=1";
      flake = false;
    };
  };

  outputs = { nixpkgs, qmk_firmware, ... }:
    let
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      lib = pkgs.lib;

      # Writable copy of qmk_firmware in the userspace: the build writes into it
      setupQmk = ''
        export QMK_USERSPACE="$PWD"
        export QMK_HOME="$QMK_USERSPACE/.qmk_firmware"
        if [ "$(cat "$QMK_HOME/.rev" 2>/dev/null)" != "${qmk_firmware.rev}" ]; then
          rm -rf "$QMK_HOME"
          cp -r --no-preserve=mode ${qmk_firmware} "$QMK_HOME"
          echo "${qmk_firmware.rev}" > "$QMK_HOME/.rev"
        fi
      '';

      targets = (lib.importJSON ./qmk.json).build_targets;

      targetName = keyboard: keymap:
        "${lib.replaceStrings [ "/" ] [ "_" ] keyboard}_${keymap}";

      firmware = keyboard: keymap: pkgs.stdenv.mkDerivation {
        name = targetName keyboard keymap;

        src = lib.fileset.toSource {
          root = ./.;
          fileset = lib.fileset.unions [ ./qmk.json ./keyboards ];
        };

        nativeBuildInputs = [ pkgs.qmk ];

        buildPhase = ''
          export HOME="$TMPDIR"
          ${setupQmk}
          qmk compile -j "$NIX_BUILD_CORES" -e SKIP_VERSION=yes -kb ${keyboard} -km ${keymap}
        '';

        installPhase = ''
          mkdir $out
          cp *.hex $out
        '';
      };

      firmwares = lib.listToAttrs (map
        (t: lib.nameValuePair
          (targetName (lib.elemAt t 0) (lib.elemAt t 1))
          (firmware (lib.elemAt t 0) (lib.elemAt t 1)))
        targets);
    in
    {
      packages.x86_64-linux = firmwares // {
        default = pkgs.symlinkJoin {
          name = "qmk-keymaps";
          paths = lib.attrValues firmwares;
        };
      };

      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [ pkgs.qmk ];

        shellHook = setupQmk;
      };
    };
}
