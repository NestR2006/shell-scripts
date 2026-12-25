#!/bin/bash

command="${1:-}"
log_file="${2:-}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$SCRIPT_DIR/modules/statistics.sh"
source "$SCRIPT_DIR/modules/security.sh"
source "$SCRIPT_DIR/modules/help.sh"
source "$SCRIPT_DIR/modules/monitoring.sh"


if [[ "$command" == "--help" ]]; then
    show_help
    exit 0
fi

case "$command" in
    count)
        count_requests
        ;;

    status-codes)
        count_status_codes
        ;;

    top)
        limit="${3:-}"
        top_ips "$limit"
        ;;

    errors)
        error_percentage
        ;;

    time-window)
        ip="${3:-}"
        request_time_window "$ip"
        ;;

    detect)
        threshold="${3:-}"
        detect_suspicious_ips "$threshold"
        ;;

    classify)
        classify_ip_activity
        ;;

    top-urls)
        limit="${3:-10}"
        top_urls "$limit"
        ;;

    methods)
        limit="${3:-10}"
        methods "$limit"
        ;;
    
    unique-ips)
        unique_ips
        ;;
    
    unique-urls)
        unique_urls
        ;;

    response-size)
        response_size
        ;;

    ip-stats)
        ip_stats "${3}"
        ;;

    help)
        show_help
        ;;

    monitor)
        monitor_errors "${3:-10}"
        ;;


    *)
        echo "Unknown command: $command" >&2
        echo "Type --help for details"
        exit 2
        ;;
esac