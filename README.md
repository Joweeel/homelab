<!--
  SCREENSHOT SPOTS
  Every picture below is a placeholder in docs/images/. To swap one, drop your own
  screenshot in that folder with the SAME file name, then commit it.
  Full checklist: docs/images/README.md
-->

<div align="center">

<img src="docs/images/banner.svg" alt="Homelab: a small rack that runs a lot of my life" width="100%">

<br>

<img src="https://img.shields.io/badge/Proxmox-VE-E57000?style=for-the-badge&logo=proxmox&logoColor=white" alt="Proxmox">
<img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
<img src="https://img.shields.io/badge/Tailscale-Private_VPN-242424?style=for-the-badge&logo=tailscale&logoColor=white" alt="Tailscale">
<img src="https://img.shields.io/badge/Debian-12-A81D33?style=for-the-badge&logo=debian&logoColor=white" alt="Debian">
<img src="https://img.shields.io/badge/License-MIT-22c55e?style=for-the-badge" alt="MIT license">

<p>
  <a href="docs/01-proxmox.md"><b>Proxmox</b></a> &nbsp;·&nbsp;
  <a href="docs/02-docker-host.md"><b>Docker host</b></a> &nbsp;·&nbsp;
  <a href="docs/03-networking.md"><b>Networking</b></a> &nbsp;·&nbsp;
  <a href="docs/04-services.md"><b>Services</b></a> &nbsp;·&nbsp;
  <a href="docs/troubleshooting.md"><b>Troubleshooting</b></a>
</p>

</div>

## Hey, welcome to my homelab

This is one HP ProDesk in a 10-inch mini rack, running Proxmox, Docker and a growing pile of self-hosted apps. I built it to learn how this stuff really works, to keep my own data at home, and because it's fun.

This repo is the notebook I wish I'd had: how it's put together, the compose files I actually use, and the fixes for everything that broke along the way.

<table>
  <tr>
    <td align="center" width="50%">
      <!-- 📸 docs/images/rack-photo.png -->
      <img src="docs/images/rack-photo.png" alt="The mini rack" width="100%">
      <br><sub><b>The rack</b></sub>
    </td>
    <td align="center" width="50%">
      <!-- 📸 docs/images/homarr-dashboard.png -->
      <img src="docs/images/homarr-dashboard.png" alt="Homarr dashboard" width="100%">
      <br><sub><b>The dashboard I open every day</b></sub>
    </td>
  </tr>
</table>

## What's running

<table>
  <tr>
    <td width="33%" valign="top">
      <h3>🛡️ AdGuard Home</h3>
      Blocks ads and trackers for every device, and hands out IP addresses too.
      <br><sub>port 80 · DNS 53</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🔐 Vaultwarden</h3>
      My password manager, only reachable over HTTPS through Tailscale.
      <br><sub>port 8080</sub>
    </td>
    <td width="33%" valign="top">
      <h3>📸 Immich</h3>
      Photo backup that lives on my own USB drive instead of someone else's cloud.
      <br><sub>port 2283</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>⚙️ n8n</h3>
      Automations. Next up: controlling the server from a Telegram bot.
      <br><sub>port 5678</sub>
    </td>
    <td valign="top">
      <h3>📈 Uptime Kuma</h3>
      Tells me when something stops responding.
      <br><sub>port 3001</sub>
    </td>
    <td valign="top">
      <h3>📊 Beszel</h3>
      Lightweight CPU, RAM and disk stats for the box.
      <br><sub>port 8090</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>💰 Securo</h3>
      Personal finance tracking, fully self-hosted.
      <br><sub>port 3002</sub>
    </td>
    <td valign="top">
      <h3>👕 Wardrowbe</h3>
      A wardrobe organizer, with Ollama doing the AI tagging.
      <br><sub>port 3003</sub>
    </td>
    <td valign="top">
      <h3>🤖 Ollama + Open WebUI</h3>
      Local AI on its own container so it can't hog the rest.
      <br><sub>port 3001 on its own LXC</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>🍎 NutriTrace</h3>
      Calorie and macro tracker with barcode scanning and AI meal photos.
      <br><sub>port 8070</sub>
    </td>
    <td valign="top">
      <h3>🥗 Tally</h3>
      The first calorie tracker I tried, still running side by side.
      <br><sub>port 8060</sub>
    </td>
    <td valign="top">
      <h3>🧭 Homarr</h3>
      The dashboard that ties everything together.
      <br><sub>port 7575</sub>
    </td>
  </tr>
  <tr>
    <td valign="top">
      <h3>🔀 Nginx Proxy Manager</h3>
      Friendly <code>.lan</code> names instead of IPs and ports.
      <br><sub>port 81 on its own LXC</sub>
    </td>
    <td valign="top">
      <h3>🌐 Tailscale</h3>
      The private way in from my phone and laptop, from anywhere.
      <br><sub>on the host and in docker-host</sub>
    </td>
    <td valign="top">
      <h3>🏠 Homepage</h3>
      My first dashboard. Retired, but its config is still here.
      <br><sub>port 3000</sub>
    </td>
  </tr>
