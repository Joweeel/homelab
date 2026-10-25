# Homepage: my first dashboard

Homepage is configured with plain YAML files, and it picks up edits on its own, so there's nothing to rebuild. My final config is in [`stacks/homepage/services.yaml`](../../stacks/homepage/services.yaml).

I've since moved to [Homarr](homarr.md), but this page is still useful if you like keeping things in text files.

## Fix the "Host validation failed" error

Homepage refuses to load unless every address you use to reach it is on its allow list:

```yaml
environment:
  - HOMEPAGE_ALLOWED_HOSTS=192.168.1.51:3000,<tailscale-ip>:3000,docker-host.<your-tailnet>.ts.net:3000,homepage.lan
```

## Real logos instead of generic icons

Homepage's built-in icon library didn't have Tally, Securo or Wardrowbe, so those tiles showed a generic picture. The fix is a folder of custom icons.

**1. Mount an icons folder** by adding this under `volumes:` in the compose file:

```yaml
      - ./homepage-icons:/app/public/icons
```

**2. Copy each app's own logo into it.** Most apps ship one already:

```bash
mkdir -p /opt/stacks/core/homepage-icons
cp /opt/stacks/tally/public/tally-icon-512.svg /opt/stacks/core/homepage-icons/tally.svg
cp /opt/stacks/securo/securo/favicons/apple-icon-180x180.png /opt/stacks/core/homepage-icons/securo.png
cp /opt/stacks/wardrowbe/frontend/public/logo.svg /opt/stacks/core/homepage-icons/wardrowbe.svg
```

**3. Point the tiles at them** with `icon: /icons/<file>` in `services.yaml`, then recreate only Homepage:

```bash
cd /opt/stacks/core
docker compose up -d homepage
```

> [!WARNING]
> Don't run `docker compose down` in the core stack. It lives next to AdGuard and Vaultwarden, so `down` would stop your DNS and your password manager too. Naming the service (`up -d homepage`) touches only that one container.

## A mistake worth remembering

I copied an SVG but saved it as `wardrowbe.png`, then pointed the tile at `wardrowbe.svg`. The tile asked for a file that didn't exist. The name in `services.yaml` has to match the real file, extension included. A hard refresh (Ctrl+Shift+R) also clears any cached broken icons.

## Removing a tile

Deleting a tile from `services.yaml` only hides it. The app keeps running until you stop it:

```bash
cd /opt/stacks/<app>
docker compose down      # keeps your volumes and data
```
