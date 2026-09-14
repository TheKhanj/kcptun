FROM golang:1.24 AS builder

RUN apt-get update
RUN apt-get install -y --no-install-recommends \
			autogen automake build-essential bzr ca-certificates clang \
			cpio g++-aarch64-linux-gnu g++-arm-linux-gnueabi \
			g++-arm-linux-gnueabihf g++-mingw-w64 g++-mips-linux-gnu \
			g++-mips64-linux-gnuabi64 g++-mips64el-linux-gnuabi64 \
			g++-mipsel-linux-gnu gcc-aarch64-linux-gnu \
			gcc-arm-linux-gnueabi gcc-arm-linux-gnueabihf gcc-mingw-w64 \
			gcc-mips-linux-gnu gcc-mips64-linux-gnuabi64 \
			gcc-mips64el-linux-gnuabi64 gcc-mipsel-linux-gnu git \
			help2man libc6-dev-arm64-cross libc6-dev-armel-cross \
			libc6-dev-armhf-cross libc6-dev-mips-cross \
			libc6-dev-mips64-cross libc6-dev-mips64el-cross \
			libc6-dev-mipsel-cross libssl-dev libtool libxml2-dev \
			llvm-dev make mercurial p7zip patch pkg-config swig texinfo \
			unzip uuid-dev wget xz-utils zip
RUN apt-get install -y --no-install-recommends \
			libc6-dev-amd64-cross libc6-dev-amd64-i386-cross
RUN apt-get install -y --no-install-recommends \
			libc6-dev-i386-cross  libc6-dev-i386-amd64-cross
RUN apt-get install -y --no-install-recommends \
			lib32gcc-14-dev lib32itm1 lib32ubsan1 libc6-i386 libx32atomic1 libx32gomp1 libx32stdc++6 lib32asan8 lib32gcc-s1 lib32quadmath0 libx32gcc-14-dev libx32itm1 libx32ubsan1 lib32atomic1 lib32gomp1 lib32stdc++6 libx32asan8 libx32gcc-s1 libx32quadmath0 libc6-x32
RUN rm -rf /var/lib/apt/lists/*

WORKDIR /src
COPY . .

RUN ./build-release-cgo.sh

FROM scratch
COPY --from=builder /src/build/ /build/
