# mTLS between a Go client and server

The code behind the post
[Secure gRPC services with mTLS](https://knabben.github.io/blog/secure-grpc-services-with-mtls/).

Create a root CA, then a server and a client certificate signed by it:

```bash
mkdir -p tls/certs
mage tls:genRootCA tls:genServerCert tls:genClientCert
```

Run the server, and the client in a second terminal. The server listens on port
50051 and refuses clients without a certificate from the same CA:

```bash
mage -v grpc:runServer
mage -v grpc:runClient
```

The keys stay in `tls/certs`, which git ignores.
