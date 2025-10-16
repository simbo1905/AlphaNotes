#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_DIR
PROJECT_ROOT="$SCRIPT_DIR"
readonly PROJECT_ROOT
RESOURCE_ROOT="$PROJECT_ROOT/assets/resources"
readonly RESOURCE_ROOT

usage() {
  cat <<'EOF'
Usage: ./import_png_stickers.sh <source_dir> <title> [set_id] [max_size_px]

Arguments:
  <source_dir>   Directory containing transparent PNG stickers to import.
  <title>        Human-friendly set title (e.g. "Animals").
  [set_id]       Optional slug for the sticker set (e.g. animals01). If omitted,
                 a slug will be generated from the title with a numeric suffix.
  [max_size_px]  Optional maximum dimension in pixels (defaults to 512).

The script resizes each PNG to the square bounding box, renames the files with
their max dimension, and copies them under assets/resources/<set_id> alongside
metadata.json so the Flutter app can discover the set at runtime.
EOF
}

abort() {
  echo "Error: $*" >&2
  exit 1
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

sanitize_slug() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | sed -e 's/[^a-z0-9]\+/_/g' -e 's/^_//' -e 's/_$//'
}

next_available_set_id() {
  local base="$1"
  local counter=1
  local candidate
  while true; do
    candidate=$(printf '%s%02d' "$base" "$counter")
    if [ ! -d "$RESOURCE_ROOT/$candidate" ]; then
      printf '%s' "$candidate"
      return 0
    fi
    counter=$((counter + 1))
  done
}

ensure_directory() {
  local dir="$1"
  mkdir -p "$dir"
}

update_pubspec_assets() {
  local set_id="$1"
  local pubspec="$PROJECT_ROOT/pubspec.yaml"
  local set_entry="assets/resources/${set_id}/"

  if grep -Fq "$set_entry" "$pubspec"; then
    return 0
  fi

  python3 - <<'PY' "$pubspec" "$set_entry"
from pathlib import Path
import sys

pubspec = Path(sys.argv[1])
set_entry = sys.argv[2]
begin_marker = "# sticker_assets_begin"
end_marker = "# sticker_assets_end"

lines = pubspec.read_text().splitlines()

try:
    begin_index = next(i for i, line in enumerate(lines) if begin_marker in line)
    end_index = next(i for i, line in enumerate(lines) if end_marker in line)
except StopIteration:
    raise SystemExit("Marker block for sticker assets not found in pubspec.yaml")

existing = []
for line in lines[begin_index + 1:end_index]:
    stripped = line.strip()
    if stripped.startswith("- "):
        path = stripped[2:].strip()
        existing.append(path)

if set_entry not in existing:
    existing.append(set_entry)
    existing.sort()

new_block = ["    - " + path for path in existing]
updated = lines[: begin_index + 1] + new_block + lines[end_index:]
pubspec.write_text("\n".join(updated) + "\n")
PY
}

main() {
  if [ "$#" -lt 2 ] || [ "$#" -gt 4 ]; then
    usage
    exit 1
  fi

  local source_dir="$1"
  local title="$2"
  local set_id="${3:-}"
  local max_size="${4:-512}"

  if [ ! -d "$source_dir" ]; then
    abort "Source directory '$source_dir' not found."
  fi

  if ! command_exists sips; then
    abort "'sips' is required but not found. Install the macOS command line tools."
  fi

  if ! source_dir="$(cd "$source_dir" && pwd)"; then
    abort "Unable to resolve source directory."
  fi

  if ! [[ "$max_size" =~ ^[0-9]+$ ]]; then
    abort "max_size_px must be an integer (got '$max_size')."
  fi

  local generated_slug
  generated_slug="$(sanitize_slug "$title")"
  if [ -z "$generated_slug" ]; then
    abort "Unable to derive slug from title '$title'."
  fi

  if [ -z "$set_id" ]; then
    set_id="$(next_available_set_id "$generated_slug")"
  fi

  if ! [[ "$set_id" =~ ^[a-z0-9_]+$ ]]; then
    abort "set_id must be lowercase alphanumeric with optional underscores."
  fi

  ensure_directory "$RESOURCE_ROOT"
  local target_dir="$RESOURCE_ROOT/$set_id"

  if [ -e "$target_dir" ]; then
    abort "Target directory '$target_dir' already exists. Choose a new set_id."
  fi

  ensure_directory "$target_dir"

  local png_found=false
  while IFS= read -r -d '' file; do
    png_found=true
    local filename
    filename="$(basename "$file")"
    local name_without_ext
    name_without_ext="${filename%.*}"
    local name_slug
    name_slug="$(sanitize_slug "$name_without_ext")"
    if [ -z "$name_slug" ]; then
      abort "File '$filename' produces an empty slug."
    fi
    local output_name="${name_slug}_${max_size}.png"
    local output_path="$target_dir/$output_name"
    echo "Resizing $filename -> $output_name"
    sips -s format png --resampleHeightWidthMax "$max_size" "$file" --out "$output_path" >/dev/null
  done < <(find "$source_dir" -maxdepth 1 -type f \( -iname '*.png' \) -print0)

  if [ "$png_found" = false ]; then
    abort "No PNG files found in '$source_dir'."
  fi

  cat >"$target_dir/metadata.json" <<EOF
{
  "title": "$title",
  "type": "png",
  "maxSize": $max_size
}
EOF

  update_pubspec_assets "$set_id"

  echo "Imported sticker set '$title' as '$set_id' into $target_dir"
  }

main "$@"
