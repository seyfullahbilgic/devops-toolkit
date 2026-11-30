# DevOps Toolkit

Read-only Linux, network, Kubernetes, Docker and certificate diagnostics. Run from a clone with Bash. Install the relevant client for each script: curl, OpenSSL, kubectl or Docker. Linux system checks use standard procps and coreutils. Kubernetes requires a context and namespace with read access. Docker uses the configured client context. The PFX tool prompts for its import password and reports leaf certificate metadata.

| Command |
| --- |
| `scripts/linux/system-health.sh ` |
| `scripts/linux/resources.sh ` |
| `scripts/network/dns.sh HOST` |
| `scripts/network/tcp.sh HOST PORT` |
| `scripts/network/http.sh URL` |
| `scripts/tls/check.sh HOST PORT` |
| `scripts/tls/inspect-pfx.sh FILE` |
| `scripts/kubernetes/pods.sh CONTEXT NAMESPACE` |
| `scripts/kubernetes/deployments.sh CONTEXT NAMESPACE` |
| `scripts/docker/health.sh ` |
| `scripts/docker/disk.sh ` |
| `scripts/storage/usage.sh ` |

Use `scripts/network/dns.sh localhost` for a local check. Commands exit nonzero on errors. Run `shellcheck scripts/*/*.sh tests/*.sh` and `bash tests/smoke.sh` to verify the toolkit. The smoke tests use a temporary local HTTPS endpoint and generated PFX. Verify Kubernetes and Docker commands using your own test context.

[Maintainer website](https://seyfullahbilgic.com)
