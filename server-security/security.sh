#!/bin/bash

command="${1:-}"
log_file="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/modules/detect.sh"

case "$command" in

    detect)
        detect_suspicious_ips
        ;;

    *)
        echo "Unknown command: $command" >&2
        exit 2
        ;;
esac