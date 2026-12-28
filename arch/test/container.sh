#!/usr/bin/env bash
set -euo pipefail

# Run the real install.sh in a throwaway Arch container. Faster than test/vm.sh, but there is no
# boot, desktop, or hardware: it shows whether everything downloads, builds, and gets configured.
# Usage: test/container.sh [--shell] [install.sh args, e.g. --skip=odin]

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
exec podman run --rm "${tty[@]}" --hostname xtm-test -v "${ARCH_ROOT}:/src:ro" --security-opt label=disable "$IMAGE" \
  bash -c "mkdir -p ~/Personal/dev && cp -r /src ~/Personal/dev/arch && cd ~/Personal/dev/arch && ./install.sh ${*@Q}${SHELL_AFTER}"
