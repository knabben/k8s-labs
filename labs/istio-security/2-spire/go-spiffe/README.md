# mTLS with SPIFFE IDs, using go-spiffe

The code behind the post
[SPIFFE/SPIRE for gRPC authz](https://knabben.github.io/blog/spiffe-spire-for-grpc-authz/).
Client and server get their certificates from the SPIRE agent, and each accepts
only the other's SPIFFE ID.

- `code/client`, `code/server`: the two programs, with a Dockerfile each.
- `specs/install.yaml`: SPIRE server and agent.
- `specs/app.yaml`: the client and server Deployments. They use the images
  `knabben/spiffe-client` and `knabben/spiffe-server`.
