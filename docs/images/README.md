# Screenshot checklist

Every picture in this repo starts as a placeholder. To use your own:

1. Take the screenshot.
2. Save it in this folder with the **exact same file name** as the placeholder. It overwrites the placeholder, so no README edits are needed.
3. Commit it, for example:

```bash
git add docs/images/homarr-dashboard.png
git commit -m "docs: add Homarr dashboard screenshot"
```

You can also do it on github.com: open this folder, choose **Add file > Upload files**, and drop the image in.

## What to capture

| File | What to show | Used in |
| --- | --- | --- |
| `rack-photo.png` | A photo of the mini rack with the lights on | README |
| `homarr-dashboard.png` | Your Homarr board with the apps and status dots | README, Homarr guide |
| `proxmox-summary.png` | Proxmox web UI with the three containers running | README, Proxmox guide |
| `beszel-stats.png` | Beszel with CPU, RAM and disk graphs | README, Services guide |
| `uptime-kuma.png` | Uptime Kuma with your monitors green | README, Services guide |
| `adguard-home.png` | AdGuard dashboard with the blocked queries chart | README, Networking guide |
| `immich-library.png` | Your Immich timeline | README, Services guide |
| `nutritrace-diary.png` | A day of logging in NutriTrace | README, NutriTrace guide |

Only show things that are working. This repo is about the finished setup, not the attempts.

## Before you upload

Screenshots leak more than you'd think. Check each one for:

- Your Tailscale network name (`*.ts.net`) and Tailscale IPs
- Email addresses and usernames
- API keys or tokens, especially in Settings pages
- Private photos in Immich, and client IPs in AdGuard

Blur or crop anything you wouldn't hand to a stranger. A phone's built-in markup tool works fine for this.
