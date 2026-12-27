# Istio security, step by step

Five steps that secure gRPC and HTTP services on Kubernetes: a test service,
SPIRE identities, a TLS gateway, per-method authorization and signed images.
Each step has its manifests in a numbered folder and
[Mage](https://magefile.org) targets that run them on Kind.

> **Written in mid-2023** for Istio 1.18, when ambient mode was alpha. It has
> not been run on a current Istio yet; see [What needs updating](#what-needs-updating).

## Before you start

You need Docker, `kind`, `kubectl`, `mage` and an `istioctl` from the 1.18
series. Step 5 also needs `helm`, `cosign` and `syft`.

Run every command from this folder; `mage -l` lists the targets.

> Each `install` target deletes any Kind cluster that has the same name first:
> `spire` (step 2), `ambient` (steps 3 and 4) or `sigstore` (step 5).

## 1. The gRPC test service

`1-grpc/grpcbin` is a cut-down copy of
[moul/grpcbin](https://github.com/moul/grpcbin) (MIT) with `grpcurl` in the
image. Step 4 uses it as client and server.

```bash
docker build -t knabben/grpcbin 1-grpc/grpcbin
```

[`1-grpc/mtls`](1-grpc/mtls/README.md) is a separate example: mTLS between a Go
client and server, with certificates you create yourself.

## 2. SPIRE identities

SPIRE issues the certificates that Istio sidecars use, through the SPIFFE CSI
driver.

```bash
mage sM2:install sM2:installSpire sM2:deploy
```

The last target prints the SPIRE entries and the certificate Envoy received.

[`2-spire/go-spiffe`](2-spire/go-spiffe/README.md) does the same without Istio:
the programs ask SPIRE for their certificates themselves.

## 3. Gateway, TLS and rate limits

Two HTTP services in ambient mode behind a Gateway API gateway, with
cert-manager, an authorization policy and a local rate limit. MetalLB gives the
gateway an address.

```bash
mage sM3:install sM3:installIstio sM3:deploy
kubectl apply -f 3-istio-gw/certs/self.yaml -f 3-istio-gw/specs/issuers.yaml
mage sM3:policies
```

## 4. Service-to-service authorization

Only `grpca` may call `grpcb`, and only one gRPC method.

```bash
mage sM4:install sM4:installIstio sM4:deploy sM4:policies
kubectl exec deploy/grpca -- grpcurl.sh grpcb
```

## 5. Signed images and SBOMs

Sign an image, attach an SBOM, and let the sigstore policy-controller admit only
images that have both.

```bash
export SIGN_IDENTITY=you@example.com   # the email you sign with
mage sM5:install sM5:installPC sM5:signAndVerify sM5:syftSBOM
```

Set the same email as `subject` in `5-supply-chain/specs/policies/policy.yaml`,
then run `mage sM5:policy`.

> Signing writes your email to a public transparency log, and it can't be
> removed. The images go to `ttl.sh`, a public registry, for a few hours.

## What needs updating

- `istioctl x waypoint apply --service-account` no longer exists. Current
  versions use `istioctl waypoint apply` for a namespace or service.
- The authorization policies select waypoints by label; the current way is
  `targetRefs`.
- Versions are pinned to 2023: SPIRE 1.5.4 (agent 1.2.3), cert-manager 1.12,
  MetalLB 0.13.10, Gateway API 0.6.2.
- The rate limit is an `EnvoyFilter`, which depends on Envoy internals.
- Both weighted backends in `3-istio-gw/specs/apps/gateway.yaml` point to
  `appb`. Point one at `appa` to see a traffic split.
- The image policy expects CycloneDX 1.4; check what your `syft` writes.
- `sM3:deleteIstio` and `sM4:deleteIstio` delete waypoints named `appa` and
  `appb`, so step 4 can't use it. Delete the cluster instead.
