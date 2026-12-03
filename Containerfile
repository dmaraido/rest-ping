# rest-ping 2.0 — multi-stage, scratch runtime
#
# Builder tag is intentionally NOT digest-pinned: golang:1.26-alpine floats
# within the 1.26 patchline so every rebuild picks up the latest security-
# patched toolchain. The shipped runtime stage is scratch (no OS packages),
# so there is nothing to pin there.

FROM golang:1.26-alpine AS builder

# Static binary; TARGETARCH makes the build work on any host arch
ARG TARGETARCH
ENV CGO_ENABLED=0 \
    GOOS=linux \
    GOARCH=${TARGETARCH:-amd64}

WORKDIR /build

# Dependencies first (layer cache)
COPY go.mod go.sum ./
RUN go mod download

COPY main.go ./
RUN go build -trimpath -ldflags="-s -w" -o /rest-ping

# --- runtime: no OS, no shell, no CVE surface ---
FROM scratch

COPY --from=builder /rest-ping /rest-ping

# Non-root (numeric UID/GID — scratch has no /etc/passwd)
USER 65532:65532

EXPOSE 8080

ENTRYPOINT ["/rest-ping"]
