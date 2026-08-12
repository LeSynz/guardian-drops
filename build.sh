#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

PACK_NAME="guardian-drops"
BUILD_DIR="$ROOT_DIR/build"
VERSION_FILE="$ROOT_DIR/VERSION"
VARIANTS_DIR="$ROOT_DIR/variants"

usage() {
    echo "Usage: $0 [--version X.Y.Z | --major | --minor | --bug] [--variant NAME]"
    echo "  --version X.Y.Z  set VERSION explicitly"
    echo "  --major          bump major, reset minor/bug to 0"
    echo "  --minor          bump minor, reset bug to 0"
    echo "  --bug            bump bug/patch (default if no flags given)"
    echo "  --variant NAME   which loot table to build (default: default)"
    echo
    echo "Available variants:"
    for f in "$VARIANTS_DIR"/*.json; do
        echo "  - $(basename "$f" .json)"
    done
    exit 1
}

[[ -f "$VERSION_FILE" ]] || echo "0.0.0" > "$VERSION_FILE"

SET_VERSION=""
BUMP="bug"
VARIANT="default"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --version)
            [[ $# -ge 2 ]] || usage
            SET_VERSION="$2"
            shift 2
            ;;
        --major)
            BUMP="major"
            shift
            ;;
        --minor)
            BUMP="minor"
            shift
            ;;
        --bug|--patch)
            BUMP="bug"
            shift
            ;;
        --variant)
            [[ $# -ge 2 ]] || usage
            VARIANT="$2"
            shift 2
            ;;
        *)
            usage
            ;;
    esac
done

VARIANT_FILE="$VARIANTS_DIR/${VARIANT}.json"
if [[ ! -f "$VARIANT_FILE" ]]; then
    echo "Unknown variant: $VARIANT" >&2
    usage
fi

if [[ -n "$SET_VERSION" ]]; then
    VERSION="$SET_VERSION"
else
    IFS='.' read -r MAJOR MINOR BUG <<< "$(tr -d '[:space:]' < "$VERSION_FILE")"

    case "$BUMP" in
        major)
            MAJOR=$((MAJOR + 1))
            MINOR=0
            BUG=0
            ;;
        minor)
            MINOR=$((MINOR + 1))
            BUG=0
            ;;
        bug)
            BUG=$((BUG + 1))
            ;;
    esac

    VERSION="${MAJOR}.${MINOR}.${BUG}"
fi

echo "$VERSION" > "$VERSION_FILE"

OUT_FILE="$BUILD_DIR/${PACK_NAME}-v${VERSION}-${VARIANT}.zip"

mkdir -p "$BUILD_DIR"
rm -f "$OUT_FILE"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

cp pack.mcmeta "$TMP_DIR/"
[[ -f pack.png ]] && cp pack.png "$TMP_DIR/"

mkdir -p "$TMP_DIR/data/minecraft/loot_table/entities"
cp "$VARIANT_FILE" "$TMP_DIR/data/minecraft/loot_table/entities/guardian.json"

find "$TMP_DIR" -type f \( -name '*.mcmeta' -o -name '*.mcfunction' \) -exec sed -i \
    -e "s/__VERSION__/$VERSION/g" \
    -e "s/__VARIANT__/$VARIANT/g" \
    {} +

(cd "$TMP_DIR" && zip -rX "$OUT_FILE" . > /dev/null)

echo "Built $OUT_FILE (version $VERSION, variant $VARIANT)"
