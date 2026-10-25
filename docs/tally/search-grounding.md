# Making the AI check official sites

The goal: when I log "Jersey Mike's chicken cheesesteak", the AI should look up the official nutrition page instead of guessing from memory.

Plain Gemini can't browse the web on its own. But Gemini has a built-in Google Search tool, and since Tally doesn't force a JSON output mode, the two work together without clashing.

## Two small changes

**1. Turn on the search tool.** In `src/lib/ai-providers.ts`, add one line after `generationConfig` in both Gemini calls (text and photo):

```ts
generationConfig: { temperature: 0.1, maxOutputTokens: 1024 },
tools: [{ google_search: {} }],
```

**2. Tell the model to use it.** In `src/app/api/ai/parse-food/route.ts`, add three rules to the prompt, just above the "Return ONLY the JSON" line:

```text
- Use Google Search to find the official website of the brand or restaurant ...
- Only estimate when no official source can be found
- Even when you search, return ONLY the JSON object
```

> [!IMPORTANT]
> That last rule matters. The app reads the reply as JSON, so any extra chatter from the model would break it.

## Apply it

```bash
bash stacks/tally/patches/enable-search-grounding.sh /opt/stacks/tally
cd /opt/stacks/tally && docker compose up -d --build
```

The script backs up both files first, and checks that its anchor lines match exactly where it expects before touching anything.

## Good to know

- Searching adds a few seconds to each request.
- The reply shares one token budget with the search. If you start seeing parse errors, the reply may be getting cut off, so raise the limit:

```bash
sed -i 's/maxOutputTokens: 1024/maxOutputTokens: 2048/g' src/lib/ai-providers.ts
```

- Searches count against Google's quota for your key. If errors show up after heavy use, that's probably a limit, not a bug.

**Previous:** [Gemini 404 fix](gemini-404-fix.md)
