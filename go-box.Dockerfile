ARG GO_VERSION=1.25.5

FROM golang:${GO_VERSION}-bookworm AS golang
ARG GO_VERSION
RUN go install go.uber.org/mock/mockgen@v0.6.0
RUN go install google.golang.org/protobuf/cmd/protoc-gen-go@v1.36.7
RUN go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@v1.6.0
# Deprecated
RUN go install github.com/pseudomuto/protoc-gen-doc/cmd/protoc-gen-doc@v1.5.1
RUN curl -sSfL https://raw.githubusercontent.com/golangci/golangci-lint/master/install.sh | sh -s -- -b $(go env GOPATH)/bin v2.7.2
RUN wget https://github.com/hairyhenderson/gomplate/releases/download/v4.3.3/gomplate_linux-$(go env GOARCH) -O $(go env GOPATH)/bin/gomplate

FROM ubuntu:noble
ARG GO_VERSION
COPY ubuntu.sources /etc/apt/sources.list.d/
RUN dpkg --add-architecture arm64 && \
    apt-get update -y && apt-get install -y \
    curl git make wget protobuf-compiler gcc gcc-aarch64-linux-gnu \
    libpcap-dev libpcap-dev:arm64 libsystemd-dev libsystemd-dev:arm64 \
    libibverbs-dev libibverbs-dev:arm64 libcap-dev libcap-dev:arm64 libnl-3-dev libnl-3-dev:arm64 && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*
ENV GOLANG_VERSION=${GO_VERSION}
ENV GOTOOLCHAIN=local
ENV GOPATH=/go
ENV PATH=/go/bin:/usr/local/go/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
COPY --from=golang /usr/local/go /usr/local/go
COPY --from=golang ${GOPATH}/bin ${GOPATH}/bin
RUN mkdir -p ${GOPATH}/src ${GOPATH}/bin && chmod -R 1777 $GOPATH

