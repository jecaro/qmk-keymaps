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
    in
    {
      devShells.x86_64-linux.default = pkgs.mkShell {
        packages = [ pkgs.qmk ];

        shellHook = ''
          export QMK_USERSPACE="$PWD"
          export QMK_HOME="$QMK_USERSPACE/.qmk_firmware"
          # Writable copy of qmk_firmware: the build writes into it
          if [ "$(cat "$QMK_HOME/.rev" 2>/dev/null)" != "${qmk_firmware.rev}" ]; then
            rm -rf "$QMK_HOME"
            cp -r --no-preserve=mode ${qmk_firmware} "$QMK_HOME"
            echo "${qmk_firmware.rev}" > "$QMK_HOME/.rev"
          fi
        '';
      };
    };
}
