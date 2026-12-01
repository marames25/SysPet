#!/bin/bash

# 1. Memory Usage
get_memory_usage() {
    free | awk '/Mem:/ {
        printf "%.2f", ($2 - $7) / $2 * 100
    }'
}

# 2. CPU Usage
get_cpu_usage() {
    read cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    idle1=$((idle + iowait))
    total1=$((user + nice + system + idle + iowait + irq + softirq + steal))

    sleep 1

    read cpu user nice system idle iowait irq softirq steal rest < /proc/stat

    idle2=$((idle + iowait))
    total2=$((user + nice + system + idle + iowait + irq + softirq + steal))

    total_diff=$((total2 - total1))
    idle_diff=$((idle2 - idle1))

    if [ "$total_diff" -gt 0 ]; then
        awk -v total="$total_diff" -v idle="$idle_diff" \
            'BEGIN { printf "%.2f", (1 - idle / total) * 100 }'
    else
        echo "0.00"
    fi
}

# 3. Disk Usage
get_disk_usage() {
    df -P / | awk 'NR==2 {
        gsub("%", "", $5)
        print $5
    }'
}

# 4. Network Usage
get_network_usage() {
    read rx1 tx1 < <(
        awk -F'[: ]+' '$2 == "eth0" {
            print $3, $11
        }' /proc/net/dev
    )

    sleep 1

    read rx2 tx2 < <(
        awk -F'[: ]+' '$2 == "eth0" {
            print $3, $11
        }' /proc/net/dev
    )

    awk -v rx1="$rx1" -v rx2="$rx2" \
        -v tx1="$tx1" -v tx2="$tx2" \
        'BEGIN {
            printf "%.2f %.2f", (rx2-rx1)/1024, (tx2-tx1)/1024
        }'
}

# 5. Load Average
get_load_average() {
    awk '{ print $1, $2, $3 }' /proc/loadavg
}

# 6. Temperature
get_temperature() {
    echo "N/A"
}

# 7. Threshold Alerts
log_alert() {
    local metric="$1"
    local value="$2"
    local message="High ${metric} Usage: ${value}%"

    echo "$timestamp,WARNING,$metric,$message" >> "$alert_file"

    echo "WARNING: $message"
}

check_thresholds() {
    if awk -v v="$memory_usage" 'BEGIN { exit !(v > 80) }'; then
        log_alert "Memory" "$memory_usage"
    fi

    if awk -v v="$cpu_usage" 'BEGIN { exit !(v > 80) }'; then
        log_alert "CPU" "$cpu_usage"
    fi

    if (( disk_usage > 80 )); then
        log_alert "Disk" "$disk_usage"
    fi
}

# 8. Prepare CSV file
mkdir -p data/logs

log_file="data/logs/system_metrics.csv"
alert_file="data/logs/system_alerts.csv"

if [ ! -s "$log_file" ]; then
    echo "timestamp,memory_percent,cpu_percent,disk_percent,download_kbps,upload_kbps,load_1m,load_5m,load_15m,temperature" > "$log_file"
fi

if [ ! -s "$alert_file" ]; then
    echo "timestamp,level,metric,message" > "$alert_file"
fi

# 8. Continuous Monitoring
while true; do

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    memory_usage=$(get_memory_usage)
    cpu_usage=$(get_cpu_usage)
    disk_usage=$(get_disk_usage)

    read download_speed upload_speed < <(get_network_usage)

    read load_1 load_5 load_15 < <(get_load_average)

    temperature=$(get_temperature)

    # 9. Threshold Alerts
    check_thresholds() {
        if (( $(echo "$memory_usage > 80" | bc -l) )); then
            echo "WARNING: High Memory Usage: ${memory_usage}%"
        fi

        if (( $(echo "$cpu_usage > 80" | bc -l) )); then
            echo "WARNING: High CPU Usage: ${cpu_usage}%"
        fi

        if (( disk_usage > 80 )); then
            echo "WARNING: High Disk Usage: ${disk_usage}%"
        fi
    }
    check_thresholds

    # Save metrics to CSV
    echo "$timestamp,$memory_usage,$cpu_usage,$disk_usage,$download_speed,$upload_speed,$load_1,$load_5,$load_15,$temperature" >> "$log_file"

    # Display current metrics
    echo "--------------------------------"
    echo "Timestamp: $timestamp"
    echo "Memory: ${memory_usage}%"
    echo "CPU: ${cpu_usage}%"
    echo "Disk: ${disk_usage}%"
    echo "Download: ${download_speed} KB/s"
    echo "Upload: ${upload_speed} KB/s"
    echo "Load Average: $load_1, $load_5, $load_15"
    echo "Temperature: $temperature"
    echo "Saved to CSV: $log_file"

    sleep 3
done
