#!/bin/bash

detect_suspicious_ips() {
    awk -v limit=5 -v window=60 '
    $9 >= 400 {
        ip = $1
        split($4, t, "[^0-9A-Za-z]+")
        now = t[2]*86400 + t[5]*3600 + t[6]*60 + t[7]

        n = ++count[ip]
        times[ip, n % limit] = now

        if (n >= limit && !banned[ip]) {
            diff = now - times[ip, (n + 1) % limit]   # самая старая из последних
            if (diff >= 0 && diff <= window) {
                banned[ip] = 1
                print "BAN: " ip " (" limit " errors in " diff " s)"
                fflush()
            }
        }
    }' "$log_file"
}