# HTTPS, DNS, client certificates and the firewall

This page explains how every service is reached at `https://<name>.lan`, why only my own devices can open them, and what keeps the direct IP and port "back doors" shut.

## The big picture

```
device -> AdGuard (DNS: *.lan -> NPM) -> Nginx Proxy Manager (HTTPS + client certificate check) -> service
```

- AdGuard Home answers DNS for the whole network.
- Nginx Proxy Manager (NPM, CT 102, `192.168.1.12`) is the only front door to the services.
- A device needs a client certificate to get past NPM. Anyone else on the home Wi-Fi only gets DNS and DHCP from AdGuard.

## DNS: how `.lan` names work

- AdGuard has a DNS rewrite: `*.lan` points to `192.168.1.12` (NPM). So `homarr.lan`, `proxy.lan` and every other `.lan` name land on NPM.
- NPM reads the name and forwards the request to the right container and port.
- Away from home, NetBird uses AdGuard as the nameserver. With NetBird on, `.lan` names work anywhere. With it off, the device uses normal internet DNS.

**Gotcha:** AdGuard only reads its config when it starts. After changing a rewrite or setting, restart it:

```bash
cd /opt/stacks/core
docker compose restart adguardhome
```

## Certificates: two separate authorities

I made two certificate authorities (CAs) on purpose:

| CA | What it signs | What it is for |
|----|---------------|----------------|
| Server CA | `lan.crt`, a server certificate whose names include `*.lan` | The padlock. Uploaded to NPM as a custom certificate, and installed as trusted on each device. |
| Client CA | One `.p12` file per device, made by `new-device.sh` | The access pass. NPM only accepts client certificates signed by this CA. |

Keeping them apart means the CA that devices trust for the padlock cannot be used to hand out access passes.

NPM has no Let's Encrypt certificates here. Everything uses the custom certificate, because public CAs cannot issue certificates for `.lan` names.

**Private keys never go in this repo.** The CA folders live on the server only, and `.gitignore` blocks `*.pem`, `*.key` and `*.crt`.

### Adding a new device

1. Run `new-device.sh` from the client CA folder to make a `.p12` file for the device.
2. Install the server CA (so the browser trusts the padlock) and the `.p12` (so NPM lets the device in).
3. Open any `https://<name>.lan` address. The browser asks which certificate to present.

## The client certificate check (mTLS) in NPM

Every proxy host has these two lines in its Advanced tab:

```
ssl_client_certificate /data/client-ca/client-ca.crt;
ssl_verify_client on;
```

- The first line tells NPM which CA it trusts for client certificates.
- The second line makes NPM refuse any connection that does not present one.

The same lines also live in `/data/nginx/custom/server_proxy.conf` on CT 102.

## The firewall: closing the direct IP and port doors

Docker published ports skip `ufw`, so anyone on the Wi-Fi could still open `192.168.1.51:<port>` directly and bypass NPM. To close those doors I use the Proxmox firewall, with one file per container in `/etc/pve/firewall/`.

| Container | File | Incoming traffic allowed |
|-----------|------|--------------------------|
| CT 100 docker-host | `100.fw` | Everything from NPM (`192.168.1.12`) and pve (`192.168.1.50`). From anyone: DNS (tcp and udp 53), DHCP (udp 67), Tailscale (udp 41641) and ping. All else is dropped. |
| CT 101 ai-tools | `101.fw` | From the home network: OpenMAIC (tcp 3000), FreeLLMAPI (tcp 3001) and SSH with a key. From pve: agentmemory (tcp 3111 and 3113). All else is dropped. |
| CT 102 NPM | `102.fw` | From anyone: tcp 80 and 443 (the client certificate check is what stops strangers) and ping. Everything from docker-host and pve. All else is dropped. |
| CT 104 downloads | `104.fw` | Everything from NPM (`192.168.1.12`) and pve (`192.168.1.50`). All else is dropped. |

How the switches work:

- The host firewall stays off (`/etc/pve/nodes/pve/host.fw` has `enable: 0`).
- Each container's network card needs `firewall=1`.
- The master switch is `enable: 1` in `/etc/pve/firewall/cluster.fw`.
- When testing, I use a safety timer that turns the firewall off after 10 minutes, so a mistake cannot lock me out.

**Current status:** the firewall is switched off while I fix an AdGuard DNS problem (see [troubleshooting](troubleshooting.md)). With it on, direct IPs were blocked and `.lan` names worked, which is the intended result.

## Test checklist

Run these after turning the firewall on:

- [ ] A normal device on the Wi-Fi cannot open `http://192.168.1.51:<port>` directly
- [ ] `https://homarr.lan` works on a device with the client certificate
- [ ] The same address is refused on a device without one
- [ ] AdGuard still answers DNS from the Wi-Fi

## Gotchas

- In the CT 102 console, heredocs get garbled. Use `printf` one-liners instead.
- The native Bitwarden and Immich apps may not support client certificates. They may need an exception.
- Family members use Immich on the home network for now. The plan is to give them NetBird for when they are away, so nothing is exposed to the public internet.
