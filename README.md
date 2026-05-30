# MY-WORKER

ELARA governed external worker candidate.

## Classification

- Type: `CloudflareWorker`
- Role: `FederationRelayGateway`
- Governance: `ADVISORY_ONLY`
- Execution: `EDGE_WORKER`
- Runtime attachment: `DISABLED`
- Federation attachment: `STAGING_ONLY`

## Endpoints

- `/`
- `/health`
- `/status`
- `/federation/routes`
- `/federation/relay`

## Safety

Live forwarding is disabled until governance approval.

No secrets are included. No production deployment is required.
