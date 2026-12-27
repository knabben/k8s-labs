# Kubernetes Labs

Hands-on labs and deep dives on Kubernetes and AI, revived for 2027.

Each lab is small and runs on a single machine. The deep dives look at what
happens underneath: runtimes, sandboxes, scheduling, networking, and what
changes when the workload is an AI agent or a model.

## Labs

| Lab | Topic | Status |
| --- | --- | --- |
| gVisor | One image on runc and runsc | Coming soon |

## Archive

| Folder | Contents | Status |
| --- | --- | --- |
| [certification/](certification/README.md) | Original notes, scripts | **Deprecated** |

The archive covers CKS study material, networking, storage, scheduling and a
cluster built by hand. It is kept for reference and targets older Kubernetes
versions.

## Linting

`make lint` runs markdownlint and ShellCheck, the same checks as CI. It skips
`certification/`.

## License

[Apache 2.0](LICENSE)
