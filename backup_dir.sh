#!/bin/bash
# Usage: ./backup_dir.sh /path/to/dir
SRC=${1:?Usage: $0 <directory>}
NAME=$(basename "$SRC")
ARCHIVE="${NAME}_$(date +%Y%m%d_%H%M%S).tar.gz"
tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$NAME" && echo "Backup: $ARCHIVE"