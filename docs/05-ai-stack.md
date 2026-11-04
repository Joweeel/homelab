# The AI stack

Everything AI-related lives in its own container, **CT 101** (`ollama`, `192.168.1.52`), so it can't starve the rest of the rack. Four things run there:

| Piece | What it does | Port |
| --- | --- | --- |
| **Ollama** | Runs small local models (`gemma3`, `llava`, and `nomic-embed-text` for embeddings) | 11434 |
| **OmniRoute** | One front door for many free cloud AI providers, with fallback when one hits its limit | 20128 |
| **Open WebUI** | The chat page. It talks to OmniRoute, not to local models | 3001 |
| **Honcho** | Long-term memory, so every chat can know what I told it before | 8000 |

```text
Open WebUI ──> OmniRoute ──> free cloud providers
     │
     └──> memory bridge ──> Honcho ──> OmniRoute (thinking) + Ollama (embeddings)
```

All the Docker pieces share one network called `ai-net`, so they find each other by name (`omniroute`, `honcho-api`).

```bash
docker network create ai-net
```

Run that once, before the first stack. The three Ollama-container stacks below all join it.

## 1. Ollama, kept to that container

Ollama is installed natively here (not in Docker). I want other containers to call it, but nothing else on the network.

```bash
mkdir -p /etc/systemd/system/ollama.service.d
cat > /etc/systemd/system/ollama.service.d/override.conf << 'EOF2'
[Service]
Environment="OLLAMA_HOST=0.0.0.0:11434"
EOF2
systemctl daemon-reload && systemctl restart ollama
```

That makes Ollama listen on every address, so now the firewall has to do the limiting:

```bash
apt install -y ufw
ufw allow 22/tcp
ufw allow from 192.168.1.51 to any port 11434 proto tcp
ufw allow from 172.16.0.0/12 to any port 11434 proto tcp
ufw enable
```

- Port 22 first, so you don't lock yourself out of SSH.
- `192.168.1.51` is `docker-host`, so apps there can call Ollama if they need it.
- `172.16.0.0/12` is Docker's internal range, which lets the stacks in this container (like Honcho) reach Ollama.

