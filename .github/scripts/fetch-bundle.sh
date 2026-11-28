#!/usr/bin/env bash
# Downloads Clavus.Hosted.tar.gz of a server release, checks its signature
# against the updater key in this repo and unpacks it into ./bundle. Nothing
# from the bundle runs before this check. With <sha256>, the download must also
# be exactly that file (the one the first job of the run checked), so both CPUs
# build the same bundle even if the release files were replaced in between.
#
#   .github/scripts/fetch-bundle.sh <tag> [<sha256>]   (needs GH_TOKEN, GITHUB_REPOSITORY)
#
# Prints the tarball's sha256 on stdout.
set -euo pipefail
TAG="$1"
WANT="${2:-}"
rm -rf dl bundle
mkdir -p dl bundle
gh release download "$TAG" -R "$GITHUB_REPOSITORY" -D dl -p 'Clavus.Hosted.tar.gz' -p 'Clavus.Hosted.tar.gz.sig' >&2
node .github/scripts/verify-minisign.mjs dl/Clavus.Hosted.tar.gz dl/Clavus.Hosted.tar.gz.sig .github/clavus-updater.pub >&2
got="$(sha256sum dl/Clavus.Hosted.tar.gz | cut -d' ' -f1)"
if [ -n "$WANT" ] && [ "$got" != "$WANT" ]; then
  echo "::error::Clavus.Hosted.tar.gz of $TAG changed during the run ($WANT, now $got)" >&2
  exit 1
fi
tar -xzf dl/Clavus.Hosted.tar.gz -C bundle
echo "$got"
