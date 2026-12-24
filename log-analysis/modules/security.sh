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