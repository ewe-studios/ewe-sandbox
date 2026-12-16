#!/usr/bin/env bash
# Build and run the public Firecracker example with the installed operator.
set -euo pipefail

case ${1:-} in
    -h|--help)
        printf 'Usage: %s [PROJECT_DIRECTORY]\n' "${0##*/}"
        exit 0
        ;;
esac
if (( $# > 1 )); then
    printf 'Pass one project directory or use --help.\n' >&2
    exit 2
fi

operator=${EWE_SANDBOX_OPERATOR:-ewe_sandbox}
temporary=
built=
tag="guide-program-$(openssl rand -hex 8)"
cleanup() {
    local status=$?
    if [[ -n $built ]]; then
        "$operator" image rm "$tag" >&2 || status=1
    fi
    if [[ -n $temporary ]]; then
        rm -rf -- "$temporary" || status=1
    fi
    exit "$status"
}
trap cleanup EXIT

if (( $# == 1 )); then
    project=$(cd -- "$1" && pwd -P)
else
    temporary=$(mktemp -d)
    project=$temporary
    cat > "$project/Sandboxfile" <<'RECIPE'
FROM image:ewe/alpine:3.22.8
ADD --mode 0755 hello.sh /usr/local/bin/hello
CMD ["/usr/local/bin/hello"]
RECIPE
    cat > "$project/hello.sh" <<'PROGRAM'
#!/bin/sh
printf '%s\n' 'Hello from the sandbox.'
PROGRAM
fi

"$operator" image build --tag "$tag" "$project" >&2
built=1
"$operator" run --driver firecracker --image "$tag" \
    --kernel-name ewe/linux-kernel:6.1.155 -- /usr/local/bin/hello
