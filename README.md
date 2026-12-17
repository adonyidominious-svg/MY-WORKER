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

Unknown paths return 404. The disabled relay returns 403 with
`accepted: false`. Run `npm test` with Node 22.12+.

## Manual D2 activation

Set the GitHub Actions variable `ELARA_D2_BUCKET` to the intended physical
R2 bucket name (3-63 characters). D2 remains the logical label. The workflow
uses secrets `ELARA_CLOUDFLARE_ACCOUNT_ID` and `ELARA_CLOUDFLARE_API_TOKEN`.
It looks up the bucket, creates it on HTTP 404, writes prefix objects and
then publishes and verifies the activation marker. This modifies remote storage.
