<div align="center">

<img src="docs/images/banner.svg" alt="Homelab: a mini PC that runs a lot of my life" width="100%">

<br>

<img src="https://img.shields.io/badge/Proxmox-VE-E57000?style=for-the-badge&logo=proxmox&logoColor=white" alt="Proxmox">
<img src="https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white" alt="Docker">
<img src="https://img.shields.io/badge/NetBird-Private_VPN-242424?style=for-the-badge" alt="NetBird">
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

This is one HP ProDesk mini PC, running Proxmox, Docker and a growing pile of self-hosted apps. I built it to learn how this stuff really works, to keep my own data at home, and because it's fun.

This repo is the notebook I wish I'd had: how it's put together, the compose files I actually use, and the fixes for everything that broke along the way.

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
      My password manager, only reachable over HTTPS.
      <br><sub>port 8080</sub>
    </td>
    <td width="33%" valign="top">
      <h3>📸 Immich</h3>
      Photo backup on my own server instead of someone else's cloud.
      <br><sub>port 2283</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>🎬 Jellyfin</h3>
      My own streaming service for movies and shows.
      <br><sub>port 8096</sub>
    </td>
    <td width="33%" valign="top">
      <h3>📥 Arr apps + qBittorrent</h3>
      Find and organize media, with downloads locked behind a VPN by Gluetun.
      <br><sub>on their own LXC</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🏠 Home Assistant</h3>
      Runs my smart home, with Alexa voice control through Matter Hub.
      <br><sub>port 8123</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>📈 Uptime Kuma</h3>
      Tells me when something stops responding.
      <br><sub>port 3001</sub>
    </td>
    <td width="33%" valign="top">
      <h3>📊 Beszel</h3>
      Lightweight CPU, RAM and disk stats for the box.
      <br><sub>port 8090</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🗺️ Scanopy</h3>
      Maps what's on my network.
      <br><sub>port 60072</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>💰 Securo</h3>
      Personal finance tracking, fully self-hosted.
      <br><sub>port 3002</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🧭 Homarr</h3>
      The dashboard that ties everything together.
      <br><sub>port 7575</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🔀 Nginx Proxy Manager</h3>
      Friendly <code>.lan</code> names instead of IPs and ports.
      <br><sub>port 81 on its own LXC</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>🌐 NetBird</h3>
      The private way in from my own devices when I am away.
      <br><sub>on the host and in docker-host</sub>
    </td>
    <td width="33%" valign="top">
      <h3>💾 Proxmox Backup Server</h3>
      Container backups that only store what changed, kept on a separate hard drive.
      <br><sub>port 8007 on its own LXC</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🎓 OpenMAIC</h3>
      Turns a topic into an interactive lesson, with voices.
      <br><sub>port 3000 on the AI LXC</sub>
    </td>
  </tr>
  <tr>
    <td width="33%" valign="top">
      <h3>🧠 agentmemory</h3>
      Lets my coding assistant remember things between sessions.
      <br><sub>on the AI LXC, not open to the network</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🔁 FreeLLMAPI</h3>
      Many free AI services behind one address, as a backup when a limit runs out.
      <br><sub>port 3001 on the AI LXC</sub>
    </td>
    <td width="33%" valign="top">
      <h3>🗞️ The Morning Paper</h3>
      My own app: mail, news, weather and calendar as a newspaper. <a href="https://github.com/Joweeel/morning-paper">Code here</a>.
      <br><sub>port 8095</sub>
    </td>
  </tr>
</table>

## How it fits together

<p align="center">
  <img src="docs/images/architecture.svg" alt="Homelab diagram: a Proxmox host with docker-host, ai-tools, downloads, nginxproxymanager and pbs containers, a media drive and a backup drive" width="100%">
</p>

Only a few things get their own container. Everything else is a Docker stack inside `docker-host`, which keeps the 16 GB of RAM from running out.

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
| [Proxmox](docs/01-proxmox.md) | Install tips, repos, containers and the hard drives |
| [Docker host](docs/02-docker-host.md) | Setting up the LXC that runs everything |
| [Networking](docs/03-networking.md) | AdGuard, NetBird and HTTPS without headaches |
| [Services](docs/04-services.md) | What each stack does and how it's set up |
| [Dashboards](docs/dashboards/homarr.md) | [Homarr](docs/dashboards/homarr.md) |
| [HTTPS and DNS](docs/07-https-and-dns.md) | Private `.lan` names, certificates and the firewall |
| [Remote access](docs/08-netbird.md) | NetBird, so I can get in from anywhere |
| [Maintenance](docs/06-maintenance.md) | Updates, backups, more disk space and restarting things |
| [Backups](docs/09-backups.md) | Proxmox Backup Server and what it covers |
| [AI tools](docs/10-ai-tools.md) | OpenMAIC, agentmemory and FreeLLMAPI in their own container |
| [Troubleshooting](docs/troubleshooting.md) | Things that broke and how I fixed them |

<details>
<summary><b>Things I learned the hard way</b></summary>

<br>

- A container can lose its gateway after Proxmox reboots. Set `gw=` in the container's config on the host, not just inside it.
- Changing a `.env` needs `docker compose up -d --force-recreate`. A plain restart keeps the old values.
- API keys are usually shown in full only once. Copy them the moment they appear, and update every app that uses them when you refresh one.
- Docker's published ports skip `ufw`. Keep internal services off the network by joining a shared Docker network instead of publishing a port.

</details>

<details>
<summary><b>Repo layout</b></summary>

<br>

```text
.
├── docs/        Step-by-step guides, with images in docs/images
└── stacks/      Compose files and configs, one folder per stack
    ├── agentmemory/
    ├── freellmapi/
    ├── openmaic/
    ├── homarr/
    ├── downloads/       Gluetun, qBittorrent and the Arr apps
    ├── homeassistant/
    ├── jellyfin/
    ├── matter-hub/
    └── scanopy/
```

</details>

<div align="center">

<br>

Made with curiosity and a few too many reboots. &nbsp;·&nbsp; [MIT licensed](LICENSE)

</div>
