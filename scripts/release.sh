#!/usr/bin/env bash
set -e

VERSION_FILE="ducktrace.sh"

current_version=$(grep -oP '^DUCKTRACE_VERSION="\K[^"]+' "$VERSION_FILE")
if [ -z "$current_version" ]; then
    echo "Error: Could not find DUCKTRACE_VERSION in $VERSION_FILE"
    exit 1
fi
echo "Current version: $current_version"

# Bump patch version
IFS='.' read -r major minor patch <<< "$current_version"
new_patch=$((patch + 1))
new_version="$major.$minor.$new_patch"
echo "New version: $new_version"

# Update ducktrace.sh
sed -i.bak "s/^DUCKTRACE_VERSION=\".*\"/DUCKTRACE_VERSION=\"$new_version\"/" "$VERSION_FILE"
rm "$VERSION_FILE.bak"
echo "Updated $VERSION_FILE"

# Update flake.nix if it exists
if [ -f "flake.nix" ]; then
    sed -i.bak "s/version = \".*\";/version = \"$new_version\";/" flake.nix
    rm flake.nix.bak
    echo "Updated flake.nix"
fi


git add "$VERSION_FILE"
[ -f "flake.nix" ] && git add flake.nix


git commit -m "Bump version to $new_version"
git tag "v$new_version"

# Push to origin (main branch)
git push origin main --tags

echo "Released version $new_version"
