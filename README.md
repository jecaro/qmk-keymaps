# qmk-keymaps

[![CI][status-png]][status]

 My [QMK](https://qmk.fm) keymaps:

- `sofle/rev1`: [Sofle](https://github.com/josefadamcik/SofleKeyboard)
- `xiudi/xd68`: 
  [XD68](https://kprepublic.com/products/xiudi-xd68-pcb-65-custom-mechanical-keyboard-support-tkg-tools-underglow-rgb-pcb-programmed-kle-lots-of-layouts)

## Develop

To enter a development shell with the QMK toolchain and the `qmk` CLI in scope, 
run:

```
$ nix develop
```

## Compile

All the targets listed in `qmk.json`:

```
$ qmk userspace-compile
```

A single one:

```
$ qmk compile -kb sofle/rev1 -km jecaro
$ qmk compile -kb xiudi/xd68 -km jecaro_iso_azerty
```

The firmwares (`*.hex`) are written at the repository root.

## Flash

```
$ qmk flash -kb sofle/rev1 -km jecaro
$ qmk flash -kb xiudi/xd68 -km jecaro_iso_azerty
```

Put the keyboard in bootloader mode when asked using the reset button. The 
Sofle halves are flashed one after the other, each plugged in alone.

[status-png]: https://github.com/jecaro/qmk-keymaps/actions/workflows/nix-build.yml/badge.svg
[status]: https://github.com/jecaro/qmk-keymaps/actions
