#!/bin/bash

show_help() {
    cat <<'EOF'
Access Log Analyzer
A Bash utility for analyzing web server access logs.

USAGE:
    ./access_log_analyzer.sh <command> <log_file> [options]

COMMANDS:

    count
        Count total number of requests.

    status-codes
        Display the distribution of HTTP status codes.

    top [limit]
        Display the most active IP addresses.
        Default limit: 10.

    errors
        Calculate the percentage of failed requests (HTTP 4xx and 5xx).

    time-window <ip>
        Display the first and last request time for a specific IP.

    detect <threshold>
        Detect IP addresses with more failed requests than the specified threshold.

    classify
        Classify suspicious IP activity (brute-force or scanning).

    top-urls [limit]
        Display the most frequently requested URLs.
        Default limit: 10.

    methods [limit]
        Display HTTP request methods statistics.
        Default limit: 10.

    unique-ips
        Count the number of unique IP addresses.

    unique-urls
        Count the number of unique requested URLs.

    response-size
        Display total and average response size in bytes.

    help
        Display this help message.

EXAMPLES:

    ./access_log_analyzer.sh count access.log
    ./access_log_analyzer.sh status-codes access.log
    ./access_log_analyzer.sh top access.log 5
    ./access_log_analyzer.sh time-window access.log 192.168.1.9
    ./access_log_analyzer.sh detect access.log 3
    ./access_log_analyzer.sh top-urls access.log 10
    ./access_log_analyzer.sh methods access.log 5
    ./access_log_analyzer.sh unique-ips access.log
    ./access_log_analyzer.sh response-size access.log

NOTES:

    - Supports the access log format used by this analyzer.
    - HTTP status codes >= 400 are considered errors.
    - Response sizes are measured in bytes.

EOF
}