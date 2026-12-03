# YamaPortal scoped project access (0.2.7)

## Deployed server scopes

The shared database has restrictive policies on 45 application-specific public tables plus four Storage policies. Existing permissive ownership/membership policies are still required. Forty existing RPCs retain their original logic and have an additional project gate. Default access is allowed and no existing user has been restricted. The shared profile, account recovery and Owner administration are intentionally independent.

- YamaPortal: community chat and forum only.
- YamaRealms: twelve gameplay tables and seven action RPCs.
- YamaView: five account-backed device directory RPCs; direct RustDesk IDs and already established remote sessions are not governed here.
- YamaChat: thirty application tables, 28 RPCs and private media/asset writes. Public catalogue, account notices, user blocking, reporting and self-cleanup remain accessible as appropriate; existing peer-to-peer sessions and service-role Edge endpoints are not automatically revoked by a database grant.

Owner v2 API checks actual AAL2 session and fresh MFA for changes, rejects modifying the Owner, and audits per-user access and service mode. Allowed = existing policies still apply; restricted = read-only (device resolution is an action); denied = no covered reads or writes. Maintenance = read-only for ordinary users; disabled = no covered access. Owner retains access under original app policies. Project role labels do not grant any existing application admin powers.

The original v1 API refuses writes to enforced projects, protecting older UI from accidental live restrictions. For rollback, set affected project integration_state to shadow and desired_access to enabled using a trusted database migration (retaining audit and stored intended grants). The guard then reverts to existing policies. Restore original RPC definitions only if necessary, with an explicit reviewed migration.

## Verification

Rollback-only real-schema tests with synthetic accounts: tests/yamaportal-project-enforcement-live.sql and tests/yamaportal-project-enforcement-chat-live.sql. CI runs tests/yamaportal-project-enforcement-core.sql in disposable PostgreSQL. Do not execute live fixture tests without an enclosing transaction and rollback; never use real account identifiers in fixtures.

## Outstanding integrations

YamaSearch legacy sync resides in a separate database: do not claim a central restriction has reached it without authenticated policy propagation and acknowledgment. YamaConvert local conversion and YamaSearch local browsing are not server services; shared profile APIs cannot safely distinguish which client is calling. YamaHost controller, YamaPowa and other separate services need their own verified server-side check (not frontend-only gating). Do not set their integration_state to enforced before end-to-end testing.