> [!WARNING]
> Docker's *published* ports skip `ufw`. That's fine for Ollama (it isn't in Docker), but it's why I don't publish Honcho's or the bridge's ports to the network.

Test it from `docker-host`:

```bash
curl http://192.168.1.52:11434/api/tags
```

Pull the models:

```bash
ollama pull gemma3
ollama pull llava:7b
ollama pull nomic-embed-text
```

## 2. OmniRoute, the AI gateway

[OmniRoute](https://github.com/diegosouzapw/OmniRoute) gives me one OpenAI-style address in front of many providers. When one hits its limit, it moves to the next.

Use [`stacks/omniroute/docker-compose.yml`](../stacks/omniroute/docker-compose.yml):

```bash
mkdir -p /opt/stacks/omniroute && cd /opt/stacks/omniroute
cp .env.example .env     # fill in INITIAL_PASSWORD
docker compose up -d
```

Open `http://192.168.1.52:20128`.

**Connect the providers:** go to **Dashboard → Providers**, pick a provider, paste its key (or sign in), and test it. Start with the free ones.

**Make keys for your apps:** go to **API Keys** and create one per app, for example `openwebui` and `honcho`. Separate keys let you see who is using what.

> [!IMPORTANT]
> A key is only shown in full when it's created. Copy it right then. If you can't copy it, it's usually because the Copy button is blocked on plain `http://`. Select the text by hand instead, or open OmniRoute through an HTTPS address.

**Reset a forgotten password:** newer versions may ignore `INITIAL_PASSWORD` after first run. If you're locked out, stop the container, move the database file out of the data volume, and start again to set a new password. You lose your provider settings, so only do it as a last resort.

## 3. Open WebUI, pointed at OmniRoute

Use [`stacks/chat/docker-compose.yml`](../stacks/chat/docker-compose.yml):

```bash
mkdir -p /opt/stacks/chat && cd /opt/stacks/chat
echo "OMNIROUTE_API_KEY=paste-the-openwebui-key-here" > .env
docker compose up -d
```

The important settings are `ENABLE_OLLAMA_API=false` and `OPENAI_API_BASE_URL=http://omniroute:20128/v1`.

Then open `http://192.168.1.52:3001` and check **Admin Panel → Settings → Connections**:

- The OpenAI connection should be `http://omniroute:20128/v1`, with your key.
- Switch the **Ollama API** toggle off.

> [!NOTE]
> Open WebUI stores its settings in its own database. After the first run, what you save in the page wins over the compose file. If you change a key in `.env`, also change it in the page.

**No models showing?** Test the key from inside the container:

```bash
cd /opt/stacks/chat
docker compose exec open-webui sh -c 'curl -s -o /dev/null -w "%{http_code}\n" http://omniroute:20128/v1/models -H "Authorization: Bearer $OPENAI_API_KEY"'
```

`200` is fine. `401` means a wrong or revoked key. `000` means the containers aren't on the same network.

## 4. Honcho, the memory

[Honcho](https://github.com/plastic-labs/honcho) stores what's said in chats, builds a picture of me from it, and hands it back to any model that asks.

It needs two AI sources:

- **A chat model** (with tool calling) for its background thinking. I point it at OmniRoute.
- **An embeddings model** to turn text into searchable numbers. OmniRoute doesn't give me one, so Ollama's `nomic-embed-text` does it.

`nomic-embed-text` makes 768-number vectors, but Honcho's database defaults to 1536. So the order matters. **Change the size before anything is stored.**

```bash
cd /opt/stacks
git clone https://github.com/plastic-labs/honcho.git
cd honcho
cp .env.template .env
cp docker-compose.yml.example docker-compose.yml
```

Add my settings to `.env` (see [`stacks/honcho/.env.example`](../stacks/honcho/.env.example)), put your OmniRoute key on the `LLM_OPENAI_API_KEY` line, and copy in [`docker-compose.override.yml`](../stacks/honcho/docker-compose.override.yml).

Then start it in this exact order:

```bash
docker compose build
docker compose up -d database redis
docker compose run --rm --no-deps --entrypoint /app/.venv/bin/python api scripts/provision_db.py
docker compose run --rm --no-deps --entrypoint /app/.venv/bin/python api scripts/configure_embeddings.py --dry-run
docker compose run --rm --no-deps --entrypoint /app/.venv/bin/python api scripts/configure_embeddings.py --yes
docker compose up -d
```

1. `build` compiles Honcho from source.
2. Only the database and Redis start first.
3. `provision_db.py` creates the tables.
4. `--dry-run` shows the plan, and `--yes` changes the vector size to 768. It refuses to run if any embeddings already exist.
5. Finally, everything starts. The API and worker refuse to start if the size and the database disagree, which is a good safety net.

**Check each connection before trusting it:**

```bash
# Is Honcho on the shared network?
docker network inspect ai-net --format '{{range .Containers}}{{.Name}} {{end}}'

# Does Ollama return 768 numbers?
curl -s http://192.168.1.52:11434/v1/embeddings -d '{"model":"nomic-embed-text","input":"hello"}' \
  | python3 -c "import sys,json; print(len(json.load(sys.stdin)['data'][0]['embedding']))"

# Does OmniRoute answer with the Honcho key?
KEY=$(grep '^LLM_OPENAI_API_KEY=' .env | cut -d= -f2-)
curl -s -w "\nstatus: %{http_code}\n" http://localhost:20128/v1/chat/completions \
  -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
  -d '{"model":"auto","messages":[{"role":"user","content":"Say hi"}]}' | head -c 400
```

You want both containers listed, `768`, and `status: 200`.

> [!NOTE]
> Honcho's auth is off (`AUTH_USE_AUTH=false`). Its ports are bound to `127.0.0.1` and it only joins `ai-net`, so nothing on the home network can reach it. Turning auth on is a next step.

## 5. The memory bridge

Open WebUI doesn't speak Honcho. A small community project, [open-webui-honcho](https://hub.docker.com/r/georgelpreput/open-webui-honcho), fills the gap with two parts:

- A **sidecar** container that makes the Honcho calls.
- A **filter** inside Open WebUI that looks up memory before each reply and saves the chat afterward.

```bash
mkdir -p /opt/stacks/honcho-bridge && cd /opt/stacks/honcho-bridge
echo "TOOL_SERVER_API_KEY=$(openssl rand -hex 24)" > .env
```

Use [`stacks/honcho-bridge/docker-compose.yml`](../stacks/honcho-bridge/docker-compose.yml), then:

```bash
docker compose up -d
docker run --rm --network ai-net curlimages/curl -s http://honcho-tools:8000/health
```

Download the filter and read it before using it, because it sees every message:

```bash
curl -fsSL -o honcho_memory_filter.py https://raw.githubusercontent.com/GeorgelPreput/open-webui-honcho/main/functions/honcho_memory_filter.py
grep -nE 'http|requests|httpx|urllib' honcho_memory_filter.py
```

Mine only used `httpx` and the default sidecar address.

Then in Open WebUI:

1. **Admin Panel → Settings → Integrations** (older versions: Tools). Add an **OpenAPI** connection to `http://honcho-tools:8000`, with Bearer set to `TOOL_SERVER_API_KEY` and these headers:

   ```json
   {"X-Honcho-User-Email":"{{USER_EMAIL}}","X-Honcho-Chat-Id":"{{CHAT_ID}}"}
   ```

2. **Functions → +**, paste the contents of `honcho_memory_filter.py`, save and switch it on.
3. Open the function's **Valves** and set `sidecar_base_url` to `http://honcho-tools:8000` and `sidecar_api_key` to the same password.
4. Turn on **Global** so every model gets memory.

**Watch it work:**

```bash
docker compose -f /opt/stacks/honcho-bridge/docker-compose.yml logs -f honcho-tools
docker compose -f /opt/stacks/honcho/docker-compose.yml logs deriver --tail 30
```

The first command shows requests from Open WebUI arriving. The second shows Honcho's worker processing them. A quiet worker means nothing has reached Honcho yet.

> [!NOTE]
> Memory comes from what I say in chats. It doesn't automatically know the state of my servers, so I tell it things once and it keeps them.

## Making it faster

- **Pick fast models.** `auto` can choose a "thinking" model that writes out long reasoning before answering. A combo in OmniRoute with fast models first (Groq, Gemini Flash) feels much quicker.
- **Turn off Open WebUI's background jobs** under **Admin Panel → Settings → Interface**: title generation, tags, follow-ups and autocomplete. Each one is a hidden AI call.
- **Give Honcho its own combo.** Its background thinking uses the same free limits as chat. A separate OmniRoute combo called `honcho` keeps them apart. Then change every model line in Honcho's `.env` from `auto` to `honcho` and run `docker compose up -d --force-recreate api deriver`.
- **Keep the filter's timeouts short**, so a slow memory lookup can't hold up a reply.
- **Turn off the Ollama connection** in Open WebUI. It tries to reach it every time it lists models.

## Tips

- If you refresh an OmniRoute key, update it everywhere it's used: `stacks/chat/.env`, Open WebUI's connection page, and `stacks/honcho/.env`. After editing a `.env`, use `docker compose up -d --force-recreate`.
- Disk fills up fast here. Docker images, build cache and models add up. See [Maintenance](06-maintenance.md).

**Previous:** [Services](04-services.md) · **Next:** [Maintenance](06-maintenance.md)
