# Remote access with NetBird

I moved from Tailscale to NetBird Cloud for remote access.

- **pve** is the routing peer for `192.168.1.0/24`, so I can reach the whole LAN when I'm away.
- **pve** is also the exit node.
- **AdGuard Home** is the DNS server for every NetBird device, so ad blocking works away from home.
- `netbird ssh` gets me into pve and docker-host.
