
#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 || -z ${1:-} ]]; then
    printf 'Usage: bash scripts/build-pages.sh <new-output-directory>\n' >&2
    exit 2
fi

repository_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
site_root="$repository_root/site"
destination=$1

# Validate the website entry point.
if [[ ! -s "$site_root/index.html" ]]; then
    printf 'Missing or empty site/index.html\n' >&2
    exit 1
fi

# Require an unused output directory.
if [[ -e "$destination" || -L "$destination" ]]; then
    printf 'Output path already exists: %s\n' "$destination" >&2
    exit 1
fi

mkdir -- "$destination"

# 1. Copy shared assets from the repository root.
if [[ -d "$repository_root/assets" ]]; then
    cp -a -- "$repository_root/assets" "$destination/assets"
fi

# 2. Copy site files and merge site/assets over shared assets.
cp -a -- "$site_root/." "$destination/"

# 3. Disable Jekyll processing.
: > "$destination/.nojekyll"

printf 'Assembled Platform Genesis Pages at %s\n' "$destination"
printf 'Entry point: /Platform-Genesis/\n'
