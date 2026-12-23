#!/bin/bash

command="${1:-}"
log_file="${2:-}"

count_requests() {
    awk 'NF > 0 { n++ } END { print n + 0 }' "$log_file"
}

count_status_codes() {
    awk 'NF > 0 { c[$9]++ } END { for (k in c) print k, c[k] }' "$log_file" | sort -n
}

top_ips() {
    awk 'NF > 0 { c[$1]++ } END { for (ip in c) print c[ip], ip }' "$log_file" |
        sort -k1,1nr -k2,2 |
        head -n "$1"
}

error_percentage() {
    awk '
        NF > 0 {
            total++
            if ($9 + 0 >= 400) errors++
        }
        END {
            if (total == 0) {
                print 0
                exit
            }
            print int((100 * errors + int(total / 2)) / total)
        }
    ' "$log_file"
}

request_time_window() {
    [ -n "$1" ] || usage

    awk -v ip="$1" '
        $1 == ip {
            t = substr($4, index($4, ":") + 1)

            if (!found || t < min) min = t
            if (!found || t > max) max = t

            found = 1
        }
        END {
            if (!found) exit 1
            print min, max
        }
    ' "$log_file"
}

detect_suspicious_ips() {
    awk -v threshold="$1" '
        NF > 0 && $9 + 0 >= 400 {
            c[$1]++
        }
        END {
            for (ip in c)
                if (c[ip] > threshold + 0)
                    print c[ip], ip
        }
    ' "$log_file" | sort -k1,1nr -k2,2
}

classify_ip_activity() {
    awk '
        NF > 0 {
            ip = $1
            requests[ip]++

            if ($9 + 0 >= 400)
                errors[ip]++

            if (!((ip, $7) in seen)) {
                seen[ip, $7] = 1
                unique_urls[ip]++
            }
        }

        END {
            for (ip in requests) {
                if (best == "" ||
                    requests[ip] > requests[best] ||
                    (requests[ip] == requests[best] && ip < best))
                    best = ip
            }

            if (best == "")
                exit

            type = "none"

            if (requests[best] >= 50 &&
                10 * errors[best] >= 7 * requests[best]) {

                if (unique_urls[best] <= 3)
                    type = "brute_force"

                else if (unique_urls[best] >= 6)
                    type = "scanning"
            }

            print type, best
        }
    ' "$log_file"
}

top_urls() {
    limit="${1:-10}"
    awk '
        NF > 0 {
            path=$7
            paths[path]++
        };
        END{
            for (path in paths){
                printf("%d\t %s\t \n", paths[path], path)
            }
        }
    ' $log_file | 
        sort -k1,1nr -k2,2 |
        head -n "$limit"
}

methods() {
    limit="${1:-10}"
    awk '
        NF > 0{
            method=$6
            gsub(/"/, "", method)
            methods[method]++
        };
        END{
            for(method in methods){
                printf("%d\t %s\t \n", methods[method], method)
            }
        }
    ' $log_file |
        sort -k1,1nr -k2,2 |
        head -n "$limit"
}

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
    

    *)
        echo "Unknown command: $command" >&2
        exit 2
        ;;
esac