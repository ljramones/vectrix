#!/bin/sh
# Build and test Vectrix, then stage its artifacts as a downloadable Maven repository for a GitHub release
# (target/release). The Central release profile (GPG signing) is not used.
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo"
# A versioned release is built from the committed sources in a fresh directory. Development POMs stay on SNAPSHOT.
if [ "${1:-}" = "--version" ]; then
    version=${2:?Usage: package-release.sh --version VERSION}
    shift 2
    case "$version" in *[!A-Za-z0-9.-]*|'') echo "Invalid release version" >&2; exit 2 ;; esac
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    git archive --format=tar --output="$stage/source.tar" HEAD
    mkdir "$stage/src"
    tar -xf "$stage/source.tar" -C "$stage/src"
    export SOURCE_DATE_EPOCH=$(git show -s --format=%ct HEAD)
    python3 - "$stage/src" "$version" <<'PY'
import sys
from pathlib import Path
from xml.etree import ElementTree
root = Path(sys.argv[1])
old = ElementTree.parse(root / "pom.xml").getroot().findtext("{*}version")
for pom in [root / "pom.xml", *root.glob("*/pom.xml")]:
    text = pom.read_text()
    pom.write_text(text.replace(">" + old + "<", ">" + sys.argv[2] + "<"))
PY
    (cd "$stage/src" && sh scripts/package-release.sh "-Dproject.build.outputTimestamp=$SOURCE_DATE_EPOCH" -Dnotimestamp=true "$@")
    mkdir -p "$repo/target/release"
    cp "$stage/src/target/release/"*.zip "$stage/src/target/release/"*.jar "$stage/src/target/release/SHA256SUMS" "$repo/target/release/"
    exit 0
fi
version=$(python3 -c 'import xml.etree.ElementTree as E; print(E.parse("pom.xml").getroot().find("{*}version").text)')
repository="$repo/target/release/repository"
rm -rf "$repo/target/release"
mvn clean deploy -DdeployAtEnd=true "-DaltDeploymentRepository=github-release::file://$repository" "$@"
# vectrix-gpu is a separate project built against the library just installed (deploy includes install) and
# DynamisGPU from the local repository; its tests run on the reference backend here, on hardware before a release.
mvn -f vectrix-gpu/pom.xml clean deploy "-DaltDeploymentRepository=github-release::file://$repository" "$@"
python3 scripts/package-release.py "$version" "$repository"
