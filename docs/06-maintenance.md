# Maintenance: updates, backups, disk and restarts

The boring stuff that keeps it all running.

## Updating the system

Beszel shows a count of waiting updates per machine. A fresh container starts with a lot of them.

**Containers (docker-host, ai-tools, nginxproxymanager, downloads, pbs):**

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

I use Proxmox Backup Server, which backs up whole containers, Docker volumes included. After the first backup, it only stores what changed. See [Backups](09-backups.md).

To run one by hand on pve:

```bash
vzdump 100 102 104 --storage pbs --mode snapshot
pvesm list pbs
```

- `--mode snapshot` backs up without stopping the container.
- `pvesm list pbs` shows the backups you have.

To schedule them: **Datacenter → Backup → Add**, choose `pbs`, a schedule and the containers.

> [!WARNING]
> The backup drive is plugged into the same machine it protects. A copy somewhere else is still on my to-do list.
>
> Backups contain API keys and passwords. Never put them in this repo.

To restore: pick a backup under `pbs` in the Proxmox page and click **Restore**.

## Giving a container more disk

Check what's free before handing anything out:

```bash
pvesm status
pct config 100 | grep rootfs
```

Then grow it. This works while the container is running:

```bash
pct resize 100 rootfs +16G
```

Check inside the container with `df -h /`. Never allocate more than `pvesm status` says is free, because over-promising can fill the pool and take every container down at once.

**Free up space first** (inside the container):

```bash
docker system df          # what's using space
docker builder prune -af  # old build cache, safe
docker image prune -f     # leftover unused images
```


## Restarting things

Use the smallest one that does the job.

| What | How |
| --- | --- |
| One Docker stack | `cd /opt/stacks/<name> && docker compose restart` |
| After changing `.env` or the compose file | `docker compose up -d --force-recreate` |
| A system service (Beszel agent) | `systemctl restart beszel-agent` |
| A whole container | `pct reboot 100` on the Proxmox host |

A plain restart keeps the old settings, so any `.env` change needs `--force-recreate`.

## Beszel: watching every machine

The **hub** (the web page) runs as a Docker stack on docker-host. Each machine gets a small **agent**:

1. In Beszel, click **Add System** and enter the machine's name and IP (`192.168.1.50` for pve, `.54` for downloads, `.12` for the proxy).
2. Copy the install command from the dialog's **binary** tab and run it on that machine.
3. Check it with `systemctl status beszel-agent --no-pager`.
4. Behind a firewall (like `ufw`), let only docker-host in:

```bash
ufw allow from 192.168.1.51 to any port 45876 proto tcp
```

**Previous:** [Services](04-services.md)
