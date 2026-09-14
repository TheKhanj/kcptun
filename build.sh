#!/usr/bin/env bash
set -euo pipefail

ROOT="$(realpath "$(dirname "$0")")"
CLEAN=false
HOST=false
CGO=false
HELP=false

RELEASE_IMAGE="kcptun-release"
RELEASE_CGO_IMAGE="kcptun-release-cgo"

usage_build() {
	cat <<EOF
Usage: ./build.sh [options]

Build kcptun release tarballs for all supported platforms.

Options:
  -c, --clean     remove cached build dir and docker images, then rebuild
      --host      build on the host instead of inside docker
  -g, --cgo       use CGO builds (build-release-cgo.sh / docker/release-cgo)
  -h, --help      show this help and exit

Notes:
  Artifacts are written to build/no-cgo by default, build/cgo with --cgo.
  --host requires the cross-compilation toolchains to be installed on the host.
EOF
}

parse_args() {
	eval set -- "$(getopt \
		-o cgh \
		-l clean,host,cgo,help \
		-n build.sh \
		-- "$@")"

	while true; do
		case "$1" in
		-c | --clean) CLEAN=true ;;
		--host) HOST=true ;;
		-g | --cgo) CGO=true ;;
		-h | --help)
			HELP=true
			usage_build
			return 1
			;;
		--)
			shift
			break
			;;
		*)
			usage_build >&2
			return 1
			;;
		esac
		shift
	done
}

log_info() {
	printf '[build.sh] %s\n' "$*"
}

clean() {
	log_info "removing $ROOT/build"
	rm -rf "$ROOT/build"

	for image in "$RELEASE_IMAGE" "$RELEASE_CGO_IMAGE"; do
		if docker image inspect "$image:latest" >/dev/null 2>&1; then
			log_info "removing docker image $image:latest"
			docker image rm "$image:latest" >/dev/null
		fi
	done
}

docker_build() {
	local dockerfile="$1" name="$2"

	if [ "$CLEAN" = true ] || ! docker image inspect "$name:latest" >/dev/null 2>&1; then
		log_info "building docker image $name"
		docker build -t "$name" -f "$dockerfile" "$ROOT" || return 1
	fi

	# The final stage is FROM scratch, which has no default command.
	# The dummy /bin/true is only recorded in the container config and
	# never executed; it lets `docker create` succeed so we can docker cp.
	local container
	container="$(docker create "$name" /bin/true)" || return 1
	trap 'docker rm -f "$container" >/dev/null 2>&1' EXIT

	local dst="$ROOT/build"
	if [ "$CGO" = true ]; then
		dst="$dst/cgo"
	else
		dst="$dst/no-cgo"
	fi
	log_info "copying artifacts to $dst"
	mkdir -p "$dst"
	docker cp "$container:/build/." "$dst"
	local ret=$?

	docker rm -f "$container" >/dev/null 2>&1 || true
	trap - EXIT
	return "$ret"
}

build_release() {
	if [ "$HOST" = true ]; then
		log_info "building on host with ./build-release.sh"
		./build-release.sh
	else
		docker_build "$ROOT/docker/release/Dockerfile" "$RELEASE_IMAGE"
	fi
}

build_release_cgo() {
	if [ "$HOST" = true ]; then
		log_info "building on host with ./build-release-cgo.sh"
		./build-release-cgo.sh
	else
		docker_build "$ROOT/docker/release-cgo/Dockerfile" "$RELEASE_CGO_IMAGE"
	fi
}

build() {
	if [ "$CLEAN" = true ]; then
		clean
	fi

	if [ "$CGO" = false ]; then
		build_release
	else
		build_release_cgo
	fi
}

main() {
	if ! parse_args "$@"; then
		[ "$HELP" = true ] || return 2
		return 0
	fi

	build
}

main "$@"