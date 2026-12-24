# FRR for Ubuntu noble, with EVPN fixes for addresses that move between hosts

This branch builds the stock FRR package for Ubuntu 24.04 (noble) from
[deb.frrouting.org](https://deb.frrouting.org) with extra patches. Everything else is
the stock package, unchanged.

- `FRR_VERSION`: the package version to build, fetched from deb.frrouting.org.
- `LOCAL_SUFFIX`: appended to that version (`10.7.1-0~ubuntu24.04.1` + `+nh1`).
- `patches/`: appended to the package's `debian/patches/series`.
- `build.sh`: the build, run in an `ubuntu:24.04` container.
- `.github/workflows/build.yml`: builds on every push to `noble-nexthop` (packages as a
  workflow artifact) and publishes a GitHub Release for tags named `noble/<version>`.

## The patches

- **0001, 0002** ([FRRouting/frr#23014](https://github.com/FRRouting/frr/pull/23014)): zebra
  crashes on freed memory after an address moves to a host that had it as a remote neighbor.
- **0003, 0005** ([FRRouting/frr#25082](https://github.com/FRRouting/frr/pull/25082)): with
  `advertise-svi-ip`, an address that moves between hosts (a keepalived VIP) can end up
  advertised by nobody, so other hosts keep sending to the old one.
- **0004** ([FRRouting/frr#24864](https://github.com/FRRouting/frr/pull/24864)): bgpd sends
  `advertise-svi-ip` to zebra only once. If zebra isn't ready, the host never announces its own
  bridge addresses. This also makes duplicate address detection, on by default in bgpd, work
  after a restart.

Drop each patch once the FRR release we build has it, and this build once all are in.

## Moving to a newer FRR

Set `FRR_VERSION` to the new version, push, and check that the patches still apply. Hosts must
pin the version: a newer stock release sorts above this build.
