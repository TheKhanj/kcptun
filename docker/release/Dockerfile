FROM golang:1.24-alpine AS builder

RUN apk add --no-cache git upx coreutils gzip bash

WORKDIR /src
COPY . .

RUN ./build-release.sh

FROM scratch
COPY --from=builder /src/build/ /build/
