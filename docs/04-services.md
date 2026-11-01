# The services

Everything runs from `/opt/stacks/<name>/docker-compose.yml` on `docker-host`. Here's what each stack does and the little gotchas I ran into.

## core

- **Vaultwarden** (port 8080) needs HTTPS because browsers only allow the password-vault crypto on a secure connection. Open it through the Tailscale HTTPS address, never the raw port.
- **AdGuard Home** runs with `network_mode: host`.
- **Homepage** (port 3000) is my old dashboard, kept around while I tested Homarr.

## automation

**n8n** (port 5678) shows a secure-cookie error over plain HTTP. Setting `N8N_SECURE_COOKIE=false` fixes it.

## media

**Immich** (port 2283) uses the project's own official `docker-compose.yml`, downloaded from their GitHub. My first hand-written version used a Postgres image without the vector extension, and Immich needs that.

<!-- 📸 docs/images/immich-library.png -->
![Immich photo library](images/immich-library.png)

> [!TIP]
> If your `DB_PASSWORD` in `.env` contains a `$`, wrap the whole value in single quotes. Otherwise Docker treats the `$` as a variable.

## monitoring

- **Uptime Kuma** (port 3001) pings everything and tells me when something goes down.
- **Beszel** (port 8090) shows CPU, RAM and disk for every machine, with a small agent on each one. It replaced Glances. Setup is in [Maintenance](06-maintenance.md#beszel-watching-every-machine).

<!-- 📸 docs/images/uptime-kuma.png -->
![Uptime Kuma status page](images/uptime-kuma.png)

<!-- 📸 docs/images/beszel-stats.png -->
![Beszel system stats](images/beszel-stats.png)

## The rest

| Stack | What it is | Port |
| --- | --- | --- |
| `securo` | Personal finance | 3002 |
| `wardrowbe` | Wardrobe organizer | 3003 |
| `tally` | Calorie tracker | 8060 |
| `nutritrace` | Calorie tracker I'm comparing | 8070 |
| `homarr` | The dashboard | 7575 |

## Local AI

Ollama, OmniRoute, Open WebUI and Honcho live in their own container (CT 101 at `192.168.1.52`). Open WebUI runs on port 3001 there, and is published over HTTPS with `tailscale serve` on port 8443. The full setup is in [The AI stack](05-ai-stack.md).

## Keeping things updated

```bash
docker compose pull            # download newer images
docker compose up -d           # recreate anything that changed
docker compose logs --tail 30  # check that it came back happy
```

Watchtower and Autoheal run on docker-host too, to keep containers updated and restart any that stop responding.

**Previous:** [Networking](03-networking.md) · **Next:** [The AI stack](05-ai-stack.md)
