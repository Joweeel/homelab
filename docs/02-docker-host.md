# docker-host: where the apps live

`docker-host` is container 100. It runs Debian 12 with 4 cores and 6 GB of RAM, and it holds almost every Docker stack in the lab.

## Create the container

In the Proxmox web UI, create an **unprivileged** LXC. Then under **Options > Features**, turn on:

- `nesting`
- `keyctl`

> [!IMPORTANT]
> Docker won't run inside the container without both of these.

## Install Docker

```bash
curl -fsSL https://get.docker.com | sh
docker --version
docker compose version
```

The first line runs Docker's official install script. The next two just confirm Docker and the Compose plugin are in.

## Let NetBird use the TUN device

NetBird needs `/dev/net/tun`, and containers don't get it by default. On the Proxmox **host**, add these lines to `/etc/pve/lxc/100.conf` and restart the container:

```text
lxc.cgroup2.devices.allow: c 10:200 rwm
lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file
```

## Fix the vanishing gateway

For a while, the container kept losing its default route after Proxmox reboots. Editing `/etc/network/interfaces` inside the container doesn't last, because Proxmox regenerates it.

The fix that sticks lives on the host. Add `gw=` to the `net0` line in `/etc/pve/lxc/100.conf`:

```text
net0: name=eth0,bridge=vmbr0,ip=192.168.1.51/24,gw=192.168.1.1
```

(Keep whatever else is already on your `net0` line, just make sure `gw=` is there.)

## How I organize the stacks

One folder per stack, so a change to one app never touches the others:

```text
/opt/stacks/
├── core/          Vaultwarden, AdGuard Home
├── media/         Immich
├── monitoring/    Uptime Kuma, Beszel
├── securo/
├── jellyfin/
├── homeassistant/
├── matter-hub/
├── scanopy/
├── jellyfin/
├── homeassistant/
├── matter-hub/
├── scanopy/
└── homarr/
```

**Previous:** [Proxmox](01-proxmox.md) · **Next:** [Networking](03-networking.md)
