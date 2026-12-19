# ups-shutdown

Per-node UPS shutdown client: NUT `upsmon` in secondary mode against the lab's
NUT server (the upsmonitor Pi). It powers its host off once the UPS has been on
battery for that node's delay, so compute leaves before storage. A forced
shutdown (FSD) from the NUT primary, or on-battery plus low-battery, powers the
host off at once, even if mains has returned.

Built on UBI 10 minimal with `nut-client` and `util-linux-core` from EPEL 10.
Runs as root, and needs `hostPID: true` and a privileged container: the power-off
is `nsenter -t 1 ... systemctl poweroff`. That is a normal systemd shutdown, so
the kubelet's graceful node shutdown still runs.

## Configuration

| Variable | Default | Meaning |
|---|---|---|
| `UPS` | required | default UPS to monitor, e.g. `cyberpower1500@upsmonitor.igou.systems` |
| `NUT_USER` | `monitor` | upsd user with `upsmon secondary` |
| `NUT_PASSWORD` | required | its password |
| `NODE_NAME` | unset | node name, used to look up its entry |
| `DELAYS_FILE` | `/etc/ups-shutdown/delays` | lines of `<node> <seconds> [<ups>]`; `<ups>` overrides `UPS` for a node on another UPS |
| `DEFAULT_DELAY` | `30` | seconds on battery for nodes without an entry |
| `DRY_RUN` | `false` | `true` logs `would power off` instead of powering off |

Returning to mains before the delay cancels the timer. Events (`onbatt`,
`online`, `lowbatt`, `fsd`, `commbad`, `commok`) and the power-off decision are
written to the container log.

## Local test

A throwaway NUT server with the `dummy-ups` driver (any distribution whose `nut`
package includes it) lets you flip the status with `upsrw`:

```bash
podman build -t localhost/ups-shutdown:test apps/ups-shutdown
podman run -d --name upscli --network <net> -e UPS=dummy@<server> \
  -e NUT_PASSWORD=<pw> -e DEFAULT_DELAY=6 -e DRY_RUN=true localhost/ups-shutdown:test
upsrw -s ups.status=OB -u <admin> -p <pw> dummy@<server>   # "would power off" after 6 s
upsrw -s ups.status=OL -u <admin> -p <pw> dummy@<server>   # before 6 s: cancelled
```

Verified this way: cancel on return to mains, power-off after the delay,
power-off on `OB LB`, power-off on an FSD sent while the UPS is on mains, and
prompt exit on SIGTERM.
