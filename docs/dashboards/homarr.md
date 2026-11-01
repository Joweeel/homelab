# Homarr: the dashboard I kept

I ran Homepage, Homarr and Glance side by side for a bit and kept **Homarr**. Homepage is all YAML, Glance is more of a feed and widget page, and Homarr is set up in the browser with drag and drop boards. That suited me best.

<!-- 📸 docs/images/homarr-dashboard.png -->
![My Homarr dashboard](../images/homarr-dashboard.png)

## Install it

```bash
mkdir -p /opt/stacks/homarr && cd /opt/stacks/homarr
echo "SECRET_ENCRYPTION_KEY=$(openssl rand -hex 32)" > .env
```

That makes the stack folder and a random encryption key. Homarr uses the key to protect any credentials you give it.

> [!IMPORTANT]
> Save that key in your password manager. If you lose it, the credentials Homarr stored can't be decrypted.

Grab [`stacks/homarr/docker-compose.yml`](../../stacks/homarr/docker-compose.yml), then start it:

```bash
docker compose up -d
```

Open `http://192.168.1.51:7575`. The first visit walks you through creating an admin account.

## Add your apps

1. Upload custom logos under **Management > Media**. Tally, Securo and Wardrowbe weren't in the built-in library.
2. Edit the board and add an **App** widget for each service.
3. Fill in the name, the URL and the icon.
4. Turn on **ping**, and you get a green or red status dot.

For apps that need HTTPS (like a barcode scanner), use the Tailscale HTTPS address as the link.

## The Uptime Kuma widget

Homarr doesn't read monitors directly. It reads an Uptime Kuma **status page**.

1. In Uptime Kuma, go to **Status Pages → New Status Page**.
2. Set a slug, like `homelab`, add your monitors and save.
3. Check that `http://192.168.1.51:3001/status/homelab` loads.
4. In Homarr, edit the Uptime Kuma item, choose the status page slug option, and enter `homelab`.

If you leave the default, you get a 404 from `/api/status-page/default`.

## How the three compare

| | Homepage | Homarr | Glance |
| --- | --- | --- | --- |
| Setup | YAML files | In the browser | One YAML file |
| Weight | Lightest | Heaviest | Light |
| Best at | Simple link tiles | Integrations and boards | Feeds and widgets |

To see how much memory each one uses while you test them:

```bash
docker stats --no-stream homepage homarr glance
```

## Removing the ones you don't keep

Glance had its own stack, so `docker compose down` in its folder was safe. Homepage shares the `core` stack with AdGuard and Vaultwarden, so I stopped only that one service:

```bash
cd /opt/stacks/core
docker compose stop homepage
docker compose rm -f homepage
```

Then delete the `homepage:` block from the compose file so it doesn't come back later.
