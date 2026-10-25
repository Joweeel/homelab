# NutriTrace: installing it

[NutriTrace](https://github.com/TraceApps/nutritrace) is a self-hosted nutrition tracker. It's one Docker container with SQLite, open source (AGPL-3.0), and it doesn't phone home. I'm running it next to [Tally](../tally/setup.md) to see which one I like more.

It's a young project run by one person, so I'm keeping Tally around until I trust it. Their docs are here: https://traceapps.github.io/docs/nutritrace/

<!-- 📸 docs/images/nutritrace-diary.png -->
![NutriTrace diary](../images/nutritrace-diary.png)

## Install it

```bash
mkdir -p /opt/stacks/nutritrace/data/db /opt/stacks/nutritrace/data/uploads
cd /opt/stacks/nutritrace
echo "JWT_SECRET=$(openssl rand -base64 48 | tr -d '\n')" > .env
```

That creates the stack folder, two data folders (the database and your uploaded photos), and a random secret that signs login cookies.

Use [`stacks/nutritrace/docker-compose.yml`](../../stacks/nutritrace/docker-compose.yml), then start it:

```bash
docker compose up -d
docker compose logs --tail 20
```

Open `http://192.168.1.51:8070`. A first-run wizard asks about user management. Skip it for single-user mode.

> [!NOTE]
> On plain `http://`, logins won't stick unless you uncomment `INSECURE_COOKIES=1` in the compose file. Once you serve it over HTTPS, you can remove that line again.

## Settings inside the app

USDA and AI are set up on the Settings page, so there's no file editing:

- **USDA:** paste a free FoodData Central key.
- **AI:** pick Gemini and paste your key.

Barcode lookups use Open Food Facts, which doesn't need a key at all.

## Updating

```bash
docker compose pull
docker compose up -d
```

The database upgrades itself on startup. The only thing worth backing up is the `data/` folder.

## Why port 8070

It was free on `docker-host`. The ports already taken are 3000 to 3003, 5678, 7575, 8060, 8080, 8090 and 2283.

**Next:** [Using it on an iPhone](ios-pwa.md)
