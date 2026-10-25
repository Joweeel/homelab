# Tally: setting it up

Tally is a self-hosted calorie and macro tracker built with Next.js and SQLite. It lives in `/opt/stacks/tally` and builds from source, so the compose file sits right next to the cloned code.

## The compose file

The reference copy is [`stacks/tally/docker-compose.yml`](../../stacks/tally/docker-compose.yml). The parts worth knowing:

- `build: .` builds the image from the cloned source.
- `8060:3000` puts the app on port 8060.
- `env_file: .env` loads your API keys.
- A named volume, `health-data`, keeps the database safe.

## Your API keys

Copy `.env.example` to `.env` and fill in whatever you use:

| Variable | What it's for |
| --- | --- |
| `USDA_API_KEY` | Food search from the USDA database (free) |
| `GEMINI_API_KEY` | AI food parsing from text and photos |
| `ANTHROPIC_API_KEY` | Optional, another AI provider |
| `GROQ_API_KEY` | Optional, text only |

You can get a free USDA key at https://fdc.nal.usda.gov/api-key-signup. Test it before putting it in Tally:

```bash
curl "https://api.nal.usda.gov/fdc/v1/foods/search?query=apple&api_key=YOUR_KEY"
```

If you get a list of foods back as JSON, the key works.

## Applying changes

> [!IMPORTANT]
> Containers only read `.env` when they're created. A plain restart keeps the old values.

```bash
docker compose up -d --force-recreate
```

To check that a key arrived without printing it:

```bash
docker compose exec tally sh -c 'test -n "$USDA_API_KEY" && echo SET || echo EMPTY'
```

## What went wrong at first

On day one, nothing worked: not the AI, not the USDA search, not even typing a barcode by hand. I spent a while testing the network, but the host, the container and Docker could all reach the internet just fine.

The real problem was boring: `USDA_API_KEY` was empty. Filling it in got food search working. The AI error was a separate bug, which is the [Gemini 404 fix](gemini-404-fix.md).

## The barcode scanner needs HTTPS

Browsers won't let a page use your camera over plain `http://192.168.x.x`. The scanner just says it couldn't start the camera. The fix is to open Tally over HTTPS with Tailscale:

```bash
tailscale serve --bg --https=10000 http://localhost:8060
```

Then use `https://docker-host.<your-tailnet>.ts.net:10000` on your phone.

**Next:** [Fixing the Gemini 404](gemini-404-fix.md)
