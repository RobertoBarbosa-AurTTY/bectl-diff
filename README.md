# bectl-diff

See what changed between two FreeBSD ZFS boot environments, before you roll back or destroy one.

> **Status:** early development, nothing to install yet.

## Why

`bectl list` tells you a boot environment exists, not what is in it. Tools like
`pkg-be-plugin` create one before every package transaction, so after a big
install you can end up with dozens of `pre-pkg-*` entries and no easy way to tell
which one is worth keeping.

## Planned

```sh
bectl-diff pre-pkg-20261206T101103          # that BE vs. the running system
bectl-diff before-upgrade default           # two BEs
```

- Package diff: added, removed and upgraded packages.
- `/etc` diff: which configuration files changed.
- Read-only by design: it reads from a temporary ZFS snapshot mounted `ro`,
  never from `bectl mount` (which is read-write), and removes the snapshot
  when done.
- Plain `sh(1)` with only base system tools (`bectl`, `zfs`, `pkg`, `diff`),
  plus a `bectl-diff(8)` manual page.

## License

BSD 2-Clause. See [LICENSE](LICENSE).
