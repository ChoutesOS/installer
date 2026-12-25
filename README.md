# ChoutesOS installer

Everything between the USB stick and the first desktop: the setup that
starts when the stick boots (language, keyboard, install or try), the
installer pages (network, disk, account, progress, done), the scripts the
install runs, and the welcome shown after the first sign-in. The installer
is [Calamares](https://calamares.io) with ChoutesOS's pages and look.

- `etc/calamares/` the Calamares settings and the ChoutesOS branding
- `qml/`, `app/` the setup and welcome screens
- `usr/` scripts and job modules installed on the live system
- `tests/` the tests
- `calamares/` the installer configuration that the current ISO uses (packaged as
  `choutes-calamares-config`); it stays until the ISO switches to the setup above

## Build and test

    cmake -S . -B out && cmake --build out && ctest --test-dir out --output-on-failure

To build the packages: `cd packaging && makepkg -s`. `VERSION` is the
release (2026.12.25); `packaging/PKGBUILD` checks the two are equal.

This tree is adapted from open-source work; see `CREDITS.md`.

## License

GPL-3.0-or-later (`LICENSE`), artwork CC BY-SA 4.0.

## Links

- Website: https://choutes.com

## Translations

Setup (`etc/calamares/branding/choutes/strings.js`) and the first-run welcome
(`app/firstrun/qml/words.js`) keep their words in JavaScript dictionaries.
For translators they are exported as gettext catalogues, one folder per
language (`de es fr hu it pt_BR ru uk`):

- `po/<lang>/choutes-setup.po` — Setup (Calamares) pages
- `po/<lang>/choutes-first-run.po` — first-run welcome

Each message has `msgctxt` = `<dictionary>:<key>` and the English text as
`msgid`; an empty `msgstr` means "not translated yet" (the screen then shows
English). Translate the `msgstr`, then run from the repository root:

    tools/po-sync.py import    # catalogues -> JavaScript
    tools/po-sync.py export    # JavaScript -> catalogues (after adding keys)

`import` writes only non-empty, changed `msgstr`. Hungarian (and Russian in
Setup) are not carried by the JavaScript yet: their catalogues are ready, but
the language must be registered (languages list and tests) before its words
can be imported. `tests/test_po_catalogues.py` fails when a catalogue is out
of step with the JavaScript.
