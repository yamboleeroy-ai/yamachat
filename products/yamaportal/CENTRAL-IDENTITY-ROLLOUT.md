# YamaPortal central identity — phase 1

This branch is additive and is not a production deployment. Existing Auth UUIDs, authentication providers, app releases, policies and user data remain unchanged.

## Components
- SQL registry, project-access records, access audit and verified-identity link schema; no accounts are merged or seeded.
- Existing server-only Owner check is reused. No new Owner assignment or changes to legacy roles.
- New read API requires a validated Owner token and AAL2; access writes through the HTTP endpoint deliberately return 409.
- All registry rows initially have integration_state=discovered. Neither access_state nor desired_access is enforced by any existing app.

## Deployment gates
1. Obtain verified recoverable backups and a disposable staging copy; use test Owner and ordinary user fixtures. Apply the standalone SQL after the existing Owner-check migration. Run tests/yamaportal-project-registry-phase1.sql in staging. Run database security advisors.
2. Deploy the new Edge Function to staging only, configure exact allowed HTTPS origins, test missing/invalid JWT, ordinary user, Owner AAL1, Owner AAL2 and disabled writes. Verify Windows/Android/browser login regression and existing app functionality.
3. Build Portal admin UI against the read API. Add paginated access/audit views and tested fresh MFA/session revocation checks before enabling writes; make all UI show the difference between desired and enforced access.
4. Integrate shared-auth apps one by one in shadow mode using existing auth.users UUID; observe decisions, verify RLS and server enforcement, then opt in per app. Keep old client contracts.
5. For YamaSearch (separate Auth), validate dual account ownership, issuer/audience, nonce/state, PKCE and server federation; preserve local UUID and sync data. Never match accounts by email alone. Keep existing login until migration tests pass.
6. Inventory YamaHost, YamaPowa and all remaining applications before classifying account usage. Do not require login for offline apps. Expand provider support centrally after identity federation is verified.
7. For production: snapshot, review, staged rollout, smoke tests, rollback rehearsal. Rollback initially means leaving the additive tables untouched and disabling the new endpoint/integration; no existing data is dropped. Destructive cleanup is not part of this phase.

No service credentials, tokens or user identifiers belong in the repository. No cross-project token sharing or service-role key in clients.
