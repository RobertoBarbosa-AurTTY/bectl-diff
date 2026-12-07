# bectl-diff

See what changed between two FreeBSD ZFS boot environments, before you roll back to one or destroy it.

```console
# bectl-diff pre-pkg-20261206T101103
Packages: pre-pkg-20261206T101103 -> default (running)
  1 added, 0 removed, 1 changed
  ~ pkg 2.8.4 -> 2.9.2
  + tree 2.3.2

/etc: no differences
```

## Why

`bectl list` tells you a boot environment exists, not what is in it. Tools like
[`pkg-be-plugin`](https://www.freshports.org/ports-mgmt/pkg-be-plugin/) create
one before every package transaction, so after a big install you can end up with
dozens of `pre-pkg-*` entries and no easy way to tell which one is worth keeping.

## Usage

```
bectl-diff [-ep] [-q] old-be [new-be]
```

Without `new-be`, `old-be` is compared with the running system.

| Option | |
|---|---|
| `-p` | packages only |
| `-e` | `/etc` only |
| `-q` | print nothing, only set the exit status |
| `-V` | print the version |

Packages: `+` added, `-` removed, `~` version changed.
`/etc`: `M` modified, `A` added, `D` deleted.
Exit status: `0` no differences, `1` differences found, `2` error.

## Safe by design

- **It never writes to a boot environment.** `bectl mount` mounts read-write,
  and running `pkg -r` against it writes journal files into the old
  environment's package database. `bectl-diff` reads each boot environment
  through a temporary ZFS snapshot, which is always mounted read-only, and
  queries a copy of the package database.
- **It cleans up after itself.** The snapshots, mounts and temporary files are
  removed on exit, also when it is interrupted or its output is cut short
  (`bectl-diff ... | head`).
- **Plain `sh(1)`, base system only:** `zfs`, `mount`, `pkg`, `diff`, `awk`.

## Install

```sh
git clone https://github.com/RobertoBarbosa-AurTTY/bectl-diff
cd bectl-diff
make install            # /usr/local/sbin/bectl-diff and bectl-diff(8)
```

`make uninstall` removes both. It must be run as root, since it creates and
mounts ZFS snapshots.

## Limitations

- Only the boot environment's own dataset is compared. `/home`, `/var/log` and
  other separate datasets are not part of a boot environment.
- The base system is compared only on pkgbase systems, where it is installed as
  packages. With `freebsd-update`, kernel and base changes are not shown, so
  "no differences" does not mean two boot environments are identical.
- The `/etc` comparison lists files; it does not show their contents yet.

Tested on FreeBSD 15.1-RELEASE (amd64, ZFS root).

## Roadmap

- Show the content of changed `/etc` files.
- Group the `pre-pkg-*` environments left by one long install, to review or
  remove them together.

## License

BSD 2-Clause. See [LICENSE](LICENSE).
