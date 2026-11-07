# Maintenance: updates, backups, disk and restarts

The boring stuff that keeps it all running.

## Updating the system

Beszel shows a count of waiting updates per machine. A fresh container starts with a lot of them.

**Containers (docker-host, ollama, nginxproxymanager):**

```bash
apt update
apt upgrade -y
```

`update` refreshes the list, and `upgrade` installs it.

**The Proxmox host (pve):**

```bash
apt update
apt dist-upgrade -y
ls /var/run/reboot-required 2>/dev/null && echo "reboot needed"
```

On Proxmox I use `dist-upgrade` instead of `upgrade`, because Proxmox packages sometimes add or remove dependencies. A kernel update needs a reboot, and that takes every container down for a minute or two. Update the containers first, then pve last.

## Backups

I use Proxmox's own backup, which copies a whole container, Docker volumes included.

```bash
mkdir -p /mnt/photos/backups
pvesm add dir usb-backup --path /mnt/photos/backups --content backup
vzdump 100 101 102 --storage usb-backup --mode snapshot --compress zstd
ls -lh /mnt/photos/backups/dump/
```

- The first two lines add a folder on the hard drive as a backup location.
- `--mode snapshot` backs up without stopping the container.
- `zstd` compresses it.

For a weekly one: **Datacenter → Backup → Add**, choose the storage, a schedule, the containers, and a retention (the last 3 or 4).

> [!WARNING]
> These backups sit on the same hard drive as the Immich photos, so one dead drive loses both. And the photos aren't in the container backups. A copy somewhere else is still on my to-do list.
>
> Backups contain API keys and passwords. Never put them in this repo.

To restore: pick a backup under the storage in the Proxmox page and click **Restore**.

## Giving a container more disk

Check what's free before handing anything out:

```bash
pvesm status
pct config 101 | grep rootfs
```

Then grow it. This works while the container is running:

```bash
pct resize 101 rootfs +16G
```

Check inside the container with `df -h /`. Never allocate more than `pvesm status` says is free, because over-promising can fill the pool and take every container down at once.

**Free up space first** (inside the container):

```bash
docker system df          # what's using space
docker builder prune -af  # old build cache, safe
docker image prune -f     # leftover unused images
```

The Honcho build alone leaves a lot of cache. Unused Ollama models can go with `ollama rm <name>`.

## Restarting things

Use the smallest one that does the job.

| What | How |
| --- | --- |
| One Docker stack | `cd /opt/stacks/<name> && docker compose restart` |
| After changing `.env` or the compose file | `docker compose up -d --force-recreate` |
| A system service (Ollama, Beszel agent) | `systemctl restart ollama` or `systemctl restart beszel-agent` |
| A whole container | `pct reboot 101` on the Proxmox host |

A plain restart keeps the old settings, so any `.env` change needs `--force-recreate`.

## Beszel: watching every machine

The **hub** (the web page) runs as a Docker stack on docker-host. Each machine gets a small **agent**:

1. In Beszel, click **Add System** and enter the machine's name and IP (`192.168.1.50` for pve, `.52` for ollama, `.12` for the proxy).
2. Copy the install command from the dialog's **binary** tab and run it on that machine.
3. Check it with `systemctl status beszel-agent --no-pager`.
4. Behind a firewall (like `ufw` on ollama), let only docker-host in:

```bash
ufw allow from 192.168.1.51 to any port 45876 proto tcp
```

**Previous:** [The AI stack](05-ai-stack.md)
