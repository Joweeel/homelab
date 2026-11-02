# AdGuard Home: network-wide blocking and DNS privacy

AdGuard Home runs on `docker-host` (CT 100) in the `core` stack. This page covers how DNS flows through the homelab, how I checked that blocking really works, and what is still on my to-do list.

![AdGuard Home dashboard](../images/adguard-home.png)

## How DNS flows

```
device -> Tailscale (MagicDNS) -> AdGuard Home on docker-host -> encrypted upstreams (DoH)
```

- AdGuard Home runs with `network_mode: host`, so it answers DNS on port 53 directly.
- At home, AdGuard's own DHCP server hands out leases that point devices at it (the ISP gateway's DHCP is turned off).
- Away from home, Tailscale pushes AdGuard as the global nameserver, with "Override DNS servers" turned on. That means my laptop and phone get ad blocking on any network, including campus Wi-Fi.
- Upstreams are encrypted DNS-over-HTTPS providers, so neither the ISP nor a campus network sees my queries.

## How I tested it

All commands run in Command Prompt on the laptop.

**1. Ask AdGuard directly (through Tailscale).**

```bat
nslookup doubleclick.net <adguard-tailscale-ip>
```

`doubleclick.net` is a well-known ad domain. Getting `0.0.0.0` back means AdGuard blocked it.

**2. Ask a normal public resolver for the same name.**

```bat
nslookup doubleclick.net 8.8.8.8
```

This returns real IP addresses. The difference between steps 1 and 2 proves the blocking comes from AdGuard's lists, not from the network.

**3. See which DNS server the laptop really uses.**

```bat
ipconfig /all
tailscale dns status
```

On campus Wi-Fi the adapter shows the campus DNS servers, but `tailscale dns status` shows the Tailscale resolver list pointing at AdGuard. Tailscale takes over DNS, so the campus servers are not used.

**4. DNS leak test.** I ran the standard test at dnsleaktest.com. The resolvers shown were AdGuard DNS and datacenter-hosted resolvers (most likely Quad9), with no campus or ISP resolver in the list. So nothing leaks.

## Gotcha I hit

Querying the home address (`192.168.1.51`) from campus Wi-Fi times out. That is expected: it is a private home address that does not exist on the campus network. Use the Tailscale address when testing away from home.

## Still to do

- [ ] Add HaGeZi Pro and HaGeZi Threat Intelligence Feeds, remove the overlapping older lists
- [ ] Turn on DNSSEC, browsing security, fallback DNS and bootstrap DNS
- [ ] Limit allowed clients to the home LAN and the Tailscale range
- [ ] Back up `AdGuardHome.yaml`
- [ ] At home: confirm every device shows up in the Query Log and nothing bypasses AdGuard (browser secure DNS, iCloud Private Relay, Android Private DNS, IPv6 router DNS)
- [ ] Run the ad and tracker test at d3ward.github.io/toolzend before and after the new blocklists

## Notes

- If docker-host goes down, devices using the Tailscale override lose DNS until the override is switched off in the Tailscale admin console under DNS.
- DNS blocking cannot remove YouTube ads, so I keep uBlock Origin in the browser as a second layer.
