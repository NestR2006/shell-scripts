#!/bin/bash

monitor_errors() {
    local limit="${1:-10}"

    tail -n 0 -F "$log_file" | awk -v limit="$limit" '
        {
            minute = substr($4, 2, 17)   # date, hours and minutes
            if (minute != current) { current = minute; errors = 0 }
            if ($9 >= 400) errors++
            if (errors == limit) {
                print "WARNING: " limit " errors within minute " minute
                fflush()
            }
        }'
}