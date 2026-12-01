# Building the Windows installer

1. Take the previous installer's package: `7z x TLA-BootPaper-Setup-<version>.exe`, then copy `$PLUGINSDIR/src` here as `src/`.
2. Change what's needed in `src/` (the version is `Release` in `common.ps1`).
3. `makensis -DVERSION=<version> TLA-BootPaper-Setup.nsi` (NSIS 3) gives `TLA-BootPaper-Setup-<version>.exe`.
4. Test it on one PC, then point `../latest.json` at it (version, url, sha256, size). Every Windows PC updates from that file.
