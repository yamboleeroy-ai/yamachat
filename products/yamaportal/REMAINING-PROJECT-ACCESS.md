# Remaining project access integrations

## Deployed YamaSearch cloud scope

Central SQL exports a snapshot signed with a dedicated Vault key and requires a separate short-lived HMAC request. Legacy database verifies signature, nonce, issued time and shape before replacing its private cache. The key is provisioned in both Vaults and never committed. The fixed HTTPS URL uses the central publishable key, not a service-role key. Direct HTTP extension calls by anon/authenticated are revoked.

Deployment order: central bridge; legacy bridge; provision matching 256-bit signing key and central publishable key in legacy Vault; successful initial pull; legacy enforcement and schedule; central activate; fresh pull; verify cron runs. The production migration combines legacy enforcement and schedule in one transaction. Two-minute polling; cloud-only fail-closed after 15 minutes without a verified snapshot. Existing linked account retains UUID and data. Unlinked legacy accounts retain default access subject to service mode; a new identity must be verified/linked before a per-user central rule can follow it. Local browsing remains available. Do not equate this with migration of browsing data or disabling local browsing.

Verified using rolled-back synthetic account and signatures: request forgery/staleness, response forgery/wrong nonce, allowed/readonly/denied access, stale policy rejection. Initial live HTTPS transfer and scheduled job succeeded.

Rollback: first set central Search state to shadow and pull a fresh enabled snapshot. If transport cannot be restored, a reviewed migration may restore the four original Search RPCs and drop only the 20 newly named restrictive policies. Unschedule only yama-search-central-policy-v1 after disabling enforcement. Do not delete user data.

## YamaConvert

The cloud downloader server now verifies central read/write permission using the same bearer token it already verifies with Auth. Quota requires read; new downloads require write. Invalid/unavailable policy fails closed; no service key. Existing local Android/Windows/PWA conversion stays independent. The Oracle downloader must be redeployed, preserving its quota volume, and both endpoints tested before marking this scope enforced. The server source is in products/yamaconvert/downloader; production access is not available in the connected tools.

## YamaHost

Private GitHub repository currently contains only README. The production controller is documented at /opt/yamahost/app/control/production.mjs; actual source and Oracle deployment access are required. On the controller, after existing token verification, call the central yama_my_project_access RPC with p_project=yamahost for the same verified token. Reads require read_allowed, changes require write_allowed. Preserve existing per-server ownership, quotas, agent trust, health, backup and safe shutdown routes; do not terminate servers merely because an account grant changes. No project mode should be marked enforced until actual controller and client paths are tested. Do not replace the live controller with a guessed implementation.

## YamaPowa

Vercel production deployment contains static frontend files; Railway Discord bot starts a base64-encoded source from the YAMAPOWA_BOT_SOURCE environment variable. Connected OAuth tools redact its value. Do not replace the bot or its credentials. Need complete bot/frontend source and existing user identity/bridge flow. For authenticated web user calls use verified central JWT and yama_my_project_access with p_project=yamapowa. Discord-origin actions must use the verified Discord user ID mapped to a central identity, not a claimed username or e-mail, with a server-only authorization adapter. Public read-only content and bot health must remain independent. Deploy and verify before activation.
