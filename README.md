# openwrt-check
Shellscript that checks for updates to the OpenWRT-firmware

```
$ ./openwrt-check.sh
Already at latest version: 24.10.2-r28739-d9340319c6
```

If a new version of the firmware exists it will be downloaded into the /tmp from which you can use the sysupgrade utility to upgrade to the latest firmware.
