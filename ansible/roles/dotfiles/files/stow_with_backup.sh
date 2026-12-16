#!/usr/bin/env bash
# Stow dotfile packages, backing up any existing files that would conflict.
#
# Usage: stow_with_backup.sh <repo_dir> <backup_dir> <target_dir> <package>...
#
# Prints one "CONFLICT: <path>" line per backed-up file and a final
# "BACKUP_DIR: <path>" line. Exits non-zero if stow itself fails.
set -o pipefail

repo=$1
backup=$2
target=$3
shift 3

# 1. Dry-run every package and collect the paths stow refuses to overwrite.
conflicts=()
for pkg in "$@"; do
  out=$(cd "$repo" && stow -n -v -t "$target" "$pkg" 2>&1)
  while IFS= read -r line; do
    case "$line" in
      "  * existing target"*) conflicts+=("${line##*: }") ;;
      "  * cannot stow"*) conflicts+=("$(sed -E 's/.* over existing target (.*) since .*/\1/' <<<"$line")") ;;
    esac
  done <<<"$out"
done

# 2. Move conflicting files into the backup directory (keeps the same relative path).
if [ "${#conflicts[@]}" -gt 0 ]; then
  mapfile -t unique < <(printf '%s\n' "${conflicts[@]}" | sort -u)
  for rel in "${unique[@]}"; do
    mkdir -p "$backup/$(dirname "$rel")"
    mv "$target/$rel" "$backup/$rel" || exit 1
    echo "CONFLICT: $rel"
  done
  echo "BACKUP_DIR: $backup"
fi

# 3. Apply the symlinks.
for pkg in "$@"; do
  (cd "$repo" && stow -v -t "$target" "$pkg") || exit 1
done
