# Proxmox: the foundation

Everything in the rack runs on one HP ProDesk mini PC called `pve` (`192.168.1.50`). This page covers getting Proxmox on it and setting up the basics.

<!-- 📸 docs/images/proxmox-summary.png -->
![Proxmox web UI with the containers running](images/proxmox-summary.png)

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

## My three containers

| ID | Name | IP | What it does |
| --- | --- | --- | --- |
| 100 | `docker-host` | 192.168.1.51 | Runs nearly every app, as Docker stacks |
| 102 | `nginxproxymanager` | 192.168.1.12 | Friendly `.lan` names |
| 104 | `downloads` | 192.168.1.54 | Gluetun, qBittorrent and the Arr apps |
| 105 | `pbs` | 192.168.1.55 | Proxmox Backup Server |

I use containers (LXC) instead of full VMs because they're much lighter, and with 16 GB of RAM every gigabyte counts. Only a few things get their own container. The rest live inside `docker-host`.

## The photo hard drive

My Immich photos live on a hard drive (HDD). The trick is to mount it on the Proxmox **host**, then share it into the container:

```bash
mkdir -p /mnt/photos
mount /dev/sdb1 /mnt/photos
chown -R 1000:1000 /mnt/photos
```

Then add this line to `/etc/pve/lxc/100.conf`:

```text
lxc.mount.entry: /mnt/photos mnt/photos none bind,create=dir 0 0
```

> [!WARNING]
> Always run `chown` on the host, never inside the container. Unprivileged containers shift user IDs by 100000, so the container can't change ownership of the drive itself.

I tried passing the raw drive through first, but unprivileged LXC blocked it. The bind mount is the one that works.

If the drive gets unplugged and plugged back in, the old mount can go stale and show input/output errors. An `fstab` entry with the `nofail` option helps it come back cleanly.

**Next:** [Setting up docker-host](02-docker-host.md)
