# Troubleshooting

Everything here actually happened to me. Find the symptom, then jump to the fix.

## Docker pulls fail with "server misbehaving"

**You'll see:** `dial tcp: lookup ... on [fd7a:115c:a1e0::53]:53: server misbehaving`

**Why:** Tailscale's DNS (MagicDNS) rewrote `/etc/resolv.conf`.

**Fix:**

```bash
tailscale set --accept-dns=false
echo -e "nameserver 1.1.1.1\nnameserver 8.8.8.8" > /etc/resolv.conf
```

It can come back after Tailscale restarts, so reapply it if it does. Containers copy DNS settings when they're created, so recreate any that were started while it was broken.

## A container can't reach the internet

Test from the outside in, so you know which layer is the problem:

```bash
ping -c 3 1.1.1.1            # basic connectivity
ping -c 3 google.com         # DNS
ip route                     # should include "default via 192.168.1.1"
docker compose exec <service> sh -c "wget -qO- https://example.com >/dev/null && echo OK"
```

- **No default route:** set `gw=` in the `net0` line of `/etc/pve/lxc/<id>.conf` on the Proxmox host.
- **IP works, name fails:** it's DNS, see the fix above.
- **Everything passes:** the network is fine, so look at the app's own config.

## An app ignores my API key

```bash
docker compose exec <service> env | grep -i api
```

An empty value means the key never reached the container.

> [!WARNING]
> That command prints real key values. Don't paste its output anywhere public.

Fix your `.env`, then recreate the container. A restart isn't enough:

```bash
docker compose up -d --force-recreate
```

## The AI feature returns 404

The model name is probably retired. See the [Gemini 404 fix](tally/gemini-404-fix.md).

## The barcode camera says it "could not start"

The page is on plain HTTP, and browsers block the camera there. Serve it over HTTPS, see [Tally setup](tally/setup.md) or the [iPhone guide](nutritrace/ios-pwa.md).

## Immich won't start after I replugged the USB drive

`/mnt/photos` shows input/output errors because the old mount went stale. Remount it on the **Proxmox host**, not inside the container, and fix the ownership there too. See [Proxmox](01-proxmox.md).

## Vaultwarden stopped loading everywhere

A `tailscale serve` rule was proxying `https://localhost:8080` instead of `http://localhost:8080`. Reset it and set it again:

```bash
tailscale serve reset
tailscale serve --bg http://localhost:8080
```

`reset` clears every mapping, so re-add your other ones too.

## Homepage says "Host validation failed"

Add the address you're using to `HOMEPAGE_ALLOWED_HOSTS`. See the [Homepage guide](dashboards/homepage.md).

## Brave can't open `*.ts.net`

Turn off Brave's **Use secure DNS** setting. It overrides Tailscale's DNS.
