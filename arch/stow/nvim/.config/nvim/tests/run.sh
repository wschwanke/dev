#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
nvim --headless -u tests/minimal_init.lua \
  -c "PlenaryBustedDirectory tests/docgen { minimal_init = 'tests/minimal_init.lua' }"
