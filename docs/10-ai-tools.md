# AI tools

My AI apps run in their own container, CT 101 (`ai-tools`, `192.168.1.56`), so they can't take memory from everything on `docker-host`. It is capped at 2 CPU cores and 3 GB of RAM, with a 20 GB disk.

| Stack | What it is | Port |
| --- | --- | --- |
| `openmaic` | Turns a topic into an interactive lesson | 3000 |
| `agentmemory` | Shared memory for my coding assistant | 3111 and 3113 |
| `freellmapi` | One address for many free AI services | 3001 |

Each one also has its own memory limit in its compose file, so one busy app can't take down the others.

## OpenMAIC

[OpenMAIC](https://github.com/THU-MAIC/OpenMAIC) is built from its own repo. I run v1.7.1 and add three files of my own from [`stacks/openmaic`](../stacks/openmaic):

```bash
git clone --branch v1.7.1 https://github.com/THU-MAIC/OpenMAIC.git /opt/stacks/openmaic
cd /opt/stacks/openmaic
# copy in docker-compose.override.yml, openmaic.yml, .env and .env.local, then:
docker compose up -d --build
```

- `openmaic.yml` picks the AI models. Mine uses Gemini's free tier for text and voices.
- Set `ACCESS_CODE` before opening it to the network. Without it, anyone who reaches the port can change or delete lessons.
- **Lessons that pause halfway** are usually a free tier limit. Voices ran out far more often than text for me. The log says which one:

```bash
docker logs --tail 50 openmaic-openmaic-1 | grep -i "rate limit"
```

## agentmemory

[agentmemory](https://github.com/rohitg00/agentmemory) keeps notes between coding sessions, so I don't have to explain the same setup twice. It isn't open to the home network. My computers reach it through an SSH tunnel.

## FreeLLMAPI

[FreeLLMAPI](https://github.com/tashfeenahmed/freellmapi) puts the free tiers of many AI services behind one address and moves on to the next one when a limit runs out. It uses about 60 MB of RAM when idle.

```bash
cd /opt/stacks/freellmapi
echo "ENCRYPTION_KEY=$(openssl rand -hex 32)" > .env
docker compose up -d
docker compose logs freellmapi | grep -i "setup code"   # needed to create the first account
```

To use it as OpenMAIC's text backup, add its key to `.env.local` as `FREELLMAPI_KEY`, then add this to `openmaic.yml` and recreate the container:

```yaml
providers:
  freellmapi:
    preset: openai-compatible
    baseUrl: http://192.168.1.56:3001/v1
    apiKey: ${FREELLMAPI_KEY}
    models: [auto]
slots:
  llm:
    model: google:gemini-3.5-flash-lite
    fallback: freellmapi:auto
```

> [!WARNING]
> Prompts go to whichever service answers, so I don't send anything private through it. Several services that need no key are switched on from the start. Turn off the ones you don't want.

OpenMAIC only allows a backup for text, not for voices.

**Previous:** [Backups](09-backups.md)
