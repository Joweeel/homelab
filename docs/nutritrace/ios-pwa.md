# NutriTrace on an iPhone

There's no iPhone app. The developer says an iOS app needs a Mac and an Apple Developer account, so the native app is Android only.

The good news: on iPhone you can use the **PWA**, which is just the website saved to your home screen. It opens full screen with its own icon and feels close to a real app.

## Step 1: Get HTTPS working

The PWA works best over HTTPS, and the barcode camera won't work without it. Publish NutriTrace with Tailscale:

```bash
tailscale serve status
tailscale serve --bg --https=10000 http://localhost:8070
```

`status` shows what's already published, so you know what you're replacing.

> [!NOTE]
> Tailscale only offers HTTPS on ports 443, 8443 and 10000. Mine were already used by Vaultwarden, Open WebUI and Tally, so pointing 10000 at NutriTrace replaced the Tally link.

Then remove the plain-HTTP cookie setting and recreate the container:

```bash
cd /opt/stacks/nutritrace
sed -i '/INSECURE_COOKIES=1/d' docker-compose.yml
docker compose up -d --force-recreate
```

Your data lives in `./data`, so recreating is safe.

## Step 2: Add it to your home screen

1. Make sure the Tailscale app is connected on your phone.
2. Open **Safari**. It has to be Safari, because iOS only lets Safari add web apps to the home screen.
3. Go to `https://docker-host.<your-tailnet>.ts.net:10000`.
4. Tap **Share**, then **Add to Home Screen**.
5. Open it from the new icon, log in, and allow the camera.

> [!TIP]
> If the camera still won't start, check iPhone **Settings > Safari > Camera** and set it to Ask or Allow.

## What you won't get on iPhone

- Health Connect and the native reminders are Android features.
- iPhone web apps can't run background reminders the way a real app can.
- Away from home, Tailscale has to be connected, because the address is private to your tailnet.

**Previous:** [Installing NutriTrace](install.md)
