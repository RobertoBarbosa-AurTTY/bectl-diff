# bectl-diff

See what changed between two FreeBSD ZFS boot environments, before you roll back to one or destroy it.

- **Base system** version, userland and kernel, so a `freebsd-update` upgrade shows up too.
- **Packages** added, removed and upgraded.
- **Configuration files** in `/etc`, `/usr/local/etc` (where packages keep theirs) and `/boot/loader.conf*`: modified, added and deleted, and optionally what changed inside them.
- **Runs:** the dozens of `pre-pkg-*` boot environments one long install leaves behind, grouped so you can review or remove them together.
- **Interactive mode** (`-i`): browse the runs, page what each one changed and destroy the ones you select, in a `bsddialog` interface.

Comparing never writes to a boot environment, and it is plain `sh(1)` using only base system tools.

## Why

`bectl list` tells you a boot environment exists, not what is in it. Tools like
[`pkg-be-plugin`](https://www.freshports.org/ports-mgmt/pkg-be-plugin/) create
one before every package transaction, so after a big install you can end up with
dozens of `pre-pkg-*` entries and no easy way to tell which one is worth keeping.

## Tutorial

The screenshots below are from a FreeBSD 15.1 virtual machine with
`pkg-be-plugin` enabled, after a few package installs.

### 1. The problem: a list of names

![bectl list showing several pre-pkg boot environments](docs/screenshots/s1-bectl-list.png)

Six `pre-pkg-*` boot environments, one per package transaction. Which install
made which one, and what is in each?

### 2. Group them into runs

```sh
bectl-diff -g
```

![bectl-diff -g grouping the boot environments into three runs](docs/screenshots/s2-group.png)

Boot environments created close together belong to the same run: a run ends
when no new one is created for 10 minutes (`-w` changes that; the screenshot
uses `-w 1` because the test installs were only minutes apart). For each run,
`bectl-diff` shows the command that tells what the whole run changed. The
first boot environment of a run is the system as it was before the run. The
prefix comes from `pkg-be-plugin`'s own `be.conf`, so a custom
`BE_PLUGIN_NAME_PREFIX` works too. This mode does not need root.

### 3. See what a run changed, and list its names

```sh
bectl-diff pre-pkg-20261207T131600 pre-pkg-20261207T131901
bectl-diff -g -w 1 -n 1
```

![bectl-diff showing three added packages, then the names in run 1](docs/screenshots/s3-run.png)

`+` added, `-` removed, `~` version changed. `-n` prints the names of one
run, one per line, ready for a pipe.

### 4. See what changed in the configuration files, inside them too

```sh
bectl-diff -e -d pre-pkg-20261207T131901
```

![bectl-diff -e -d showing a unified diff of /etc/shells and hiding /etc/spwd.db](docs/screenshots/s4-etc.png)

`-d` adds a unified diff of each modified file. Files that are not
world-readable, like `/etc/master.passwd`, `/etc/spwd.db` or private keys,
are named but never printed, and binary files are named only.

### 5. Clean up a run from the command line

To remove a run but keep its first boot environment (the system before the
run), hand its names to `bectl`:

```sh
bectl-diff -g -n 1 | tail -n +2 | xargs -n 1 bectl destroy -o
```

Or use the interactive mode below.

## Interactive mode

```sh
bectl-diff -i
```

The same runs, in a [`bsddialog(1)`](https://man.freebsd.org/cgi/man.cgi?query=bsddialog)
interface. On FreeBSD 15.1, where it was tested, `bsddialog` is in the base
system, so there is nothing to install.

| | |
|---|---|
| ![The runs](docs/screenshots/tui-1-runs.png) | ![A run](docs/screenshots/tui-2-run.png) |
| **1. The runs**, with time span, count and size. | **2. A run:** page what it changed, the configuration file changes, its names, or destroy. |
| ![What run 4 changed](docs/screenshots/tui-3-changes.png) | ![Destroy checklist](docs/screenshots/tui-4-checklist.png) |
| **3. What the run changed**, the same output as the command line. | **4. Destroy:** everything selected except the first one, the system before the run. |
| ![Confirmation](docs/screenshots/tui-5-confirm.png) | ![Result](docs/screenshots/tui-6-result.png) |
| **5. A second confirmation**, with **Cancel** as the default. | **6. The result** of each `bectl destroy -o`. |

Destroying is the only thing `bectl-diff` does that changes the system, and
only here:

- The boot environment in use, and the one set for the next boot, are never
  listed, and each one is checked again right before it is destroyed.
- Nothing is destroyed without the selection and the second confirmation.

## Usage

![bectl-diff -h](docs/screenshots/s5-help.png)

```
bectl-diff [-dep] [-q] old-be [new-be]
bectl-diff -g [-w minutes] [-n run] [prefix]
bectl-diff -i [-w minutes] [prefix]
```

| Option | |
|---|---|
| `-p` | base system version and packages only |
| `-e` | configuration files only (`/etc`, `/usr/local/etc`, `/boot/loader.conf*`) |
| `-d` | also show the changes inside modified configuration files |
| `-q` | print nothing, only set the exit status |
| `-g` | group the boot environments named `prefix-*` into runs |
| `-w minutes` | with `-g`: time without a new one that ends a run (default 10) |
| `-n run` | with `-g`: print only the names in that run |
| `-i` | interactive: browse the runs, and destroy the boot environments you select |
| `-V` | print the version |
| `-h` | print a usage summary |

Without `new-be`, `old-be` is compared with the running system.
Exit status: `0` no differences, `1` differences found, `2` error.
See [`bectl-diff(8)`](bectl-diff.8) for the full manual.

## Safe by design

- **It never writes to a boot environment.** `bectl mount` mounts read-write,
  and running `pkg -r` against it writes journal files into the old
  environment's package database. `bectl-diff` reads each boot environment
  through a temporary ZFS snapshot, which is always mounted read-only, and
  queries a copy of the package database.
- **It cleans up after itself.** The snapshots, mounts and temporary files are
  removed on exit, also when it is interrupted or its output is cut short
  (`bectl-diff ... | head`). Tested by interrupting it 60 times at different
  points.
- **It never runs code from another boot environment.** Versions are read
  from `/bin/freebsd-version` and the kernel's `what(1)` string, as text.
- **It does not print secrets.** With `-d`, files that are not
  world-readable are never shown.
- **It destroys only when you ask, in `-i`:** after a selection and a
  second confirmation that defaults to Cancel, and never the boot environment
  in use or the next-boot one.

## Install

```sh
git clone https://github.com/RobertoBarbosa-AurTTY/bectl-diff
cd bectl-diff
make install            # /usr/local/sbin/bectl-diff and bectl-diff(8)
```

`make uninstall` removes both. Comparing and `-i` need root, since they
create and mount ZFS snapshots; `-g` does not.

## Limitations

- Only the boot environment's own dataset is compared. `/home`, `/var/log` and
  other separate datasets are not part of a boot environment.
- With `freebsd-update`, the base system is compared by its version
  (`freebsd-version -u` and the kernel's), not file by file. On pkgbase
  systems its packages are compared as well.
- A boot environment without a package database (from before `pkg` was
  bootstrapped) has its packages reported as not compared.
- Runs are found by creation time alone: two installs started within
  `-w` minutes of each other count as one run.

## Tested on

FreeBSD 15.1-RELEASE (amd64, ZFS root) with pkg-be-plugin 1.0.1, only.
It has not been tested on FreeBSD 14 or any other release yet; reports are
welcome.

## License

BSD 2-Clause. See [LICENSE](LICENSE).
