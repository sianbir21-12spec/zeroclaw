# ZeroClaw on Render

Deploy a lightweight ZeroClaw gateway on Render and use OpenRouter as its model provider.

## What this repository does

- Builds ZeroClaw from a pinned upstream commit, rather than silently tracking upstream changes on every deployment.
- Creates a ZeroClaw v4 configuration at container startup.
- Reads the Render-provided PORT and binds the gateway to 0.0.0.0, as required for a Render web service.
- Keeps the OpenRouter key in Render's environment settings. The entrypoint bridges it into ZeroClaw's typed provider configuration; the key is not written into config.toml.
- Enables gateway pairing (require_pairing = true) so public network reachability does not mean unauthenticated access to the agent API.

## Deploy or repair the Render service

1. In Render, open the existing zeroclaw Web Service (or create a Docker Web Service connected to this repository).
2. Confirm the branch is main and the Dockerfile path is ./Dockerfile.
3. Select the Free instance if you are testing within the free-tier memory limit.
4. Open Environment and add:
   - OPENROUTER_API_KEY: your OpenRouter API key.
   - ZEROCLAW_MODEL (optional): an OpenRouter model ID. Defaults to openrouter/auto.
5. Save changes and deploy the latest commit.

Do not paste the API key into source files, commit it to GitHub, or share it in chat. Render supplies PORT automatically; do not hard-code it in the Environment settings.

## Health check

Set the Render service's Health Check Path to:

~~~
/health
~~~

ZeroClaw documents /health as its public component-liveness endpoint. Detailed diagnostics are available through authenticated routes.

After deployment, open:

~~~
https://YOUR-RENDER-SERVICE.onrender.com/health
~~~

A successful response confirms that the gateway's liveness endpoint is responding. It does not, by itself, prove that an OpenRouter model request succeeds. Check Render Logs for the startup line and then test a model request through an authenticated, paired client.

## Configuration and security notes

- The config uses ZeroClaw schema version 4 and the current provider layout: [providers.models.openrouter.default].
- OPENROUTER_API_KEY is mapped to ZEROCLAW_providers__models__openrouter__default__api_key, following ZeroClaw's documented environment override convention.
- The gateway listens on the Render port and keeps pairing enabled. Do not disable pairing on a publicly reachable service.
- The container image is built from a pinned ZeroClaw source revision. To upgrade ZeroClaw, intentionally update ZEROCLAW_REF in the Dockerfile and redeploy.
- Render Free does not provide a persistent disk by default. Local workspace and agent data may be lost when the service restarts or spins down. Do not rely on this deployment for durable memory.

## Current scope

This deployment starts the ZeroClaw gateway only. Telegram and other messaging channels, an ESP32 relay, and a custom live dashboard are not configured yet. Add those only after the base gateway is healthy and pairing is tested.

## Troubleshooting

### Container exits with OPENROUTER_API_KEY missing

Add OPENROUTER_API_KEY in Render → service → Environment, save, and redeploy.

### Build fails during Cargo compilation

Check the build log for the first compiler error. The Dockerfile pins an upstream revision and uses the current Rust toolchain image; avoid changing the Rust version to an older fixed tag because current ZeroClaw may require a newer compiler.

### Health endpoint responds but model requests fail

Check that the key is valid, that the selected model ID is available to your OpenRouter account, and that the paired client is sending the required gateway authorization. The public health endpoint is not a model-provider test.
