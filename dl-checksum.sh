#!/usr/bin/env sh
set -e
MIRROR=https://gitea.com/gitea/tea/releases/download
DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    local ver="$1"
    local lchecksums="$2"
    local os="$3"
    local arch="$4"
    local dotexe="${5:-}"
    local platform="${os}-${arch}"
    local file="tea-${ver}-${platform}${dotexe}"
    # https://gitea.com/gitea/tea/releases/download/v0.9.2/tea-0.9.2-darwin-amd64
    local url="$MIRROR/v${ver}/$file"
    local sum
    sum=$(awk -v f="$file" '$2 == f { print $1 }' "$lchecksums")
    if ! printf '%s\n' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "no valid sha256 for $file in $MIRROR/v${ver}/checksums.txt" >&2
        exit 1
    fi
    printf "    # %s\n" "$url"
    printf "    %s: sha256:%s\n" "$platform" "$sum"
}

dl_ver ()
{
    local ver="$1"
    local lchecksums="$DIR/tea-${ver}-checksums.txt"
    curl -fsSL --proto '=https' --tlsv1.2 -o "$lchecksums" "$MIRROR/v${ver}/checksums.txt"
    printf "  '%s':\n" "$ver"
    dl "$ver" "$lchecksums" darwin amd64
    dl "$ver" "$lchecksums" darwin arm64
    dl "$ver" "$lchecksums" linux amd64
    dl "$ver" "$lchecksums" linux arm-5
    dl "$ver" "$lchecksums" linux arm-6
    dl "$ver" "$lchecksums" linux arm-7
    dl "$ver" "$lchecksums" linux arm64
    dl "$ver" "$lchecksums" windows amd64 .exe
}

for v in "${@:-0.16.0}"; do
    dl_ver "$v"
done
