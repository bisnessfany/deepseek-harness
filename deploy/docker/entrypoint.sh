#!/bin/sh
# Starts `dsh web` on loopback and forwards $PORT on every container interface to
# it. `dsh web` rejects wildcard bind addresses, and a container's overlay
# address is not known in advance, so socat owns the container-facing port.
# Browser trust and authentication stay with dsh: the Host fence admits only
# PUBLIC_URL's host and TRUSTED_HOSTS, and the printed launch URL carries the token.
set -eu

INTERNAL_PORT=3080
set -- --no-open --host 127.0.0.1 --port "$INTERNAL_PORT"

if [ -n "${PUBLIC_URL:-}" ]; then
  # Authority without scheme, path, or port, e.g. agent.example.com.
  public_host=$(printf '%s' "$PUBLIC_URL" | sed -E 's#^[a-zA-Z]+://##; s#[/?].*$##; s#:[0-9]+$##')
  set -- "$@" --public-url "$PUBLIC_URL" --trusted-host "$public_host"
fi

for trusted in ${TRUSTED_HOSTS:-}; do
  set -- "$@" --trusted-host "$trusted"
done

socat "TCP-LISTEN:${PORT:-80},fork,reuseaddr" "TCP:127.0.0.1:${INTERNAL_PORT}" &

exec dsh web "$@"
