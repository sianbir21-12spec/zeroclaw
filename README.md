# ZeroClaw on Render (free tier)

This packages [ZeroClaw](https://github.com/zeroclaw-labs/zeroclaw) — a tiny Rust AI agent
runtime — to deploy on Render's free web service tier, using OpenRouter as the LLM provider.

## What this does differently from a plain `git clone`

ZeroClaw's gateway **refuses to bind to `0.0.0.0` by default** for security — it only listens
on `127.0.0.1` unless `allow_public_bind = true` is explicitly set in its config. Since Render's
proxy needs your app listening on `0.0.0.0:$PORT`, the `entrypoint.sh` script here generates
`config.toml` at container startup (not build time) from environment variables, so:

- You can change your API key or model later by just editing the Render env var and
  restarting — no rebuild needed.
- The gateway binds publicly, as Render requires, with `allow_public_bind = true` set
  intentionally (this is safe here because Render's own network layer is what's actually
  exposed to the internet, same as any other Render web service).

## Deploying to Render

1. Push this folder to a new GitHub repo.
2. On [render.com](https://render.com), click **New > Web Service**, connect the repo.
   Render will detect the `Dockerfile` automatically.
3. Set **Instance Type** to **Free**.
4. Under **Environment**, add:
   - `OPENROUTER_API_KEY` — your key from openrouter.ai/keys (starts with `sk-or-v1-...`)
   - `ZEROCLAW_MODEL` (optional) — defaults to `openrouter/auto`; set to a specific model
     id from openrouter.ai/models if you want to pin one instead
5. Click **Deploy Web Service**.

Render sets `PORT` automatically — the entrypoint script picks it up, so you don't need to
set it yourself.

## Verifying it's alive

Once deployed, your Render URL should respond at `/health` (per ZeroClaw's own gateway
health endpoint). Render's dashboard will also show the service as "Live" once the gateway
starts successfully — check the Logs tab for a line like:

```
Starting ZeroClaw — provider=openrouter model=openrouter/auto port=10000
```

If it crash-loops instead, the most likely cause is `OPENROUTER_API_KEY` missing or invalid
— check the Logs tab for the exact error.

## What this does NOT include yet

- **No messaging channels** (Telegram, Discord, etc.) are wired up — this just runs the bare
  gateway so you can confirm the LLM connection works. Per your earlier choice, we're
  deferring OmniRoute and channel setup until this base is confirmed working.
- **No persistent memory/workspace across restarts** — Render's free tier has no attached
  disk, so `/zeroclaw-data/workspace` resets whenever the service restarts or spins down
  from inactivity. Fine for testing; something to revisit before relying on this long-term.
- **Pairing/security model** — ZeroClaw's docs describe a pairing system and allowlists for
  channels and tool access. Since no channels are connected yet, this isn't yet relevant, but
  worth reading `docs/ops/network-deployment.html` in the official docs before adding any
  (e.g. Telegram) later, so you understand what `allow_public_bind` and pairing actually
  protect against.

## Next steps (once this is confirmed working)

- Add a messaging channel (Telegram, per your earlier plan) by switching the start command
  from `zeroclaw gateway` to `zeroclaw daemon` and adding `TELEGRAM_BOT_TOKEN`.
- Revisit OmniRoute later if you want multi-provider fallback — on a paid Render tier or a
  small VPS, since it needs more RAM than the free tier offers.
