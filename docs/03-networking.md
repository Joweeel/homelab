# Networking: AdGuard, Tailscale and HTTPS

The goal here is simple: ads blocked everywhere at home, and a safe way to reach everything from anywhere else.

<!-- 📸 docs/images/adguard-home.png -->
![AdGuard Home dashboard](images/adguard-home.png)

## AdGuard Home does DNS and DHCP

The Verizon 5G gateway has its DHCP turned off. AdGuard hands out the IP addresses instead, and tells every device to use AdGuard for DNS. That's how ad blocking covers the whole network without installing anything on each device.

- AdGuard runs with `network_mode: host`, so it grabs ports 53 and 80 directly. You open it at `http://192.168.1.51` with no port number.
- If AdGuard ever dies, the router's DHCP can take over. With 24-hour leases, most devices keep working until you fix it.

## Tailscale

Tailscale runs in two places.

**On the Proxmox host**, as an exit node:

```bash
tailscale up --ssh --advertise-exit-node
```

For that to work, IP forwarding has to be on:

```bash
echo 'net.ipv4.ip_forward = 1' >> /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' >> /etc/sysctl.d/99-tailscale.conf
sysctl -p /etc/sysctl.d/99-tailscale.conf
```

Then approve the exit node in the Tailscale admin console.

**Inside docker-host**, without letting Tailscale take over DNS:

```bash
tailscale up --ssh --accept-dns=false
```

> [!IMPORTANT]
> `--accept-dns=false` matters a lot. Without it, Tailscale rewrites DNS settings and Docker stops being able to pull images. See [Troubleshooting](troubleshooting.md).

## HTTPS with `tailscale serve`

Some apps refuse to work without HTTPS. Vaultwarden does, and so does any web app that wants your camera. `tailscale serve` gives them HTTPS with zero certificate work:

```bash
tailscale serve --bg http://localhost:8080
tailscale serve --bg --https=10000 http://localhost:8070
tailscale serve status
```

- `--bg` keeps it running after you close the terminal.
- `status` shows what's currently published.

Your address looks like `https://docker-host.<your-tailnet>.ts.net`.

> [!WARNING]
> Tailscale only offers HTTPS on ports **443, 8443 and 10000**, so you get three apps. And `tailscale serve reset` wipes every mapping at once, so only use it when you really mean to.

## Reverse proxy

Nginx Proxy Manager lives in its own container at `192.168.1.12`, with the admin page on port 81. An access list called `local-and-tailscale` only lets in `192.168.1.0/24` and `100.64.0.0/10`. An AdGuard DNS rewrite points every `*.lan` name at it. See [HTTPS and DNS](07-https-and-dns.md).

## A weird browser problem

On one laptop, every `*.ts.net` address stopped working in Brave, but worked fine in Chrome and curl. The culprit was Brave's **Use secure DNS** setting, which overrides Tailscale's DNS. Turning it off fixed it.

**Previous:** [Docker host](02-docker-host.md) · **Next:** [Services](04-services.md)
