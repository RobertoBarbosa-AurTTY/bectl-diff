# Changelog

All notable changes to this project are listed here. Versions follow
[semantic versioning](https://semver.org/).

## 0.5.0 - 2026-12-08

### Added
- `/usr/local/etc` is compared, where packages keep their configuration, so
  a package upgrade that changes a config file shows up. So are the loader's
  settings: `/boot/loader.conf`, `/boot/loader.conf.local` and the files
  under `/boot/loader.conf.d`.
- A configuration path on another file system of the running system, such
  as a separate `/usr/local` dataset or `/boot` on a GELI boot pool, is
  reported as not compared, instead of as unchanged or all deleted.

### Changed
- `-e` compares all the configuration files above, not only `/etc`, and `-d`
  shows the changes inside any of them.

## 0.4.1 - 2026-12-07

### Fixed
- A package database that could not be read was not detected: `pkg`'s
  failure was lost in a pipe, and the packages were reported as "no
  differences", or all as added or removed. It is now an error (exit 2).
- A boot environment without a package database, from before `pkg` was
  bootstrapped, is reported as not compared instead of having every
  package listed as removed.
- Options that had no effect are refused: `-d` with `-p`, and `-p`, `-e`,
  `-d` or `-q` with `-g` or `-i`.

### Changed
- The documentation no longer says that `-i` works on FreeBSD 14: it has
  only been tested on FreeBSD 15.1.
- The interface screenshots in the README were all retaken with this
  version, on one run.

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
