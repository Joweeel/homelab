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

## Homarr's Uptime Kuma widget says 404

**You'll see:** `Response error 404` from `.../api/status-page/default`.

**Why:** Homarr reads a *status page* in Uptime Kuma, and there isn't one with that name.

**Fix:** in Uptime Kuma, open **Status Pages → New Status Page**, give it a slug like `homelab`, add your monitors and save. Check that `http://192.168.1.51:3001/status/homelab` loads. In Homarr, edit the Uptime Kuma item, use the status page slug option, and enter `homelab`.

## `git push` is rejected: "fetch first"

Something changed on GitHub that your server doesn't have, often a README edit made on github.com.

```bash
git fetch
git log --oneline HEAD..origin/main
git pull --rebase
```

If the README conflicts and yours is the good one, keep it. During a rebase, "theirs" means your own commit:

```bash
git checkout --theirs README.md
git add README.md
GIT_EDITOR=true git rebase --continue
git push
```

Don't paste README HTML into GitHub's web editor. It flattens the layout.

## Open WebUI says "no models available"

Open WebUI can't list models from OmniRoute. See [the AI stack guide](05-ai-stack.md#3-open-webui-pointed-at-omniroute). The usual causes are a wrong or revoked OmniRoute key, or an old key saved in Open WebUI's own settings, which win over `.env`.

## OmniRoute returns 401

The key was refreshed, deleted or never copied correctly. Create a new one, copy it the moment it appears, and update every place that uses it. Then recreate the containers that read it:

```bash
docker compose up -d --force-recreate
```

## Honcho won't start: the vector size doesn't match

Honcho's database defaults to 1536-number embeddings. If your embeddings model makes a different size (mine makes 768), set `EMBEDDING_VECTOR_DIMENSIONS` and run `scripts/configure_embeddings.py` **before** anything is stored. After that, it refuses to change. The full order is in [the AI stack guide](05-ai-stack.md#4-honcho-the-memory).

## A container's disk is almost full

```bash
docker system df
docker builder prune -af
```

Then see [Maintenance](06-maintenance.md) for growing the disk.

## A published Docker port ignores `ufw`

Docker puts its own firewall rules in front of `ufw`, so `ufw` can't block ports Docker publishes. Bind the port to `127.0.0.1` in the compose file instead, or don't publish it and use a shared Docker network.
