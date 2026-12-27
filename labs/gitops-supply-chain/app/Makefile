REPO:=ttl.sh/knabben/dos-poc
TAG:=latest

.PHONY: build
build:
	docker build -t ${REPO}:${TAG} -f Dockerfile .

# self-signed development certificate, never commit the key
.PHONY: certs
certs: certs/server.key
certs/server.key:
	mkdir -p certs
	openssl req -x509 -newkey rsa:2048 -nodes -days 30 -subj "/CN=localhost" \
		-keyout certs/server.key -out certs/server.crt

.PHONY: test
test: certs
	go test -v ./...
