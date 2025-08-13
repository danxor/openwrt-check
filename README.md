# openwrt-check
Shellscript that checks for updates to the OpenWRT-firmware

## Installation

```
$ wget https://raw.githubusercontent.com/danxor/openwrt-check/refs/heads/main/openwrt-check.sh && chmod 0755 ./openwrt-check.sh
```

## Example usage

```
$ ./openwrt-check.sh
Already at latest version: 24.10.2-r28739-d9340319c6
```

If a new version of the firmware exists it will be downloaded into /tmp from which you can use the sysupgrade utility to upgrade to the latest firmware.
