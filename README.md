# Force IGMP and MLD version

A small bash script to force IGMP and MLD versions on Linux network interfaces via `sysctl`.

Useful when you need to test or work around IGMP/MLD version negotiation issues or simply want to understand how each version behaves.

## Usage

```
Usage: set_igmp_mld_version.sh <get|version|reset> [interface...]
```

## Options

- `get` : Show current `force_igmp_version` and `force_mld_version` values for all detected interfaces.
- `version` : Set IGMP version (2 or 3). MLD version is derived automatically by subtracting 1 from the IGMP version. Selecting IGMPv1 reverts MLD to the kernel default of 0.
- `reset` : Reset all settings to kernel defaults (`force_igmp_version=0`, `force_mld_version=0`).
- `interface` : Optional. One or more interfaces to target, separated by spaces. Defaults to all interfaces with a valid IPv4 or IPv6 address, plus the `all` and `default` pseudo-interfaces.

## Examples

Show current values for all interfaces:
```
./set_igmp_mld_version.sh get
```

Show current values for specific interfaces:
```
./set_igmp_mld_version.sh get eth0 eth1
```

Set IGMPv3 (and MLDv2) on all interfaces:
```
./set_igmp_mld_version.sh 3
```

Set IGMPv2 (and MLDv1) on specific interfaces:
```
./set_igmp_mld_version.sh 2 eth0 eth1
```

Reset a single interface to kernel defaults:
```
./set_igmp_mld_version.sh reset ens4
```

Reset everything:
```
./set_igmp_mld_version.sh reset
```

## Notes

- Requires `sudo` as `sysctl` writes need root privileges. `get` reads directly from `/proc/sys` and does not require `sudo`.
- Changes are not persistent across reboots. To make them permanent, add the relevant `sysctl` settings to `/etc/sysctl.conf` or a file in `/etc/sysctl.d/`.
- Interface list is detected at runtime using `ip addr`.

