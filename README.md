# DevOps Toolkit

[![Main CI](https://github.com/seyfullahbilgic/devops-toolkit/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/seyfullahbilgic/devops-toolkit/actions/workflows/ci.yml?query=branch%3Amain)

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

Use `scripts/network/dns.sh localhost` for a local check. Commands exit nonzero on errors. Run `shellcheck scripts/*/*.sh tests/*.sh` and `bash tests/smoke.sh` to verify the toolkit. The smoke tests use a temporary local HTTPS endpoint and generated PFX. Use your own test context to inspect Docker output.

[Maintainer website](https://seyfullahbilgic.com)

## Kubernetes diagnostics

Pass the context and namespace explicitly. These tools read Pods, Deployments and Events using `kubectl get`. A namespace-scoped role with `get` and `list` on those resources is sufficient.

```console
$ scripts/kubernetes/pods.sh kind-toolkit-ci toolkit-test
NAME                          READY   STATUS    RESTARTS   AGE   ...
sample-web-<generated-name>   1/1     Running   0          45s   ...

$ scripts/kubernetes/deployments.sh kind-toolkit-ci toolkit-test
NAME         READY   UP-TO-DATE   AVAILABLE   AGE   ...
sample-web   1/1     1            1           45s   ...
LAST SEEN   TYPE     REASON              OBJECT                   MESSAGE
45s         Normal   ScalingReplicaSet   deployment/sample-web    Scaled up replica set ...
```

The dedicated kind workflow exercises both commands with a service account whose role lacks write permissions. Pod suffixes, ages and events vary by run.

## License

[MIT](LICENSE)
