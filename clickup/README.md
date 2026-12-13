# ClickUp alerts in a channel

1. If the channel is private, add `rocket.cat` to it (`/invite @rocket.cat`).
2. Rocket.Chat: Manage > Workspace > Integrations > New > Incoming. Pick the
   channel, post as `rocket.cat`, enable the script and paste
   `rocketchat-script.js` with `__HOOK_SECRET__` replaced by
   `openssl rand -hex 24`.
3. ClickUp (needs a plan with the "Call webhook" action): Automations > choose a
   trigger > Call webhook > paste the Rocket.Chat webhook URL and add the header
   `X-Hook-Secret` with the same value.
