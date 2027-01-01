# Perabel Redis

Pushes to develop and master roll independent cache pairs on the GCP VM. Grant this repository access to GCP_HOST, GCP_USER and GCP_SSH_KEY. Merge and deploy this repository before the backend for each stage. No GitHub read credential is needed on the VM for Redis.

cache-a and cache-b store public counts. state-a and state-b store only encrypted, version-specific room snapshots for up to ten minutes. They have separate AOF volumes. The backend mirrors writes independently, without Redis Cluster or Sentinel. SQLite on the backend volume supplies the committed revision and fallback. Losing the entire VM is outside this design. The two additional containers have a combined 384 MiB memory limit per stage. Check headroom before enabling them.

Do not publish ports. Only trusted backend slots and the router may join the internal environment-specific network. Roll each pair separately and repair a failed member first. Verify AOF using redis-cli INFO persistence. Roll back via a reviewed revert without deleting volumes.
