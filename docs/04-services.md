# The services

Everything runs from `/opt/stacks/<name>/docker-compose.yml` on `docker-host`. Here's what each stack does and the little gotchas I ran into.

## core

- **Vaultwarden** (port 8080) needs HTTPS because browsers only allow the password-vault crypto on a secure connection. Open it at its `.lan` HTTPS address, never the raw port.
- **AdGuard Home** runs with `network_mode: host`.

## media

**Immich** (port 2283) uses the project's own official `docker-compose.yml`, downloaded from their GitHub. My first hand-written version used a Postgres image without the vector extension, and Immich needs that.

> [!TIP]
> If your `DB_PASSWORD` in `.env` contains a `$`, wrap the whole value in single quotes. Otherwise Docker treats the `$` as a variable.

## monitoring

- **Uptime Kuma** (port 3001) pings everything and tells me when something goes down.
- **Beszel** (port 8090) shows CPU, RAM and disk for every machine, with a small agent on each one. It replaced Glances. Setup is in [Maintenance](06-maintenance.md#beszel-watching-every-machine).

## The rest

| Stack | What it is | Port |
| --- | --- | --- |
| `securo` | Personal finance | 3002 |
| `homarr` | The dashboard | 7575 |
| `jellyfin` | Movies and shows | 8096 |
| `homeassistant` | Smart home | 8123 |
| `matter-hub` | Connects Home Assistant to Alexa | 8482 |
| `scanopy` | Network map | 60072 |

The downloads stack (Gluetun, qBittorrent and the Arr apps) runs in its own container, CT 104.
| `jellyfin` | Movies and shows | 8096 |
| `homeassistant` | Smart home | 8123 |
| `matter-hub` | Connects Home Assistant to Alexa | 8482 |
| `scanopy` | Network map | 60072 |

The downloads stack (Gluetun, qBittorrent and the Arr apps) runs in its own container, CT 104.

## Keeping things updated

```bash
docker compose pull            # download newer images
docker compose up -d           # recreate anything that changed
docker compose logs --tail 30  # check that it came back happy
```

Watchtower and Autoheal run on docker-host too, to keep containers updated and restart any that stop responding.

**Previous:** [Networking](03-networking.md) · **Next:** [Maintenance](06-maintenance.md)
