#!/bin/bash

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

top_urls() {
    local limit="${1:-10}"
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
    local limit="${1:-10}"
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

unique_ips() {
    awk '
        NF > 0 {
            ip=$1
            ips[ip] = 0
        };
        END{
            for (ip in ips){
                ip_number += 1
            }
            printf("Unique ips: %d\n", ip_number)
        }    
    ' "$log_file"
}

unique_urls() {
    awk '
        NF > 0{
            path=$7
            paths[path] = 0
        };
        END{
            for(path in paths){
                paths_number += 1
            }
            printf("Unique paths: %d\n", paths_number)
        }
    ' "$log_file"
}

response_size() {
    local total_size=0
    local avg_size=0
    local iter=0

    awk '
        NF > 0{
            size=$10
            total_size += size + 0
            iter += 1
        };
        END{
            if (iter == 0) {
                print "No requests found"
                exit
            }
            avg_size = total_size / iter

            printf("Total size: %d\n", total_size)
            printf("Average size: %d\n", avg_size)
        }
    ' "$log_file"
}

ip_stats() {
    local ip_address="${1:?не указан IP}"

    awk -v ip="$ip_address" '
        $1 == ip {
            requests++

            if ($9 >= 200 && $9 < 300)      successful++
            else if ($9 >= 300 && $9 < 400) redirects++
            else if ($9 >= 400 && $9 < 500) client_errors++
            else if ($9 >= 500 && $9 < 600) server_errors++

            if (first_request == "")
                first_request = substr($4, 2)

            last_request = substr($4, 2)

            method=$6
            gsub(/"/, "", method)
            methods[method]=0
        }
        END {
            printf("IP:\t%s\t\n", ip)
            printf ("Total requests:\t%d\n", requests)
            printf ("Successful:\t%d\n", successful)
            printf ("Redirects:\t%d\n", redirects)
            printf ("Client errors:\t%d\n", client_errors)
            printf ("Server errors:\t%d\n", server_errors)
            printf ("Methods:\t")
            for (method in methods){
                printf ("%s ", method)
            }
            printf ("\t \n")
            printf ("First request:\t%s\n", first_request)
            printf ("Last request:\t%s\n", last_request)
        }
    ' "$log_file"
}