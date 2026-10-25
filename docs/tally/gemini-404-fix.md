# Fixing "Gemini API error: 404"

Tally's AI features (describe a food, analyze a photo) kept failing with:

```text
AI parsing failed: Gemini API error: 404
```

The Gemini key was valid, so something else was off.

## What a 404 really means

A 404 from Gemini usually means the **model name doesn't exist** for your key. So the first step is to ask Google which models your key can use:

```bash
export $(grep '^GEMINI_API_KEY=' .env | xargs)
curl -s "https://generativelanguage.googleapis.com/v1beta/models?key=$GEMINI_API_KEY" | grep '"name"'
```

The first line loads your key into a temporary variable, so you never have to paste it anywhere. The second asks Google for the list and keeps just the names.

Then try the model Tally was calling:

```bash
curl -s "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"contents":[{"parts":[{"text":"Say hi"}]}]}'
```

Google's answer was clear: `gemini-2.5-flash` is no longer available to new users, and it pointed to a newer model.

> [!NOTE]
> When I tested the newer model, I got a 503 "high demand" error. That's different. A 503 means the model exists and your key works, Google is just busy. Wait a minute and retry.

## Finding the bad model name

```bash
grep -rn -i "gemini-" src
```

The name was hardcoded in two places in `src/lib/ai-providers.ts`, one for text and one for photos.

## The fix

Point both at `gemini-flash-latest`, an alias Google keeps aimed at a current Flash model. That way it won't break the next time a model gets retired.

```bash
bash stacks/tally/patches/fix-gemini-model.sh /opt/stacks/tally
cd /opt/stacks/tally && docker compose up -d --build
```

The model name lives in the source code, so the image has to be rebuilt. `--force-recreate` alone would keep running the old code.

## Two things to remember

- Check what your key can actually call before you blame the network.
- Editing a cloned repo leaves a local change, so a later `git pull` may complain. If it does, re-apply the script after pulling.

**Next:** [Letting the AI check official sites](search-grounding.md)
