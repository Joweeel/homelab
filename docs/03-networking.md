# Networking: AdGuard, NetBird and HTTPS

The goal here is simple: ads blocked everywhere at home, and a safe way to reach everything from anywhere else.

<!-- 📸 docs/images/adguard-home.png -->
![AdGuard Home dashboard](images/adguard-home.png)

## AdGuard Home does DNS and DHCP

The Verizon 5G gateway has its DHCP turned off. AdGuard hands out the IP addresses instead, and tells every device to use AdGuard for DNS. That's how ad blocking covers the whole network without installing anything on each device.

- AdGuard runs with `network_mode: host`, so it grabs ports 53 and 80 directly. You open it at `http://192.168.1.51` with no port number.
- If AdGuard ever dies, the router's DHCP can take over. With 24-hour leases, most devices keep working until you fix it.

## NetBird

NetBird handles remote access. pve routes the home network and is the exit node. See [Remote access with NetBird](08-netbird.md).

## Reverse proxy

Nginx Proxy Manager lives in its own container at `192.168.1.12`, with the admin page on port 81. An access list called `local-and-tailscale` only lets in `192.168.1.0/24` and `100.64.0.0/10`. An AdGuard DNS rewrite points every `*.lan` name at it. See [HTTPS and DNS](07-https-and-dns.md).

## A weird browser problem

Back when I used Tailscale, every `*.ts.net` address stopped working in Brave, but worked fine in Chrome and curl. The culprit was Brave's **Use secure DNS** setting, which overrides Tailscale's DNS. Turning it off fixed it.

**Previous:** [Docker host](02-docker-host.md) · **Next:** [Services](04-services.md)
