#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <petalinux_project_path>" >&2
  exit 2
fi

PL_PROJ="$1"
CONF="${PL_PROJ}/build/conf/local.conf"

if [[ ! -f "$CONF" ]]; then
  echo "ERROR: can't find $CONF" >&2
  exit 1
fi

MARKER_BEGIN="# ANTSdr: disable sstate mirrors (network-timeout workaround)"
if grep -qF "$MARKER_BEGIN" "$CONF"; then
  exit 0
fi

cat >>"$CONF" <<'EOF'

# ANTSdr: disable sstate mirrors (network-timeout workaround)
# Some networks time out on petalinux.xilinx.com → edf.amd.com redirects.
# Disabling sstate mirrors forces bitbake to run the real tasks locally.
INHERIT:remove = "plnx-mirrors"
SSTATE_MIRRORS = ""
EOF
