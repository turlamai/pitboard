#!/bin/sh
# Relay-deploy pitboard from the operator machine (macOS) to 47.101.152.163.
#
# The CI `image-publish` job pushes ghcr.io/turlamai/pitboard on main pushes.
# The server cannot pull ghcr or Docker Hub directly (mainland network), so
# this script copies the CI-built image through the Mac: skopeo -> tarball ->
# scp -> docker load -> compose up -> healthz gate. Requires skopeo and ssh
# key access to the host.
#
# Usage: scripts/deploy-relay.sh <tag>    # tag = main or a commit sha
set -eu

tag=${1:?usage: scripts/deploy-relay.sh <main|commit-sha>}
image="ghcr.io/turlamai/pitboard:$tag"
host=root@47.101.152.163
tarball=/tmp/pitboard-deploy-image.tar

command -v skopeo >/dev/null || { echo "skopeo required (brew install skopeo)" >&2; exit 1; }

echo "== copying $image through this Mac =="
skopeo copy --retry-times 3 \
  --override-os linux --override-arch amd64 \
  "docker://$image" "docker-archive:$tarball:$image"

echo "== shipping to $host =="
scp -qC "$tarball" "$host:/opt/pitboard/"
rm -f "$tarball"

echo "== loading and restarting =="
ssh "$host" '
  set -eu
  docker load -i /opt/pitboard/pitboard-deploy-image.tar
  rm -f /opt/pitboard/pitboard-deploy-image.tar
  cd /opt/pitboard
  sed -i "s|^    image: .*|    image: '"$image"'|" docker-compose.yml
  docker compose up -d --force-recreate >/dev/null
  for i in $(seq 1 90); do
    curl -sf -m 2 http://127.0.0.1:8090/healthz >/dev/null 2>&1 && break
    sleep 2
  done
  health=$(curl -sf -m 2 http://127.0.0.1:8090/healthz) || { echo "healthz FAILED" >&2; exit 1; }
  [ "$health" = ok ] || { echo "healthz=$health, expected ok" >&2; exit 1; }
  echo "deployed '"$image"' — healthz ok"
'
