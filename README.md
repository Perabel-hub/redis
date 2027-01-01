# Perabel Redis

Pushes to develop and master roll independent cache pairs on the GCP VM. Grant this repository access to GCP_HOST, GCP_USER and GCP_SSH_KEY. Merge and deploy this repository before the backend for each stage. No GitHub read credential is needed on the VM for Redis.

Only non-sensitive live room counts are cached. Both nodes receive periodic writes from the backend router. No user sessions or game state are stored here. Never expose the private cache network to other tenants or publish port 6379. These nodes have no persistence or authentication and rely on Docker network isolation. A failed roll stops before touching the next node. Re-run the previous configuration via a revert PR if needed. A VM failure takes out both nodes.
