#!/bin/sh
# Render the one FASTCGI-related nginx location block from its template at container *start* (not
# at image build time), so FASTCGI_URL/FASTCGI_PORT can be set as ordinary per-environment
# Kubernetes env vars instead of a CI build-arg baked into the image once for every environment
# forever. That mismatch (an image built with FASTCGI_URL=ats-backend, deployed into an
# environment whose actual Kubernetes Service was never named that) took a real staging
# environment down - see sks-platform's doc/ai/decisions-log.md, 2026-09-30 entries, for the
# incident this replaces.
#
# The rest of nginx.conf is a plain, fully static file (not rendered at all) and only this small
# generated file lives on a writable volume: the container's root filesystem is read-only
# (Kubernetes `readOnlyRootFilesystem: true`, real hardening for an internet-facing process), so
# nginx.conf itself can never be written to here - only /etc/nginx/generated/, which the
# deployment mounts as a separate writable emptyDir for exactly this purpose.
#
# Runs via nginx's own /docker-entrypoint.d/ convention (any executable *.sh in there is run
# before nginx starts) - no custom ENTRYPOINT/CMD override needed.
set -e

: "${NGINX_ALLOWED_PHP_FILES:=index|xmlrpc}"
: "${FASTCGI_URL:=fastcgi-php}"
: "${FASTCGI_PORT:=9000}"
: "${FASTCGI_EXTRA_DIRECTIVES:=}"
# `:=` only sets a shell-local variable - it has to be exported to be visible to envsubst (a
# child process) when a default kicked in. A value already set in the container's own process
# environment (every real deployment) doesn't need this, since it's already inherited; this only
# matters for the fallback path, but must be right there too, not just for the common case.
export NGINX_ALLOWED_PHP_FILES FASTCGI_URL FASTCGI_PORT FASTCGI_EXTRA_DIRECTIVES

mkdir -p /etc/nginx/generated

# Substitute only these four names - nginx's own runtime variables (\$remote_addr, \$uri,
# \$request_filename, ...) must reach the rendered location block untouched, which is why this
# passes an explicit variable list rather than a blanket envsubst (which would zero out every
# $-looking token nginx itself needs).
envsubst '$NGINX_ALLOWED_PHP_FILES $FASTCGI_URL $FASTCGI_PORT $FASTCGI_EXTRA_DIRECTIVES' \
  < /etc/nginx/fastcgi-php.conf.template \
  > /etc/nginx/generated/fastcgi-php.conf
