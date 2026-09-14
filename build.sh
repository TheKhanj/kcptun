#!/usr/bin/env bash

ROOT="$(realpath "$(dirname "$0")")"
CLEAN=false
HOST=false
CGO=false

usage_build() {
	echo "ai fill"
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
			usage_build >&2
			return 2
			;;
		--)
			shift
			break
			;;
		*)
			usage_build >&2
			return 2
			;;
		esac
		shift
	done
}

clean() {
	# TODO:
	echo "cleaning"
}

docker_build() {
	local dockerfile="$1" name="$2"
	if [ "$CLEAN" = true ] || !(docker images | grep "$name"); then
		docker build -t "$name" -f "$dockerfile" "$ROOT" || return 1
	fi
	container="$(docker create "$name" /bin/true)" || return 1
	local dst="$ROOT/build"
	if [ "$CGO" = true ]; then
		dst="$dst/cgo"
	else
		dst="$dst/no-cgo"
	fi
	mkdir -p "$dst" >/dev/null 2>&1 || true
	docker cp "$container:/build/." "$dst"
	ret=$?
	docker rm "$container" >/dev/null

	return "$ret"
}

build_release() {
	if [ "$HOST" = true ]; then
		./build-release.sh
		return $?
	else
		docker_build "$ROOT/docker/release/Dockerfile" "kcptun-release"
		return $?
	fi
}

build_release_cgo() {
	if [ "$HOST" = true ]; then
		./build-release-cgo.sh
		return $?
	else
		docker_build "$ROOT/docker/release-cgo/Dockerfile" "kcptun-release-cgo"
		return $?
	fi
}

build() {
	if [ "$CLEAN" = true ]; then
		clean || return 1
	fi

	if [ "$CGO" = false ]; then
		build_release
		return $?
	else
		build_release_cgo
		return $?
	fi
}

main() {
	parse_args "$@" || return $?

	build
}

main "$@"
