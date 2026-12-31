#!/usr/bin/env bash
set -euo pipefail

ARCH_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
IMAGE="localhost/xtm-arch-container"

SHELL_AFTER=""
if [[ "${1:-}" == "--shell" ]]; then
  SHELL_AFTER="; exec bash"
  shift
fi
(( $# > 0 )) || set -- --skip=hardware

podman build -q -t "$IMAGE" "${ARCH_ROOT}/test/container"

tty=()
[[ -t 0 ]] && tty=(-it)
REPO_ROOT="$(cd -- "${ARCH_ROOT}/.." && pwd)"
exec podman run --rm "${tty[@]}" --hostname xtm-test -v "${REPO_ROOT}:/src:ro" --security-opt label=disable "$IMAGE" \
  bash -c "mkdir -p ~/Personal/dev && cp -r /src/arch /src/skills ~/Personal/dev/ && cd ~/Personal/dev/arch && ./install.sh ${*@Q}${SHELL_AFTER}"
