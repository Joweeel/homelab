# Proxmox: the foundation

Everything runs on one HP ProDesk mini PC called `pve` (`192.168.1.50`). This page covers getting Proxmox on it and setting up the basics.


## Installing it

I flashed the installer with Rufus in **DD mode**. The regular ISO mode wouldn't boot for me, so if yours won't either, try DD.

During the install, Proxmox guessed the wrong subnet (`192.168.100.x`). My real network is `192.168.1.0/24` with the router at `192.168.1.1`, so I fixed it afterwards:

```bash
nano /etc/network/interfaces
```

Set the address and gateway to match your real network, then reboot.

> [!TIP]
> Do this with a keyboard and screen plugged into the box, not over SSH. If you get the address wrong, you'll lock yourself out.

## Skipping the paid repos

Without a subscription, the default repos throw errors on every update. I swap them for the free one:

```bash
cd /etc/apt/sources.list.d
mv pve-enterprise.list pve-enterprise.list.disabled
mv ceph.list ceph.list.disabled
```

Renaming (instead of deleting) means you can switch them back later. Then in the web UI, go to **Updates > Repositories**, add `pve-no-subscription`, and update:

```bash
apt update && apt full-upgrade
```

## My five containers

| ID | Name | IP | What it does |
| --- | --- | --- | --- |
| 100 | `docker-host` | 192.168.1.51 | Runs nearly every app, as Docker stacks |
| 101 | `ai-tools` | 192.168.1.56 | My AI apps, capped at 2 cores and 3 GB of RAM |
| 102 | `nginxproxymanager` | 192.168.1.12 | Friendly `.lan` names |
| 104 | `downloads` | 192.168.1.54 | Gluetun, qBittorrent and the Arr apps |
| 105 | `pbs` | 192.168.1.55 | Proxmox Backup Server |

I use containers (LXC) instead of full VMs because they're much lighter, and with 16 GB of RAM every gigabyte counts. Only a few things get their own container. The rest live inside `docker-host`.

## The hard drives

I use two hard drives (HDD), both mounted on the Proxmox **host**:

- **Media drive (1 TB)** at `/mnt/media`, shared with Jellyfin and the downloads container.
- **Backup drive** at `/mnt/photos`, used only by Proxmox Backup Server. It used to hold my Immich photos, which is where the folder name comes from.

To mount the media drive, find its UUID:

```bash
blkid
```

Then add a line like this to `/etc/fstab`, and run `mount -a`:

```text
UUID=<drive-uuid> /mnt/media ext4 defaults,nofail 0 2
```

`nofail` lets Proxmox start even if the drive is unplugged. After that, a bind mount in each container's config shares the folder.

> [!WARNING]
> Always run `chown` on the host, never inside the container. Unprivileged containers shift user IDs by 100000, so user 1000 in the container is 101000 on the host.

I tried passing a raw drive through first, but unprivileged LXC blocked it. The bind mount is the one that works.

If a drive gets unplugged and plugged back in, the old mount can go stale and show input/output errors. Remount it on the host, then restart the containers that use it.

**Next:** [Setting up docker-host](02-docker-host.md)
