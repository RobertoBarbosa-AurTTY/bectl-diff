# Changelog

All notable changes to this project are listed here. Versions follow
[semantic versioning](https://semver.org/).

## 0.4.0 - 2026-12-07

### Added
- The base system version, userland and kernel, is compared, so an upgrade
  made with `freebsd-update` is no longer reported as "no differences". The
  versions are read from `/bin/freebsd-version` and the kernel's `what(1)`
  string; nothing from the other boot environment is run.

### Fixed
- `-h` prints the usage summary to standard output and exits 0. An invalid
  option still prints it to standard error and exits 2.
- No `write error` message when the output is cut short, as in
  `bectl-diff ... | head`.
- Clean under `shellcheck`.

## 0.3.0 - 2026-12-07

### Added
- `-i`: interactive mode with `bsddialog(1)`. Browse the runs, page what each
  one changed, and destroy the boot environments you select, after a second
  confirmation that defaults to Cancel. The boot environment in use and the
  next-boot one are never offered.

## 0.2.0 - 2026-12-07

### Added
- `-d`: unified diff of each modified file under `/etc`. Files that are not
  world-readable and binary files are named only.
- `-g`, `-w`, `-n`: group the boot environments left by one install or
  upgrade into runs, and list the names in a run.

## 0.1.0 - 2026-12-07

### Added
- Compare the packages and the files under `/etc` of two boot environments,
  or of one and the running system, reading each one through a read-only
  snapshot.