</table>

## How it fits together

```mermaid
flowchart TD
    Internet((Internet)) --- Router[Home router<br/>192.168.1.1]
    Router --- PVE

    subgraph PVE[Proxmox host · pve · 192.168.1.50]
        CT100[docker-host<br/>192.168.1.51<br/>Docker + Tailscale]
        CT101[ollama<br/>192.168.1.52<br/>Ollama + Open WebUI]
        CT102[nginxproxymanager<br/>192.168.1.12]
        USB[(USB photo drive)]
    end

    USB -. bind mount .-> CT100
    Phone[Phone and laptop] -- Tailscale --> CT100
    Phone -- home Wi-Fi --> CT102
```

Only a few things get their own container. Everything else is a Docker stack inside `docker-host`, which keeps the 16 GB of RAM from running out.

## Take a look inside

<table>
  <tr>
    <td align="center" width="50%">
      <!-- 📸 docs/images/proxmox-summary.png -->
      <img src="docs/images/proxmox-summary.png" alt="Proxmox summary" width="100%">
      <br><sub><b>Proxmox</b>, the foundation</sub>
    </td>
    <td align="center" width="50%">
      <!-- 📸 docs/images/beszel-stats.png -->
      <img src="docs/images/beszel-stats.png" alt="Beszel stats" width="100%">
      <br><sub><b>Beszel</b>, how the box is feeling</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <!-- 📸 docs/images/uptime-kuma.png -->
      <img src="docs/images/uptime-kuma.png" alt="Uptime Kuma" width="100%">
      <br><sub><b>Uptime Kuma</b>, everything green</sub>
    </td>
    <td align="center">
      <!-- 📸 docs/images/adguard-home.png -->
      <img src="docs/images/adguard-home.png" alt="AdGuard Home" width="100%">
      <br><sub><b>AdGuard Home</b>, queries blocked</sub>
    </td>
  </tr>
  <tr>
    <td align="center">
      <!-- 📸 docs/images/immich-library.png -->
      <img src="docs/images/immich-library.png" alt="Immich library" width="100%">
      <br><sub><b>Immich</b>, my photos at home</sub>
    </td>
    <td align="center">
      <!-- 📸 docs/images/nutritrace-diary.png -->
      <img src="docs/images/nutritrace-diary.png" alt="NutriTrace diary" width="100%">
      <br><sub><b>NutriTrace</b>, a day of food</sub>
    </td>
  </tr>
</table>

## Want to copy something?

Every app follows the same recipe, one folder per stack on `docker-host`:

```bash
mkdir -p /opt/stacks/<name> && cd /opt/stacks/<name>
cp .env.example .env        # fill in your own values
docker compose up -d
```

Real `.env` files never get committed. The `.gitignore` takes care of that.

## Read the guides

| Guide | What you'll get out of it |
| --- | --- |
| [Proxmox](docs/01-proxmox.md) | Install tips, repos, containers and the USB drive |
| [Docker host](docs/02-docker-host.md) | Setting up the LXC that runs everything |
| [Networking](docs/03-networking.md) | AdGuard, Tailscale and HTTPS without headaches |
| [Services](docs/04-services.md) | What each stack does and how it's set up |
| [Tally](docs/tally/setup.md) | Setup, plus the [Gemini 404 fix](docs/tally/gemini-404-fix.md) and [live search](docs/tally/search-grounding.md) |
| [Dashboards](docs/dashboards/homarr.md) | [Homarr](docs/dashboards/homarr.md) vs [Homepage](docs/dashboards/homepage.md) |
| [NutriTrace](docs/nutritrace/install.md) | Install, plus [using it on an iPhone](docs/nutritrace/ios-pwa.md) |
| [Troubleshooting](docs/troubleshooting.md) | Things that broke and how I fixed them |

<details>
<summary><b>Things I learned the hard way</b></summary>

<br>

- Tailscale's DNS can overwrite `/etc/resolv.conf` and break Docker pulls. Run it with `--accept-dns=false`.
- A container can lose its gateway after Proxmox reboots. Set `gw=` in the container's config on the host, not just inside it.
- Browser cameras (barcode scanners) only work over HTTPS. `tailscale serve` is the easy fix.
- Changing a `.env` needs `docker compose up -d --force-recreate`. A plain restart keeps the old values.
- A hardcoded AI model name will eventually 404. Check which models your key can use before blaming the network.

</details>

<details>
<summary><b>Repo layout</b></summary>

<br>

```text
.
├── docs/        Step-by-step guides, with screenshots in docs/images
└── stacks/      Compose files and configs, one folder per stack
    ├── tally/
    ├── homepage/
    ├── homarr/
    └── nutritrace/
```

</details>

<div align="center">

<br>

Made with curiosity and a few too many reboots. &nbsp;·&nbsp; [MIT licensed](LICENSE)

</div>
