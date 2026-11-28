#!/usr/bin/env bash
# Downloads Clavus.Hosted.tar.gz of a server release, checks its signature
# against the updater key in this repo and unpacks it into ./bundle. Nothing
# from the bundle runs before this check.
#
#   .github/scripts/fetch-bundle.sh <tag>      (needs GH_TOKEN, GITHUB_REPOSITORY)
set -euo pipefail
TAG="$1"
rm -rf dl bundle
mkdir -p dl bundle
gh release download "$TAG" -R "$GITHUB_REPOSITORY" -D dl -p 'Clavus.Hosted.tar.gz' -p 'Clavus.Hosted.tar.gz.sig'
node .github/scripts/verify-minisign.mjs dl/Clavus.Hosted.tar.gz dl/Clavus.Hosted.tar.gz.sig .github/clavus-updater.pub
tar -xzf dl/Clavus.Hosted.tar.gz -C bundle
